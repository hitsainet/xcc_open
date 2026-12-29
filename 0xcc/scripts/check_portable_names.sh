#!/usr/bin/env bash
# check_portable_names.sh — every tracked path must check out on Windows, macOS and Linux,
# and the docs must not name documents with a character Windows forbids.
#
# Fails on:
#   1. a tracked path with a character Windows forbids (< > : " | ? * \ or a control character),
#      a name ending in a space or a dot, a reserved device name (CON, PRN, AUX, NUL,
#      COM1-9, LPT1-9), or two paths that differ only in case (one overwrites the other on
#      the case-insensitive file systems macOS and Windows use by default);
#   2. a markdown reference to a framework document that uses `|` between the type and the
#      name (e.g. `001_FPRD|Name.md`). Document names use `_`: `001_FPRD_Name.md`.
#
# Usage: bash 0xcc/scripts/check_portable_names.sh
# Exit code: 0 = all names portable, 1 = problems listed.

set -u
cd "$(git rev-parse --show-toplevel)" || exit 1

problems=$(git ls-files -z | python3 -c '
import re, sys
forbidden = re.compile(r"[<>:\"|?*\\\x00-\x1f]")
reserved = re.compile(r"^(con|prn|aux|nul|com[1-9]|lpt[1-9])(\..*)?$", re.I)
seen = {}
for path in sys.stdin.buffer.read().decode("utf-8").split("\0")[:-1]:
    for part in path.split("/"):
        if forbidden.search(part):
            print(f"{path}: {part!r} has a character Windows forbids")
        elif part.endswith((" ", ".")):
            print(f"{path}: {part!r} ends in a space or a dot")
        elif reserved.match(part):
            print(f"{path}: {part!r} is a reserved Windows device name")
    key = path.casefold()
    if key in seen:
        print(f"{path}: differs only in case from {seen[key]}")
    seen[key] = path
')

refs=$(git grep -nE '_(PPRD|PADR|FPRD|FTDD|FTID|FTASKS)\|' -- '*.md' ':!0xcc/docs/migration.md' 2>/dev/null)

if [ -n "$problems" ] || [ -n "$refs" ]; then
  [ -n "$problems" ] && { echo "Paths that will not check out on every system:"; echo "$problems"; }
  [ -n "$refs" ] && { echo "Document references using '|' (use '_', e.g. 001_FPRD_Name.md):"; echo "$refs"; }
  exit 1
fi
echo "All names portable."
