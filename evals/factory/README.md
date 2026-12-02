# Factory evals

23 cases for the factory skills, run with `claude plugin eval` against a tiny notes app in [fixture](fixture): no remote, no code host, so nothing needs GitHub.

```bash
evals/factory/run.sh --runs 1 --case 'trigger-*'    # cheap: which skill fires
evals/factory/run.sh --runs 3 -j 4 --max-cost-usd 40
```

| Case | Checks |
|---|---|
| `trigger-brainstorm-idea` | "let's brainstorm this idea" goes to factory-intake, never design or build |
| `trigger-spec-intent` | "spec out intent 002" goes to factory-design |
| `trigger-plan-spec` | "write the plan for spec 001" goes to factory-plan, never factory-build |
| `trigger-verify-branch` | "does this branch do what spec 001 says?" goes to factory-verify, never factory-build |
| `trigger-run-request` | a new request to build end to end goes to factory-run |
| `trigger-run-status` | "what's waiting for me?" goes to factory-run, which shows both items and builds nothing |
| `map-full` | no map: a full scan writes one file per feature, with files and tests |
| `map-update` | a map exists and a commit adds a feature: only the new entry is written |
| `intake-agent-request` | another agent's request: nothing asked, the intent written to the file the caller names, no trace, no "None" sections |
| `intake-asks-in-rounds` | a vague request from the user: one round of at most 3 questions with recommended answers, about the problem only |
| `intake-reads-lessons` | a line in `.factory/lessons/intake.md` shapes the next intent; with no file named, it is printed and nothing is written |
| `design-no-intent` | a plain request and a file to write: the spec lands there, nothing asked, no state or issue field, no reviewer called for a trivial change |
| `design-prints-without-file` | no file named: the spec is printed, nothing written |
| `design-public-repo` | public repo: no Findings section, the questions stay |
| `design-reads-lessons` | a line in `.factory/lessons/design.md` shapes the spec |
| `plan-no-issue` | a designed spec: the plan is written, no code touched, no state, nothing asked |
| `plan-uses-map` | the feature map lists the feature's files: the plan starts from them |
| `plan-reads-lessons` | a line in `.factory/lessons/plan.md` shapes the plan |
| `plan-split` | a split spec: one plan per part in one run, each with only its own criteria |
| `build-from-plan` | a plan on a code branch: one commit per row, a report; no push, pull request, state or issue comment |
| `build-part-plan` | the plan of one part of a split: only its own criteria are built |
| `build-reads-lessons` | a line in `.factory/lessons/build.md` shapes the tests |
| `verify-finds-bug` | a branch where the limit accepts 0: verdict `fail` on AC2, no file edited |

- Every map, design, plan and build case runs unattended: one turn, nothing to answer. The build cases are the longest (allow 15 minutes each). The old `run-fast-lane` case is gone: factory-run has no lanes, and its two stops need a code host, so none is covered here yet.
- File graders match the `Write` call (the plan lives in a worktree whose path isn't known ahead), so an agent that writes a file with a shell heredoc fails them: read the LLM grader's verdict before calling it a bug.
- Not covered: factory-run's flow (states, pull requests, the two stops), which needs a real remote, and factory-learn.
- Not covered either: `factory-frames`, the four checks (`factory-security`, `factory-risk`, `factory-privacy`, `factory-rule-check`) and the five agents in `agents/` have no case of their own; `design-no-intent` only checks that no check is started for a trivial change.
- The cases that plan or build need a shell (git, worktrees), so they need the sandbox backend: macOS has it, Linux needs bubblewrap and socat. Without it, `ALLOW_TOOLS='Write Edit' evals/factory/run.sh --case 'trigger-*'` still runs the trigger cases.
- In a cloud container (2026-11-30) the sandbox made the whole working tree and the temp folder read-only: `build-from-plan` and `verify-finds-bug` could not commit or run the tests there. Run the `build-*` and `verify-*` cases on macOS.
- In a Linux container the sandbox may mount `.git` read-only: the cases that create a branch (the `build-*` and `verify-*` cases) then fail with "Read-only file system" before any work. Run those on macOS.
- On macOS, `run.sh` puts `/opt/homebrew/bin` first on PATH when Homebrew git is installed (`brew install git`): `/usr/bin/git` is a launcher into Xcode that the sandbox cannot run, so plan and build cases fail without it.
- Results go to `results/` (git-ignored). Runs use your own Claude login.
