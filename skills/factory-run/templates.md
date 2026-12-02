# Templates

Fill a template as it is: keep its headings and their order.

<board-template>

| Item | Kind | Stands at | Waits for | Next |
|---|---|---|---|---|
| <id> · <title> | <kind> | <proposed, building, in review, shipped, blocked> | <the user, an owner, nobody> | <the one thing: "merge <link>", "answer Q1 in <link>", "running now"> |

<n> items wait for you · <n> can move now.

</board-template>

<proposal-template>

<the problem's first sentence>. Refs <issue, no closing keyword>.

**Criteria** <n> · **Questions** <n>

Merge = go to build · close = reject · review comments = changes.

## Read in this order

1. [Intent](<path>)
2. [Spec](<path>)
3. [Plan](<path>) <with a split, one line per part, in build order>
4. [Frames](<path or link>) <drop when no screen changes>

## Questions

<**Q1 · @owner**: the question, the recommended answer, and "applied: merging accepts it" or "waits for @owner"; or "None.">

## High risks

<each `high` finding from design's report and how it is answered (on a public repo, drop these), then, unrated, each risk of the plan that no finding covers and how it is kept safe; or "None.">

## Assumptions

<at most 5, one line each with the station it came from: those that change what a user sees or are costly to undo, the costliest first. The others go below in a `<details>` block titled "<n> more"; or "None.">

</proposal-template>

<code-pr-template>

Closes <issue>. Spec: <link> · Plan: <link>

## What changed

<the smallest visual that makes the change clear: a table, a screenshot, a before/after>

## Check it

```
<build, test and lint commands with their summary lines>
```

**Verify** <pass | fail> · **Departures from the plan** <lines, or "None."> · **Not covered by tests** <what, or "Nothing.">

**Merge danger** <one-way or two-way door, and what breaks if it is wrong>

</code-pr-template>

## Comments

| Where | When | What |
|---|---|---|
| The item | each change of state | the **status comment**, edited in place |
| The item | `blocked` | a new comment: the question and your recommendation |
| A pull request | a review comment was handled | a reply on its thread: what changed, or why not |
| A pull request | you pushed after a review | one comment listing what the push changed |

<status-comment>

**Factory** · <proposed | building | in review | shipped | blocked>

<Proposal | Code>: <pull request link> · **Waits for** <the user, @owner, nobody>

<one line: what the merge approves, or what was shipped>

</status-comment>
