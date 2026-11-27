#!/usr/bin/env bash
# Dafny: real code, every run. Z3 does the checking; you write the hints.
cd "$(dirname "$0")"
BUILD=build; mkdir -p "$BUILD"   # git-ignored; keeps the generated Java and Rust
RUNTIME="$(dirname "$(readlink -f "$(command -v dafny)")")/../libexec/DafnyRuntime.jar"

verify() {
  echo; echo "\$ dafny verify $*"
  dafny verify "$@" 2>&1 | grep -E 'Error|finished' | sed -E 's/^[^ ]*\.dfy\(([0-9]+),[0-9]+\): /  line \1: /; s/^Dafny/  Dafny/'
}
show() { echo; grep -n "$1" "$2" | sed "s/^/  $2:/"; }
indent() { sed 's/^/  /'; }
caller() {  # run boundary/Caller.java against a translated Skip
  javac -cp "$BUILD/$1/java-classes:$RUNTIME" -d "$BUILD/$1/caller" boundary/Caller.java
  java -cp "$BUILD/$1/caller:$BUILD/$1/java-classes:$RUNTIME" Caller | indent
}

echo "1. Everyone buys for everyone, any office: the claim Z3 timed out on."
verify 1-covers-no-hint.dfy
echo; echo "   Add one line, the year in which i buys for j:"
show 'the hint' 2-covers-with-hint.dfy
verify 2-covers-with-hint.dfy

echo; echo "2. New requirement: keep people guessing. Double the skip each year."
echo "   One function, Skip, from naive to verified."

echo; echo "2a. The obvious code."
verify 3-skip-naive.dfy
echo; echo "   What it does when shipped, for an office of 11. Java:"
java naive/Skip.java | indent
echo; echo "   Rust, debug build:"
rustc -o "$BUILD/skip-debug" naive/skip.rs && "$BUILD/skip-debug" 2>&1 | grep -v -e '^$' -e RUST_BACKTRACE | indent
echo; echo "   Rust, release build:"
rustc -O -o "$BUILD/skip-release" naive/skip.rs && "$BUILD/skip-release" | indent

echo; echo "2b. Admit the limit in the contract."
show 'requires 1 <= year' 4-skip-31-years.dfy
verify 4-skip-31-years.dfy

echo; echo "2c. Double the remainder, not the number. Every year, but a new limit."
show 'requires 2 <= n' 5-skip-remainder.dfy
verify 5-skip-remainder.dfy
echo; echo "   Compiled by Dafny to Java and Rust:"
./translate.sh 5-skip-remainder.dfy "$BUILD/remainder" | indent

echo; echo "2d. Verified code, called from ordinary Java, with an office of 2 billion."
caller remainder

echo; echo "2e. Compare with what's left of the circle. No limit left to break."
show 'requires 2 <= n' 6-skip-circle.dfy
verify 6-skip-circle.dfy
./translate.sh 6-skip-circle.dfy "$BUILD/circle" > /dev/null
echo; echo "   The same Java caller:"
caller circle

echo; echo "3. Is there always a bigger office where doubling is fair?"
verify 7-doubling-scales.dfy
