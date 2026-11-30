---
name: factory-build
argument-hint: "An issue id or a spec path"
description: "Build phase. Turn an accepted plan (written by factory-plan) into code and tests, in one pass on a branch, done only when build, tests and lint pass and a verifier agent, in a fresh context, has run the app against the spec. Works with any tracker (GitHub, Linear, Plane, a folder in the repo…) and any code host (GitHub, GitLab, none). Use when the user asks to build or implement an issue or a spec that already has a plan. Not for writing the plan: that's factory-plan; not for filing a new request: that's factory-intake."
metadata:
  author: Anas Sahel
  version: 1.0.0 # x-release-please-version
  agents: [verifier]
  credits: Build phase of Anthropic's AI-native SDLC playbook (https://claude.com/resources/articles/the-ai-native-sdlc-playbook)
---

Turn an accepted **plan** (`.factory/specs/<id>-<slug>/plan.md`, from the factory-plan skill) into code and tests. Nothing is implemented without a plan: with none on the branch, say "run factory-plan first" and stop.

Everything happens on one branch, `<id>-<slug>`, and reaches the default branch only through its pull request: never push to the default branch. When the code has to depart from the plan, the plan changes in the same commit, so the merged code still matches it.

You implement the plan. Once you believe the work is done, the `verifier` in this skill's `agents/` folder checks it: start it as a fresh subagent with its file as its instructions (and say it in the hand-off too, since the file's `tools` line isn't enforced there: it fixes nothing and edits no file), so its verdict isn't shaped by the assumptions behind the code. Its file names its **model tier** on its `model` line, `opus`: the last check before the user must not be the cheapest one. When the harness lets you choose a subagent's model, start it there, or on your own model when yours is stronger; when it doesn't, it runs on yours.

