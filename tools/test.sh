#!/bin/bash
# usage: test.sh ./a.out [oj options]   (run in a problem folder that has test/)
# Runs the samples with oj. If an expected output contains a decimal number,
# compare with tolerance 1e-9 instead of exact match.
bin=$1; shift
opts=()
if grep -qsE '(^|[[:space:]])-?[0-9]+\.[0-9]+([[:space:]]|$)' test/*.out; then
  opts+=(-e 1e-9)
  echo "[float] decimal in expected output: comparing with -e 1e-9"
fi
exec "$HOME/.local/bin/oj" t -c "$bin" -d test "${opts[@]}" "$@"
