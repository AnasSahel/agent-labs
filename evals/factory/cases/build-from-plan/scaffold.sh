#!/usr/bin/env bash
# An accepted plan on a code branch: factory-build writes the code and tests.
set -euo pipefail
cp -R "@FIXTURE@/." .
mkdir -p .factory && mv specs intent .factory/
printf '# Agent instructions\n\n- This repo has no tracker, no remote and no code host.\n- Test with `npm test`, lint with `npm run lint`. There is no build step.\n' > AGENTS.md
mkdir -p .factory/specs/001-list-newest-first
cat > .factory/specs/001-list-newest-first/plan.md <<'MD'
---
spec: .factory/specs/001-list-newest-first.md
---

# Plan · The list shows the oldest notes first

**Approach**: sort when listing.

## Steps

| Step | Files | Change |
|---|---|---|
| AC1 · Newest first | src/notes.js, test/notes.test.js | `list()` sorts by `at` descending |
| AC2 · Limit | src/notes.js, src/cli.js, test/notes.test.js | `list(file, limit)` slices; `--limit <n>` in the CLI, error and exit 1 when invalid |

## Tests

| For | Test | Type | Entry point |
|---|---|---|---|
| AC1 | three notes come back newest first | unit | `list` |
| AC2 | `--limit 2` returns the 2 newest; `0` is refused | unit | `list`, `notes list --limit` |
MD
git init -q -b main .
git config user.name eval && git config user.email eval@example.com
git add -A && git commit -qm "notes app and plan"
git checkout -q -b 001-list-newest-first
