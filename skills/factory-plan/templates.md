# Templates

Fill the template as it is: keep its headings, their order and its front matter fields. Risks, Commands and Assumptions are dropped when empty.

<plan-template>

---
spec: .factory/specs/<id>-<slug>.md
part: <part id, or drop the line when the item isn't split>
---

# Plan · <title>

**Approach**: <the spec's chosen option, in one or two sentences>

## Files

| Path | Change | For |
|---|---|---|
| <path> | <add, change, remove: what> | AC1, C2 |

## Order

1. **AC1 · <name>**: <files> · tests: <test names>

## Tests

| For | Test | Type | Entry point |
|---|---|---|---|
| AC1 | <test name: case> | <unit, integration, end to end> | <page, route, command, function> |

## Risks

| Risk | Level | Effect | Kept safe by |
|---|---|---|---|
| <risk> | <high, or empty> | <what breaks> | <how> |

## Commands

- Build: `<command>`
- Test: `<command>`
- Lint: `<command>`

## Assumptions

## Departures

<written by factory-build: each change to this plan, and why; "None." until then>

</plan-template>
