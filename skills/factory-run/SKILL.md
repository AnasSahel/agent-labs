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
| Map | `factory-map`, run by a subagent | scan the code and describe each feature that exists, and where | `.factory/features/<feature>.md`, one file per feature |
| Intake | `factory-intake` | brainstorm the request with the user, then write the intent | `.factory/intent/<id>-<slug>.md` |
| Design | `factory-design` | write the spec, reviewed by specialist agents | `.factory/specs/<id>-<slug>.md`, frames |
| Plan | `factory-plan` | write the plan: files, order, tests, risks; with a split, one plan per part | `.factory/specs/<id>-<slug>/plan.md` |
| Build | `factory-build` | write the code and tests, checked by a verifier | code, tests |
| Learn | `factory-learn`, run by a subagent | turn what a stop corrected into lessons | `.factory/lessons/<station>.md` |

Every document the factory produces lives in `.factory/`. Only the code lives outside it.

Ask nothing while carrying: take every recommended answer and keep it as an **assumption**. The user corrects assumptions at the stop, in one place. The only questions before a stop are the intake's brainstorm, when the user is in the conversation.

## The two stops

| Stop | Pull request | Branch | Merge = |
|---|---|---|---|
| Before the build | the **proposal**: everything that isn't code (intent, spec, frames, every plan) | `proposal/<id>-<slug>` | the go to build |
| Review | the **code**, with its map update | `<id>-<slug>` | shipped |

A **split** item has one proposal, holding the spec and one plan per part, then one code pull request per part.

**States** say where the item stands. Set each when the item reaches it.

| State | Means |
|---|---|
| `proposed` | the proposal is open |
| `building` | the proposal is merged, the code is being written |
| `in review` | the code pull request is open |
| `shipped` | the code is merged |
| `blocked` | the build can't finish without a decision: the verifier still fails after its retries, or the code must depart from what the proposal accepted. Comment the question, with your recommendation, on the item, and carry on when it is answered |

**Comments** keep the item and its pull requests readable without the conversation ([templates.md](templates.md)):

| Where | When | What |
|---|---|---|
| The item | each change of state | one **status comment**, edited in place: the state, the pull request's link, who it waits for |
| The item | `blocked` | a new comment: the question and your recommendation |
| A pull request | a review comment was handled | a reply on its thread: what changed, or why not |
| A pull request | you pushed after a review | one comment listing what the push changed |

## The report

Each station hands back the same few things. Use them to open the stop.

| From | Report |
|---|---|
| map | feature files written or changed |
| intake | intent file, kind, priority, open questions |
| design | spec file, `high` findings, questions (owner, recommendation), assumptions, split |
| plan | plan files, whether the tech lead must accept |
| build | verifier verdict, departures, test and lint output |
| learn | lesson files changed, new factory lessons, proposed rules |

## Steps

1. **Read the board.**
   - **Tracker**: find the list of items (the request names it, then `AGENTS.md`, `CLAUDE.md` or the README; GitHub Issues, Linear, Plane, Jira, or `.factory/intent/` files) and read each item's state.
   - **Open PRs**: find the factory pull requests waiting for the user.
   - **Board**: show one line per item (format in [templates.md](templates.md)).
   - **Next action**, from what the user asked:
     - new request: step 2;
     - item named: step 3 if it never reached a stop, else step 4;
     - nothing named: step 4 on each item whose stop was passed, highest priority first;
     - "status": stop here.

   Done when the board is shown or the item is known.

2. **Intake.**
   - **Map**: reuse `.factory/features/`. Call `factory-map` in a subagent only when the map is missing (a full scan), or when code merged outside the factory since the map's last update (those files only). Its files travel in the proposal.
   - **Already built?**: look the request up in the map, and check the code it points to. On a match, tell the user with the evidence and stop. If it is partly built, the intent covers only the gap.
   - **Duplicate**: compare the request with the open items. On a match, comment the new details on that item and stop.
   - **Item**: create it in the tracker to get its id.
   - **Intent**: call `factory-intake` to write the intent on the proposal branch.

   Done when the item has an id and its intent committed.

3. **Carry to the proposal stop.** On the proposal branch:
   - **Design**: call `factory-design` for the spec.
   - **Plan**: call `factory-plan` for the plan; with a split, for each part's plan.
   - **Answers**: every question gets its recommended answer, listed in the proposal as an assumption.
   - **Proposal PR**: open it, ready for review. It is a draft only while it waits for someone other than the user: a question's owner, or the tech lead when the plan needs their yes.
   - **State**: set `proposed`, and post the status comment.

   Done when the proposal is open and merges cleanly.

4. **After a stop.** Read the pull request:
   - **review comments or an answer**: hand each to the station that owns the file, on the same branch. Push, answer each comment.
   - **proposal merged**: that merge is the go. Set `building` and call `factory-build` on a new code branch. Once its verifier passes, call `factory-map` in a subagent on the files the branch changed, commit its files on the branch, and open the code pull request, ready for review. Set `in review`. With a split, do this for each part in build order.
   - **code merged**: set `shipped`. Close the issue if the merge didn't.
   - **closed without merge**: a no. Close the issue with the reason.
   - **open, nothing new**: it waits for the user. Say so.

   Done when the item stands at its next stop, is shipped, is closed, or is `blocked` with its question.

## After every stop

Two chores, each time a stop is read or a pull request merges:

- **Keep every stop mergeable.** Check every open stop against the code host's own verdict, before replying about any item. On a conflict, merge the default branch into the branch (never rebase a pushed branch). Lesson files keep both sides; a feature file takes the default branch's side, then `factory-map` runs again on the branch's changes. Re-check ids and links, and run the build, test and lint commands again on a code branch. A conflict that needs a decision is a question with your recommendation.
- **Learn.** Call `factory-learn` in a subagent with the stop's pull request, the verifier's report and the plan's departures. Commit the files it writes in the item's open pull request; with none open, in the next proposal. Add the rules it proposes to that pull request's body.

When you call a station, pass it its own lessons file (`.factory/lessons/<station>.md`) and nothing else. `factory.md` is yours: read it at step 1, and list its new lines in the reply so the user can take them to the skills' repo.

## No code host

A stop is the user's yes in the conversation or on the issue. Show what the pull request would hold, then on yes merge the branch into the default branch yourself. Unattended, say what waits.

## Public repo

Name no finding in a branch, commit or pull request. Word each question as a plain decision.

## Reply

One board line per item you touched, with its link, then the assumptions (count and where to read them). Each stop asks for one action, the merge. List the questions already answered by a recommendation so the user can object. Ask for no reply before the merge.
