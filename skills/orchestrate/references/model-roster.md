# Model roster

One home for which model fills which role. Every abbestack skill that spawns a
subagent reads its model from here, so a model change is one edit in this file
(plus the CLI panel pins in `scripts/panel.sh` and `scripts/panel.ps1`).

Set by the user on 2026-10-19. Opus 5.5 and GPT-6.1 Sol are the strongest
models and do most of the work; GPT-6 Astra is kept for review. When a pin is
missing from the live catalog, say so and ask rather than guessing an ID.

**Not used:** Grok models (too slow to be worth it), Fable models, and the
Gemini and Cursor lanes. Do not route work to them unless the user asks.

## Route: T3 Code first

**If the `t3-code` MCP server is present, every subagent goes through
`delegate_task`.** Not the native Agent tool, not a CLI. Call
`orchestrator_capabilities` once per session before the first spawn to confirm
the targets below are live.

Only when T3 Code is absent, use the fallback column in each role: the
harness's own subagent tool, or the `claude` and `codex` CLIs.

T3 Code rules that change how a brief is written:

- A child gets only the `task` text, none of this conversation. The brief carries everything.
- `runtimeMode` is not a read-only switch. For a read-only role, write "read-only: do not edit files" into the task itself.
- `isolation: "worktree"` checks out the parent's last local commit. Commit first; uncommitted edits do not travel.
- Use `mode: "async"` and launch each [resource-limited batch](../SKILL.md#share-the-machine) together. Each child wakes this thread when it finishes.
- Give each spawn its own `clientRequestId`, and reuse it only when you retry that same spawn.

## Roles

A T3 target is `providerInstanceId/model` plus `options`.

### explore: read-only fan-out

Used by: `how` explorers, `why` investigators, `improve` audit fan-out, and any
other read-only search fan-out (for example a `grilling` fact lookup).

| T3 target | Options | Use |
|---|---|---|
| `codex/gpt-6.1-sol` | `reasoningEffort: medium`, or `high` for a broad or tangled slice | First pick |
| `codex/gpt-6-luna` | `reasoningEffort: max` | Second slice |
| `claudeAgent/claude-haiku-5-5` | `effort: max` | Third slice |

Spread a fan-out across the rows: slice 1 on Sol, slice 2 on Luna, slice 3 on
Haiku, then wrap round. Different models notice different code.

Fallback without T3: the Agent tool with `subagent_type: Explore` and
`model: haiku`.

### explain: no subagent

Used by: the `how` explanation and the `why` synthesis.

The thread's own model writes the final explanation. Do not hand it to a
subagent. Subagents explore and investigate; this thread reads their findings
and writes the answer the user sees.

### review: one critic per model

Used by: `how` critique mode, `interrogate`, `spec-review`, the
`show-me-your-work` cross-review, and the `improve review-plan` cold read.

| T3 target | Options | Family |
|---|---|---|
| `claudeAgent/claude-opus-5-5` | `effort: high` | Anthropic |
| `codex/gpt-6.1-sol` | `reasoningEffort: high` | OpenAI |
| `codex/gpt-6-astra` | `reasoningEffort: high` | OpenAI |

Use `role: "review"`, and give every critic the same prompt and rubric.

**Count agreement by family, not by critic.** Sol and Astra are both OpenAI, so
when they agree it is one family's opinion twice. A finding is cross-model only
when Opus and at least one OpenAI critic both raise it. A critic whose task
fails, times out, or returns nothing did not review. If fewer than two families
returned a review, say so and do not call the result cross-model.

Fallback without T3: `scripts/panel.sh <claude|codex> <prompt-file>`, which
pins Opus 5.5 and GPT-6.1 Sol at high effort. Astra is not on the CLI panel.

### execute: write code in a worktree

Used by: `orchestrate`, and `improve execute` through it.

| T3 target | Options | CLI fallback, run from inside the worktree |
|---|---|---|
| `claudeAgent/claude-opus-5-5` | `effort: high` | `claude -p "<brief>" --model claude-opus-5-5 --effort high --permission-mode acceptEdits` |
| `codex/gpt-6.1-sol` | `reasoningEffort: high` | `codex exec -m gpt-6.1-sol -c model_reasoning_effort=high -s workspace-write "<brief>"` |

Pick per unit. Two units in flight on the two lanes burn two separate quotas.

### default: any other subagent

Used by: anything not named above, such as `codebase-design` design-it-twice
or a one-off delegated task.

| T3 target | Options |
|---|---|
| `claudeAgent/claude-opus-5-5` | `effort: high` |
| `codex/gpt-6.1-sol` | `reasoningEffort: high` |

When a fan-out wants several independent takes, as design-it-twice does,
alternate between the two.

## Refreshing this file

| Source | Command |
|---|---|
| T3 Code | `orchestrator_capabilities` |
| Claude CLI | `claude --help` for `--model` and `--effort` |
| Codex CLI | `codex exec --help`; the model list lives in T3 or the ChatGPT account |

When you change a pin, change the matching line in `scripts/panel.sh` and
`scripts/panel.ps1` if it is a review pin, update the date at the top, and log
the change in `decisions.tsv`.
