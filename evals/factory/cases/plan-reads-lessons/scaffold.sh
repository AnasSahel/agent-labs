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
mkdir -p .factory/lessons
cat > .factory/lessons/plan.md <<'MD'
# Lessons · plan

| Lesson | From | Times seen |
|---|---|---|
| Name in the plan the exact command that runs only the new tests (`npm test -- --test-name-pattern`) | 007 | 1 |
MD
git add -A && git commit -qm "plan lessons"
