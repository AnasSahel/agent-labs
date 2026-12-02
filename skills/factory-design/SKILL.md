---
name: factory-design
argument-hint: "An intent file or a request, and the spec file to write"
description: "Design station of the factory. Turn an intent or a plain request into a spec: acceptance criteria, approach, build order and frames, and answer the findings that the security, risk, privacy and rule checks raise on it. Writes the spec to the file it is given, or prints it. Use this, instead of writing the spec by hand, whenever the user asks to design, spec or scope something (\"spec this\", \"design it\"); factory-run calls it. Not for filing the request (factory-intake) or planning the code (factory-plan)."
metadata:
  author: Anas Sahel
  version: 1.1.0 # x-release-please-version
  credits: Design phase of Anthropic's AI-native SDLC playbook (https://claude.com/resources/articles/the-ai-native-sdlc-playbook)
---

Turn an **intent** into a **spec**: what to build and how, with the project's rules applied while it is written.

Write the spec only: no pull request, no state, no tracker, no gate. Ask nothing: an unknown that two sensible people would settle differently becomes an **assumption** with the plainest default, which the user corrects when they review the spec. Settle every other unknown the way the code already does, and don't list it.

The spec is as small as the request: a one-line request gets a spec of a few lines. Add nothing the intent didn't ask for.

You are given:
- the **intent**: a file (`.factory/items/<id>-<slug>/intent.md`) or the request itself;
- optionally a **file** to write the spec to. With none, print the spec and write nothing.

You never check your own spec. The checks (`factory-security`, `factory-risk`, `factory-privacy`, `factory-rule-check`) are run on it by someone else: the `auditor` agent, which factory-run starts. On your own, start it yourself with the spec and what your report says it touches (with no `auditor` installed, a plain subagent told to use those checks). Their **findings** come back to you to answer: see Findings.

## Steps

1. **Load.**
   - Read the intent: its problem, success and constraints bind the spec.
   - Read the code it touches, the README and the existing screens. Start from the map (`.factory/features/`) when it exists.
   - Read `.factory/lessons/design.md` when it exists: each line is a rule for this run.
   - Read the **rules**: every rule `AGENTS.md` or `CLAUDE.md` names, and each file in `.factory/rules/` (`risk-context.md` aside: it is `factory-risk`'s context).

   Done when you can name who is affected, which code changes, and every rule.

2. **Define what and how.**
   - **Problem** and users, in 2 to 4 sentences.
   - **Criteria** AC1, AC2…: Given / When / Then, one behaviour each, observable results, numbers instead of adjectives. One per behaviour the intent names. An edge case gets a criterion only when leaving it undefined would break something that works today; otherwise the code keeps doing what it does.
   - **Approach**: for the main choice, 2 or 3 options with cost and risk; pick one and say why. With one obvious way, one line and no options. Follow the stack the code already uses.
   - **Structure**: files or modules to add or change, the criteria each serves. **Data**: tables, fields, routes, settings, with names and types. **Build order**: every criterion, the foundation first.

   Done when a test author could write a failing test for each criterion without asking, and a developer knows where its code goes.

3. **Frames**, only when the change adds or alters a screen:
   - **A link to frames** came with the intent: put it in the spec, one line per screen state saying which criteria it shows.
   - **Otherwise** use the `factory-frames` skill, with the criteria, the approach and the paths of the existing screens. With a spec file, the mockup goes beside it, as `frames.html` in the same folder. With none, text frames only.

   Done when each screen state a criterion names has a frame, or there is no screen.

4. **Split**, only when the spec has more than 8 criteria. Cut it into 2 to 4 parts that each work for users on their own. For each part, in build order (safest first): a title, one sentence, its criteria by ID, and the parts it comes after. Reword a criterion that spans parts so each part tests its share alone, marked `(reworded)`.

   Done when every criterion has a part, or there is no split.

5. **Write** the spec with [templates.md](templates.md), to the given file, or print it.

   Done when the spec is written or printed.

## Findings

Given findings on a spec you wrote (from the `auditor`, or from the checks), answer each `high` and `medium` one, once, then write the spec again. A `low` finding changes nothing in the spec: it is one line in the report.
- a **constraint** C1, C2…: the safe behaviour the code must keep, where it lives, and the test that checks it through a public entry point. Fold what it changes into the criteria and the structure.
- or a **question** Q1…, when only a person can settle it (a retention period, a legal basis, a trade-off with the intent): its owner (named by the rule or `AGENTS.md`, else the user) and your recommended answer, which the spec applies.
- **Split** also when a part with no `high` finding could ship without waiting for the part that has one: each part lists its findings by ID.
- **Public repo** (`AGENTS.md`, `CLAUDE.md` or the remote says so): no finding reaches the spec. Constraints stay as plain requirements with no `For` column, the Findings section is dropped, and each question is worded as a plain decision ("How long are notes kept? Recommended: 30 days"). The findings stay in the report only, which says the spec leaves them out because the repo is public.

Done when every `high` and `medium` finding has a constraint or a question, and the spec names no finding without one.

To revise after a review comment or an answer, go back to the step it touches, change the spec, and say in the report what changed.

## Report

- the spec file (or the printed spec) and the frames;
- once findings were answered, the **`high` findings** and how each is answered, which factory-run lists under its proposal's High risks (on a public repo, here only);
- the **questions**: owner and recommended answer;
- **Touches**, so the caller knows which checks the spec needs: sign-in, permissions, money or a new way for outside input to come in (a route, an upload, a file someone else writes); personal data; each project rule the change is about; or "nothing to check". A change to wording, to a message or to how existing data is shown touches nothing;
- the assumptions;
- the split, when proposed.
