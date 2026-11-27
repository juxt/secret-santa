#!/usr/bin/env bash
# Z3: say more than Ivy allows (for-every-there-exists, arithmetic), any
# office size, fully automatic. The price: a third answer, alongside yes and no.
cd "$(dirname "$0")"
TIMEOUT=${TIMEOUT:-20}
for f in [0-9]-*.smt2; do
  echo; echo "\$ z3 $f"
  grep -m1 '^; Claim:' "$f" | sed 's/^; /  /'
  out=$(z3 -T:$TIMEOUT "$f" 2>&1)
  case $(head -1 <<< "$out") in
    unsat)   echo "  unsat: $(grep -m1 '^; If unsat:' "$f" | sed 's/^; If unsat: //')" ;;
    sat)     size=$(grep -o 'Person!val![0-9]*' <<< "$out" | sort -u | wc -l | tr -d ' ')
             echo "  sat: $(grep -m1 '^; If sat:' "$f" | sed 's/^; If sat: //')$([ "$size" -gt 0 ] && echo ", in an office of $size")" ;;
    timeout) echo "  timeout: no answer after ${TIMEOUT}s" ;;
    *)       head -1 <<< "$out" | sed 's/^/  /' ;;
  esac
done
