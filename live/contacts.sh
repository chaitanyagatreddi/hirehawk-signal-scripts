#!/bin/zsh
# Live demo: for each firm in picks.tsv, find the decision maker (Apollo people search, free)
# and their verified work email (Apollo people/match, ~$0.026 each), all via the Monid CLI.
# Prints a tab-separated table and copies it to the clipboard, ready to paste into the "Live demo" tab.
cd "${0:A:h}"; mkdir -p out
: > out/contacts.tsv
grep -v '^#' picks.tsv | grep -v '^$' | while IFS=$'\t' read -r firm dom; do
  s=$(python3 -c 'import json,sys;print(json.dumps({"q_organization_domains_list[]":[sys.argv[1]],"person_seniorities[]":["owner","founder","partner","c_suite","director","manager"],"per_page":5}))' "$dom")
  monid run -p apollo -e /mixed_people/api_search --query "$s" -w 60 -o "out/s_$dom.json" > /dev/null 2>&1
  pid=$(python3 -c 'import json,sys
try: p=(json.load(open(sys.argv[1])).get("people") or [])
except Exception: p=[]
print(p[0]["id"] if p else "")' "out/s_$dom.json")
  if [[ -z $pid ]]; then printf "%s\t%s\t\t\tnot found in Apollo\n" "$firm" "$dom" >> out/contacts.tsv; continue; fi
  monid run -p apollo -e /people/match --query "{\"id\":\"$pid\"}" -w 60 -o "out/m_$dom.json" > /dev/null 2>&1
  python3 - "$firm" "$dom" "out/m_$dom.json" >> out/contacts.tsv <<'PY'
import json,sys
firm,dom,f=sys.argv[1:4]
p=json.load(open(f)).get("person") or {}
email=p.get("email") or ""
st=p.get("email_status") or "none"
ok=email.endswith("@"+dom) and st=="verified"
print("\t".join([firm,dom,(p.get("name") or "")+" ("+(p.get("title") or "")+")",email if ok else "",("Apollo – verified" if ok else f"not used: {st}{' / other domain' if email and not email.endswith('@'+dom) else ''}")]))
PY
done
column -t -s $'\t' out/contacts.tsv
pbcopy < out/contacts.tsv && echo "\nCopied. Click cell A2 in the Live demo tab and paste."
