#!/usr/bin/env bash
# Alloy: one spec for every office, checked up to a bound.
cd "$(dirname "$0")" && source ../bin/env.sh

ask() {  # ask <command> <what a solution means> <what no solution means>
  echo; echo "\$ alloy exec -c $1 santa.als"
  grep -E "^(run|check) $1 " santa.als | sed 's/^/  /'
  java -jar ../tools/alloy.jar exec -q -f -c "$1" -t text -o - santa.als 2>/dev/null \
    | python3 -I ../bin/alloy-pretty.py "$2" "$3"
  rm -rf santa
}

echo "1. A draw for four people."
ask aDraw "A draw:" "No draw exists."

echo; echo "2. Do the present-opening chains always come back round?"
ask chainsComeBack "Counterexample:" "No counterexample found in any office of up to 6. Assertion may be valid."

echo; echo "3. Is the whole office one chain?"
ask oneChain "Counterexample:" "No counterexample found. Assertion may be valid."

echo; echo "4. No repeats, year after year."
ask yearAfterYear "Year after year, for three people:" "Impossible."
ask yearAfterYearForTwo "Year after year, for two people:" "No instance found: impossible for two people."
