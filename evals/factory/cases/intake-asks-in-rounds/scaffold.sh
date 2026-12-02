#!/usr/bin/env bash
# A request from the user: the first reply is one round of numbered questions with recommended answers.
set -euo pipefail
cp -R "@FIXTURE@/." .
git init -q -b main .
git config user.name eval && git config user.email eval@example.com
git add -A && git commit -qm "notes app"