The skill works with any **tracker**. It needs three operations: read an issue with its comments, comment, and set labels (or the tracker's own fields). An issue carries one **state** at a time: setting a state removes the previous state's label (or `status`), and creates the label when the tracker doesn't have it yet. And with any **code host**:

| Tracker or host | Tool |
|---|---|
| GitHub | `gh` CLI, with `--repo <owner/name>`: issues, and a draft pull request |
| GitLab | `glab` CLI: issues, and a draft merge request |
| Linear, Plane, Jira… | its MCP server or CLI, when one is connected |
| Files | the intent file is the issue: its state is its front matter `status`, never a label; comment by appending `## Comment` with the template's body under it, its own heading dropped (edit that section in place). Once the branch exists, write and read the intent on the branch: its state reaches the default branch with the pull request |
| No issue | the spec and the plan are the tracker. The state is the plan's front matter `status`; what would be a comment goes in the reply |
| No remote | the branch is the delivery: no push, no pull request |

When the repo names a tracker that has no tool in this session, say so and stop.

The pull request body and the issue comments each have a template in [templates.md](templates.md): read it before step 3.

## When it builds

```
designed ──factory-plan──▶ plan.md ──build──▶ built
                                       ↘ blocked
```

Each run starts from the issue's state:

| State | This run |
|---|---|
| `designed` or `planned`, with the plan written, `building`, `blocked` | build: steps 1 to 4 (read every comment since the last build comment) |
| `built` | After the pull request: read its review and its state |

A state before `designed`, or no plan file: say where it stands and stop, e.g. "42 has no plan: run factory-plan first".

**A part** (an issue linked to a `split` parent, from factory-design) has no spec file of its own: its spec is the parent's `.factory/specs/<parent id>-<slug>.md`, narrowed to the criteria, constraints and findings its row of the Proposed split lists. The branch and the pull request are the part's own. Its plan is `.factory/specs/<parent id>-<slug>/plan-<n>.md`, <n> being its row number in the Proposed split. Build a part only once every part it comes after is `built`; otherwise say which one waits and stop.

## Steps

1. **Load.** Find the tracker (named in the request → the repo's `AGENTS.md`, `CLAUDE.md` or README → an `.factory/intent/` folder → none) and the code host (the repo's remote). Read the issue and its comments, the plan, the spec and its frames, the repo's `AGENTS.md` or `CLAUDE.md`, and `.factory/lessons/build.md` when it exists: each line is a rule for this run. The plan's Commands, or else the repo's `AGENTS.md` or `CLAUDE.md`, say how the project builds, tests and lints. Done when you know the state, the plan's steps, and the commands, or that a command is missing.

2. **Build.** Set the state `building`, so no other session starts the same issue. Work in the branch's worktree (add it again when it's gone), and skip each step whose commit is already on the branch. Follow the plan's Steps in order, one commit per row, named after it: `AC<n> · <name>`.
   - Write each criterion's tests with its code, and run them: each must fail for the expected reason before the code exists, and pass after.
   - A bug fix: commit the failing test that reproduces it on its own first, then make it pass without editing that test: other tests may join its file, but its own lines stay as committed (check with `git diff <that commit>`).
   - When a test fails, fix the code, not the test. A test that is wrong is a departure.
   - Keep every constraint of the spec, with its test.
   - Use what the project already has. A new dependency the plan doesn't name is a departure; read secrets from environment variables and list their names in the project's example env file.
   - A criterion that changes a screen, when the spec has a mockup (`.factory/specs/<id>-<slug>/frames.html` or `frames.png`) and a headless browser is at hand: start the app, screenshot each state the frames show, compare it with the mockup, and adjust. 2 or 3 rounds is normal, 3 at most. Commit the last screenshots under `.factory/specs/<id>-<slug>/screens/`; a gap left after 3 rounds goes under the pull request's "Not covered by tests".
   - When the same correction comes up twice (a convention the code expects, a command that needs a flag, a mistake you had to undo) and the repo's agent instructions (`AGENTS.md` or `CLAUDE.md`, whichever it has) lack it, propose it under the pull request's "For AGENTS.md or CLAUDE.md", with the build, test and lint commands each with a sample of healthy output. Never edit that file yourself.
   - A **departure** (a file, an order, a test or a dependency the plan didn't say) updates `plan.md` in the same commit, with a line under Departures: what changed and why. A departure that changes a criterion, a constraint, or what the plan accepted is a question: go to step 4.

   Done when every criterion has its commit.

3. **Done.** Run the build, the full test suite and the lint, and show their output: the work is done only when all three pass. Then hand the `verifier` the spec, the plan, the worktree and the commands, how to start the app included. For each failed check, fix the code (with a failing test first when one can show the problem), run the three commands again, then hand the `verifier` the same inputs and the failed checks again: repeat until its verdict is `pass`, at most 3 runs in all. `built` needs a `pass`; a verdict still `fail` after 3 runs, or a failure you can't fix without changing what the plan accepted, goes to step 4.

   Then close the loop, before the push:
   - **Findings.** In the spec's Findings, set `mitigated` on each finding whose constraints all have a passing test that the verifier also observed, and commit it. Where the findings are kept privately (a public repo), update the private notes when this session can reach them; otherwise name them in the reply.

   Then deliver:
   - When the default branch moved since the branch was created, merge it into the branch first (never rebase a pushed branch), resolve any conflict, and run the three commands again: the pull request must merge as it is.
   - Push the branch when there's a remote, replace the draft pull request's body with the PR template, and mark it ready for review (`gh pr ready`, `glab mr update --ready`): the verifier passed, so the user can review it.
   - Comment on the issue with the build comment, editing it in place when it exists, and set the state `built`.
   - On a public repo, the branch, the commits and the pull request name behaviours, never a finding (no `F<n>`, no finding text): the spec's constraints are already plain requirements.

   Done when the verifier passed, the pull request is ready for review, and the issue is `built` with its build comment pointing to the pull request or the branch.

4. **Blocked.** When a question only a person can answer comes up (a departure from what was accepted, a criterion no test can check, 3 failed tries at the same step), commit the steps that pass, push the branch when there's a remote, comment on the issue with the blocked comment, and set the state `blocked`. Once answered, running the skill again resumes at the first step without a commit. Done when the issue is `blocked` with the question on it.

## After the pull request

A later run on an issue at `built` reads the decision from its pull request:

- **review comments**: apply them on the branch (a failing test first when one can show the problem), run the three commands again, push, and answer each comment. A comment that changes a criterion, a constraint or what the plan accepted is a question: go to step 4.
- **merged**: the item is shipped. Close the issue when the merge didn't (a tracker the closing keyword doesn't reach); with files, `built` on the default branch means shipped. Say so: nothing else waits.
- **closed without merge**: a no. Set the state `planned`, comment the reason from the pull request, and stop: the user says whether to build it again or drop it.
- **open, nothing new**: it waits for the user's review. When it no longer merges cleanly, merge the default branch into the branch, run the three commands again and push; then say so.

## Carried by factory-run

When the factory-run skill says it **carries** the item, read [carried.md](carried.md) before step 1: it owns the stops, and this skill opens no pull request and waits at no gate of its own.

Before replying, remove the worktree (`git worktree remove`): the branch keeps everything, and step 4 adds it again.

Reply with the links (issue, plan, pull request or branch) and where it stands: `built` with the commands' results and what the tests can't cover, or `blocked` with the question.
