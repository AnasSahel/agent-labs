---
name: factory-plan
argument-hint: "A spec path or an item id, and the branch to write on"
description: "Plan station of the factory. Turn a designed spec into a plan: the steps of the work in order with the files each one changes, the test that proves each criterion and the risks (one plan per part when the spec is split), written to .factory/items/<id>-<slug>/plan.md (plan-<n>.md per part) without touching the code. Starts from the feature map instead of reading the code from scratch. Use this, instead of writing the plan by hand, whenever the user asks how to build a spec or an issue that is already designed, or asks for its plan or implementation plan (\"plan it\", \"how would we build this\"); factory-run calls it. Not for filing a request (factory-intake) or writing the code (factory-build)."
metadata:
  author: Anas Sahel
  version: 1.2.0 # x-release-please-version
  credits: Build phase of Anthropic's AI-native SDLC playbook (https://claude.com/resources/articles/the-ai-native-sdlc-playbook)
---

Turn a **spec** into a **plan**: the steps of the work in order, with the files each one changes, the tests and the risks. A good plan is one a developer who never saw this conversation could implement alone.

Write the plan file only: change no code. Open no pull request, set no state, wait at no gate and ask nothing: an unknown that two sensible people would settle differently becomes an **assumption** with the plainest default, which the user corrects when they review the plan. Settle every other unknown the way the code already does, and don't list it.

You are given the spec (`.factory/items/<id>-<slug>/spec.md`) and the branch to write on.

With a **split** (the spec has a Proposed split), write one plan per part in the same run, in build order:
- each plan covers only the criteria, constraints and findings its part's row lists;
- part <n> (its row number in the Proposed split) goes to `.factory/items/<id>-<slug>/plan-<n>.md`, beside the spec: the parts have no id yet;
- a later part's plan builds on the files the earlier plans add, by name.

## Steps

1. **Load.**
   - Read the spec and its frames.
   - Read the repo's `AGENTS.md` or `CLAUDE.md` for the build, test and lint commands. Look in the README, the scripts and the CI config only for a command it doesn't give.
   - Read `.factory/lessons/plan.md` when it exists: each line is a rule for this run.

   Done when you know the criteria, the constraints, and the build, test and lint commands (or that one is missing).

2. **Find the files.** Start from the **map**: `.factory/features/` has one entry per feature, listing its code files and its test files.
   - **Entries**: pick the entry of each feature the spec changes or relies on.
   - **Code**: read the code files those entries list, then follow their imports and callers to what else must change.
   - **Tests**: read the test files those entries list: the new tests go there, written the same way.
   - **Rest of the code**: search it only for what the map doesn't cover.
   - **New feature**: copy the pattern of the closest feature in the map.
   - **No map, or no entry for this feature**: explore the code instead, and say so in the report. For code too large for one context, hand a subagent the spec's structure and take back the files involved.

   Done when every file you will name was read, or is a new file placed beside one you read.

3. **Write the plan** with [templates.md](templates.md), from the spec's approach, structure, data and build order, and the code as it is today:
   - **Steps**: one row per criterion, in build order, the foundation first: the files that change or are added, and what changes in each. Follow the spec's build order; a different one says why. A constraint goes on the row of the criterion it limits.
   - **Tests**: for each criterion and constraint, the test that proves it, its type (unit, integration, end to end) and the public entry point it goes through (a page, a route, a command, an exported function). Test every number in a criterion on both sides of its limit. A bug fix starts with a test that reproduces the bug.
   - **Risks**: what could break while building or shipping it (a migration, a changed interface, stored data, a slow query, a dependency), each with how the plan keeps it safe. Describe a risk by its effect, never as a way to attack the project. Rate no risk: the level is the audit's call. When a finding in the spec already names the risk, point to it (`F2`) and keep its level.
   - **Commands**: build, test, lint, only when the repo's `AGENTS.md` or `CLAUDE.md` doesn't give them. With none yet (no stack, no test runner), the smallest setup is the plan's first step.
   - **Assumptions**: each one, with its default. When the spec and the code contradict each other, say so here with your recommendation.

   Drop Risks, Commands or Assumptions when it has nothing to say: a small change gets a small plan.

   Done when every criterion and constraint has its row and its test, and the plan names no file you haven't read or placed.

To revise a plan after a review comment, go back to step 3 on the same branch, apply the comment, and say in the report what changed.

On a public repo, the plan names no finding (no `F<n>`, no finding text): its constraints are plain requirements.

Report: the plan files, the risks no finding covers, the assumptions, and the map gaps you met.
