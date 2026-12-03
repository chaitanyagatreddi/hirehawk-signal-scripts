#!/bin/zsh
# one person: row<TAB>name<TAB>domain -> out/<row>.find.json and out/<row>.verify.json
cd "${0:A:h}"; IFS=$'\t' read -r row name dom <<< "$1"
[[ -s out/$row.find.json ]] && exit
body=$(python3 -c 'import json,sys;print(json.dumps({"fullName":sys.argv[1],"companyDomain":sys.argv[2],"providers":"waterfall"}))' "$name" "$dom")
monid run -p outbound.dev -e /people/enrich/email -i "$body" -w 240 -o out/$row.find.json > out/$row.log 2>&1
email=$(python3 -c 'import json,sys,re
t=open(sys.argv[1]).read();m=re.findall(r"[\w.+-]+@[\w-]+\.[\w.-]+",t);print(m[0] if m else "")' out/$row.find.json 2>/dev/null)
if [[ -z $email ]]; then echo "$row not found $name"; exit; fi
monid run -p outbound.dev -e /emails/verify -i "{\"email\":\"$email\"}" -w 60 -o out/$row.verify.json >> out/$row.log 2>&1
echo "$row $email"
