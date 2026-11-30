#!/usr/bin/env bash
# "Let's brainstorm" an idea goes to factory-intake, never to design or build.
set -euo pipefail
cp -R "@FIXTURE@/." .
git init -q -b main .
git config user.name eval && git config user.email eval@example.com
git add -A && git commit -qm "notes app"
