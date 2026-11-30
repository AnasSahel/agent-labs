---
name: factory-intake
argument-hint: "The request: a bug, idea or feature to think through"
description: "Intake station of the factory. Use this, instead of writing an intent by hand, whenever the user wants to brainstorm or think through a bug, idea or feature before it is built (\"let's brainstorm this\", \"help me flesh this out\", \"what do I actually want here?\"): short rounds of questions with recommended answers, one builder check that ends it, a trace of every answer, then the intent file. Also writes the intent for a request from another agent, asking nothing. Called by factory-run for every new request; to build and deliver it, use factory-run."
metadata:
  author: Anas Sahel
  version: 1.0.0 # x-release-please-version
  credits: Structure and stop rules adapted from obra's superpowers brainstorming (https://github.com/obra/superpowers), MIT. Rounds with recommended answers from Matt Pocock's grilling (https://github.com/mattpocock/skills), MIT. Plan phase of Anthropic's AI-native SDLC playbook (https://claude.com/resources/articles/the-ai-native-sdlc-playbook).
---

Turn a **request** into an **intent**: the problem, not the solution, in the originator's words, brainstormed until it is concrete. Ask only what changes what gets built, decide the small things yourself and say so.

This station only does work. It opens no pull request, touches no tracker, sets no state, writes no file and waits at no gate: factory-run does all that. It runs before the item has an id, so it hands the intent back as a **draft**, in its report. It is handed the **source** (`user`, or `agent:<name>`).

The intent goes wherever the repo goes: it never says how the project could be attacked.

## Steps

1. **Load.** Read `.factory/lessons/intake.md` when it exists: each line is a rule for this run. Read nothing else of the factory's. Then read what the request points at, plus the project's `CLAUDE.md`, `AGENTS.md`, glossary and `.factory/features/` when present, until you can say how the relevant parts work today. Use the project's own terms, and call out a word that clashes with them or a claim the code contradicts. Never ask what this reading answers.

   Done when you can say what the request touches and what is still unknown.

2. **Ask.** Skip it when the request came from another agent: ask nothing. Put the facts the code answers (what goes wrong today, where) in the problem and the evidence, and leave each decision it didn't state as `[to fill]`.

   Otherwise talk in rounds of at most 3 numbered questions, each with your recommended answer, worded so "yes" accepts it:

   <round-template>
   **Q1. <title>**: <question, built on their last answer or on what you found>
   Recommended: <your answer, and why when it isn't plain>
   </round-template>

   - **Only the problem**: who is affected, why now, what success looks like, what is out of scope, a constraint. A choice about the solution (a limit, a placement, a format, who may do what) is never asked, even with a default: write it under **Open questions** for the spec.
   - **Theirs, fact, minor**: a decision that changes what gets built is theirs. A fact is yours to look up. A minor choice a sensible builder would settle is yours: decide it and say so.
   - **Open before menus**: "what should someone do when they land on it?" first; options only when they're stuck.
   - **Way out**: the first round ends with "Or say go and I'll work with my recommendations."
   - **Play back**: once a part is clear, say it in a few lines, theirs as theirs and your fills as your proposals, then move on.

   Done when every field of the intent is concrete.

3. **Builder check.** Start a fresh subagent (or read it yourself without one) with the draft and this brief: "You must build from this and can't ask its author. List only the questions where a wrong guess would matter, most important first, or say nothing important is left." Sort what comes back: **answered** (fill it in), **minor** (decide, mark as your call), **theirs**. Ask the theirs pile in one last round, with their recommended answers. With another agent's request, theirs becomes Open questions. There is no round after this one.

   Done when the last round is answered, or nothing important is left.

4. **Triage.** Set **kind** (`bug`, `feature`, `improvement`, `chore`) and **priority** (`urgent`, `high`, `normal`, `low`), one line of reasoning each. Take them from the request's own words when it states them; `normal` when nothing says otherwise.

   Done when each has its value and its line.

5. **Draft.** Fill the intent template. Keep the originator's words wherever they're clear. When the request proposes a solution, keep it as evidence. Propose a **slug** from the title: lowercase, accents and punctuation dropped, filler words dropped (a, the, of, is, le, de, est…), at most 5 words joined by `-`. "Notes are lost when the page is reloaded" → `notes-lost-page-reloaded`.

   When the request asks for several things that could each go live on its own, draft the intent for the first and list the others in the report, one line each, for factory-run to file.

   Done when the intent's problem fits in three sentences without naming a solution, and success is something you could check.

**Report**: the title, slug, kind, priority, open questions, the calls you made and any other items to file, then the intent and its trace in full, each in its own block. factory-run names them `.factory/intent/<id>-<slug>.md` and `.factory/intent/<id>-<slug>.decisions.md`. When the user called this skill directly and not factory-run, show the draft and offer to save it as `.factory/intent/<slug>.md`.

## Trace

Keep a **trace** as you go: every question, its recommended answer, the answer and who settled it, so anyone can see later why the intent says what it says. Number every question Q1, Q2… across rounds and give each the questions it depends on. Facts you looked up and calls you made get a row too.

**Round** is the round number, `0` for a fact found before the first round, or `builder`. **Settled by** is exactly one of: `user`, `yes` (accepted the recommendation), `call` (minor, you decided), `fact: <source>` (looked up), `agent` (another agent's request, nothing asked).

<trace-template>

---
topic: <title>
date: <YYYY-MM-DD>
---

# Decisions · <title>

| # | Round | Question | Recommended | Answer | Settled by | Depends on |
|---|---|---|---|---|---|---|
| Q1 | <0 · 1 · 2… · builder> | <question> | <recommended> | <answer> | <user · yes · call · fact: source · agent> | — |

</trace-template>

<intent-template>

---
issue: <set by factory-run>
title: <title>
source: <user | agent:name>
kind: <kind>
priority: <priority>
---

# <title>

## Problem

<who is affected, which systems are involved, what goes wrong>

## Why now

<value or cost of waiting>

## Success looks like

<what the affected people can do once it's solved, observable, never a solution>

## Out of scope

<what this intent doesn't cover>

## Constraints

<what any solution must respect: deadline, budget, rules, systems it can't change; "None known" when there are none>

## Open questions

<what's still unknown, for the spec to answer; "None" when there are none>

## Evidence

<logs, links, screenshots; the original proposal when the request came as a solution>

## Decisions

<link to the trace, `<id>-<slug>.decisions.md` next to this file>

</intent-template>
