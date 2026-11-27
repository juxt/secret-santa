"""Compress Quint output: the verdict, and for a violation the draw at each step.

Usage: quint run ... | python3 quint-pretty.py
"""
import re
import sys

text = sys.stdin.read()
violation = "[violation]" in text
if violation:
    for block in re.split(r"\[State \d+\]", text)[1:]:
        buys = block.split("buys:", 1)[1].split("inHat", 1)[0]
        pairs = re.findall(r'\("(\w+)", "(\w+)"\)', buys)
        print("  " + (", ".join(f"{a} → {b}" for a, b in sorted(pairs)) or "nobody yet"))
for line in text.splitlines():
    if line.startswith("[ok]") or line.startswith("[violation]") or line.startswith("Trace length"):
        print(line)
