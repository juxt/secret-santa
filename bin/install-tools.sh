#!/usr/bin/env bash
# Installs every tool the demos need into ./tools (ignored by git).
# Lean and Z3 are expected on PATH already (elan and `brew install z3`).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$ROOT/tools/src"
cd "$ROOT/tools"

command -v dafny >/dev/null || brew install dafny

[ -f alloy.jar ] || curl -sSL -o alloy.jar \
  https://github.com/AlloyTools/org.alloytools.alloy/releases/download/v6.2.0/org.alloytools.alloy.dist.jar

[ -f tla2tools.jar ] || curl -sSL -o tla2tools.jar \
  https://github.com/tlaplus/tlaplus/releases/download/v1.7.4/tla2tools.jar

command -v quint >/dev/null || npm install -g @informalsystems/quint

if [ ! -x limboole ]; then
  cd src
  curl -sSL -o picosat.tar.gz https://fmv.jku.at/picosat/picosat-965.tar.gz
  curl -sSL -o limboole.tgz https://fmv.jku.at/limboole/limboole1.2.tgz
  tar xzf picosat.tar.gz && rm -rf picosat && mv picosat-965 picosat
  tar xzf limboole.tgz
  (cd picosat && ./configure.sh && make)
  (cd limboole1.2 && ./configure.sh --picosat && make)
  cp limboole1.2/limboole ../limboole
  cd ..
fi

# Ivy only ships wheels for CPython 3.10.
if [ ! -x ivy-venv/bin/ivy_check ]; then
  uv venv --python 3.10 ivy-venv
  uv pip install --python ivy-venv/bin/python ms-ivy
fi

echo "Tools installed. Run: source bin/env.sh"
