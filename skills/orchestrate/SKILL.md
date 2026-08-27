---
name: orchestrate
description: "Stay the orchestrator and hand execution to other model CLIs (agy, grok, agent), each in its own worktree, then verify their work against the spec before it lands. Use for /orchestrate, 'you orchestrate, let the subagents execute', 'delegate this to gemini/grok', or any run where a cheaper or different model does the writing and you do the judging."
disable-model-invocation: true
---

# Orchestrate

You plan, delegate, verify, and commit. You do not write the implementation.

The point is division of labour, not parallelism for its own sake: judgment is the expensive part and stays here, execution is the cheap part and goes out. This is the opposite trade from `interrogate`, where the same question goes to several families to compare their answers. Here each delegate gets a *different* task and there is nothing to compare, so the verification burden lands entirely on you.

## The lanes

| Command | Model | Backend | Invocation |
|---|---|---|---|
| `agy` | `gemini-3.7-flash-high` | Google | `agy -p "<prompt>" --model gemini-3.7-flash-high` |
| `grok` | `grok-4.6` | grok.com | `grok -p "<prompt>" -m grok-4.6` |
| `agent` (= `cursor-agent`) | `cursor-grok-4.6-high` | `api2.cursor.sh` | `agent -p "<prompt>" --model cursor-grok-4.6-high` |

Three real lanes on three separate accounts, so they burn three separate quotas and a rate limit on one does not stall the others. The Cursor lane carries the widest catalog (`cursor-agent --list-models`): the `cursor-grok-4.6-*` tier ladder, `gpt-5.3-codex-*`, `composer-2.5`, `gemini-3.7-flash-high`, and the Claude and Sol families. Reach for it when a unit needs a model the other two cannot supply.

Pin the model explicitly on every call. A default that changes under you turns a verified run into an unverified one, and the log row will say the wrong thing.

Flags that matter:

- `agy`: `--model`, `--effort low|medium|high`, `--add-dir <path>`, `--dangerously-skip-permissions` for unattended writes, `--mode accept-edits`.
- `grok`: `-m/--model`, `-w/--worktree <name>`, `--cwd <path>`, `--always-approve` for unattended writes, `--max-turns <n>`, `--rules "<text>"` to append to the system prompt.
- `agent`: `-p/--print` is required for non-interactive use, `--model`, `-w/--worktree [name]` (isolates into `~/.cursor/worktrees/<repo>/<name>`), `--workspace <path>`, `--add-dir <path>`, `--force`/`--yolo` for unattended writes, `--output-format text|json|stream-json`, `--mode plan|ask` for a read-only lane.

**The `agent` name is contested; resolve it before you trust it.** Both vendors ship an `agent` launcher: Cursor at `%LOCALAPPDATA%\cursor-agent` and grok at `~/.grok/bin/agent.exe`. Whichever directory comes first on `PATH` wins, so the same command can mean different things on two machines or in two shells. Run `Get-Command agent -All` and `agent --version` first. A version like `2026.07.20-8cc9c0b` is Cursor; `grok 1.0.5` is grok.

Do this in PowerShell, not Git Bash. Git Bash's `which` resolves only `.exe`, so it reports grok's alias and hides Cursor's `.cmd` launcher even when Cursor is the one that actually runs. Use `cursor-agent` in any script that must be unambiguous.

`scripts/panel.sh` is not the tool here. It runs one-shot review prompts with no write access. These lanes write code.

## Process

### 1. Frame it yourself

Do the thinking before spawning anything. State, in your own words:

- The definition of done, as something checkable (`principle-prove-it-works`). If there is a spec, that is the predicate; read it rather than re-deriving it.
- The decomposition into units that can land independently.
- Which unit goes to which lane, and why.

If the work has no spec and is more than a couple of units, run `to-spec` first. A delegate given a vague brief returns confident, plausible, wrong code, and you will spend longer reviewing it than writing it.

Open a todolist with one entry per unit. Delegated runs lose steps silently.

### 2. Give each delegate its own worktree

Two delegates writing to one checkout is shared mutable state, and it fails in ways that look like model error. Isolate first:

