# Templates

Fill a template as it is: keep its headings, their order and its front matter fields.

<pr-template>

Closes <issue reference>. Spec: <link> · Plan: <link>

## Criteria

- [x] **AC1 · <name>** · `<test file>`

## Check it

```
<the build, test and lint commands, and their summary lines>
```

## Departures from the plan

<each line from the plan's Departures, or "None.">

## Not covered by tests

<what no automated test can check, or "Nothing.">

## Verifier

**Verdict** <pass | fail> · **Checks** <n> · **App** <started | not started: why>

<runs: <n>. Each failed check: what it saw, and the commit that fixed it>

## For AGENTS.md or CLAUDE.md

<each line proposed in step 2, or drop the section>

</pr-template>

<build-comment>

## Build

**Criteria** <n> · **Branch** `<branch>` · **Pull request** <link, or "none (no remote)"> · **Departures** <n>

</build-comment>

<blocked-comment>

## Blocked in Build

**Stopped at** <AC<n> · <name>, or "setup"> · **Branch** `<branch>`

<the question, with your recommended answer>

Answer here, then run the skill again.

</blocked-comment>
