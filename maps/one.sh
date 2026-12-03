#!/bin/zsh
# one firm: row<TAB>name<TAB>city
cd "${0:A:h}"; IFS=$'\t' read -r row name city <<< "$1"
[[ -s out/$row.rev.json ]] && exit
q=$(python3 -c 'import json,sys;print(json.dumps({"q":sys.argv[1]+" "+sys.argv[2],"type":"search","location":sys.argv[2],"z":12}))' "$name" "$city")
monid run -p litescrape -e /google/maps --query "$q" -w 60 -o out/$row.maps.json >/dev/null 2>&1
pid=$(python3 -c 'import json,sys
d=json.load(open(sys.argv[1]));r=d.get("local_results") or [];p=d.get("place_results") or {}
print((r[0] if r else p).get("place_id",""))' out/$row.maps.json 2>/dev/null)
[[ -z $pid ]] && { echo "$row NO MATCH $name"; exit; }
monid run -p litescrape -e /google/reviews --query "{\"place_id\":\"$pid\",\"sort_by\":\"newestFirst\",\"num\":20}" -w 60 -o out/$row.rev.json >/dev/null 2>&1
echo "$row done $name"
