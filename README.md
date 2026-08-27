# abbestack

abbestack is a personal engineering-skills plugin covering cross-model review, an understanding layer, and evidence-based decision logging.

Skills are plain markdown; the scripts are Bash (Git Bash on Windows) plus PowerShell 7 ports. No Node, no Python, no test framework. Superpowers is disabled in both Claude Code and Codex. This repo is the shared workflow layer.

## Skills

### Principles

A routing index (`principles`) over ten curated principle leaves:

| Skill | Apply when |
|---|---|
| `principle-fix-root-causes` | Debugging. Trace symptoms to root causes |
| `principle-prove-it-works` | Before declaring done. Verify against the real artifact |
| `principle-laziness-protocol` | Refactoring. Bias toward deletion and smallest change |
| `principle-type-system-discipline` | Types/signatures. Make illegal states unrepresentable |
| `principle-guard-the-context-window` | Context filling up. Route bulk to subagents |
| `principle-model-the-domain` | Stateful/branched logic. Encode domain in structure |
| `principle-minimize-reader-load` | Hard-to-trace code. Collapse wrappers, shrink scope |
| `principle-build-the-lever` | Non-trivial work. Build the tool that does or proves it |
| `principle-sequence-verifiable-units` | Multi-step work. Units that each end verifiable |
| `principle-boundary-discipline` | Validation/adapters. Guards at system boundaries |
| `principle-subtract-before-you-add` | Additions and refactors. Remove dead weight first, then build |

### Understanding

| Skill | Purpose |
|---|---|
| `how` | Architectural explanations; critique mode fans critics across model families via the panel |
| `why` | Cited design rationale from git history, Notion, and GitHub issues |
| `teach` | Plain explanations composed from `how` + `why`, with comprehension checks |

### Adversarial review

| Skill | Purpose |
|---|---|
| `interrogate` | Multi-family adversarial code review with a synthesized verdict |
| `blast-radius` | Five-level evidence ladder for judging change risk. Auto-invocable |
| `spec-review` | Two-axis diff review: repo standards plus fidelity to the originating spec |
| `to-spec` | Turn a grilled conversation into a written spec with test seams |
| `orchestrate` | You judge, other model CLIs execute in isolated worktrees. Verify before landing |

### Writing and process

| Skill | Purpose |
|---|---|
| `unslop` | Cut AI tells from writing |
| `technical-writing` | Diátaxis mode, Google style, STE, and Global English for human-facing docs |
| `writing-for-agents` | Reference for writing skills and agent-facing docs |
| `grill-with-docs` | Relentless interview that writes glossary terms and ADRs as they resolve |
| `grilling` | Interview primitive. Loaded by `grill-with-docs` |
| `domain-modeling` | Glossary and ADR discipline. Loaded by `grill-with-docs` |
| `show-me-your-work` | TSV decision trail: what, why, evidence, result |
| `figure-it-out` | Auditable playbook when no narrower one fits, including debugging |
| `typescript-best-practices` | TypeScript rules grounding `principle-type-system-discipline` in syntax |
| `codebase-design` | Deep-module vocabulary: interface, seam, adapter, depth, leverage, locality |
| `improve` | Read-only nine-category audit, HTML report, then executor-ready plans |
| `session-handoff` | Close out `decisions.tsv` at end of session |
| `update-docs` | Align README and `docs/` after a milestone |

## What this replaces, and what it does not

Superpowers is off. Mapping against its 14 workflows:

| Superpowers skill | abbestack |
|---|---|
| `requesting-code-review` | `interrogate` + `blast-radius` + `spec-review` |
| `dispatching-parallel-agents` | `orchestrate` |
| `verification-before-completion` | `principle-prove-it-works` |
| `writing-skills` | `writing-for-agents` |
| `brainstorming` | `grill-with-docs` |
| `systematic-debugging` | `figure-it-out` + `principle-fix-root-causes` |
| `test-driven-development` | accepted gap |
| `writing-plans` | `to-spec` for specs, `improve` for executor-ready plans |
| `executing-plans` | `improve execute` dispatches and reviews; `orchestrate` owns the lanes |
| `receiving-code-review` | accepted gap |
| `subagent-driven-development` | `orchestrate` |
| `using-git-worktrees` | accepted gap. Claude Code has EnterWorktree |
| `finishing-a-development-branch` | accepted gap. `blast-radius` has "Before you merge" |
| `using-superpowers` | no router, no SessionStart hook |

## Cross-model panel

Review skills dispatch to three CLI families through one shared primitive,
`scripts/panel.sh` (PowerShell twin: `scripts/panel.ps1`):

```
claude -p    grok -p    codex exec --skip-git-repo-check
```

**The panel needs at least two families answering for a genuine cross-model review.** It degrades honestly: every response carries an envelope with `status:` and `cross_model:` fields read through dedicated helpers, so a quota wall or missing binary is never presented as independent confirmation. When fewer than two families answer, the output says which families answered and explicitly declines to call itself cross-model.

## Decision logging

`scripts/log.sh` / `log.ps1 <logfile> <phase> <decision> <why> <evidence> <result>` appends one row to a TSV log, writing the header on first use. Rows stay single-line and spreadsheet-safe (formula-injection guard included).

## Install

Two harnesses, two junctions. Junction, not symlink: `mklink /J` needs neither admin nor Developer Mode.

**Claude Code.** Junction the repo root (not `skills/`) into the user skills dir. It auto-loads as `abbestack@skills-dir`. Restart the session before new skills appear. `plugin.json` `author` must be an object (`{"name": "..."}`), not a string, or `claude plugin validate` fails.

```
cmd /c mklink /J "%USERPROFILE%\.claude\skills\abbestack" "<repo>"
```

**Codex / OpenCode.** Junction `skills/` onto the workspace portable-skills dir itself, so each skill is one level deep (`<workspace>/.agents/skills/figure-it-out/SKILL.md`). The old nested `abbestack/` subdirectory was only there to sit beside Superpowers copies.

```
cmd /c mklink /J "<workspace>\.agents\skills" "<repo>\skills"
```

Teammates with Claude Code can also:

```
claude plugin install <git-url-for-this-repo>
```

Do not keep a third copy of a workflow beside the junction. Workspace skills that every harness should see (`typescript-best-practices`, `session-handoff`, `update-docs`) live in this repo.

## Development

```bash
bash tests/test-validate-skills.sh   # skill frontmatter and index integrity
bash tests/test-log.sh               # decision log appender
bash tests/test-panel-classify.sh    # failure classification
bash tests/test-panel-dispatch.sh    # dispatch envelopes (stubbed CLIs)
pwsh tests/test-panel-classify.ps1   # PowerShell parity
pwsh tests/test-panel-dispatch.ps1
pwsh tests/test-panel-envelope.ps1   # envelope forgery resistance
bash scripts/validate-skills.sh      # run before committing any skill change
```
