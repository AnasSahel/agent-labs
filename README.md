# agent-labs

Skills and agents for Claude Code.

## Install

This repo is a Claude Code plugin marketplace with two plugins:

| Plugin | What's in it |
|---|---|
| `factory` | the 13 `factory-*` skills and the 5 agents in [agents/](agents) |
| `grc` | the 16 skills in [skills/grc/](skills/grc) |

In Claude Code:

```
/plugin marketplace add AnasSahel/agent-labs
/plugin install factory@agent-labs
/plugin install grc@agent-labs
```

`/plugin marketplace update agent-labs` picks up what was merged to `main`. Plugin names take a prefix: `/factory:factory-run`, `factory:architect`. To give a project's team the factory, add to its `.claude/settings.json`:

```json
{
  "extraKnownMarketplaces": { "agent-labs": { "source": { "source": "github", "repo": "AnasSahel/agent-labs" } } },
  "enabledPlugins": { "factory@agent-labs": true }
}
```

The other skills aren't in a plugin: `npx skills add AnasSahel/agent-labs` installs any skill on its own.

## Skills

- [write-skill](skills/write-skill/SKILL.md): draft a new skill, or rewrite an existing one, short and built on leading words. Method adapted from [Matt Pocock's skills](https://github.com/mattpocock/skills).
- [factory-run](skills/factory-run/SKILL.md): the factory's driver. Give it a request and it carries it through the stations below, and you only merge two pull requests: the proposal (intent, spec, plans: everything that isn't code), then the code. Between the two it takes its own recommended answers and lists them as assumptions for you to correct. With no request, it shows the board (where each item stands, what waits for whom) and moves on whatever you've merged. It is the only skill that touches the tracker and the code host; each station also works on its own. Everything the factory writes lives in `.factory/`.
- [factory-map](skills/factory-map/SKILL.md): Map station. Keep `.factory/features/`, one short file per feature that says what it does and where its code and tests are, so a request that is already built is noticed before anything is written.
- [factory-intake](skills/factory-intake/SKILL.md): Intake station. Brainstorm a bug, idea or request in short rounds of questions with recommended answers, then write the intent: the problem in your words, never the solution, with a trace of every answer. Adapted from [obra's superpowers brainstorming](https://github.com/obra/superpowers/blob/main/skills/brainstorming/SKILL.md) and [Matt Pocock's grilling](https://github.com/mattpocock/skills/blob/main/skills/productivity/grilling/SKILL.md).
- [factory-design](skills/factory-design/SKILL.md): Design station. Turn an intent into a spec, what to build and how: criteria, approach, build order and frames, then answers the findings the four checks below raise on it. Writes the spec only. Follows the Design phase of [Anthropic's AI-native SDLC playbook](https://claude.com/resources/articles/the-ai-native-sdlc-playbook).
- [factory-frames](skills/factory-frames/SKILL.md): draw what users will see for a spec: a text wireframe per screen state, and a static HTML mockup built from the project's own styles.
- [factory-security](skills/factory-security/SKILL.md): find the security risks of a spec or a change against the OWASP Top 10. Findings with a level, never the fix.
- [factory-risk](skills/factory-risk/SKILL.md): a light risk analysis of a spec or a change by EBIOS RM scenarios and ISO 27005: who could cause which harm, how severe, how likely.
- [factory-privacy](skills/factory-privacy/SKILL.md): find the personal-data risks of a spec or a change against the GDPR: legal basis, minimization, retention, rights, transfers, exposure.
- [factory-rule-check](skills/factory-rule-check/SKILL.md): check a spec or a change against one of your own rules (brand, accessibility, compliance…), quoting the rule where it is broken.
- [factory-plan](skills/factory-plan/SKILL.md): Plan station. Turn a designed spec into `plan.md`: the files that change (starting from the feature map), the order, the test that proves each criterion, and the risks, with one plan per part when the spec is split. Writes the file only: no code, no pull request, no questions.
- [factory-build](skills/factory-build/SKILL.md): Build station. Turn an accepted plan into code and tests, one commit per plan step, done when build, tests and lint pass. Hands back a report; opens no pull request. Follows the Build phase of [Anthropic's AI-native SDLC playbook](https://claude.com/resources/articles/the-ai-native-sdlc-playbook).
- [factory-verify](skills/factory-verify/SKILL.md): Verify station. Check a finished change in a fresh context, the way a user would see it: run the build and tests, start the app, try each criterion and the features around it, and report pass or fail per check. Fixes nothing.
- [factory-learn](skills/factory-learn/SKILL.md): Learn station. Turn what a stop corrected (a review comment, a failed check, a departure from the plan) into one-line lessons in `.factory/lessons/`, one file per station, so the next item avoids the same mistake.
- [grill-me-live](skills/grill-me-live/README.md): get grilled on an idea while its decision tree grows live in your browser: answer on the page or in chat, and dropped branches fade with everything under them. At the end: a receipt of every decision and a slide deck for the people who were not in the room. Runs a small local server (Node). Interview method from [Matt Pocock's grilling](https://github.com/mattpocock/skills/blob/main/skills/productivity/grilling/SKILL.md).
- [sail-fill-campaign](skills/sail-fill-campaign/SKILL.md): fill a SailPoint Identity Security Cloud certification campaign (manager, source owner, search, role composition): deduces the type from what you want to certify, follows your project's written rules and your tenant's existing campaigns, shows every field with where its value comes from, then hands you the `sail` commands to run yourself, or the filled form for the UI.
- [grc-router](skills/grc/grc-router/SKILL.md): not sure which GRC skill you need? Ask in your own words: it reads `grc/`, sends the request to the skill that owns it, chains several in the right order (gaps, risks, register, attack chains, committee, policies), and tells you the next step. No grilling.
- [grc-init](skills/grc/grc-init/SKILL.md): start GRC work for a company: creates its own folder `grc/<company>/` as an [Open Knowledge Format](https://github.com/GoogleCloudPlatform/knowledge-catalog/blob/main/okf/SPEC.md) bundle of 8 files (company, regulations, authorities, organization, certifications, contracts, suppliers, assets), fills `COMPANY.md` from public data, checks stated licences in the official registers (REGAFI, ORIAS, AMF), then decides NIS2, DORA and GDPR (applies, likely, unlikely, with the fact that decided it and what would change it) and lists the authorities from a fixed file. Never overwrites; refreshes only what is still empty; the client confirms the rest.
- [company-report](skills/grc/company-report/SKILL.md): turn one company folder in `grc/` into a report a manager can read: the group tree with each subsidiary tagged (regulated, to confirm, no impact), company facts with their sources, regulations with their authorities, completeness per file and every open question. Reads only the folder, invents nothing. As a full report or a one-page ID card; HTML by default, PDF, Word or PowerPoint on request.
- [company-profiling](skills/grc/company-profiling/SKILL.md): give a French company name or SIREN, get a first regulatory profile from public data in minutes (identity, activity, size, group hints, and whether NIS2, DORA and GDPR probably apply), with open questions for the scoping interview. Needs the bundled Python script and network access to `recherche-entreprises.api.gouv.fr`.
- [grc-grill](skills/grc/grc-grill/SKILL.md): get grilled on a governance, risk or compliance decision, one question at a time, each with a recommended answer cited to a clause (ISO 27001, NIS2, DORA, GDPR), within a question budget (`hard` 10, `light` 5, `none`), then pick the output format. Reads `grc/` first so it never asks what your documents answer, and keeps a trace of who decided what for your auditors. Called by the GRC skills. Method from [Matt Pocock's grilling](https://github.com/mattpocock/skills/blob/main/skills/productivity/grilling/SKILL.md).
- [risk-assessment](skills/grc/risk-assessment/SKILL.md): assess a security risk as an EBIOS RM scenario, score it before and after treatment (ISO 27005), map its controls to ISO 27001, NIS2, DORA and GDPR, and record it in `grc/risk-register.md`, with the report in md, html, pdf, pptx, xlsx, csv, json or a Jira issue.
- [security-advice](skills/grc/security-advice/SKILL.md): get a security opinion on a question or a choice between options, fast and with nothing written to the register: a clear position, the limits of the solution, the measures in priority order, each based on a standard or good practice and ending in something concrete (a setting, a document, a recurring check, a decision), and the risk that remains, then the email or slides you can send.
- [risk-register](skills/grc/risk-register/SKILL.md): keep `grc/risk-register.md` as the one list of your risks: view and filter it, flag what is overdue, stale or above your risk appetite, update status, owner, due dates and controls, import from a spreadsheet or Jira, and export it with a portfolio heat map. No grilling; new scores go back to risk-assessment.
- [committee-report](skills/grc/committee-report/SKILL.md): turn the risk register into a report for a committee or board: posture in one sentence, a heat map of what moved since last time, risks above appetite, fix progress and numbered decisions, as a 7-slide deck by default. After the meeting, records what was decided and updates the register.
- [gap-analysis](skills/grc/gap-analysis/SKILL.md): check where you stand against ISO 27001 and any framework mapped to it (NIS2, DORA, GDPR, SOC 2, PCI DSS...), line by line from the fixed files in `frameworks/` so no requirement is skipped: each one met, partial, missing, n/a or unknown with its evidence from `grc/`, then a ranked plan where one fix closes every clause it maps to (legal deadlines first). Shows coverage bars and an Annex A map; xlsx by default, usable as a statement of applicability.
- [policy-writer](skills/grc/policy-writer/SKILL.md): write or review a security policy in plain words, each rule traced to an ISO 27001 control, the NIS2, DORA or GDPR clauses in scope, and the register risks it reduces, after a hard grill on scope, owner, approver and the rules that are yours to decide. Shows a coverage map of duties met, gaps and conflicts, keeps `grc/policies/index.md` with review dates, and records the approval. Word document by default.
- [attack-chain](skills/grc/attack-chain/SKILL.md): chain risks from the register into one bigger attack, where what the attacker holds after one risk is the way in to the next. Scored by its hardest step and its final impact, so three medium risks can add up to one high; names the one fix that breaks the whole chain and draws it for managers. risk-assessment looks for new chains after every risk.
- [vendor-risk](skills/grc/vendor-risk/SKILL.md): assess a supplier or SaaS before signing or at renewal: tier it by how much you depend on it, check its certificates, questionnaire, contract and DPA against what that tier requires, score it as one risk and give a verdict (approve, approve with conditions, reject) with owned, dated conditions. Keeps the vendor list in `grc/vendors/` (DORA register of information fields included) and sends high-risk vendors to the risk register.
- [raci-builder](skills/grc/raci-builder/SKILL.md): build a RACI matrix (who does, signs off, is asked, is told) for a security process or the whole programme, each activity tied to an ISO 27001, NIS2, DORA or GDPR duty, after a hard grill on who answers for what. Then checks it for missing or double sign-off, conflicts of interest, empty seats, missing deputies and accountability handed to a supplier. Excel by default.
- [audit-evidence](skills/grc/audit-evidence/SKILL.md): keep `grc/evidence/` audit-ready: file each piece of evidence against the ISO 27001 controls it proves, with its hash and expiry date, see which controls are evidenced, stale or missing for ISO 27001, NIS2, DORA or GDPR, catch controls the register calls in place with nothing to prove it, send precise requests to control owners, build the auditor's pack, and record the findings. No grilling.
- [framework-mapper](skills/grc/framework-mapper/SKILL.md): map controls and clauses across ISO 27001 and the 14 frameworks mapped to it (NIS2, DORA, GDPR, SOC 2, PCI DSS, NIST CSF...) from the fixed files in [frameworks/](frameworks), never from memory: what a control covers, what meets a clause (with the duties ISO 27001 misses), a full crosswalk, or which clauses your risk register's controls touch and which they leave untouched. No grilling; a small script reads the files so no row is skipped.
- [meeting-minutes](skills/productivity/meeting-minutes/SKILL.md): turn raw meeting notes into clean minutes in the template that fits (team sync, steering committee, board decision, client call, kickoff, retro, 1:1, workshop, audit): proposes the type from your notes, asks only what is missing, lists decisions and actions (owner, due date) on their own and never invents either. Word document by default, plus a short email version copied to your clipboard.
- [cyber-scout](skills/watch/cyber-scout/SKILL.md): find fresh, real cyber incidents for a given period and return a sourced shortlist: every claim with its URL and who says it (victim, authority, press, attacker), and what was dropped and why. Generic: reads and writes no files, keeps no state. First step of the Watch line; fact-check, write-up and tagging come after.
- [incident-fact-check](skills/watch/incident-fact-check/SKILL.md): check a cyber incident before it is written: open every cited source, confirm it really says the claim, grade each claim (verified, unverified, contradicted, not found at source), keep attacker claims labelled "(unverified)", and decide pass, hold or reject. Never fills a gap; what is missing stays "not public yet".

## Agents

[agents/](agents) holds the factory's five roles: `architect` and `auditor` for the design, `developer` and `tester` for the build, `learner` for the lessons. An agent has tools, a model and a shelf of skills from which it takes what the job needs; it holds no knowledge of its own. The one who does and the one who checks are never the same agent. The `factory` plugin installs them; without it, copy the files to `.claude/agents/`. See [docs/agents.md](docs/agents.md).

## Checks

- `scripts/check-skills` fails when a `SKILL.md`'s front matter isn't valid YAML (quote a description that holds `: `), its name isn't its folder's, or its description is over 1024 characters. CI runs it.
- The factory skills' evals are in [evals/factory](evals/factory): `evals/factory/run.sh`.

## Frameworks

[frameworks/](frameworks) holds the fixed mappings the GRC skills cite, so a clause is looked up, never recalled: ISO 27001:2022 (the pivot, all 93 Annex A controls) and 14 frameworks mapped to it (NIS2, DORA, GDPR, AI Act, CRA, ISO 27701, ISO 22301, ISO 42001, SOC 2, PCI DSS, HDS, NIST CSF 2.0, CIS v8.1, ANSSI hygiene guide), each with the duties ISO doesn't cover (deadlines, registers). Same copy rule as agents: a skill lists them in `metadata.frameworks`, `scripts/sync-agents` copies them, and CI also runs `scripts/check-frameworks`, which fails on an ISO ref that doesn't exist. How to add one: [frameworks/README.md](frameworks/README.md).

## Versioning

Each skill has its own version, changelog and tags (`<skill>-v<version>`), managed by [release-please](https://github.com/googleapis/release-please). Never edit a `version` by hand.

- Commit with [Conventional Commits](https://www.conventionalcommits.org), scoped by the skill: `fix(factory-plan): …` bumps the patch, `feat(factory-plan): …` the minor, `feat(factory-plan)!: …` the major. `docs`, `chore`, `ci` bump nothing.
- The bump goes to every skill whose folder the commit touches: keep one skill per commit.
- Pushing to `main` releases nothing. When you want a release, run `gh workflow run release-please.yml --repo AnasSahel/agent-labs`: it opens one PR, "chore: release main", with every skill changed since its last release (version in `SKILL.md` and `version.txt`, `CHANGELOG.md`). Merging it tags each skill and publishes its GitHub release.
- A new skill: add its folder to `release-please-config.json` only, with `version: 1.0.0` and the marker in its `SKILL.md`. Its first release PR is `1.0.0` and adds it to `.release-please-manifest.json`. A renamed skill is a new skill.
