#!/usr/bin/env bash
# Quint: the same model, in syntax closer to TypeScript, with three ways to check it.
cd "$(dirname "$0")"
q() { echo; echo "\$ quint $*"; quint "$@" 2>&1 | python3 -I ../bin/quint-pretty.py | sed 's/^/  /'; }

echo "1. Random simulation: 2,000 runs of up to 20 steps. Do the promises hold?"
q run --main=office3 --invariant=promises --max-steps=20 --max-samples=2000 santa.qnt

echo; echo "2. No complaint about the jam. Ask for it explicitly."
q run --main=office3 --invariant=neverJammed --max-steps=20 santa.qnt

echo; echo "3. Exhaustive, every run up to 8 steps, via Apalache (which uses Z3)."
q verify --main=office3 --invariant=promises --max-steps=8 santa.qnt

echo; echo "4. Exhaustive, every reachable state, via TLC. Quint runs TLC with -deadlock, which turns the jam check off."
q verify --backend=tlc --main=office3 --invariant=promises santa.qnt
