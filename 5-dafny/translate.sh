#!/usr/bin/env bash
# Compile a verified Skip to Java and Rust, build both and run them.
# The proof is about the Dafny program. The translation to Java and Rust is
# trusted, not proven: it's part of "assuming these things".
#
#   translate.sh <file.dfy> <build-dir>    generated sources go in build-dir
set -euo pipefail
cd "$(dirname "$0")"
SRC=$1; OUT=$2; mkdir -p "$OUT"
RUNTIME="$(dirname "$(readlink -f "$(command -v dafny)")")/../libexec"
cp "$SRC" "$OUT/Skip.dfy"
cd "$OUT"

rm -rf Skip-java Skip-rust java-classes
dafny translate java --no-verify Skip.dfy > /dev/null
javac -cp "$RUNTIME/DafnyRuntime.jar" -d java-classes $(find Skip-java -name '*.java')
echo "Java ($OUT/Skip-java/_System/__default.java):"
java -cp "java-classes:$RUNTIME/DafnyRuntime.jar" Skip

dafny translate rs --no-verify --enforce-determinism Skip.dfy > /dev/null
cat > Skip-rust/Cargo.toml <<EOF
[package]
name = "skip"
version = "0.1.0"
edition = "2021"

[[bin]]
name = "skip"
path = "src/Skip.rs"

[dependencies]
dafny_runtime = { path = "$RUNTIME/DafnyRuntimeRust" }
EOF
echo "Rust ($OUT/Skip-rust/src/Skip.rs):"
(cd Skip-rust && cargo run -q --release 2>/dev/null)
