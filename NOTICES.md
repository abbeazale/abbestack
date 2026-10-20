# Notices

abbestack vendors and adapts work from three MIT-licensed projects.

## pstack — Copyright (c) 2026 Lauren Tan

<https://github.com/cursor/plugins/tree/main/pstack>

Adapted here:
- `skills/principles/` — routing index, written for this repo
- `skills/principle-fix-root-causes/` — vendored substantially unmodified; synced to upstream `e5136d8` on 2026-10-20
- `skills/principle-prove-it-works/` — vendored substantially unmodified
- `skills/principle-laziness-protocol/` — vendored substantially unmodified
- `skills/principle-type-system-discipline/` — vendored substantially unmodified
- `skills/principle-guard-the-context-window/` — vendored substantially unmodified
- `skills/principle-model-the-domain/` — vendored substantially unmodified
- `skills/principle-minimize-reader-load/` — vendored substantially unmodified
- `skills/principle-build-the-lever/` — vendored substantially unmodified; the link to the non-vendored `principle-encode-lessons-in-structure` leaf removed
- `skills/principle-sequence-verifiable-units/` — vendored substantially unmodified
- `skills/principle-boundary-discipline/` — vendored substantially unmodified
- `skills/unslop/` — vendored substantially unmodified
- `skills/principle-subtract-before-you-add/` — vendored unmodified
- `skills/technical-writing/` — vendored substantially unmodified; repo-specific voice notes re-pointed at `writing-for-agents` and the project's own formatter, and the `unslop` precedence rule made explicit
- `skills/how/` — SKILL.md adapted: explorers spawn on the explore role in `skills/orchestrate/references/model-roster.md` (T3 Code `delegate_task` first); the explanation is written by the lead thread, not an explainer subagent; critics run on the roster review role, with `scripts/panel.sh` as the fallback and the two-family honesty rule; `references/` vendored substantially unmodified. Upstream has since removed Critique mode; abbestack keeps it
- `skills/why/` — SKILL.md adapted: evidence sources cut to git history, Notion MCP, and GitHub issues; citation discipline retained verbatim; unused source playbooks removed; investigators spawn on the model roster explore role, and the lead thread writes the synthesis instead of a synthesizer subagent
- `skills/show-me-your-work/` — SKILL.md adapted: the helper re-pointed at abbestack's `scripts/log.sh` and `scripts/log.ps1`, the template at `templates/`, the transcript audit at Claude Code's `~/.claude/projects/` paths, the multi-run `start` row and append-only audit synced from upstream `12d587d` (delegated child tasks named as runs), and an opt-in cross-model review of the trail added on the model roster review role, with `scripts/panel.sh` as the fallback
- `skills/teach/` — adapted from pstack's `teach`, grafted with comprehension-checking from mattpocock/skills `productivity/teach`
- `skills/interrogate/` — SKILL.md adapted: reviewers run on the model roster review role (T3 Code `delegate_task` first, `scripts/panel.sh` as the fallback) with the two-family honesty rule; `references/` vendored substantially unmodified
- `skills/blast-radius/` — vendored substantially unmodified
- `skills/typescript-best-practices/` — vendored substantially unmodified; principle references re-pointed at abbestack's `principle-type-system-discipline` and `principle-boundary-discipline`; the type-guard brand (`0317eb8`), schema-first zod example (`23e4138`), and "Schemas before guards" row synced on 2026-10-20; upstream's `disable-model-invocation` and `paths` not taken, so the skill still loads on any `.ts` edit
- `skills/figure-it-out/` — SKILL.md adapted: dangling pstack playbooks and non-vendored principle leaves removed or re-pointed at vendored skills (`show-me-your-work`, `principle-fix-root-causes`, `principle-prove-it-works`, `principle-laziness-protocol`, `principle-sequence-verifiable-units`); the retired `arena` reference re-pointed at `interrogate`; debugging trigger added

## shadcn/improve — MIT, Copyright (c) shadcn

<https://github.com/shadcn/improve>

Adapted here:
- `skills/improve/` — merged with mattpocock/skills `engineering/improve-codebase-architecture`. From this source: the nine audit categories, the read-only and secret-handling hard rules, the effort-level table, the vet-before-presenting pass, the self-contained plan template, and the `branch` / `next` / `plan` / `review-plan` / `execute` / `reconcile` / `--issues` variants. Adapted: plans route to a Notion subpage or gitignored `.scratch/plans/` instead of a committed `plans/`; `execute` defers to `orchestrate` for lane selection, worktree discipline, and the no-co-author rule; findings are logged to `decisions.tsv`; the `branch` variant defers to `spec-review` for spec fidelity

## mattpocock/skills — Copyright (c) 2026 Matt Pocock

<https://github.com/mattpocock/skills>

Adapted here:
- `skills/writing-for-agents/` — vendored substantially unmodified, including `SKILL-MECHANICS.md` (added 2026-10-19; the first vendoring linked to it but left it out); the `agents/openai.yaml` runner config was not vendored
- `skills/grilling/` — vendored from `productivity/grilling`; `disable-model-invocation` set so the interview runs through `grill-with-docs`; the "yes accepts the recommendation" rule synced from upstream `95249b0` on 2026-10-20
- `skills/domain-modeling/` — vendored substantially unmodified, including `CONTEXT-FORMAT.md` and `ADR-FORMAT.md`
- `skills/codebase-design/` — vendored substantially unmodified, including `DEEPENING.md` and `DESIGN-IT-TWICE.md`; the `agents/openai.yaml` runner config was not vendored
- `skills/improve/` — merged with shadcn/improve. From `engineering/improve-codebase-architecture`: the HTML report format (`references/html-report.md`, from `HTML-REPORT.md`), the churn-weighted scoping rule, the deep-module and deletion-test lens grafted onto the tech-debt audit category, and the optional `grilling` plus `domain-modeling` deep-dive. Adapted: the report generalized from architecture-only to all nine categories with a findings table and a separate direction section
- `skills/to-spec/` — adapted from `engineering/to-spec`: the test-seams step and spec template retained; the issue-tracker publish and `ready-for-agent` label replaced with Notion, GitHub issues, or `docs/plan.md`; the no-interview rule re-pointed at `grill-with-docs` as the prerequisite; open-questions section and ADR handoff to `domain-modeling` added
- `skills/spec-review/` — adapted from `engineering/code-review`: renamed so it does not shadow Claude Code's built-in `/code-review`; the `docs/agents/issue-tracker.md` dependency replaced with this workspace's spec sources (GitHub issues, Notion, `docs/plan.md`, `decisions.tsv`); standards sources re-pointed at `AGENTS.md`, ADRs, and `typescript-best-practices`; Fowler smell baseline and two-axis separation retained; both sub-agents run on the model roster review role
- `skills/grill-with-docs/` — adapted from the one-line upstream wrapper: body names the two sibling skills so a harness without Claude Code's Skill tool still loads them; auto-invocable to replace `grill`
- `skills/teach/` — checking-for-understanding portion adapted into abbestack's `teach` skill (the exercise-scaffold workspace was not vendored)

---

All three projects are MIT licensed. Full license text: see `LICENSE`, which is
the same MIT terms. None of the authors endorse this fork.
