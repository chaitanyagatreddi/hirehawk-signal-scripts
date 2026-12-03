#!/bin/zsh
# 8 firms at a time
cd "${0:A:h}"; mkdir -p out
tr '\n' '\0' < firms.tsv | xargs -0 -P 8 -I{} ./one.sh {}
echo ALL DONE
