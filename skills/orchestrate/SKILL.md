---
name: orchestrate
description: "Stay the orchestrator and hand execution to other models (T3 Code delegate_task first, else the claude and codex CLIs), each in its own worktree, then verify their work against the spec before it lands. Use for /orchestrate, 'you orchestrate, let the subagents execute', 'delegate this to sol/opus', or any run where another model does the writing and you do the judging."
disable-model-invocation: true
---

# Orchestrate

You plan, delegate, verify, and commit. You do not write the implementation.

The point is division of labour, not parallelism for its own sake: judgment stays here, execution goes out, and each delegate's context holds only its own unit. This is the opposite trade from `interrogate`, where the same question goes to several families to compare their answers. Here each delegate gets a *different* task and there is nothing to compare, so the verification burden lands entirely on you.

## The lanes

Two lanes, from the **execute** role of [`references/model-roster.md`](references/model-roster.md): Opus 5.5 and GPT-6.1 Sol. They run on separate accounts, so two units in flight burn two separate quotas and a rate limit on one does not stall the other. Pick per unit.

Pin the model and effort explicitly on every call. A default that changes under you turns a verified run into an unverified one, and the log row will say the wrong thing.

### Route 1: T3 Code (always, when available)

If the `t3-code` MCP server is present, dispatch every unit with `delegate_task`:

- `target`: the lane's T3 target from the roster, with its options.
- `isolation: "worktree"`. T3 creates the checkout from the parent's last local commit and runs project setup. Commit the plan or spec first, because uncommitted edits do not travel.
- `role: "implementation"`, `mode: "async"`, and a distinct `clientRequestId` per unit.
- `task`: the full brief from step 3. The child sees nothing else.

Launch the units in the current batch together. Use the resource limits in step 1 to size the batch. Each child wakes this thread when it finishes. Keep each returned `taskId` and follow the tool’s next step. T3 owns these worktrees, so step 2 and the cleanup in step 6 do not apply; find each child's checkout with `t3_worktree_list` before you review its diff.

### Route 2: the CLIs

Only when T3 Code is not running. The invocation for each lane is in the roster's CLI fallback column; run it from inside the unit's worktree.

Flags that matter:

- `claude -p`: `--model`, `--effort`, `--permission-mode acceptEdits` for unattended edits, `--add-dir <path>`, `--output-format text|json|stream-json`.
- `codex exec`: `-m/--model`, `-c model_reasoning_effort=<level>`, `-C/--cd <dir>`, `-s/--sandbox workspace-write` for unattended writes, `-o/--output-last-message <file>`, `--json`.

`scripts/panel.sh` is not the tool here. It runs one-shot review prompts with no write access. These lanes write code.

## Process

### 1. Frame it yourself

Do the thinking before spawning anything. State, in your own words:

- The definition of done, as something checkable (`principle-prove-it-works`). If there is a spec, that is the predicate; read it rather than re-deriving it.
- The decomposition into units that can land independently.
- Which unit goes to which lane, and why.

If the work has no spec and is more than a couple of units, run `to-spec` first. A delegate given a vague brief returns confident, plausible, wrong code, and you will spend longer reviewing it than writing it.

Open a todolist with one entry per unit. Delegated runs lose steps silently.

#### Share the machine

- Let independent reads run in parallel. If several delegates need a large build, test suite or benchmark on one host, put the same resource instructions in every brief. Include the parent’s verification runs.
- Use the project’s shared check runner when it has one. Otherwise, on Linux with a systemd user session and util-linux, pass the absolute path to [heavy-check.sh](../../scripts/heavy-check.sh) to each delegate. Run it from the checkout, for example `/path/to/heavy-check.sh npm run build`. It runs one foreground command per user at a time. It waits up to five minutes for the lock and caps each command tree at 4 GiB of RAM and 512 MiB of swap.
- If those limits do not fit or the runner is unavailable, schedule heavy commands one at a time in separate batches. Keep long-lived servers outside the lock. Take the shared machine lock before any project data lock. Release both before waiting on another agent.
- If a check runs out of memory, reduce its worker count or split its inputs before retrying. If a provider reports a quota limit, keep completed work and pause new calls on that account until reset. Continue independent work on available accounts within the user’s model choices.

