---
name: factory-plan
argument-hint: "A spec path or an item id, and the branch to write on"
description: "Plan station of the factory. Turn a designed spec into a plan: the files that change, the order of the work, the test that proves each criterion and the risks (one plan per part when the spec is split), written to .factory/specs/<id>-<slug>/plan.md without touching the code. Starts from the feature map instead of reading the code from scratch. Use this, instead of writing the plan by hand, whenever the user asks how to build a spec or an issue that is already designed, or asks for its plan or implementation plan (\"plan it\", \"how would we build this\"); factory-run calls it. Not for filing a request (factory-intake) or writing the code (factory-build)."
metadata:
  author: Anas Sahel
  version: 1.0.0 # x-release-please-version
  credits: Build phase of Anthropic's AI-native SDLC playbook (https://claude.com/resources/articles/the-ai-native-sdlc-playbook)
---

Turn a **spec** into a **plan**: the files that change, the order of the work, the tests and the risks. A good plan is one a developer who never saw this conversation could implement alone.

Write the plan file only: change no code. Open no pull request, set no state, wait at no gate and ask nothing: each unknown becomes an **assumption** with the plainest default, which the user corrects when they review the plan.

You are given the spec (`.factory/specs/<id>-<slug>.md`) and the branch to write on.

With a **split** (the spec has a Proposed split), write one plan per part in the same run, in build order:
- each plan covers only the criteria, constraints and findings its part's row lists;
- each goes to `.factory/specs/<part id>-<slug>/plan.md`;
- a later part's plan builds on the files the earlier plans add, by name.

## Steps

1. **Load.** Read the spec and its frames, the intent it came from, the repo's `AGENTS.md` or `CLAUDE.md`, and how the project builds, tests and lints (README, scripts, CI config). Read `.factory/lessons/plan.md` when it exists: each line is a rule for this run.

   Done when you know the criteria, the constraints, and the build, test and lint commands (or that one is missing).

2. **Find the files.** Start from the **map**: the files of `.factory/features/` for each feature the spec touches or sits next to. Read them, then follow their imports and callers to what else must change. Search the rest of the code only for what the map doesn't cover. A feature that is new, copies the pattern of its nearest neighbour in the map. When the map is missing, or the spec's feature isn't in it, say so in the report and explore the code instead: for code too large for one context, hand a subagent the spec's structure and take back the files involved.

   Done when every file you will name was read, or is a new file placed beside one you read.

3. **Write the plan** with [templates.md](templates.md), from the spec's approach, structure, data and build order, and the code as it is today:
   - **Files**: each path that changes or is added, what changes, and the criteria and constraints it serves.
   - **Order**: every criterion, the foundation first, each with its files and its tests. Follow the spec's build order; a different one says why.
   - **Tests**: for each criterion and constraint, the test that proves it, its type (unit, integration, end to end) and the public entry point it goes through (a page, a route, a command, an exported function). Test every number in a criterion on both sides of its limit. A bug fix starts with a test that reproduces the bug.
   - **Risks**: what could break while building or shipping it (a migration, a changed interface, stored data, a slow query, a dependency), each with how the plan keeps it safe. Describe a risk by its effect, never as a way to attack the project. Mark a risk `high` only when it changes stored data, breaks a public interface people already use (an API, a file format, a command's options), or the repo's `AGENTS.md` or `CLAUDE.md` calls it high.
   - **Commands**: build, test, lint, only when the repo's `AGENTS.md` or `CLAUDE.md` doesn't give them. With none yet (no stack, no test runner), the smallest setup is the plan's first step.
   - **Assumptions**: each unknown, with its default. When the spec and the code contradict each other, say so here with your recommendation.

   Drop Risks, Commands or Assumptions when it has nothing to say: a small change gets a small plan.

   Done when every criterion and constraint has its place in the order and its test, and the plan names no file you haven't read or placed.

To revise a plan after a review comment, go back to step 3 on the same branch and answer the comment.

On a public repo, the plan names no finding (no `F<n>`, no finding text): its constraints are plain requirements.

Report: the plan files, the `high` risks, the assumptions, and the map gaps you met.
