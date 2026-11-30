---
name: factory-design
argument-hint: "An intent file or a request, and the spec file to write"
description: "Design station of the factory. Turn an intent (or a plain request) into a spec: acceptance criteria, approach, structure, build order and frames, reviewed while it is written by specialist agents (security by OWASP, risk by EBIOS RM and ISO 27005, privacy by GDPR, and each of the project's own rules). Writes the spec to the file it is given, or prints it. Use this, instead of writing the spec by hand, whenever the user asks to design, spec or scope a request or an intent (\"spec this\", \"design it\"); factory-run calls it. Not for filing the request (factory-intake) or planning the code (factory-plan)."
metadata:
  author: Anas Sahel
  version: 1.1.0 # x-release-please-version
  credits: Design phase of Anthropic's AI-native SDLC playbook (https://claude.com/resources/articles/the-ai-native-sdlc-playbook)
  agents: [ui-designer, security, risk, privacy, rule-reviewer]
---

Turn an **intent** into a **spec**: what to build and how, with the project's rules applied while it is written.

Write the spec only. Open no pull request, set no state, touch no tracker, wait at no gate and ask nothing: each unknown becomes an **assumption** with the plainest default, which the user corrects when they review the spec.

You are given:
- the **intent**: a file (`.factory/intent/<id>-<slug>.md`) or the request itself;
- optionally a **file** to write the spec to. With none, print the spec and write nothing.

You write the spec. Agents in this skill's `agents/` folder do the rest: the `ui-designer` draws frames, the reviewers (`security`, `risk`, `privacy`, `rule-reviewer`) raise **findings**. Start each as a fresh subagent with its file as its instructions, and say in the hand-off that a reviewer reads only and starts no subagent. Reviewers never write fixes and you never judge your own work. Each agent's `model` line names its tier: start it on that tier when you can choose.

## Steps

1. **Load.**
   - Read the intent: its problem, success and constraints bind the spec.
   - Read the code it touches, the README and the existing screens. Start from the map (`.factory/features/`) when it exists.
   - Read `.factory/lessons/design.md` when it exists: each line is a rule for this run.
   - **Rules**: the built-in security, risk and privacy reviewers, every rule `AGENTS.md` or `CLAUDE.md` names, and each file in `.factory/rules/` (`risk-context.md` aside: it is the risk agent's context).
   - **Owners**: who settles a reviewer's questions (`owner:` in a rule file's front matter, or the repo's `AGENTS.md`). Anyone unnamed is the user.

   Done when you can name who is affected, which code changes, and every rule.

2. **Define what and how.**
   - **Problem** and users, in 2 to 4 sentences.
   - **Criteria** AC1, AC2…: Given / When / Then, one behaviour each, observable results, numbers instead of adjectives. Done when a test author could write a failing test for each without asking.
   - **Approach**: for the main choice, 2 or 3 options with cost and risk; pick one and say why. Prefer the option that leaves fewer decisions, when it meets the intent as well. Follow the stack the code already uses.
   - **Structure**: files or modules to add or change, the criteria each serves. **Data**: tables, fields, routes, settings, with names and types. **Build order**: every criterion, the foundation first.

   Done when a developer knows where each criterion's code goes, and in which order.

3. **Frames.** When the change adds or alters a screen:
   - **External frames** (the intent or the caller gives a link): don't call the `ui-designer`. Put the link in the spec, one line per screen state saying which criteria it shows.
   - **Otherwise** hand the `ui-designer` the criteria, the approach, and the paths of the existing screens and their styles. With a file to write, it writes `<spec file without .md>/frames.html`, and you render it to `frames.png` when a headless browser is at hand. With no file, it returns text frames only. Add its assumptions to yours.
   - **A process with several actors**: draw a Mermaid `flowchart` yourself, one `subgraph` per actor.

   Done when each screen state a criterion names has a frame, or there is no screen.

4. **Review.** Hand every reviewer, in parallel, the draft and the code paths: `security`, `risk` (with `risk-context.md` when it exists) and `privacy` always, `rule-reviewer` once per repo rule with that rule's text. Number the findings F1, F2…, each with its reviewer. Findings describing the same harm are one, at the highest level.

   Done when every reviewer has answered.

5. **Answer.** For each finding:
   - a **constraint** C1, C2…: the safe behaviour the code must keep, where it lives, and the test that checks it through a public entry point. Fold what it changes into step 2. Status `open`.
   - or, when only a person can settle it (a retention period, a legal basis, a trade-off with the intent), a **question** Q1…: its owner, and your recommended answer, applied in the spec as an assumption. Status `open`.

   Then hand each reviewer the revised draft and its findings answered by a constraint, for one check. A finding it marks not closed is revised once more; if still not closed, it becomes a question with your answer as the recommendation.

   Done when every finding has a constraint or a question.

6. **Split.** When the change has 2 to 4 groups of criteria that each work for users on their own, propose a split: for each part, in build order (safest first), a title, one sentence, its criteria and findings by ID, and the parts it comes after. Reword a criterion that spans parts so each part tests its share alone, marked `(reworded)`.

   Done when every criterion and finding has a part, or there is no split.

7. **Write** the spec with [templates.md](templates.md), to the given file, or print it.

   **Public repo** (or unknown): no finding reaches the spec. Keep the constraints as plain requirements with no `For` column, drop the Findings section, and word each question as a plain decision ("How long are notes kept? Recommended: 30 days"). Keep the findings and their full questions out of the repo: put them in the report.

   Done when the spec names no criterion without a test and no finding without a constraint or a question.

To revise after a review comment or an answer, go back to the step it touches, change the spec, and say in the report what changed.

## Report

- the spec file (or the printed spec) and the frames;
- the **`high` findings**, which factory-run lists under its proposal's High risks (on a public repo, here only);
- the **questions**: owner and recommended answer;
- the assumptions;
- the split, when proposed.
