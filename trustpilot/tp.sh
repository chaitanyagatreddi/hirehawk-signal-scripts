#!/bin/zsh
# Trustpilot newest 20 reviews per firm domain, 8 at a time. ~$0.0015 per firm.
cd "${0:A:h}"; mkdir -p tp
tr '\n' '\0' < tp.tsv | xargs -0 -P 8 -I{} zsh -c '
IFS=$'"'"'\t'"'"' read -r row dom <<< "$1"
[[ -s tp/$row.json ]] && exit
monid run -p dataforseo -e /trustpilot/reviews -i "{\"domain\":\"$dom\",\"sort_by\":\"recency\",\"depth\":20}" -w 120 -o tp/$row.json > tp/$row.log 2>&1
echo "$row $dom"' _ {}
echo ALL DONE
