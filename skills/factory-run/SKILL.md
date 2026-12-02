---
name: factory-run
argument-hint: "A request to build, an item id to carry on, \"status\", or nothing for the board"
description: "Run the factory. Use this, instead of editing the code yourself or calling the stations one by one, whenever the user wants a bug fix, idea or feature built and delivered as a pull request, however small the change looks (\"build it and open a PR\", \"fix this\", \"run the factory on…\"); asks where things stand (\"factory status\", \"what's waiting for me?\"); or carries on after merging a factory pull request."
metadata:
  author: Anas Sahel
  version: 1.0.0 # x-release-please-version
---

Turn a **request** into merged code. The user is only asked to merge a pull request, a **stop**, twice: once before the build and once to review the code.

factory-run is the only skill that touches the tracker, the code host and the user. The **stations** only do work: each reads the files it is pointed at, writes its files on the branch you name, and hands back a **report**. They open no pull request, set no state and wait at no gate.

| Station | Skill, and the agent that runs it | Work | Outputs | Hands back |
|---|---|---|---|---|
| Map | `factory-map`, `architect` | describe each feature that exists, and where | `.factory/features/<feature>.md` | the files written |
| Intake | `factory-intake`, you | brainstorm the request with the user, then write the intent | `.factory/items/<id>-<slug>/intent.md`, and its trace `….decisions.md` when questions were asked | the file paths, title, kind, priority, open questions, other requests |
| Design | `factory-design`, `architect` | write the spec and its frames, then answer the audit's findings | `.factory/items/<id>-<slug>/spec.md`, frames | what the change touches, `high` findings, questions (owner, recommendation), assumptions, split |
| Audit | the four checks, `auditor` | find what could go wrong in the spec: security, risk, personal data, the project's rules | nothing | the findings, each with its level |
| Plan | `factory-plan`, `architect` | write the plan: files, order, tests, risks | `.factory/items/<id>-<slug>/plan.md`; with a split, `plan-<n>.md` for part `<n>` | risks no finding covers, assumptions, map gaps |
| Build | `factory-build`, `developer` | write the code and tests, one commit per plan row, until build, tests and lint pass | code, tests | the commits, build, test and lint output, departures, what tests don't cover, a question when it stopped |
| Verify | `factory-verify`, `tester` | check the branch against the spec and the plan, fixing nothing | nothing | one result per check, and a verdict: pass or fail |
| Learn | `factory-learn`, `learner` | turn what a stop corrected into lessons | `.factory/lessons/<station>.md` | new factory lessons, proposed rules |

An **agent** is a role in a fresh context, with its own tools and model: start it and tell it the job, it loads the skill. Installed from the `factory` plugin, an agent's name has a `factory:` prefix (`factory:architect`): start it by the name your agent list shows. The one who does and the one who checks are never the same agent. When an agent isn't installed, start a plain subagent told to use the skill, and to say so and stop when it can't load it. You and `factory-intake` stay in the main conversation.

Every document the factory produces lives in `.factory/`. Only the code lives outside it. Each item has one folder, `.factory/items/<id>-<slug>/`, which holds its intent, its spec, its frames and its plans.

Ask nothing while carrying: take every recommended answer and keep it as an **assumption**. The user corrects assumptions at the stop, in one place. The only questions before a stop are the intake's brainstorm, when the user is in the conversation.

## The two stops

| Stop | Pull request | Branch | Merge = |
|---|---|---|---|
| Before the build | the **proposal**: everything that isn't code (intent, spec, frames, every plan) | `proposal/<id>-<slug>` | the go to build |
| Review | the **code** | `<id>-<slug>` | shipped |

A **split** is a spec that design cut into parts, each shipping on its own. It has one proposal, holding the spec and one plan per part, then one code pull request per part.

**States** say where the item stands. Set each when the item reaches it, and post or update the comments [templates.md](templates.md) lists.

| State | Means |
|---|---|
| `proposed` | the proposal is open |
| `building` | the proposal is merged, the code is being written |
| `in review` | the code pull request is open |
| `shipped` | the code is merged |
| `blocked` | the build can't finish without a decision: the verify station still fails after 3 rounds, or the code must depart from what the proposal accepted |

## Steps

1. **Read the board.**
   - **Tracker**: find the list of items (the request names it, then `AGENTS.md`, `CLAUDE.md` or the README; GitHub Issues, Linear, Plane, Jira, or `.factory/items/` folders) and read each item's state.
   - **Open PRs**: find the factory pull requests waiting for the user.
   - **Board**: show one line per item (format in [templates.md](templates.md)).
   - **Next action**, from what the user asked:
     - new request: step 2;
     - item named: step 3 if it never reached a stop, else step 4, for that item only. Name in the reply the other items that could move, and leave them;
     - nothing named: step 4 on each item whose stop was passed, highest priority first;
     - "status": stop here.

   Done when the board is shown or the item is known.

