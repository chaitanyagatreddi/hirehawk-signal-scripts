#!/bin/zsh
# 5 at a time (outbound.dev has a shared rate limit). Max ~$0.05 find + $0.01 verify per person.
cd "${0:A:h}"; mkdir -p out
tr '\n' '\0' < people.tsv | xargs -0 -P 5 -I{} ./one.sh {}
echo ALL DONE
