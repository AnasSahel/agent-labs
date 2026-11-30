---
name: factory-design
argument-hint: "An intent file or a request, and the spec file to write"
description: "Design station of the factory. Turn an intent or a plain request into a spec: acceptance criteria, approach, build order and frames, reviewed by specialist agents when the change is sensitive. Writes the spec to the file it is given, or prints it. Use this, instead of writing the spec by hand, whenever the user asks to design, spec or scope something (\"spec this\", \"design it\"); factory-run calls it. Not for filing the request (factory-intake) or planning the code (factory-plan)."
metadata:
  author: Anas Sahel
  version: 1.1.0 # x-release-please-version
  credits: Design phase of Anthropic's AI-native SDLC playbook (https://claude.com/resources/articles/the-ai-native-sdlc-playbook)
  agents: [ui-designer, security, risk, privacy, rule-reviewer]
---

Turn an **intent** into a **spec**: what to build and how, with the project's rules applied while it is written.

Write the spec only: no pull request, no state, no tracker, no gate. Ask nothing: each unknown becomes an **assumption** with the plainest default, which the user corrects when they review the spec.

You are given:
- the **intent**: a file (`.factory/intent/<id>-<slug>.md`) or the request itself;
- optionally a **file** to write the spec to. With none, print the spec and write nothing.

Agents in this skill's `agents/` folder help: the `ui-designer` draws frames, the reviewers (`security`, `risk`, `privacy`, `rule-reviewer`) raise **findings**. Start each as a fresh subagent with its file as its instructions. A reviewer reads only: it never writes the fix, and you never judge your own work.

## Steps

1. **Load.**
   - Read the intent: its problem, success and constraints bind the spec.
   - Read the code it touches, the README and the existing screens. Start from the map (`.factory/features/`) when it exists.
   - Read `.factory/lessons/design.md` when it exists: each line is a rule for this run.
   - Read the **rules**: every rule `AGENTS.md` or `CLAUDE.md` names, and each file in `.factory/rules/` (`risk-context.md` aside: it is the risk agent's context).

   Done when you can name who is affected, which code changes, and every rule.

2. **Define what and how.**
   - **Problem** and users, in 2 to 4 sentences.
   - **Criteria** AC1, AC2…: Given / When / Then, one behaviour each, observable results, numbers instead of adjectives.
   - **Approach**: for the main choice, 2 or 3 options with cost and risk; pick one and say why. Follow the stack the code already uses.
   - **Structure**: files or modules to add or change, the criteria each serves. **Data**: tables, fields, routes, settings, with names and types. **Build order**: every criterion, the foundation first.

   Done when a test author could write a failing test for each criterion without asking, and a developer knows where its code goes.

3. **Frames**, only when the change adds or alters a screen:
   - **A link to frames** came with the intent: put it in the spec, one line per screen state saying which criteria it shows.
   - **Otherwise** hand the `ui-designer` the criteria, the approach and the paths of the existing screens. With a spec file, it writes its mockup beside it, as `<spec file without .md>/frames.html`. With none, it returns text frames.

   Done when each screen state a criterion names has a frame, or there is no screen.

4. **Review**, only what the change touches. In parallel, hand each reviewer the draft and the code paths:

   | The change touches | Reviewer |
   |---|---|
   | sign-in, permissions, money, or input from outside (a form, a file, a network call) | `security`, and `risk` (with `risk-context.md` when it exists) |
   | personal data | `privacy` |
   | what a repo rule is about (a screen for an accessibility rule, wording for a brand rule) | `rule-reviewer`, once per rule that applies, with the rule's text |

   Nothing touched: no review, and the report says so. Number the findings F1, F2…, each with its reviewer. Findings describing the same harm are one, at the highest level.

   Done when every reviewer called has answered, or none was needed.

5. **Answer** each finding, once, with:
   - a **constraint** C1, C2…: the safe behaviour the code must keep, where it lives, and the test that checks it through a public entry point. Fold what it changes into step 2.
   - or a **question** Q1…, when only a person can settle it (a retention period, a legal basis, a trade-off with the intent): its owner (named by the rule or `AGENTS.md`, else the user) and your recommended answer, which the spec applies.

   Done when every finding has a constraint or a question.

6. **Split**, only when the spec has more than 8 criteria, or when a part with no `high` finding could ship without waiting for the part that has one. Cut it into 2 to 4 parts that each work for users on their own. For each part, in build order (safest first): a title, one sentence, its criteria and findings by ID, and the parts it comes after. Reword a criterion that spans parts so each part tests its share alone, marked `(reworded)`.

   Done when every criterion and finding has a part, or there is no split.

7. **Write** the spec with [templates.md](templates.md), to the given file, or print it.

   **Public repo** (`AGENTS.md`, `CLAUDE.md` or the remote says so): no finding reaches the spec. Constraints stay as plain requirements with no `For` column, the Findings section is dropped, and each question is worded as a plain decision ("How long are notes kept? Recommended: 30 days"). The findings go in the report only.

   Done when the spec is written or printed, and names no finding without a constraint or a question.

To revise after a review comment or an answer, go back to the step it touches, change the spec, and say in the report what changed.

## Report

- the spec file (or the printed spec) and the frames;
- the **`high` findings**, which factory-run lists under its proposal's High risks (on a public repo, here only);
- the **questions**: owner and recommended answer;
- the assumptions, and whether a review ran;
- the split, when proposed.
