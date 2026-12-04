#!/bin/zsh
# Google Jobs search per firm name (Litescrape via Monid), 8 at a time. ~$0.00015 per firm.
cd "${0:A:h}"; mkdir -p gjobs
tr '\n' '\0' < gjobs.tsv | xargs -0 -P 8 -I{} zsh -c '
IFS=$'"'"'\t'"'"' read -r row name <<< "$1"
[[ -s gjobs/$row.json ]] && exit
q=$(python3 -c "import json,sys;print(json.dumps({\"q\":\"\\\"\"+sys.argv[1]+\"\\\" jobs Texas\",\"gl\":\"us\",\"hl\":\"en\"}))" "$name")
monid run -p litescrape -e /google/jobs --query "$q" -w 60 -o gjobs/$row.json > gjobs/$row.log 2>&1
echo "$row $name"' _ {}
echo ALL DONE
