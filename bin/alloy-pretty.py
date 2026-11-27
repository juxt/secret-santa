"""Turn Alloy's text output into a readable draw, one line per year.

Usage: alloy exec ... -t text -o - | python3 alloy-pretty.py FOUND NOT_FOUND
"""
import re
import sys

NAMES = ["Alice", "Bob", "Carol", "Dave", "Erin", "Frank", "Grace", "Heidi"]
found, not_found = sys.argv[1], sys.argv[2]


def name(atom):
    return NAMES[int(atom.split("$")[1])]


years, loop_at = [], None
for line in sys.stdin:
    if line.startswith("------State"):
        if "(loop)" in line:
            loop_at = len(years)
    m = re.search(r"<:buysFor=\{(.*)\}", line)
    if m:
        pairs = [p.split("->") for p in m.group(1).split(", ") if p]
        years.append(", ".join(f"{name(a)} → {name(b)}" for a, b in pairs))

if not years:
    print(f"  {not_found}")
else:
    print(f"  {found}")
    for i, draw in enumerate(years):
        label = f"year {i + 1}" if len(years) > 1 else "draw"
        print(f"    {label}: {draw}")
    if len(years) > 1 and loop_at is not None:
        print(f"    then back to year {loop_at + 1}, for ever")
