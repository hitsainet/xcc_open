# Migration from Old Structure

If you have an existing XCC project without the `0xcc/` structure, use this to
migrate framework files into it.

### Quick Migration Script
```bash
#!/bin/bash
echo "Migrating XCC framework to 0xcc directory..."

# Create new structure
mkdir -p 0xcc

# Move existing directories
[ -d "adrs" ] && mv adrs 0xcc/
[ -d "docs" ] && mv docs 0xcc/
[ -d "instruct" ] && mv instruct 0xcc/
[ -d "prds" ] && mv prds 0xcc/
[ -d "tasks" ] && mv tasks 0xcc/
[ -d "tdds" ] && mv tdds 0xcc/
[ -d "tids" ] && mv tids 0xcc/

# Create missing directories
mkdir -p 0xcc/scripts

echo "Migration complete! Update your AGENT.md file references to use 0xcc/ paths"
```

### Update File References
After migration, update your `AGENT.md` file references:
- Change `@prds/` to `@0xcc/prds/`
- Change `@adrs/` to `@0xcc/adrs/`
- Update all other framework paths to include `0xcc/` prefix

---

## Renaming documents named with `|`

Earlier versions of this framework named documents `NNN_TYPE|Name.md` (for example `001_FPRD|User_Login.md`).
Windows does not allow `|` in a file name, so such a repository fails to check out there. Names now use `_`:
`001_FPRD_User_Login.md`. To rename existing documents and update references to them, run this from the
repository root on Linux or macOS (it uses `git mv`, so the history follows each file):

```bash
# 1. Rename every tracked file whose name contains '|'.
git ls-files -z | while IFS= read -r -d '' f; do
  case "$f" in *'|'*) git mv -- "$f" "${f//|/_}" ;; esac
done

# 2. Update references in tracked text files: `_FPRD|`, `_FTASKS|` and the rest become `_FPRD_`, `_FTASKS_`.
# (The framework's own script and this guide keep their '|' examples.)
git grep -lzE '_(PPRD|PADR|FPRD|FTDD|FTID|FTASKS)\|' -- . ':!0xcc/scripts/' ':!0xcc/docs/migration.md' | xargs -0 -r \
  perl -pi -e 's/_(PPRD|PADR|FPRD|FTDD|FTID|FTASKS)\|/_$1_/g'

# 3. Check, then review the diff and commit.
bash 0xcc/scripts/check_portable_names.sh
```

If someone already cloned the repository on Windows and the checkout failed, they can fetch again after this
change is pushed. Code or scripts that build document names (for example `f"{num}_FTASKS|{name}.md"`) need the
same change by hand: search them for `|` next to a document type.
