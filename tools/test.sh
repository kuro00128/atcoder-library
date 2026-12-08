#!/bin/bash
# usage: test.sh ./a.out [oj options]   (run in a problem folder that has test/)
# Runs the samples with oj. If an expected output contains a decimal number,
# compare with tolerance 1e-9 instead of exact match.
# Spaces at the end of a line are always ignored, like the AtCoder judge.
bin=$1; shift
ulimit -s 1048576 2>/dev/null  # 1 GB stack like the judge (default 8 MB dies on deep recursion)
opts=(-S)  # ignore trailing/extra spaces within a line (newlines still matter)
if grep -qsE '(^|[[:space:]])-?[0-9]+\.[0-9]+([[:space:]]|$)' test/*.out; then
  opts+=(-e 1e-9)
  echo "[float] decimal in expected output: comparing with -e 1e-9"
fi
exec "$HOME/.local/bin/oj" t -c "$bin" -d test "${opts[@]}" "$@"
