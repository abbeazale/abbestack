---
name: session-handoff
description: Use this skill before ending a work session or compacting context - closes out the project's decision log (decisions.tsv) and summarizes the session.
---

# Skill: session-handoff

Use this skill before ending a work session or compacting context.

## Goal

Leave behind an honest, auditable trail of what happened, so any agent or human can reconstruct the session without reading the whole transcript.

## Required Outputs

- `decisions.tsv` closed out: a final row summarising the session's outcome
- The log audited against what actually happened
- `docs/plan.md` updated if priorities or milestones changed
- `docs/resources.md` updated if commands, references, or integrations changed
- a concise user-facing handoff summary

## Workflow

1. Check for `decisions.tsv` in the project root (or `.audit/<task-slug>.tsv` when several efforts ran at once).
2. Audit this session's rows against what actually happened. Rows written by other runs (before this session's `start` row, or after another run's) are not part of this audit:
   - Check that every row maps to a real decision or action.
   - Check that each row's evidence pointer resolves and shows what the row claims.
   - A fork, pivot, or abandoned approach that shaped the work but isn't logged is a gap. Add it.
   - When a row is invented or wrong, add a row that supersedes it. Never edit or remove a row.
3. Append one final row summarising the session's outcome. Use the helper:
   - Git Bash: `bash scripts/log.sh <logfile> <phase> <decision> <why> <evidence> <result>`
   - PowerShell: `pwsh scripts/log.ps1 <logfile> <phase> <decision> <why> <evidence> <result>`

   (`scripts/` here means the abbestack repo's `scripts/` directory.) Suggested phase: `handoff`; evidence: the primary artifact of the session; result: `done`, `blocked`, or `open`.
4. Update `docs/plan.md` if the current milestone, scope, or priorities changed.
5. Update `docs/resources.md` if the session introduced new commands, files, services, or references worth keeping.
6. Keep the notes factual and specific. Prefer file paths, outcomes, and decisions over long prose.

## Guardrails

- The log is append-only. A wrong row gets a superseding row, never an edit.
- Fix the log, not the story. If the work diverged from what a row claims, the row is wrong.
- Do not claim work is complete unless the code or docs actually reflect it.
- If no decision log exists and nothing meaningful happened, say so plainly instead of starting one retroactively.

## Completion

Tell the user which files were updated, report the final log row, and name the next recommended step.
