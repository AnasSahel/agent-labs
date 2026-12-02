# Templates

Fill the template as it is: keep its headings, their order and its front matter fields. Risks, Commands and Assumptions are dropped when empty.

<plan-template>

---
spec: .factory/items/<id>-<slug>/spec.md
part: <n, the row number in the Proposed split; drop the line when the item isn't split>
---

# Plan · <title>

**Approach**: <the spec's chosen option, in one or two sentences>

## Steps

In build order. factory-build makes one commit per row.

| Step | Files | Change |
|---|---|---|
| AC1 · <name> (C2) | <paths> | <add, change, remove: what> |

## Tests

| For | Test | Type | Entry point |
|---|---|---|---|
| AC1 | <test name: case> | <unit, integration, end to end> | <page, route, command, function> |

## Risks

| Risk | Finding | Effect | Kept safe by |
|---|---|---|---|
| <risk> | <F<n> and its level, or empty> | <what breaks> | <how> |

## Commands

- Build: `<command>`
- Test: `<command>`
- Lint: `<command>`

## Assumptions

## Departures

<written by factory-build: each change to this plan, and why; "None." until then>

</plan-template>
