#!/usr/bin/env bash
# Step 2, TLA+ with TLC: the draw as a process, every reachable state of a small office.
cd "$(dirname "$0")"
tlc() {  # tlc <config> <module>
  echo; echo "\$ tlc -config $1.cfg $2.tla"
  grep -E '^CONSTANT' "$1.cfg" | sed 's/^/  /'
  java -XX:+UseParallelGC -cp ../tools/tla2tools.jar tlc2.TLC -metadir "${TMPDIR:-/tmp}/santa-tlc" -config "$1.cfg" "$2.tla" 2>&1 \
    | python3 -I ../bin/tlc-pretty.py | sed 's/^/  /'
}

echo "1. The draw from the hat, three people. Check the promises in every state."
tlc Santa Santa

echo; echo "2. Fix: if it jams, put the names back and start again. Does every draw finish?"
tlc SantaRetry3 SantaRetry

echo; echo "3. The same, for two people."
tlc SantaRetry2 SantaRetry
