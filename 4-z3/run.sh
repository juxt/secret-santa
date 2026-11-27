#!/usr/bin/env bash
# Z3: numbers, arithmetic and "for every office size", fully automatic.
# The price: a third answer, alongside yes and no.
cd "$(dirname "$0")"
TIMEOUT=${TIMEOUT:-20}
for f in [0-9]-*.smt2; do
  echo; echo "\$ z3 $f"
  grep -m1 '^; Claim:' "$f" | sed 's/^; /  /'
  result=$(z3 -T:$TIMEOUT "$f" 2>&1 | head -1)
  case $result in
    unsat)   echo "  unsat: no counterexample exists" ;;
    sat)     echo "  sat: counterexample found" ;;
    timeout) echo "  timeout: no answer after ${TIMEOUT}s" ;;
    *)       echo "  $result" ;;
  esac
done
