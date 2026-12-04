#!/bin/zsh
# Live demo: search Google Jobs for Texas PI support roles and print firms NOT already in the sheet.
# Uses Litescrape /google/jobs via the Monid CLI. ~$0.00015 per search.
cd "${0:A:h}"; mkdir -p out
i=0
for q in "personal injury case manager Texas" "personal injury intake specialist Texas" "personal injury paralegal Texas" "personal injury legal assistant Texas"; do
  i=$((i+1))
  monid run -p litescrape -e /google/jobs --query "$(python3 -c 'import json,sys;print(json.dumps({"q":sys.argv[1],"gl":"us","hl":"en"}))' "$q")" -w 60 -o out/$i.json > /dev/null 2>&1
done
python3 - <<'PY'
import json,glob
skip=[l.strip() for l in open("existing.txt") if l.strip()]
seen=set(); rows=[]
for f in sorted(glob.glob("out/*.json")):
    for j in json.load(open(f)).get("jobs_results") or []:
        c=(j.get("company_name") or "").strip(); loc=j.get("location") or ""
        if not c or "TX" not in loc and "Texas" not in loc: continue
        if any(s in c.lower() for s in skip): continue
        k=(c.lower(), j.get("title","").lower())
        if k in seen: continue
        seen.add(k); rows.append((c, j.get("title",""), loc, j.get("posted") or "", j.get("via") or ""))
print(f"{len(rows)} new Texas posts from firms not in the sheet\n")
for c,t,l,p,v in rows: print(f"{c[:38]:38} | {t[:42]:42} | {l[:22]:22} | {p:12} | {v}")
PY
