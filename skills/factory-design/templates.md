# Templates

Fill the template as it is: keep its headings and their order. Drop a section that has nothing to say.

<spec-template>

---
intent: <path of the intent, when there is one>
title: <title>
---

# <title>

## Problem and users

## Acceptance criteria

**AC1 · <name>**
- Given <context>
- When <action>
- Then <observable result>

## Approach

**Chosen**: <option>. <why, in one or two sentences>

| Option | How | Cost | Risk |
|---|---|---|---|

## Structure

| Path | Holds | Criteria |
|---|---|---|

## Data

## Build order

1. **AC<n> · <name>**: <why it comes here>

## Frames

Mockup: [frames.html](<folder>/frames.html), and its image when rendered; external frames: their link.

<text frames or the flowchart>

## Constraints

| ID | For | Constraint | Where | Test |
|---|---|---|---|---|
| C1 | F1 | <safe behaviour, one line> | <file or module> | <how a test checks it> |

## Findings

| ID | From | Finding | Level | Answer | Status |
|---|---|---|---|---|---|
| F1 | security | <effect, never an attack> | <level> | C1 | open |

Status is `open` (waiting for code), `mitigated` (a test proves its constraint; factory-build sets it), `accepted` (by its owner, with the date) or `dropped` (the scope changed).

## Questions

**Q1 · @owner**: <the question, the findings it settles>. Recommended, and applied here: <answer>.

## Assumptions

## Proposed split

| Part | Title | Criteria | Findings | After |
|---|---|---|---|---|

</spec-template>
