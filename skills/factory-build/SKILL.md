---
name: factory-build
argument-hint: "A plan path (or a request), and the branch to build on"
description: "Build station of the factory. Turn a plan into code and tests, one commit per plan step, done when build, tests and lint pass, and hand back a report. Use this, instead of writing the code by hand, whenever the user asks to build or implement a spec or a plan, or to apply review comments on code it built; factory-run calls it. Not for writing the plan (factory-plan) or checking the result (factory-review)."
metadata:
  author: Anas Sahel
  version: 1.0.0 # x-release-please-version
  credits: Build phase of Anthropic's AI-native SDLC playbook (https://claude.com/resources/articles/the-ai-native-sdlc-playbook)
---

Turn a **plan** into code and tests, and hand back a **report**.

Commit code, tests and the plan's departures on the branch you are given, and never push. Open no pull request, set no state, touch no tracker, comment on no issue and ask nothing.

You are given the plan (`.factory/specs/<id>-<slug>/plan.md`, or `plan-<n>.md` for part `<n>` of a split) and the branch.

On its own, anything can be missing:
- **no plan**: the request is the plan, each thing it asks for is one step;
- **no branch**: build on the current one, unless it is the default branch: then create one.

## Steps

1. **Load.**
   - Read the plan, its spec and frames, and the repo's `AGENTS.md` or `CLAUDE.md`.
   - Read the entries of `.factory/features/` that list the plan's files: their tests are the neighbours' tests, which must still pass.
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

3. **Check.** Run the build, the full test suite and the lint. Fix the code until all three pass, 3 tries at most on the same failure; then it is a question.

   Done when all three pass.

## Failed checks

Given the failed checks of a review (`factory-review`), fix each on the same branch, a failing test first when one can show the problem, one commit per check, then run step 3. Never edit a test to make a check pass.

## Review comments

Given review comments on code it built, apply each one on the same branch, one commit per comment, then run step 3. Say in the report which ones change what the code does: those need a review again. A comment that changes a criterion, a constraint or what the plan accepted is a question.

## Report

- **Commits**: one line per plan row, failed check or review comment.
- **Output**: the build, test and lint summary lines.
- **Departures**: each, with why, or "None".
- **Not covered by tests**: what no automated test can check.
- **Question**: when the run stopped, the question and your recommended answer. Running again after the answer resumes at the first row without a commit.

On a public repo, commits and the report name no finding: they say what the code does.
