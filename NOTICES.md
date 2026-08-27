# Notices

abbestack vendors and adapts work from two MIT-licensed projects.

## pstack — Copyright (c) 2026 Lauren Tan

<https://github.com/cursor/plugins/tree/main/pstack>

Adapted here:
- `skills/principles/` — routing index, written for this repo
- `skills/principle-fix-root-causes/` — vendored substantially unmodified
- `skills/principle-prove-it-works/` — vendored substantially unmodified
- `skills/principle-laziness-protocol/` — vendored substantially unmodified
- `skills/principle-type-system-discipline/` — vendored substantially unmodified
- `skills/principle-guard-the-context-window/` — vendored substantially unmodified
- `skills/principle-model-the-domain/` — vendored substantially unmodified
- `skills/principle-minimize-reader-load/` — vendored substantially unmodified
- `skills/principle-build-the-lever/` — vendored substantially unmodified
- `skills/principle-sequence-verifiable-units/` — vendored substantially unmodified
- `skills/principle-boundary-discipline/` — vendored substantially unmodified
- `skills/unslop/` — vendored substantially unmodified
- `skills/principle-subtract-before-you-add/` — vendored unmodified
- `skills/technical-writing/` — vendored substantially unmodified; repo-specific voice notes re-pointed at `writing-for-agents` and the project's own formatter, and the `unslop` precedence rule made explicit
- `skills/how/` — SKILL.md adapted: critic step re-pointed at `scripts/panel.sh`; explorer/synthesis steps and `references/` vendored substantially unmodified
- `skills/why/` — SKILL.md adapted: evidence sources cut to git history, Notion MCP, and GitHub issues; citation discipline retained verbatim; unused source playbooks removed
- `skills/teach/` — adapted from pstack's `teach`, grafted with comprehension-checking from mattpocock/skills `productivity/teach`
- `skills/interrogate/` — SKILL.md adapted: reviewer spawn re-pointed at `scripts/panel.sh` families with the two-family honesty rule; `references/` vendored substantially unmodified
- `skills/blast-radius/` — vendored substantially unmodified
- `skills/typescript-best-practices/` — vendored substantially unmodified; principle references re-pointed at abbestack's `principle-type-system-discipline` and `principle-boundary-discipline`
- `skills/figure-it-out/` — SKILL.md adapted: dangling pstack playbooks and non-vendored principle leaves removed or re-pointed at vendored skills (`show-me-your-work`, `principle-fix-root-causes`, `principle-prove-it-works`, `principle-laziness-protocol`, `principle-sequence-verifiable-units`); the retired `arena` reference re-pointed at `interrogate`; debugging trigger added

## shadcn/improve — MIT, Copyright (c) shadcn

<https://github.com/shadcn/improve>

Adapted here:
- `skills/improve/` — merged with mattpocock/skills `engineering/improve-codebase-architecture`. From this source: the nine audit categories, the read-only and secret-handling hard rules, the effort-level table, the vet-before-presenting pass, the self-contained plan template, and the `branch` / `next` / `plan` / `review-plan` / `execute` / `reconcile` / `--issues` variants. Adapted: plans route to a Notion subpage or gitignored `.scratch/plans/` instead of a committed `plans/`; `execute` defers to `orchestrate` for lane selection, worktree discipline, and the no-co-author rule; findings are logged to `decisions.tsv`; the `branch` variant defers to `spec-review` for spec fidelity

## mattpocock/skills — Copyright (c) 2026 Matt Pocock

<https://github.com/mattpocock/skills>

Adapted here:
- `skills/writing-for-agents/` — vendored substantially unmodified
- `skills/grilling/` — vendored from `productivity/grilling`; `disable-model-invocation` set so the interview runs through `grill-with-docs`
- `skills/domain-modeling/` — vendored substantially unmodified, including `CONTEXT-FORMAT.md` and `ADR-FORMAT.md`
- `skills/codebase-design/` — vendored substantially unmodified, including `DEEPENING.md` and `DESIGN-IT-TWICE.md`; the `agents/openai.yaml` runner config was not vendored
- `skills/improve/` — merged with shadcn/improve. From `engineering/improve-codebase-architecture`: the HTML report format (`references/html-report.md`, from `HTML-REPORT.md`), the churn-weighted scoping rule, the deep-module and deletion-test lens grafted onto the tech-debt audit category, and the optional `grilling` plus `domain-modeling` deep-dive. Adapted: the report generalized from architecture-only to all nine categories with a findings table and a separate direction section
- `skills/to-spec/` — adapted from `engineering/to-spec`: the test-seams step and spec template retained; the issue-tracker publish and `ready-for-agent` label replaced with Notion, GitHub issues, or `docs/plan.md`; the no-interview rule re-pointed at `grill-with-docs` as the prerequisite; open-questions section and ADR handoff to `domain-modeling` added
- `skills/spec-review/` — adapted from `engineering/code-review`: renamed so it does not shadow Claude Code's built-in `/code-review`; the `docs/agents/issue-tracker.md` dependency replaced with this workspace's spec sources (GitHub issues, Notion, `docs/plan.md`, `decisions.tsv`); standards sources re-pointed at `AGENTS.md`, ADRs, and `typescript-best-practices`; Fowler smell baseline and two-axis separation retained
- `skills/grill-with-docs/` — adapted from the one-line upstream wrapper: body names the two sibling skills so a harness without Claude Code's Skill tool still loads them; auto-invocable to replace `grill`
- `skills/teach/` — checking-for-understanding portion adapted into abbestack's `teach` skill (the exercise-scaffold workspace was not vendored)

---

Both projects are MIT licensed. Full license text: see `LICENSE`, which is
the same MIT terms. Neither author endorses this fork.
