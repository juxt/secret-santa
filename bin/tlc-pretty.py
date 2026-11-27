"""Turn a TLC error trace into one line per step: which action, and the draw so far.

Usage: java ... tlc2.TLC ... | python3 tlc-pretty.py
"""
import re
import sys

lines = sys.stdin.read().splitlines()
out, action = [], None
for line in lines:
    if line.startswith("Error:") and "behavior" not in line:
        out.append(line)
    elif m := re.match(r"State (\d+): <(\w+)", line):
        action = "start" if m.group(2) == "Initial" else m.group(2)
    elif m := re.match(r"State (\d+): Stuttering", line):
        out.append("  ... and then nothing can ever happen")
    elif m := re.match(r"/\\ buys = \{(.*)\}", line):
        pairs = re.findall(r"<<(\w+), (\w+)>>", m.group(1))
        draw = ", ".join(f"{a} → {b}" for a, b in sorted(pairs)) or "nobody yet"
        out.append(f"  {action:<8} {draw}")
    elif line.startswith("Back to state"):
        out.append("  ... back to the start, for ever")
    elif line.startswith("Model checking completed"):
        out.append(line)
    elif re.match(r"\d+ states generated", line):
        out.append(line)
print("\n".join(out))
