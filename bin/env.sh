# Source this to put the demo tools on PATH. Install them with bin/install-tools.sh.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")/.." && pwd)"
export PATH="$ROOT/tools:$ROOT/tools/ivy-venv/bin:$PATH"
alloy() { java -jar "$ROOT/tools/alloy.jar" "$@"; }
