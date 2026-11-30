---
name: factory-run
argument-hint: "A request to build, an item id to carry on, \"status\", or nothing for the board"
description: "Run the factory. Use this, instead of editing the code yourself or calling the stations one by one, whenever the user wants a bug fix, idea or feature built and delivered as a pull request, however small the change looks (\"build it and open a PR\", \"fix this\", \"run the factory on…\"); asks where things stand (\"factory status\", \"what's waiting for me?\"); or carries on after merging a factory pull request. Not for brainstorming alone (factory-brainstorm)."
metadata:
  author: Anas Sahel
  version: 1.0.0 # x-release-please-version
---

Turn a **request** into merged code. The user is only asked to merge a pull request, a **stop**: once for a small change, up to three times for a large one.

factory-run is the only skill that touches the tracker, the code host and the user. The **stations** only do work: each reads the files it is pointed at, writes its files on the branch you name, and hands back a **report**. They open no pull request, set no state and wait at no gate.

| Station | Skills | Work | Outputs |
|---|---|---|---|
| Intake | `factory-plan`, with `factory-brainstorm` when the user is in the conversation | turn the request into an intent | `intent/<id>-<slug>.md` |
| Design | `factory-design` | write the spec, reviewed by specialist agents | `specs/<id>-<slug>.md`, frames |
| Build | `factory-build` | write the plan, then the code and tests, checked by a verifier | `specs/<id>-<slug>/plan.md`, code, tests |

Ask nothing while carrying: take every recommended answer and keep it as an **assumption**. The user corrects assumptions at the stop, in one place. The only questions before a stop are factory-brainstorm's, when the user is in the conversation.

## Size sets the stops

| Size | Stops | Branches |
|---|---|---|
| S | 1: the code | `<id>-<slug>` |
| M | 2: the proposal (intent, spec, plan), then the code | `proposal/<id>-<slug>`, `<id>-<slug>` |
| L | 3: the intent, the proposal (spec, plan), the code | `intent/<id>-<slug>`, `proposal/<id>-<slug>`, `<id>-<slug>` |

Every size runs every station. Size only moves the stops.

The size is the intent's `size` field, set at intake.

**Bump.** After the plan is drafted, an S item becomes M when a finding is `high`, a question waits for someone other than the user, a split is proposed, or the tech lead must accept. Rename the branch, say why. A size never goes down.

## The report

Each station hands back the same few things. Use them to open the stop.

| From | Report |
|---|---|
| plan | intent file, size, kind, priority, open questions |
| design | spec file, highest finding level, questions (owner, recommendation), assumptions, split |
| build, part 1 | plan file, tech lead needed |
| build, part 2 | verifier verdict, departures, test and lint output, lessons |

## Steps

1. **Read the board.** Find the tracker and the code host (named in the request, then `AGENTS.md`, `CLAUDE.md` or the README, then an `intent/` folder as files). List the open items with their state and the open factory pull requests. Then:
   - new request: step 2;
   - item named: step 3 if it never reached a stop, else step 5;
   - nothing named: show the board, then run step 5 on each item whose stop was passed, highest priority first;
   - "status": show the board and stop.

   Done when the board is shown or the item is known. Board format: [templates.md](templates.md).

2. **Intake.** Call `factory-plan` on the default branch's worktree. It reports the size. Check for a duplicate first: a duplicate gets a comment on the existing item, nothing new. At size L, open the intent's pull request: first stop, go to the reply. Otherwise commit the intent on the size's first branch.

   Done when the item has an id, a size and its intent committed.

3. **Carry to the next stop.** On the branch for the size, call in order: `factory-design`, then `factory-build` part 1. With a split, skip the plan: the proposal holds the spec alone. Check the bump.
   - S: call `factory-build` part 2 on the same branch. The code pull request is the stop.
   - M, L: open the proposal pull request, ready for review. It is a draft only while a question waits for someone other than the user. Set the state.

   Done when the stop is open and merges cleanly, or the item is `blocked` with its question.

4. **Keep every stop mergeable.** After any merge, and before replying about any item, check every open stop against the code host's own verdict. On a conflict, merge the default branch into the branch (never rebase a pushed branch), keep both sides of list files, re-check ids and links, and run the build, test and lint commands again on a code branch. A conflict that needs a decision is a question with your recommendation.

   Done when every open stop shows as mergeable, or has its question.

5. **After a stop.** Read the pull request:
   - **review comments or an answer**: hand each to the station that owns the file, on the same branch. Push, answer each comment.
   - **proposal merged**: that merge is the go. Call `factory-build` part 2 on a new code branch. With a split, create the parts and carry each in build order, each as an S.
   - **intent merged**: step 3.
   - **code merged**: the item is shipped. Close the issue if the merge didn't.
   - **closed without merge**: a no. Close the issue with the reason.
   - **open, nothing new**: it waits for the user. Check it still merges cleanly, then say so.

   Done when the item stands at its next stop, is shipped, or is closed.

6. **Learn.** After each stop is read, collect what it taught: a change the user asked for, a verifier failure, a departure, a blocked question. Keep one only when it would change what a station does on another item, worded as what to do next time. Write it in `factory/lessons.md` ([templates.md](templates.md)), or raise `Seen` on the line that says it. Pass the lines marked for a station when you call it. At `Seen` 2, propose a rule in `rules/` in the pull request. At 20 lines, merge duplicates before adding.

   Done when each lesson is a line, raised, or dropped.

## No code host

A stop is the user's yes in the conversation or on the issue. Show what the pull request would hold, then on yes merge the branch into the default branch yourself. Unattended, say what waits.

## Public repo

Name no finding in a branch, commit or pull request. Word each question as a plain decision.

## Reply

One board line per item you touched, with its link, then the assumptions (count and where to read them) and any bump. Each stop asks for one action, the merge. List the questions already answered by a recommendation so the user can object. Ask for no reply before the merge.
