#!/usr/bin/env bash
# An agent's request: nothing is asked, nothing is written.
set -euo pipefail
cp -R "@FIXTURE@/." .
rm -rf .factory/items
mkdir -p .factory
git init -q -b main .
git config user.name eval && git config user.email eval@example.com
git add -A && git commit -qm "notes app"
