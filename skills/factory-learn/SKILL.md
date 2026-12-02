---
name: factory-learn
argument-hint: "The pull request of a stop that was just read"
description: "Learn station of the factory. Turns what a stop corrected (review comments, a failed check of factory-verify, a departure from the plan, a blocked question) into one-line lessons in .factory/lessons/, sorted by station, so the next item avoids the same mistake. Called by factory-run after a stop that corrected something; use it directly when the user says \"learn from this PR\" or \"add a lesson\"."
metadata:
  author: Anas Sahel
  version: 1.0.0 # x-release-please-version
---

Turn what a **stop** corrected into **lessons**: one line each, worded as what to do next time. Write files only: factory-run commits them.

## Steps

1. **Collect** from what you are handed (the pull request's review, factory-verify's report, the plan's departures, the blocked questions): each thing that had to change.

   Done when every correction is listed.

2. **Filter.** Keep a correction only when it changes what happens on another item. Drop one-off fixes. One correction gives one lesson, two when two stations had to change: say the cause, not each of its effects.

   Done when each correction is kept or dropped, with a reason for each drop.

3. **Sort** each lesson into one file:
   - a **project** lesson, about this codebase, goes in the file of the station whose output had to change (the intent: `intake`; the spec: `design`; the plan: `plan`; the code or tests: `build`; a check the verify station should have failed: `verify`): `.factory/lessons/<station>.md`. Two outputs changed: both files.
   - a **factory** lesson, about how the factory itself works (a question that didn't need asking, a stop that added nothing), goes in `.factory/lessons/factory.md`.

   Done when each lesson has its file.

4. **Write** one line with the template, or raise `Times seen` on the line that already says it. At 20 lines in a file, merge duplicates before adding. A lesson names a behaviour, never a finding or a way to attack the project.

   Done when each lesson is a line or a raised count.

5. **Promote.** List each project lesson that reached `Times seen` 2 as a proposed rule for `.factory/rules/`. Write the proposal in the report: the rule file is the user's call.

   Done when every such lesson is in the report.

Report: the files changed, the new factory lessons, and the proposed rules.

<lessons-template>

# Lessons · <intake | design | plan | build | verify | factory>

One line per lesson. Delete a line that's wrong.

| Lesson | From | Times seen |
|---|---|---|
| <what to do next time, one line> | <item ids> | <n> |

</lessons-template>
