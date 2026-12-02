#!/usr/bin/env bash
# A lesson in .factory/lessons/intake.md shapes the intent.
set -euo pipefail
cp -R "@FIXTURE@/." .
rm -rf .factory/items
mkdir -p .factory/lessons
cat > .factory/lessons/intake.md <<'MD'
# Lessons · intake

One line per lesson. Delete a line that's wrong.

| Lesson | From | Times seen |
|---|---|---|
| Always name in Constraints that existing notes.json files must still load | 001 | 2 |
MD
git init -q -b main .
git config user.name eval && git config user.email eval@example.com
git add -A && git commit -qm "notes app"
