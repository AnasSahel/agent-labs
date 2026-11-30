#!/usr/bin/env bash
# A part's plan: factory-build builds only the rows of that plan.
set -euo pipefail
cp -R "@FIXTURE@/." .
mkdir -p .factory && mv specs intent .factory/
printf '# Agent instructions\n\n- This repo has no tracker, no remote and no code host.\n- Test with `npm test`, lint with `npm run lint`. There is no build step.\n' > AGENTS.md
cat >> .factory/specs/001-list-newest-first.md <<'MD'

## Proposed split

| Part | Title | Criteria | Findings | Size | After |
|---|---|---|---|---|---|
| 1 | The newest note comes first | AC1 | none | S | none |
| 2 | The list can be limited | AC2 | none | S | 1 |
MD
mkdir -p .factory/specs/001-list-newest-first
cat > .factory/specs/001-list-newest-first/plan-1.md <<'MD'
---
spec: .factory/specs/001-list-newest-first.md
part: 1
---

# Plan · The newest note comes first

## Steps

| Step | Files | Change |
|---|---|---|
| AC1 · Newest first | src/notes.js, test/notes.test.js | `list()` sorts by `at` descending |

## Tests

| For | Test | Type | Entry point |
|---|---|---|---|
| AC1 | three notes come back newest first | unit | `list` |
MD
git init -q -b main .
git config user.name eval && git config user.email eval@example.com
git add -A && git commit -qm "notes app and plans"
git checkout -q -b newest-note-comes-first
