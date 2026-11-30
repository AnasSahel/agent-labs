---
name: factory-map
argument-hint: "Nothing for a full scan, or the files a change touched"
description: "Map station of the factory. Scans the code and keeps `.factory/features/`, an index with one short entry per feature: what it does, its code files and its tests. Use this, instead of listing the features by hand or searching the code yourself, whenever the user asks what the product already does or where a feature lives, or when factory-run needs to know whether a request is already built. Full scan when the map is missing; otherwise only the entries a change touched."
metadata:
  author: Anas Sahel
  version: 1.0.0 # x-release-please-version
---

Keep a **map** of the features that exist: the folder `.factory/features/`, with one **entry** per feature. An entry is a short file that says what the feature does and points to its code, so the factory can tell whether a request is already built without reading all the code.

Write files only: no pull request, no state, no question.

## Steps

1. **Pick the mode.** No `.factory/features/` folder (or it is empty): **full scan**. Otherwise **update**, on the files you are handed (a list, or a commit range: take its changed files). Handed no files: write nothing and say so.

   Done when the mode and, for an update, the changed files are known.

2. **Read the code.**
   - **Full scan**: read the entry points first (routes, commands, screens, jobs, exports), then follow them. Skip generated code, vendored code, lockfiles and `.factory/`.
   - **Update**: read the changed files, and every entry that lists one of them.

   Done when every code file in scope is read or skipped.

3. **Group by feature.** A feature is something a user or another system can do or rely on ("share a note by email"), never a folder or a layer. A code file that serves several features (a router, a schema, a command line entry) is listed in each of their entries.

   Done when every code file read is in an entry or skipped.

4. **Write** one entry per feature with the template: `.factory/features/<slug>.md`, the slug from the feature's name (lowercase, dashes, at most 5 words). Never rename a slug that exists.
   - **Full scan**: write every entry.
   - **Update**: edit only the entries that list a changed file. A code file that no entry lists joins the entries it serves, or starts one. A deleted code file leaves its entries; an entry left with no code files is deleted. Leave every other entry untouched.

   Done when each entry in scope matches the code, and its list says what a user can do today.

Report: the entries created, changed and deleted, one line each.

<entry-template>

---
title: <Feature name>
description: <What it is for, in one sentence.>
---

# <Feature name>

## What it does

- <one thing a user can do, with the detail that tells it apart: "list notes, oldest first">
- <at most 5 lines; with more, split the feature>

## Files

- <path>

## Tests

- <path, or "none">

</entry-template>
