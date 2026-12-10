#!/usr/bin/env python3
"""Check that relative Markdown links resolve inside the repository."""

from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
errors = []

for path in sorted(ROOT.rglob("*.md")):
    if ".git" in path.parts:
        continue
    text = path.read_text(encoding="utf-8", errors="replace")
    for target in re.findall(r"\[[^\]]+\]\(([^)]+)\)", text):
        if "://" in target or target.startswith(("#", "mailto:")):
            continue
        local_part = target.split("#", 1)[0]
        if local_part and not (path.parent / local_part).exists():
            errors.append(f"{path.relative_to(ROOT)}: missing {target}")

if errors:
    print("\n".join(errors), file=sys.stderr)
    sys.exit(1)

print("all relative markdown links resolve")
