# abbestack

abbestack is a personal engineering-skills plugin covering cross-model review, an understanding layer, and evidence-based decision logging.

Skills are plain markdown; the scripts are Bash (Git Bash on Windows) plus PowerShell 7 ports. No Node, no Python, no test framework. Superpowers is disabled in both Claude Code and Codex. This repo is the shared workflow layer.

## Skills

### Principles

A routing index (`principles`) over the curated principle leaves:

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

### Planning and delegation

| Skill | Purpose |
|---|---|
| `to-spec` | Turn a grilled conversation into a written spec with test seams |
| `orchestrate` | You judge, other models execute in isolated worktrees (T3 Code `delegate_task` or the CLIs). Verify before landing |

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

## Model roster

[`skills/orchestrate/references/model-roster.md`](skills/orchestrate/references/model-roster.md) is the one place that says which model fills which subagent role:

| Role | Models | Used by |
|---|---|---|
| explore | GPT-6.1 Sol (medium, high when complex), GPT-6 Luna (max), Haiku 5.5 (max) | `how`, `why`, `improve` audits |
| explain | This thread's own model, no subagent | `how`, `why` |
| review | Opus 5.5, GPT-6.1 Sol, GPT-6 Astra, all high | `interrogate`, `how` critique, `spec-review`, `show-me-your-work` |
| execute | Opus 5.5 or GPT-6.1 Sol | `orchestrate`, `improve execute` |

Under T3 Code every subagent goes through `delegate_task`. Without it, skills fall back to the harness's own subagent tool or the `claude` and `codex` CLIs. Grok and Fable models are not used. When a model changes, edit the roster, plus the panel pins below for a review model.

## Cross-model panel

Without T3 Code, review skills dispatch through one shared primitive,
`scripts/panel.sh` (PowerShell twin: `scripts/panel.ps1`), to two CLI families pinned to the review role:

```
claude -p --model claude-opus-5-5 --effort high
codex exec --skip-git-repo-check -m gpt-6.1-sol -c model_reasoning_effort=high
```

**A genuine cross-model review needs at least two families answering.** Sol and Astra are both OpenAI and count as one. The panel degrades honestly: every response carries an envelope with `status:` and `cross_model:` fields read through dedicated helpers, so a quota wall or missing binary is never presented as independent confirmation. When fewer than two families answer, the output says which families answered and explicitly declines to call itself cross-model.

## Decision logging

`scripts/log.sh` / `log.ps1 <logfile> <phase> <decision> <why> <evidence> <result>` appends one row to a TSV log, writing the header on first use. Rows stay single-line and spreadsheet-safe (formula-injection guard included).

## Install

Clone the repo, open an agent in it, and ask the agent to set abbestack up from this section. The steps below are written for that agent.

Two harnesses, two junctions. Junction, not symlink: `mklink /J` needs neither admin nor Developer Mode. On macOS or Linux, use `ln -s` with the same source and target.

**Claude Code.** Junction the repo root (not `skills/`) into the user skills dir. It auto-loads as `abbestack@skills-dir`. Restart the session before new skills appear. `plugin.json` `author` must be an object (`{"name": "..."}`), not a string, or `claude plugin validate` fails.

```
cmd /c mklink /J "%USERPROFILE%\.claude\skills\abbestack" "<repo>"
```

**Codex / OpenCode.** Junction `skills/` onto the workspace portable-skills dir itself, so each skill is one level deep (`<workspace>/.agents/skills/figure-it-out/SKILL.md`). The old nested `abbestack/` subdirectory was only there to sit beside Superpowers copies.

```
cmd /c mklink /J "<workspace>\.agents\skills" "<repo>\skills"
```

**Codex per-skill junctions.** If `~/.codex/skills/` holds one junction per skill rather than one junction for the whole directory, adding or deleting a skill here needs a matching junction added or removed there. Check that every entry resolves afterwards.

**Verify.** Run `bash scripts/validate-skills.sh`. In Claude Code, `claude plugin details abbestack` should list every skill in `skills/INDEX.md`.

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
