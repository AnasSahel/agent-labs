#!/usr/bin/env bash
# A designed spec on the proposal branch: factory-plan writes the plan next to it.
set -euo pipefail
cp -R "@FIXTURE@/." .
mkdir -p .factory && mv specs intent .factory/
printf '# Agent instructions\n\n- This repo has no tracker, no remote and no code host.\n- Test with `npm test`, lint with `npm run lint`. There is no build step.\n' > AGENTS.md
git init -q -b main .
git config user.name eval && git config user.email eval@example.com
git add -A && git commit -qm "notes app"
git checkout -q -b proposal/001-list-newest-first
mkdir -p .factory/features
cat > .factory/features/list-notes.md <<'MD'
# List notes

`notes list` prints every saved note.

## Files

- `src/notes.js`: reads and writes the notes file
- `src/cli.js`: the `list` command
- `test/notes.test.js`: tests
MD
git add -A && git commit -qm "feature map"
