---
name: factory-map
argument-hint: "Nothing for a full scan, or the files a change touched"
description: "Map station of the factory. Scans the code and keeps `.factory/features/`, an index with one short file per feature: what it does, its files and its tests. Use this, instead of listing the features by hand or searching the code yourself, whenever the user asks what the product already does or where a feature lives, or when factory-run needs to know whether a request is already built. Full scan when the map is missing; otherwise only the entries a change touched."
metadata:
  author: Anas Sahel
  version: 1.0.0 # x-release-please-version
---

Keep a **map** of the features that exist and where they live, so the factory can tell whether a request is already built without reading the whole code. Write files only: no pull request, no state, no question, no commit id stored. factory-run commits them, and a commit on the folder is what dates the map.

The map is the folder `.factory/features/`. It holds one **entry** per feature: a short file that says what the feature does and points to its code. Pull requests that work in parallel rarely touch the same entry. The folder listing is the index: there is no index file to conflict on.

## Steps

1. **Pick the mode.** No `.factory/features/` folder (or it is empty): **full scan**. Otherwise **update**, on the files you are handed (a list, or a commit range: take its changed files). Nothing to update from: stop.

   Done when the mode and, for an update, the changed files are known.

2. **Read the code.**
   - **Full scan**: read the entry points first (routes, commands, screens, jobs, exports), then follow them. Skip generated code, vendored code, lockfiles and `.factory/`.
   - **Update**: read the changed files, and every entry that lists one of them.

   Done when every code file in scope is read or skipped.

3. **Group by feature.** A feature is something a user or another system can do or rely on ("share a note by email"), never a folder or a layer. A code file that serves several features (a router, a schema, a command line entry) is listed in each of their entries.

   Done when every feature has its code files, and no code file that matters is left out.

4. **Write** one entry per feature with the template: `.factory/features/<slug>.md`, the slug from the feature's name (lowercase, dashes, at most 5 words). Never rename a slug that exists.
   - **Full scan**: write every entry.
   - **Update**: edit only the entries that list a changed file. A new code file joins the entries it serves, or starts one. A deleted code file leaves its entries; an entry left with no code files is deleted. Leave every other entry untouched.

   Done when each entry in scope matches the code.

Report: the entries created, changed and deleted, one line each.

## Conflicts

When two branches changed the same entry, take the default branch's version. The next update corrects it if needed.

<entry-template>

# <Feature name>

<What it does for a user, in one sentence.>

- **Files**: <path, path…>
- **Tests**: <path, path… or "none">

</entry-template>
