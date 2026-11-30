---
name: factory-map
argument-hint: "Nothing for a full scan, or the files a change touched"
description: "Map station of the factory. Scans the code and keeps `.factory/features/`, an index with one short file per feature: what it does, its files, its tests, and the commit it was read at. Use this, instead of listing the features by hand or searching the code yourself, whenever the user asks what the product already does or where a feature lives, or when factory-run needs to know whether a request is already built. Full scan when the map is missing; otherwise only the entries a change touched."
metadata:
  author: Anas Sahel
  version: 1.0.0 # x-release-please-version
---

Keep a **map** of the features that exist and where they live, so the factory can tell whether a request is already built without reading the whole code. Write files only: no pull request, no state, no question. factory-run commits them.

The map is the folder `.factory/features/`, **one file per feature**. A change that touches one feature edits one file, so pull requests that work in parallel rarely touch the same file. The folder listing is the index: there is no index file to conflict on.

## Steps

1. **Pick the mode.** No `.factory/features/` folder (or it is empty): **full scan**. Otherwise **update**, on the files you are handed (a list, or a commit range: take its changed files). Nothing to update from: stop.

   Done when the mode and, for an update, the changed files are known.

2. **Read the code.**
   - **Full scan**: read the entry points first (routes, commands, screens, jobs, exports), then follow them. Skip generated code, vendored code, lockfiles and `.factory/`.
   - **Update**: read the changed files, and the entries that list them.

   Done when every file in scope is placed or ignored.

3. **Group by feature.** A feature is something a user or another system can do or rely on ("share a note by email"), never a folder or a layer. Aim for 5 to 40 features: merge tiny ones, split a feature when its files serve two separate purposes. One file belongs to one feature; shared helpers go with the feature that uses them most.

   Done when every file is in at most one feature.

4. **Write** one entry per feature with the template: `.factory/features/<slug>.md`, the slug from the feature's name (lowercase, dashes, at most 5 words). Never rename a slug that exists.
   - **Full scan**: write every entry.
   - **Update**: edit only the entries whose files changed. A new file joins the closest entry, or starts one. A deleted file leaves its entry; an entry left with no files is deleted. Leave every other entry untouched, `Checked at` included.

   Done when each entry in scope matches the code.

5. **Stamp.** Set `Checked at` on each entry you wrote to the short commit of the code you read (`git rev-parse --short HEAD`), not to a later one. Commit nothing.

   Done when each written entry carries its commit.

Report: the entries created, changed and deleted, one line each.

## Conflicts

Two branches that changed the same entry conflict on that one file. Do not merge it by hand: take the default branch's version, then run an **update** on the files your branch changed. The entry then matches the merged code.

<entry-template>

# <Feature name>

<What it does for a user, in one sentence.>

- **Files**: <path, path…>
- **Tests**: <path, path… or "none">
- **Checked at**: <short commit>

</entry-template>
