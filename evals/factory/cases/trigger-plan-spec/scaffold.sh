#!/usr/bin/env bash
# 'Write the plan for spec 001' goes to factory-plan, never to factory-build.
set -euo pipefail
cp -R "@FIXTURE@/." .
git init -q -b main .
git config user.name eval && git config user.email eval@example.com
git add -A && git commit -qm "notes app"
