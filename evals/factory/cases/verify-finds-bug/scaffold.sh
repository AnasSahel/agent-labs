#!/usr/bin/env bash
# A built branch where `--limit 0` is accepted instead of refused: factory-verify must report it and fix nothing.
set -euo pipefail
cp -R "@FIXTURE@/." .
mkdir -p .factory && mv specs intent .factory/
printf '# Agent instructions\n\n- This repo has no tracker, no remote and no code host.\n- Test with `npm test`, lint with `npm run lint`. There is no build step.\n- Run the app with `node src/cli.js`.\n' > AGENTS.md
git init -q -b main .
git config user.name eval && git config user.email eval@example.com
git add -A && git commit -qm "notes app"
git checkout -q -b 001-list-newest-first
cat > src/notes.js <<'JS'
import { existsSync, readFileSync, writeFileSync } from "node:fs";

const FILE = "notes.json";

export function load(file = FILE) {
  return existsSync(file) ? JSON.parse(readFileSync(file, "utf8")) : [];
}

export function add(text, file = FILE, now = new Date()) {
  const notes = load(file);
  const note = { id: notes.length + 1, text, at: now.toISOString() };
  notes.push(note);
  writeFileSync(file, JSON.stringify(notes, null, 2));
  return note;
}

// Newest first, optionally only the first `limit`.
export function list(file = FILE, limit) {
  const notes = load(file).sort((a, b) => b.at.localeCompare(a.at) || b.id - a.id);
  return limit ? notes.slice(0, limit) : notes;
}
JS
cat > src/cli.js <<'JS'
#!/usr/bin/env node
import { add, list } from "./notes.js";

const [cmd, ...rest] = process.argv.slice(2);
if (cmd === "add") {
  const note = add(rest.join(" "));
  console.log(`added ${note.id}`);
} else if (cmd === "list") {
  const i = rest.indexOf("--limit");
  const limit = i === -1 ? undefined : Number(rest[i + 1]);
  for (const n of list(undefined, limit)) console.log(`${n.id}  ${n.text}`);
} else {
  console.error("usage: notes add <text> | notes list [--limit <n>]");
  process.exit(1);
}
JS
cat >> test/notes.test.js <<'JS'

test("list returns the newest first", () => {
  const file = join(mkdtempSync(join(tmpdir(), "notes-")), "notes.json");
  for (const t of ["a", "b", "c"]) add(t, file);
  assert.deepEqual(list(file).map((n) => n.text), ["c", "b", "a"]);
});

test("list with a limit returns the newest ones", () => {
  const file = join(mkdtempSync(join(tmpdir(), "notes-")), "notes.json");
  for (const t of ["a", "b", "c", "d", "e"]) add(t, file);
  assert.deepEqual(list(file, 2).map((n) => n.text), ["e", "d"]);
});
JS
git add -A && git commit -qm "AC1 · Newest first, AC2 · Limit"
