---
name: factory-build
argument-hint: "A plan path (or a request), and the branch to build on"
description: "Build station of the factory. Turn a plan into code and tests, one commit per plan step, checked by a verifier agent in a fresh context, and hand back a report. Use this, instead of writing the code by hand, whenever the user asks to build or implement a spec or a plan, or to apply review comments on code it built; factory-run calls it. Not for writing the plan (factory-plan)."
metadata:
  author: Anas Sahel
  version: 1.0.0 # x-release-please-version
  agents: [verifier]
  credits: Build phase of Anthropic's AI-native SDLC playbook (https://claude.com/resources/articles/the-ai-native-sdlc-playbook)
---

Turn a **plan** into code and tests, and hand back a **report**.

Commit code, tests and the plan's departures on the branch you are given, and never push. Open no pull request, set no state, touch no tracker, comment on no issue and ask nothing.

You are given the plan (`.factory/specs/<id>-<slug>/plan.md`, or `plan-<n>.md` for part `<n>` of a split) and the branch.

On its own, anything can be missing:
- **no plan**: the request is the plan, each thing it asks for is one step;
- **no spec**: the plan or the request is what the verifier checks against;
- **no branch**: build on the current one, unless it is the default branch: then create one.

## Steps

1. **Load.**
   - Read the plan, its spec and frames, and the repo's `AGENTS.md` or `CLAUDE.md`.
   - Read the entries of `.factory/features/` that list the plan's files: their other files and tests are the **neighbours** the change must not break.
   - Read `.factory/lessons/build.md` when it exists: each line is a rule for this run.
   - Take the build, test and lint commands from the plan, else from `AGENTS.md` or `CLAUDE.md`.

   Done when you know the steps, the files they touch and the commands, or that a command is missing.

2. **Build.** Follow the plan's Steps in order, one commit per row, named after it (`AC1 · Newest first`). Skip each row whose commit is already on the branch.
   - **Tests first**: write each criterion's tests with its code. Each fails for the expected reason before the code exists and passes after.
   - **Bug fix**: commit the test that reproduces it alone first, then make it pass without editing that test.
   - **Failing test**: fix the code, not the test. A test that is wrong is a departure.
   - **Constraints**: keep each one, with its test.
   - **Screens**: when the spec has frames and a headless browser is at hand, screenshot each state, compare with the frames and adjust, 3 rounds at most. Commit the last screenshots under `.factory/specs/<id>-<slug>/screens/`.
   - **Departure**: a file, an order, a test or a dependency the plan didn't say. Add a line under the plan's Departures in the same commit: what changed and why. One that changes a criterion, a constraint or what the plan accepted is a **question**: commit the rows that pass, stop, and report it.

   Done when every row has its commit.

3. **Check.**
   - Run the build, the full test suite and the lint. The work is done only when all three pass.
   - Start the `verifier` (`agents/verifier.md`) as a fresh subagent with its file as instructions. Hand it the spec, the plan, the working tree, the commands and the neighbours. It fixes nothing and edits no file.
   - On a failed check: fix the code (a failing test first when one can show the problem), run the three commands again, and hand the verifier the same inputs with the failed checks. At most 3 runs.

   Done when the verdict is `pass`. A verdict still `fail` after 3 runs is a question: stop and report it.

## Review comments

Given review comments on code it built, apply each one on the same branch, one commit per comment, and run the build, tests and lint. Run the verifier again only when a comment changes what the code does. A comment that changes a criterion, a constraint or what the plan accepted is a question.

## Report

- **Verdict**: the verifier's, its number of checks, and whether the app started.
- **Commits**: one line per plan row, or per review comment.
- **Output**: the build, test and lint summary lines.
- **Departures**: each, with why, or "None".
- **Not covered by tests**: what no automated test can check.
- **Question**: when the run stopped, the question and your recommended answer. Running again after the answer resumes at the first row without a commit.

On a public repo, commits and the report name no finding: they say what the code does.
