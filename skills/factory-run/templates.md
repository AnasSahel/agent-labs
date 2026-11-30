# Templates

Fill a template as it is: keep its headings and their order.

<board-template>

| Item | Route | Stands at | Waits for | Next |
|---|---|---|---|---|
| <id> · <title> | <route> | <state, "proposal open", "code in review", "shipped"> | <the user, an owner, the tech lead, nobody> | <the one thing: "merge <link>", "answer Q1 in <link>", "running now"> |

<n> items wait for you · <n> can move now.

</board-template>

<proposal-template>

<the problem's first sentence>. Refs <issue, no closing keyword>.

**Route** <route> · **Size** <size> · **Criteria** <n> · **Questions** <n>

Merge = go for <intent, spec and plan | spec and plan> · close = reject · review comments = changes.

## Read in this order

1. [Intent](<path>) <drop in the `full` route>
2. [Spec](<path>)
3. [Plan](<path>) <drop with a split>
4. [Frames](<path or link>) <drop when no screen changes>

## Questions

<**Q1 · @owner**: the question, the recommended answer, and "applied: merging accepts it" or "waits for @owner"; or "None.">

## Assumptions

<one line each, with the station it came from; or "None.">

</proposal-template>

<code-pr-template>

Closes <issue>. Spec: <link> · Plan: <link>

<`fast` route only:> This pull request also carries the intent, the spec and the plan. Merging it approves them.

## What changed

<the smallest visual that makes the change clear: a table, a screenshot, a before/after>

## Check it

```
<build, test and lint commands with their summary lines>
```

**Verifier** <pass | fail> · **Departures from the plan** <lines, or "None."> · **Not covered by tests** <what, or "Nothing.">

**Merge danger** <one-way or two-way door, and what breaks if it is wrong>

</code-pr-template>

<lessons-template>

# Lessons

What the factory learned on this project. Stations read the lines marked for them. Delete a line that's wrong.

| Lesson | For | From | Seen |
|---|---|---|---|
| <what to do next time, one line> | <intake · design · plan · build · all> | <issue ids> | <n> |

</lessons-template>
