---
name: factory-plan
argument-hint: "A spec path or an item id, and the branch to write on"
description: "Plan station of the factory. Turn a designed spec into a plan: the files that change, the order of the work, the test that proves each criterion and the risks, written to .factory/specs/<id>-<slug>/plan.md without touching the code. Starts from the feature map instead of reading the code from scratch. Use this, instead of writing the plan by hand, whenever the user asks how to build a spec or an issue that is already designed, or asks for its plan or implementation plan (\"plan it\", \"how would we build this\"); factory-run calls it. Not for filing a request (factory-intake) or writing the code (factory-build)."
metadata:
  author: Anas Sahel
  version: 1.0.0 # x-release-please-version
  credits: Build phase of Anthropic's AI-native SDLC playbook (https://claude.com/resources/articles/the-ai-native-sdlc-playbook)
---

Turn a **spec** into a **plan**: the files that change, the order of the work, the tests and the risks. A good plan is one a developer who never saw this conversation could implement alone.

Write the plan file only: change no code. Open no pull request, set no state, wait at no gate and ask nothing: each unknown becomes an **assumption** with the plainest default, which the user corrects when they review the plan.

You are given the spec (`.factory/specs/<id>-<slug>.md`) and the branch to write on. With a **split**, you are given the spec and one part: the plan covers only the criteria, constraints and findings that part's row of the Proposed split lists, and goes to `.factory/specs/<part id>-<slug>/plan.md`. A part that comes after another assumes the earlier one is built.

## Steps

1. **Load.** Read the spec and its frames, the intent it came from, the repo's `AGENTS.md` or `CLAUDE.md`, and how the project builds, tests and lints (README, scripts, CI config). Read `.factory/lessons/plan.md` when it exists: each line is a rule for this run.

   Done when you know the criteria, the constraints, and the build, test and lint commands (or that one is missing).

2. **Find the files.** Start from the **map**: the files of `.factory/features/` for each feature the spec touches or sits next to. Read them, then follow their imports and callers to what else must change. Search the rest of the code only for what the map doesn't cover. A feature that is new, copies the pattern of its nearest neighbour in the map. When the map is missing, or the spec's feature isn't in it, say so in the report and explore the code instead: for code too large for one context, hand a subagent the spec's structure and take back the files involved.

   Done when every file you will name was read, or is a new file placed beside one you read.

3. **Write the plan** with [templates.md](templates.md), from the spec's approach, structure, data and build order, and the code as it is today:
   - **Files**: each path that changes or is added, what changes, and the criteria and constraints it serves.
   - **Order**: every criterion, the foundation first, each with its files and its tests. Follow the spec's build order; a different one says why.
   - **Tests**: for each criterion and constraint, the test that proves it, its type (unit, integration, end to end) and the public entry point it goes through (a page, a route, a command, an exported function). Test every number in a criterion on both sides of its limit. A bug fix starts with a test that reproduces the bug.
   - **Risks**: what could break while building or shipping it (a migration, a changed interface, stored data, a slow query, a dependency), each with how the plan keeps it safe. Describe a risk by its effect, never as a way to attack the project.
   - **Commands**: build, test, lint. With none yet (no stack, no test runner), the smallest setup is the plan's first step.
   - **Assumptions**: each unknown, with its default. When the spec and the code contradict each other, say so here with your recommendation.

   Done when every criterion and constraint has its place in the order and its test, and the plan names no file you haven't read or placed.

4. **Rate the risk.** Set `tech-lead: yes` in the plan's front matter when the repo's `AGENTS.md` or `CLAUDE.md` classes the change as higher risk. When it has no such rule, set it when the spec has a `high` finding, or the plan has a migration or changes a public interface (an API, a file format, a command's options). Otherwise `no`.

   Done when the front matter says `yes` or `no`.

To revise a plan after a review comment, go back to step 3 on the same branch and answer the comment.

On a public repo, the plan names no finding (no `F<n>`, no finding text): its constraints are plain requirements.

Report: the plan files, whether the tech lead must accept, the assumptions, and the map gaps you met.
