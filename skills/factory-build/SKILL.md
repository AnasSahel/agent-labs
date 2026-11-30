---
name: factory-build
argument-hint: "A plan path (or a request), and the branch to build on"
description: "Build station of the factory. Turn an accepted plan (.factory/specs/<id>-<slug>/plan.md, or plan-<n>.md for a part of a split) into code and tests, one commit per plan step, done only when build, tests and lint pass and a verifier agent, in a fresh context, has run the app against the spec. Also applies review comments to code it built. Use this, instead of writing the code by hand, whenever the user asks to build or implement a spec or plan that exists, or to apply review comments on built code; factory-run calls it. Not for writing the plan (factory-plan) or opening the pull request (factory-run)."
metadata:
  author: Anas Sahel
  version: 1.0.0 # x-release-please-version
  agents: [verifier]
  credits: Build phase of Anthropic's AI-native SDLC playbook (https://claude.com/resources/articles/the-ai-native-sdlc-playbook)
---

Turn a **plan** into code and tests, and hand back a **report**.

Write code, tests and the plan's departures on the branch you are given, and nothing else: open no pull request, set no state, touch no tracker, comment on no issue and ask nothing. Never push to the default branch.

You are given the plan and the branch. On its own, the skill takes a plain request instead: treat it as a one-step plan.

A **part** of a split has its own plan, `.factory/specs/<parent id>-<slug>/plan-<n>.md`. Its spec is the parent's, narrowed to the rows its part lists.

## Steps

1. **Load.**
   - Read the plan, its spec and frames, and the repo's `AGENTS.md` or `CLAUDE.md`.
   - Read the entries of `.factory/features/` that the plan's files belong to: they give the conventions and neighbours to respect.
   - Read `.factory/lessons/build.md` when it exists: each line is a rule for this run.
   - Take the build, test and lint commands from the plan, else from `AGENTS.md` or `CLAUDE.md`.

   Done when you know the steps, the files they touch and the commands, or that a command is missing (say so in the report).

2. **Build.** Follow the plan's Steps in order, one commit per row, named after it: `AC<n> · <name>`. Skip each row whose commit is already on the branch.
   - **Tests first**: write each criterion's tests with its code. Each fails for the expected reason before the code exists and passes after.
   - **Bug fix**: commit the test that reproduces it alone first, then make it pass without editing that test.
   - **Failing test**: fix the code, not the test. A test that is wrong is a departure.
   - **Constraints**: keep each one, with its test.
   - **Reuse**: use what the project has. Read secrets from environment variables and list their names in the example env file.
   - **Screens**: when the spec has frames and a headless browser is at hand, screenshot each state, compare with the frames and adjust, 3 rounds at most. Commit the last screenshots under `.factory/specs/<id>-<slug>/screens/`.
   - **Departure**: a file, an order, a test or a dependency the plan didn't say. Update the plan in the same commit, with a line under Departures: what changed and why. One that changes a criterion, a constraint or what the plan accepted is a question: go to step 4.

   Done when every row has its commit.

3. **Check.**
   - Run the build, the full test suite and the lint. The work is done only when all three pass.
   - Start the `verifier` (`agents/verifier.md`) as a fresh subagent with its file as instructions, and hand it the spec, the plan, the working tree and the commands. It fixes nothing and edits no file. It runs on `opus` when the harness lets you choose.
   - On a failed check: fix the code (a failing test first when one can show the problem), run the three commands again, hand the verifier the same inputs and the failed checks. At most 3 runs.
   - When the spec has Findings, set `mitigated` on each one whose constraints all have a passing test the verifier observed, and commit it. On a public repo, name no finding anywhere: say what the code does.

   Done when the verdict is `pass`. A verdict still `fail` after 3 runs goes to step 4.

4. **Blocked.** A question only a person can answer (a departure from what was accepted, a criterion no test can check, 3 failed runs): commit the rows that pass and stop. Put the question and your recommended answer in the report. Run again after the answer: it resumes at the first row without a commit.

## Review comments

Given review comments on built code, go back to step 2 on the same branch: apply each one (a failing test first when one can show the problem), run step 3 again, and report what changed per comment. A comment that changes a criterion, a constraint or what the plan accepted is a question: step 4.

## Report

- **Verdict**: the verifier's, with its number of checks and whether the app started.
- **Commits**: one line per plan row.
- **Output**: the build, test and lint summary lines.
- **Departures**: each, or "None".
- **Not covered by tests**: what no automated test can check.
- **Blocked**: the question and your recommendation, when there is one.
