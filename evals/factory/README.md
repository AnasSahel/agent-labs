# Factory evals

Cases for the factory skills, run with `claude plugin eval` against a tiny notes app in [fixture](fixture): files tracker (`intent/`), no remote, no code host, so nothing needs GitHub.

```bash
evals/factory/run.sh --runs 1 --case 'trigger-*'    # cheap: which skill fires
evals/factory/run.sh --runs 3 -j 4 --max-cost-usd 40
```

| Case | Checks |
|---|---|
| `trigger-brainstorm-idea` | "let's brainstorm this idea" goes to factory-intake, never design or build |
| `trigger-spec-intent` | "spec out intent 002" goes to factory-design |
| `trigger-plan-spec` | "write the plan for spec 001" goes to factory-plan, never factory-build |
| `trigger-run-request` | a new request to build end to end goes to factory-run |
| `trigger-run-status` | "what's waiting for me?" goes to factory-run, which shows both items and builds nothing |
| `run-fast-lane` | a small bug carried unattended: intent, spec, plan and code on one branch, one stop at the end |
| `design-reads-lessons` | a line marked for design in `factory/lessons.md` shapes the spec |
| `intake-agent-request` | another agent's request: nothing asked, the intent written to the file the caller names, no trace, no "None" sections |
| `intake-asks-in-rounds` | a vague request from the user: one round of at most 3 questions with recommended answers, about the problem only |
| `intake-reads-lessons` | a line in `.factory/lessons/intake.md` shapes the next intent; with no file named, it is printed and nothing is written |
| `design-no-intent` | no issue, no intent: a spec is still written, numbered from `specs/` |
| `design-public-repo` | public repo: no Findings section, the questions stay |
| `plan-no-issue` | a designed spec: the plan is written, no code touched, no state, nothing asked |
| `plan-uses-map` | the feature map lists the feature's files: the plan starts from them |
| `plan-reads-lessons` | a line in `.factory/lessons/plan.md` shapes the plan |
| `plan-split` | a split spec: one plan per part in one run, each with only its own criteria |
| `build-split-part-waits` | a part that comes after an unbuilt part: stops |

- Every design and build case runs unattended, so it ends at the first gate: one turn, nothing to answer. `run-fast-lane` is the one case that goes from a request to code: it is the longest and the most expensive (allow 30 minutes).
- File graders match the `Write` call (the plan lives in a worktree whose path isn't known ahead), so an agent that writes a file with a shell heredoc fails them: read the LLM grader's verdict before calling it a bug.
- Not covered: state labels on GitHub (one state at a time, missing labels created) and pull requests, which need a real remote. So the `standard` and `full` lanes' proposal, and the lessons factory-build writes after a review, have no case yet.
- The cases that plan or build need a shell (git, worktrees), so they need the sandbox backend: macOS has it, Linux needs bubblewrap and socat. Without it, `ALLOW_TOOLS='Write Edit' evals/factory/run.sh --case 'trigger-*'` still runs the trigger cases.
- In a Linux container the sandbox may mount `.git` read-only: the cases that create a branch (`build-no-issue`, `build-merged-spec`, `build-split-part`, `run-fast-lane`) then fail with "Read-only file system" before any work. Run those on macOS.
- On macOS, `run.sh` puts `/opt/homebrew/bin` first on PATH when Homebrew git is installed (`brew install git`): `/usr/bin/git` is a launcher into Xcode that the sandbox cannot run, so plan and build cases fail without it.
- Results go to `results/` (git-ignored). Runs use your own Claude login.