### 2. Give each delegate its own worktree

On Route 1, `isolation: "worktree"` already does this. On Route 2, two delegates writing to one checkout is shared mutable state, and it fails in ways that look like model error. Isolate first:

```
git worktree add ../wt-<slug> -b <branch>
```

Then run the delegate from inside it: `cd ../wt-<slug>` before `claude -p`, or `codex exec -C ../wt-<slug>`.

Never let two units share a branch.

### 3. Write the brief

Each delegate is a fresh process with none of this conversation. The brief carries everything or the work comes back wrong. Include:

- The unit's goal and its done predicate, stated as something observable.
- The files and directories it may touch, and the ones it may not.
- The relevant repo conventions: `AGENTS.md`, `CONTEXT.md` vocabulary, `typescript-best-practices` for `.ts` and `.tsx`.
- The verification command it must run before reporting done.
- An instruction to report what it could not do, rather than working around it.

Say what "done" looks like concretely. "Make the tests pass" invites deleting the test.

### 4. Dispatch

On Route 1, use the T3 Code batch above. On Route 2, run the units in each batch in the background. Save each unit’s output in its own file.

```
(cd ../wt-one && claude -p "$(cat ../brief-1.md)" --model claude-opus-5-5 --effort high --permission-mode acceptEdits) > out-1.log 2>&1
codex exec -m gpt-6.1-sol -c model_reasoning_effort=high -C ../wt-two -s workspace-write "$(cat brief-2.md)" > out-2.log 2>&1
```

If a unit fails or returns nothing, proceed with the rest and record the dropout. Do not silently reassign its work to yourself without saying so.

### 5. Verify every delegate's work

This is the part that earns the delegation. A delegate's summary is a claim, not evidence.

Read the diff each lane produced. All of it. Not the summary, the diff.

Check, in this order:

1. **Does it do what was asked?** Against the done predicate from step 1, or the spec. `spec-review` covers this properly when the unit was specced.
2. **Is it correct?** Run the real verification command yourself in the delegate's worktree. A passing report from the delegate does not count. Run the built-in `/code-review` over the diff for bug hunting.
3. **Is it clean?** Dead code, leftover scaffolding, commented-out attempts, a test weakened to pass, an abstraction added for a need the brief did not have.
4. **Did it stay in bounds?** Files outside the brief's allowed set are scope creep. `blast-radius` if the change reaches further than expected.

**Watch for drift.** Delegates wander off the brief on longer runs: solving an adjacent problem, renaming things nobody asked about, or reformatting untouched files. The tells are a diff much larger than the unit warrants, changes in files the brief never named, and a summary that describes a different task than the one you sent. When you see drift, reset the worktree and re-dispatch with a tighter brief and a smaller unit. Do not hand-patch around it, because the next unit will drift the same way.

A verdict is VERIFIED, NOT VERIFIED, or INCONCLUSIVE. Inconclusive is not a pass. Never present unverified delegate output as finished work.

### 6. Land it

Only after verification. Merge each verified worktree, then clean up:

```
git worktree remove ../wt-<slug>
```

Commit messages describe what changed and why, in the repo's existing style. Check `git log` for that style rather than assuming it.

**No co-author trailers.** No `Co-Authored-By`, no `Generated with`, no tool attribution of any kind. The commit is yours. This holds even though a delegate wrote the diff, because you are the one who verified it.

### 7. Log the run

One row per unit in `decisions.tsv` via `show-me-your-work`: which route, which model, the verdict, and the evidence. Record dropouts and re-dispatches too. A run where several delegates wrote code and you never said which model wrote what is not auditable.

## Rules

- You orchestrate. The moment you start writing the implementation yourself, say so, because the run is no longer what the log claims.
- Pin the model on every call.
- In T3 Code, every delegate goes through `delegate_task`.
- One worktree per unit, always.
- Never report a delegate's claim as a result. Read the diff, run the check.
