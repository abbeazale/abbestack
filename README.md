# abbestack

abbestack is a personal engineering-skills plugin covering cross-model review, an understanding layer, and evidence-based decision logging.

Skills are plain markdown; the scripts are Bash (Git Bash on Windows) plus PowerShell 7 ports. No Node, no Python, no test framework. Superpowers is disabled in Claude Code as of 2026-08-26; Codex still has it enabled. Phase 2 is closing that split.

## Skills

### Principles

A routing index (`principles`) over ten curated principle leaves:

| Skill | Apply when |
|---|---|
| `principle-fix-root-causes` | Debugging — trace symptoms to root causes |
| `principle-prove-it-works` | Before declaring done — verify against the real artifact |
| `principle-laziness-protocol` | Refactoring — bias toward deletion and smallest change |
| `principle-type-system-discipline` | Types/signatures — make illegal states unrepresentable |
| `principle-guard-the-context-window` | Context filling up — route bulk to subagents |
| `principle-model-the-domain` | Stateful/branched logic — encode domain in structure |
| `principle-minimize-reader-load` | Hard-to-trace code — collapse wrappers, shrink scope |
| `principle-build-the-lever` | Non-trivial work — build the tool that does or proves it |
| `principle-sequence-verifiable-units` | Multi-step work — units that each end verifiable |
| `principle-boundary-discipline` | Validation/adapters — guards at system boundaries |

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
| `blast-radius` | Five-level evidence ladder for judging change risk |
| `arena` | N parallel candidates at one task; pick a base, graft the rest |

### Writing and process

| Skill | Purpose |
|---|---|
| `unslop` | Cut AI tells from writing |
| `writing-for-agents` | Reference for writing skills and agent-facing docs |
| `grill` | Relentless interview to stress-test a plan or decision |
| `show-me-your-work` | TSV decision trail: what, why, evidence, result |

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

**Codex / OpenCode.** Junction `skills/` into the workspace portable-skills dir:

```
cmd /c mklink /J "<workspace>\.agents\skills\abbestack" "<repo>\skills"
```

Teammates with Claude Code can also:

```
claude plugin install <git-url-for-this-repo>
```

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
