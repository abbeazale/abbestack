---
name: spec-review
description: "Review a diff on two axes that a bug hunt misses: Standards (does it follow this repo's documented rules and avoid known smells?) and Spec (does it do what the issue or spec actually asked for?). Runs both as isolated sub-agents and reports them side by side, unmerged. Use for /spec-review, 'review this branch against the spec', 'does this match what we asked for', or a read-only branch audit before merge."
disable-model-invocation: true
---

# Spec review

Review the diff between `HEAD` and a fixed point on two axes:

- **Standards.** Does the code follow this repo's documented rules?
- **Spec.** Does the code faithfully implement what the originating issue or spec asked for?

Each axis runs as its own sub-agent so neither pollutes the other's context. This skill then reports both, side by side, without merging them.

## What this is not

Three neighbours cover different ground. Reach for the right one:

- Claude Code's built-in `/code-review` hunts correctness bugs and reuse or efficiency cleanups, and can apply fixes. It has no spec axis. Run it as well, not instead.
- `interrogate` runs the same adversarial prompt across model families on the review role. Its signal is model diversity. This skill's signal is axis separation, and both sub-agents can be the same family.
- `blast-radius` asks what a change breaks elsewhere. This skill asks whether the change is the right change.

## Process

### 1. Pin the fixed point

Whatever the user named is the fixed point: a commit SHA, a branch, a tag, `main`, `HEAD~5`. If they named nothing, ask.

Capture the diff command once, three-dot so the comparison is against the merge-base:

```
git diff <fixed-point>...HEAD
git log <fixed-point>..HEAD --oneline
```

Confirm `git rev-parse <fixed-point>` resolves and the diff is non-empty before going further. A bad ref should fail here, not inside two parallel sub-agents.

### 2. Find the spec

Look in this order, and stop at the first hit:

1. Issue references in the commit messages (`#123`, `Closes #45`). Fetch via `gh issue view`.
2. A path the user passed as an argument.
3. The project's Notion page for this work, when Notion is the system of record for it.
4. `docs/plan.md` in the project repo, or a spec under `docs/`, `specs/`, or `.scratch/` matching the branch name.
5. `decisions.tsv` at the project root. It is a decision trail rather than a spec, but the rows covering this branch state what was chosen and why, which is enough to review scope creep against.

If nothing is found, ask the user where the spec is. If they say there is no spec, skip the Spec sub-agent and say so in the report. Do not invent a spec from the diff, because a spec derived from the code can never disagree with the code.

### 3. Collect the standards sources

Read whatever this repo says about how its code should be written:

- `AGENTS.md` and `CLAUDE.md` at the repo root and in the workspace above it.
- `CONTRIBUTING.md`, `CODING_STANDARDS.md`, or an equivalent.
- Any ADRs under `docs/adr/` that touch the changed area, and `CONTEXT.md` for the domain vocabulary.
- `typescript-best-practices` when the diff touches `.ts` or `.tsx`.

On top of whatever the repo documents, the Standards axis always carries the smell baseline below, so the review still has teeth in a repo that documents nothing. Two rules bind it:

- **The repo overrides.** A documented repo standard always wins. Where it endorses something the baseline would flag, suppress the smell.
- **Always a judgement call.** Each smell is a labelled heuristic ("possible Feature Envy"), never a hard violation.

Skip anything tooling already enforces. A lint rule that fails CI does not need a reviewer.

Each smell reads *what it is* then *how to fix it*. Match each against the diff:

- **Mysterious Name.** A function, variable, or type whose name does not reveal what it does or holds. Rename it. If no honest name comes, the design is murky.
- **Duplicated Code.** The same logic shape appears in more than one hunk or file in the change. Extract the shared shape, call it from both.
- **Feature Envy.** A method reaches into another object's data more than its own. Move the method onto the data it envies.
- **Data Clumps.** The same few fields or parameters keep travelling together, a type wanting to be born. Bundle them into one type, pass that.
- **Primitive Obsession.** A primitive or string stands in for a domain concept that deserves its own type. Give the concept its own small type. See `typescript-best-practices` on branded types.
- **Repeated Switches.** The same `switch` or `if` cascade on the same type recurs across the change. Replace with polymorphism, or one map both sites share.
- **Shotgun Surgery.** One logical change forces scattered edits across many files in the diff. Gather what changes together into one module.
- **Divergent Change.** One file or module is edited for several unrelated reasons. Split so each module changes for one reason.
- **Speculative Generality.** Abstraction, parameters, or hooks added for needs the spec does not have. Delete it. Inline it back until a real need shows.
- **Message Chains.** Long `a.b().c().d()` navigation the caller should not depend on. Hide the walk behind one method on the first object.
- **Middle Man.** A class or function that mostly just delegates onward. Cut it, call the real target directly.
- **Refused Bequest.** A subclass or implementer that ignores or overrides most of what it inherits. Drop the inheritance, use composition.

### 4. Spawn both sub-agents in parallel

Send both in one message so they run at the same time. Neither sees the other's brief. Both are read-only subagents on the **review** role in [`model-roster.md`](../orchestrate/references/model-roster.md) (in T3 Code, `delegate_task` with `role: "review"`); any model from that row will do for either axis.

**Standards sub-agent.** Give it the diff command, the commit list, the paths of the standards sources from step 3, and the smell baseline pasted in full, because the sub-agent has no other access to it. Then the brief:

> Report, per file or hunk where relevant: (a) every place the diff violates a documented standard, citing the standard by file and rule; and (b) any baseline smell you spot, naming it and quoting the hunk. Distinguish hard violations from judgement calls. A documented-standard breach can be hard; a baseline smell is always a judgement call, and a documented repo standard overrides the baseline. Skip anything tooling enforces. Under 400 words.

**Spec sub-agent.** Give it the diff command, the commit list, and the path or fetched contents of the spec. Then the brief:

> Report: (a) requirements the spec asked for that are missing or partial; (b) behaviour in the diff that was not asked for, meaning scope creep; (c) requirements that look implemented but where the implementation looks wrong. Quote the spec line for each finding. Under 400 words.

If the spec is missing, skip this sub-agent and note it in the report.

### 5. Aggregate

Present the two reports under `## Standards` and `## Spec`, verbatim or lightly cleaned. Do not merge or rerank the findings. The two axes are deliberately separate.

End with one line: the finding count per axis, and the worst issue *within each axis*. Do not pick a single winner across axes. That is the reranking the separation exists to prevent.

This skill is read-only. Report the findings. Do not apply them unless the user asks.

## Why two axes

A change can pass one axis and fail the other:

- Code that follows every standard but implements the wrong thing. Standards pass, Spec fail.
- Code that does exactly what the issue asked but breaks the project's conventions. Spec pass, Standards fail.

Reporting them separately stops one axis from masking the other.
