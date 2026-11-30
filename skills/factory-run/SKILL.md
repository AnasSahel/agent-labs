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

| Station | Skills | Work | Outputs |
|---|---|---|---|
| Map | `factory-map`, run by a subagent | scan the code and list the features that exist, and where | `.factory/features.md` |
| Intake | `factory-intake` | brainstorm the request with the user, then write the intent | `.factory/intent/<id>-<slug>.md` |
| Design | `factory-design` | write the spec, reviewed by specialist agents | `.factory/specs/<id>-<slug>.md`, frames |
| Plan | `factory-plan` | write the plan: files, order, tests, risks | `.factory/specs/<id>-<slug>/plan.md` |
| Build | `factory-build` | write the code and tests, checked by a verifier | code, tests |

Every document the factory produces lives in `.factory/`. Only the code lives outside it.

Ask nothing while carrying: take every recommended answer and keep it as an **assumption**. The user corrects assumptions at the stop, in one place. The only questions before a stop are the intake's brainstorm, when the user is in the conversation.

## The two stops

| Stop | Pull request | Branch | Merge = |
|---|---|---|---|
| Before the build | the **proposal**: intent, spec and plan | `proposal/<id>-<slug>` | the go to build |
| Review | the **code** | `<id>-<slug>` | shipped |

**States**: each says where the item stands: `proposed` (proposal open), `building`, `in review` (code PR open), `shipped`, and `blocked` when a question waits. Set each state when the item reaches it.

## The report

Each station hands back the same few things. Use them to open the stop.

| From | Report |
|---|---|
| map | features file |
| intake | intent file, kind, priority, open questions |
| design | spec file, highest finding level, questions (owner, recommendation), assumptions, split |
| plan | plan file, tech lead needed |
| build | verifier verdict, departures, test and lint output |

## Steps

1. **Read the board.**
   - **Tracker**: find the list of items (the request names it, then `AGENTS.md`, `CLAUDE.md` or the README; GitHub Issues, Linear, Plane, Jira, or `.factory/intent/` files) and read each item's state.
   - **Open PRs**: find the factory pull requests waiting for the user.
   - **Board**: show one line per item (format in [templates.md](templates.md)).
   - **Next action**, from what the user asked:
     - new request: step 2;
     - item named: step 3 if it never reached a stop, else step 6;
     - nothing named: step 6 on each item whose stop was passed, highest priority first;
     - "status": stop here.

   Done when the board is shown or the item is known.

2. **Intake.**
   - **Map**: reuse `.factory/features.md`. Call `factory-map` in a subagent only when the map is missing.
   - **Already built?**: look the request up in the map, and check the code it points to. On a match, tell the user with the evidence and stop. If it is partly built, the intent covers only the gap.
   - **Duplicate**: compare the request with the open items. On a match, comment the new details on that item and stop.
   - **Item**: create it in the tracker to get its id.
   - **Intent**: call `factory-intake` to write the intent on the proposal branch.

   Done when the item has an id and its intent committed.

3. **Carry to the proposal stop.** On the proposal branch:
   - **Design**: call `factory-design` for the spec.
   - **Plan**: call `factory-plan` for the plan. With a split, skip it: the proposal holds the spec alone.
   - **Answers**: every question gets its recommended answer, listed in the proposal as an assumption.
   - **Proposal PR**: open it, ready for review. It is a draft only while a question waits for someone other than the user.
   - **State**: set `proposed`.

   Done when the proposal is open and merges cleanly, or the item is `blocked` with its question.

4. **Update the map.** Each time a pull request merges on the default branch, the factory's or not, call `factory-map` in a subagent on the files it changed only, and record the merge commit in the map.

   Done when the map records the latest merge.

5. **Keep every stop mergeable.** After any merge, and before replying about any item, check every open stop against the code host's own verdict. On a conflict, merge the default branch into the branch (never rebase a pushed branch), keep both sides of list files, re-check ids and links, and run the build, test and lint commands again on a code branch. A conflict that needs a decision is a question with your recommendation.

   Done when every open stop shows as mergeable, or has its question.

6. **After a stop.** Read the pull request:
   - **review comments or an answer**: hand each to the station that owns the file, on the same branch. Push, answer each comment.
   - **proposal merged**: that merge is the go. Set `building`, call `factory-build` on a new code branch, then open the code pull request, ready for review, once its verifier passes. Set `in review`. With a split, create the parts and do this for each in build order: each part's code pull request is its review stop.
   - **code merged**: the item is shipped. Close the issue if the merge didn't.
   - **closed without merge**: a no. Close the issue with the reason.
   - **open, nothing new**: it waits for the user. Check it still merges cleanly, then say so.

   Done when the item stands at its next stop, is shipped, or is closed.

7. **Learn.** After each stop is read:
   - **Collect** what it taught: a change the user asked for, a verifier failure, a departure from the plan, a question that blocked the work.
   - **Filter**: keep a lesson only when it changes what happens on another item. Word it as what to do next time.
   - **Sort** it into one file ([templates.md](templates.md)):
     - a **project** lesson, about this codebase, goes in the file of the station whose output had to change (the intent: intake; the spec: design; the plan: plan; the code or tests: build): `.factory/lessons/<station>.md`;
     - a **factory** lesson, about how the factory itself works (a question that didn't need asking, a stop that added nothing), goes in `.factory/lessons/factory.md`.
   - **Write** one line, or raise `Times seen` on the line that already says it. At 20 lines in a file, merge duplicates before adding.
   - **Commit** it in the item's open pull request. With none open, it goes in the next proposal.
   - **Promote**: a project lesson seen twice is proposed, in that pull request, as a rule in `.factory/rules/`.

   Done when each lesson is a line, raised, or dropped.

   When you call a station, pass it its own lessons file and nothing else. `factory.md` is yours: read it at step 1, and list its new lines in the reply so the user can take them to the skills' repo.

## No code host

A stop is the user's yes in the conversation or on the issue. Show what the pull request would hold, then on yes merge the branch into the default branch yourself. Unattended, say what waits.

## Public repo

Name no finding in a branch, commit or pull request. Word each question as a plain decision.

## Reply

One board line per item you touched, with its link, then the assumptions (count and where to read them). Each stop asks for one action, the merge. List the questions already answered by a recommendation so the user can object. Ask for no reply before the merge.
