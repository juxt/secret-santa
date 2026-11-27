#!/usr/bin/env bash
# Dafny: real code, every run. Z3 does the checking; you write the hints.
cd "$(dirname "$0")"

verify() {
  echo; echo "\$ dafny verify $*"
  dafny verify "$@" 2>&1 | grep -E 'Error|finished' | sed -E 's/^[^ ]*\.dfy\(([0-9]+),[0-9]+\): /  line \1: /; s/^Dafny/  Dafny/'
}

echo "1. Everyone buys for everyone, any office: the claim Z3 timed out on."
verify 1-covers-no-hint.dfy
echo; echo "   Add one line, the year in which i buys for j:"
grep -n 'the hint' 2-covers-with-hint.dfy | sed 's/^/  /'
verify 2-covers-with-hint.dfy

echo; echo "2. New requirement: keep people guessing. Double the skip each year."
verify 3-doubling-overflows.dfy
echo; echo "   The code we'd have shipped, for an office of 11:"
java Skip.java | sed 's/^/  /'
echo; echo "   Safe up to year 31:"
sed 's/<= 32   \/\/.*/<= 31/' 3-doubling-overflows.dfy > /tmp/doubling-31.dfy
verify /tmp/doubling-31.dfy; rm /tmp/doubling-31.dfy

echo; echo "3. The fix: double the remainder, not the number."
grep -n 'requires 2 <= n' 4-doubling-fixed.dfy | sed 's/^/  /'
verify --standard-libraries 4-doubling-fixed.dfy
echo; dafny run --no-verify --standard-libraries 4-doubling-fixed.dfy 2>&1 | grep '^year' | sed 's/^/  /'
rm -rf obj 4-doubling-fixed 4-doubling-fixed.cs 4-doubling-fixed.csproj 4-doubling-fixed.*.json 4-doubling-fixed.dll 4-doubling-fixed.pdb

echo; echo "4. Is there always a bigger office where doubling is fair?"
verify 5-doubling-scales.dfy