```
git worktree add ../wt-<slug> -b <branch>
```

Then point the delegate at it: `grok --cwd ../wt-<slug>`, `agy --add-dir ../wt-<slug>`, or `agent --workspace ../wt-<slug>`. Both `grok -w <name>` and `agent -w <name>` will make their own instead; `agent` puts it under `~/.cursor/worktrees/<repo>/<name>`, outside the repo, so find it before you review the diff.

Never let two lanes share a branch.

### 3. Write the brief

Each delegate is a fresh process with none of this conversation. The brief carries everything or the work comes back wrong. Include:

- The unit's goal and its done predicate, stated as something observable.
- The files and directories it may touch, and the ones it may not.
- The relevant repo conventions: `AGENTS.md`, `CONTEXT.md` vocabulary, `typescript-best-practices` for `.ts` and `.tsx`.
- The verification command it must run before reporting done.
- An instruction to report what it could not do, rather than working around it.

Say what "done" looks like concretely. "Make the tests pass" invites deleting the test.

### 4. Dispatch

Run the lanes in parallel, in the background, one message. Capture each lane's stdout to its own file so the transcript survives:

```
grok -p "$(cat brief-1.md)" -m grok-4.6 --cwd ../wt-one --always-approve > out-1.log 2>&1
agy -p "$(cat brief-2.md)" --model gemini-3.7-flash-high --add-dir ../wt-two --dangerously-skip-permissions > out-2.log 2>&1
agent -p "$(cat brief-3.md)" --model cursor-grok-4.6-high --workspace ../wt-three --force > out-3.log 2>&1
```

If a lane fails or returns nothing, proceed with the rest and record the dropout. Do not silently reassign its work to yourself without saying so.

### 5. Verify every delegate's work

This is the part that earns the delegation. A delegate's summary is a claim, not evidence.

Read the diff each lane produced. All of it. Not the summary, the diff.

Check, in this order:

1. **Does it do what was asked?** Against the done predicate from step 1, or the spec. `spec-review` covers this properly when the unit was specced.
2. **Is it correct?** Run the real verification command yourself in the delegate's worktree. A passing report from the delegate does not count. Run the built-in `/code-review` over the diff for bug hunting.
3. **Is it clean?** Dead code, leftover scaffolding, commented-out attempts, a test weakened to pass, an abstraction added for a need the brief did not have.
4. **Did it stay in bounds?** Files outside the brief's allowed set are scope creep. `blast-radius` if the change reaches further than expected.

**Watch for drift.** Gemini lanes in particular tend to wander off the brief on longer runs: solving an adjacent problem, renaming things nobody asked about, or reformatting untouched files. The tells are a diff much larger than the unit warrants, changes in files the brief never named, and a summary that describes a different task than the one you sent. When you see drift, reset the worktree and re-dispatch with a tighter brief and a lower `--max-turns`. Do not hand-patch around it, because the next unit will drift the same way.

A verdict is VERIFIED, NOT VERIFIED, or INCONCLUSIVE. Inconclusive is not a pass. Never present unverified delegate output as finished work.

### 6. Land it

Only after verification. Merge each verified worktree, then clean up:

```
git worktree remove ../wt-<slug>
```

Commit messages describe what changed and why, in the repo's existing style. Check `git log` for that style rather than assuming it.

**No co-author trailers.** No `Co-Authored-By`, no `Generated with`, no tool attribution of any kind. The commit is yours. This holds even though a delegate wrote the diff, because you are the one who verified it.

### 7. Log the run

One row per unit in `decisions.tsv` via `show-me-your-work`: which lane, which model, the verdict, and the evidence. Record dropouts and re-dispatches too. A run where three lanes wrote code and you never said which model wrote what is not auditable.

## Rules

- You orchestrate. The moment you start writing the implementation yourself, say so, because the run is no longer what the log claims.
- Pin the model on every call.
- One worktree per lane, always.
- Never report a delegate's claim as a result. Read the diff, run the check.
- Cross-model means different families. Confirm with `--version` and `--list-models` before you call a run cross-model, because `agent` can resolve to either vendor.
