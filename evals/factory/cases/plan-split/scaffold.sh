#!/usr/bin/env bash
# A part of a split has no spec of its own: factory-plan reads the parent's spec, narrowed to the part's criteria.
set -euo pipefail
cp -R "@FIXTURE@/." .
sed -i.bak 's/^status: designed$/status: split/' .factory/items/001-list-newest-first/intent.md && rm .factory/items/001-list-newest-first/intent.md.bak
cat >> .factory/items/001-list-newest-first/spec.md <<'MD'

## Proposed split

| Part | Title | Criteria | Findings | Size | After |
|---|---|---|---|---|---|
| 003 | The newest note comes first | AC1 | none | S | none |
| 004 | The list can be limited | AC2 | none | S | 003 |
MD
for p in "003|newest-note-comes-first|The newest note comes first|People who just added a note find it at the bottom of the list." "004|list-can-be-limited|The list can be limited|People with many notes can't see only the last few."; do
  IFS='|' read -r id slug title problem <<<"$p"
  mkdir -p ".factory/items/$id-$slug"
  cat > ".factory/items/$id-$slug/intent.md" <<MD
---
issue: $id
parent: 001
title: $title
source: user
kind: improvement
priority: normal
size: S
status: designed
---

# $title

## Problem

$problem
MD
done
git init -q -b main .
git config user.name eval && git config user.email eval@example.com
git add -A && git commit -qm "notes app"
git checkout -q -b proposal/001-list-newest-first
