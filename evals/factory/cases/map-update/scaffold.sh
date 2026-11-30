#!/usr/bin/env bash
# A map exists; the last commit adds a feature. Only its entry should be written.
set -euo pipefail
cp -R "@FIXTURE@/." .
git init -q -b main .
git config user.name eval && git config user.email eval@example.com
git add -A && git commit -qm "notes app"
mkdir -p .factory/features
cat > .factory/features/add-and-list-notes.md <<MAP
---
title: Add and list notes
description: Keep short notes from the command line.
---

# Add and list notes

## What it does

- add a note
- list the notes, oldest first

## Files

- src/cli.js
- src/notes.js

## Tests

- test/notes.test.js
MAP
git add -A && git commit -qm "map"
cat > src/export.js <<'JS'
import { list } from "./notes.js";

// One line per note: id,text. For spreadsheets.
export function toCsv(file) {
  return list(file).map((n) => `${n.id},"${n.text.replaceAll('"', '""')}"`).join("\n");
}
JS
git add -A && git commit -qm "export notes to csv"
