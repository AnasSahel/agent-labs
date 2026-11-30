---
name: factory-intake
argument-hint: "The request: a bug, idea or feature to think through"
description: "Intake station of the factory. Use this, instead of writing an intent by hand, whenever the user wants to brainstorm or think through a bug, idea or feature before it is built (\"let's brainstorm this\", \"help me flesh this out\", \"what do I actually want here?\"): short rounds of questions with recommended answers, one builder check that ends it, then the intent written to a file with a trace of every answer. Also writes the intent for a request from another agent, asking nothing. Works on its own, or called by factory-run for every new request; to build and deliver it, use factory-run."
metadata:
  author: Anas Sahel
  version: 1.0.0 # x-release-please-version
  credits: Structure and stop rules adapted from obra's superpowers brainstorming (https://github.com/obra/superpowers), MIT. Rounds with recommended answers from Matt Pocock's grilling (https://github.com/mattpocock/skills), MIT. Plan phase of Anthropic's AI-native SDLC playbook (https://claude.com/resources/articles/the-ai-native-sdlc-playbook).
---

Turn a **request** into an **intent**: the problem, not the solution, in the originator's words, brainstormed until it is concrete.

It works on its own or inside the factory, the same way. It writes two files and nothing else: no pull request, no tracker item, no state, no commit.

| Given by the caller | Without it |
|---|---|
| **file**: where to write the intent | `.factory/intent/<slug>.md` |
| **source**: `user`, or `agent:<name>` | `user` |

The intent goes wherever the repo goes: it never says how the project could be attacked.

## Steps

1. **Load.**
   - Read `.factory/lessons/intake.md` when it exists: each line is a rule for this run.
   - Read what the request points at, the project's `CLAUDE.md`, `AGENTS.md` and glossary, and `.factory/features/` when present.
   - Use the project's own terms. Call out a word that clashes with them, or a claim the code contradicts.

   Done when you can say how the relevant parts work today, and what is still unknown.

2. **Ask.** With a request from another agent, ask nothing: put what the code answers in the problem and the evidence, and write `[to fill]` for each decision it didn't state.

   Otherwise talk in rounds of at most 3 numbered questions, each with your recommended answer, worded so "yes" accepts it:

   <round-template>
   **Q1. <title>**: <question, built on their last answer or on what you found>
   Recommended: <your answer, and why when it isn't plain>
   </round-template>

   - **Only the problem**: who is affected, why now, what success looks like, what is out of scope, a constraint. A choice about the solution (a limit, a placement, a format, who may do what) is never asked, even with a default: it goes under Open questions, for the spec.
   - **Never a fact**: what the code or the docs answer is yours to look up.
   - **Never a minor choice**: decide it and say so.
   - **Open before menus**: "what should someone do when they land on it?" first; options only when they're stuck.
   - **Way out**: the first round ends with "Or say go and I'll work with my recommendations."
   - **Play back**: once a part is clear, say it in a few lines, theirs as theirs and your fills as your proposals.

   Done when every section the intent needs is concrete.

3. **Builder check.** Hand the draft to a fresh subagent (or read it yourself without one) with this brief: "You must build from this and can't ask its author. List only the questions where a wrong guess would matter, most important first, or say nothing important is left." Sort what comes back:
   - **answered**: fill it in;
   - **minor**: decide, and mark it as your call;
   - **theirs**: ask them in one last round, with your recommended answers. With another agent's request, they become Open questions.

   Done when that round is answered. There is no round after it.

4. **Triage.** Set **kind** (`bug`, `feature`, `improvement`, `chore`) and **priority** (`urgent`, `high`, `normal`, `low`), with one line of reasoning each. `normal` when nothing says otherwise.

   Done when each has its value and its line.

5. **Write.**
   - **Intent**: fill the intent template and write it to the file.
   - **Trace**: write it next to the intent, same name ending in `.decisions.md`.
   - **Slug**, when no file was given: from the title, lowercase, accents and punctuation dropped, filler words dropped (a, the, of, is, le, de, est…), at most 5 words joined by `-`. "Notes are lost when the page is reloaded" → `notes-lost-page-reloaded`.
   - **Words**: keep the originator's wherever they're clear. A solution they proposed is kept as evidence.
   - **Several requests in one** (each could go live on its own): write the first, and list the others in the report.

   Done when the problem fits in three sentences without naming a solution, and success is something you could check.

**Report**: both file paths, the title, kind, priority, open questions, the calls you made, and any other request to file. Ask for nothing more: the caller, or the user, decides what comes next.

## Intent

**Always**: Problem, Success looks like. **Only when there is something to say**: every other section. Never write "None".

<intent-template>

---
title: <title>
source: <user | agent:name>
kind: <kind>
priority: <priority>
---

# <title>

## Problem

<who is affected, which systems are involved, what goes wrong>

## Success looks like

<what the affected people can do once it's solved, observable, never a solution>

## Why now

<value or cost of waiting>

## Out of scope

<what this intent doesn't cover>

## Constraints

<what any solution must respect: deadline, budget, rules, systems it can't change>

## Open questions

<what's still unknown, for the spec to answer>

## Evidence

<logs, links, screenshots; the original proposal when the request came as a solution>

</intent-template>

## Trace

One row per question, fact looked up, or call you made, so anyone can see later why the intent says what it says.

- **#**: Q1, Q2… across rounds.
- **Round**: the round number, `0` for a fact found before the first round, or `builder`.
- **Settled by**, exactly one of: `user`, `yes` (accepted the recommendation), `call` (you decided), `fact: <source>`, `agent` (another agent's request, nothing asked).

<trace-template>

# Decisions · <title>

| # | Round | Question | Recommended | Answer | Settled by | Depends on |
|---|---|---|---|---|---|---|
| Q1 | <0 · 1 · 2… · builder> | <question> | <recommended> | <answer> | <settled by> | <Q numbers, or —> |

</trace-template>
