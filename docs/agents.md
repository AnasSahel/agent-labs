# Agents

An agent is a **role**: it has tools, a model, and a shelf of skills from which it takes only what the job needs. It holds no knowledge of its own: that stays in the skills.

| | Do | Check |
|---|---|---|
| **Design** | [architect](../agents/architect.md) | [auditor](../agents/auditor.md) |
| **Build** | [developer](../agents/developer.md) | [tester](../agents/tester.md) |
| **Learn** | [learner](../agents/learner.md) | the user |

| Agent | Skills on its shelf | Tools | Model |
|---|---|---|---|
| `architect` | factory-map, factory-design, factory-frames, factory-plan | read, write, shell | the caller's |
| `auditor` | factory-security, factory-risk, factory-privacy, factory-rule-check | read only | opus |
| `developer` | factory-build | all | the caller's |
| `tester` | factory-verify | read, shell | opus |
| `learner` | factory-learn | read, write | haiku |

- **The one who does and the one who checks are never the same agent.**
- `factory-run` and `factory-intake` have no agent: they run in the main conversation and talk to the user.
- **Install**: `/plugin install factory@agent-labs` installs them with the factory skills, named `factory:architect` and so on. Without the plugin, copy these files to `.claude/agents/` in a project, or to `~/.claude/agents/` for every project, and install the skills too.
- **Without them** the skills still work: the caller starts a plain subagent and tells it which skill to use.
- **A specialist** for one kind of project is the same file with more skills on the shelf, for example a `developer` that also names your stack's skills.
- The tools line limits an agent, it doesn't make it harmless: the `tester` needs a shell to start the app, and a shell can change files.
- No agent checks the map or the plan: the user's merge of the proposal does.