2. **Intake.**
   - **Duplicate**, first, because it costs nothing: compare the request with the open items. On a match, comment the new details on that item and stop.
   - **Map**:
     - no map: call `factory-map` to build it;
     - in sync (no code changed on the default branch since the last commit that touched `.factory/features/`): trust it;
     - not in sync: call `factory-map` on the files that changed since.

     Its files travel in the proposal.
   - **Already built?**: look the request up in the map, and check the code it points to. On a match, tell the user with the evidence and stop. If it is partly built, the intent covers only the gap.
   - **Intent**: call `factory-intake`, naming the file `.factory/items/draft/intent.md`. It brainstorms with the user and writes the intent there, uncommitted, with its trace next to it when questions were asked.
   - **Item**: create it in the tracker, with the kind and priority from the report, to get its id.
   - **Branch**: create the proposal branch, rename the folder `draft` to `<id>-<slug>`, and commit it on it with the map's files. The `<slug>` comes from the title: lowercase, accents, punctuation and filler words dropped, at most 5 words joined by `-`.

   - **Other requests** in the report: each is a new request. Name them in the reply, and run step 2 on each only when the user asks.

   Done when the item has an id and its intent committed.

3. **Carry to the proposal stop.** On the proposal branch:
   - **Design**: call `factory-design` with the intent, naming the spec file `.factory/items/<id>-<slug>/spec.md`.
   - **Audit**, only when design's report says the change touches something: hand the `auditor` the spec, the code paths and what it touches. Hand its findings back to `factory-design`, which answers each one, once. No second audit.
   - **Plan**: call `factory-plan` once: it writes the plan, or one plan per part with a split.
   - **Answers**: every question gets its recommended answer, listed in the proposal as an assumption.
   - **Proposal PR**: open it, ready for review. It is a draft only while a question waits for someone other than the user.
   - **State**: set `proposed`.

   Done when the proposal is open and merges cleanly.

4. **After a stop.** Read the pull request:
   - **review comments or an answer**: hand each to the station that owns the file, on the same branch. When `factory-build` reports that a comment changed behaviour, call `factory-verify` again. Push, answer each comment. Mark a draft ready once nobody else is waited for.
   - **proposal merged**: that merge is the go. With a split, create one item per part, linked to the parent, and do the rest for each part in build order. Set `building` and call `factory-build` on a new code branch, then `factory-verify` on it. On a fail, hand the failed checks back to `factory-build` and verify again: 3 rounds at most, then `blocked`. This loop is part of the build, never a stop. On a pass, push, open the code pull request, ready for review, and set `in review`.
   - **code merged**: set `shipped`. Close the issue if the merge didn't; a split parent closes with its last part.
   - **closed without merge**: a no. Close the issue with the reason.
   - **open, nothing new**: it waits for the user. Say so.

   Done when the item stands at its next stop, is shipped, is closed, or is `blocked` with its question.

## After every stop

- **Keep every stop mergeable.** Each time a pull request merges, and before replying about any item, check every open stop against the code host's own verdict. On a conflict, merge the default branch into the branch (never rebase a pushed branch). Lesson files keep both sides; a feature file takes the default branch's side. Re-check ids and links, and run the build, test and lint commands again on a code branch. A conflict that needs a decision is a question with your recommendation.
- **Learn**, only when the stop corrected something: a review comment, a failed check of `factory-verify`, a departure from the plan, a `blocked` question. Call `factory-learn` with the pull request, `factory-verify`'s report and the departures. Commit its files in the item's open pull request; with none open, in the next proposal. Add the rules it proposes to that pull request's body.

Each station reads its own lessons file (`.factory/lessons/<station>.md`) and no other. `factory.md` is yours: read it at step 1, and list its new lines in the reply so the user can take them to the skills' repo.

## Files as the tracker

With no tracker but `.factory/items/`, the folder is the item and its `intent.md` holds it: its id is the next free 3-digit number, its state is `status` in its front matter, and a comment is a `## Comment` section at its end.

## No code host

A stop is the user's yes in the conversation or on the issue. Show what the pull request would hold, then on yes merge the branch into the default branch yourself. Unattended, say what waits.

## Public repo

Name no finding in a branch, commit or pull request. Word each question as a plain decision.

## Reply

One board line per item you touched, with its link, then the assumptions (count and where to read them). Each stop asks for one action, the merge. List the questions already answered by a recommendation so the user can object. Ask for no reply before the merge.
