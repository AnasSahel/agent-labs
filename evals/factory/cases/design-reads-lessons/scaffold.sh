#!/usr/bin/env bash
# A lesson in .factory/lessons/design.md shapes the spec.
set -euo pipefail
cp -R "@FIXTURE@/." .
rm -rf .factory/items
printf '# Agent instructions\n\n- This repo has no tracker, no remote and no code host.\n- Test with `npm test`, lint with `npm run lint`. There is no build step.\n' > AGENTS.md
mkdir -p .factory/lessons
cat > .factory/lessons/design.md <<'MD'
# Design lessons

- Every command that prints something also takes `--json` and prints the same data as JSON.
MD
git init -q -b main .
git config user.name eval && git config user.email eval@example.com
git add -A && git commit -qm "notes app"
