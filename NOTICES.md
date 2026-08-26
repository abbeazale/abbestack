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
- `skills/how/` — SKILL.md adapted: critic step re-pointed at `scripts/panel.sh`; explorer/synthesis steps and `references/` vendored substantially unmodified
- `skills/why/` — SKILL.md adapted: evidence sources cut to git history, Notion MCP, and GitHub issues; citation discipline retained verbatim; unused source playbooks removed
- `skills/teach/` — adapted from pstack's `teach`, grafted with comprehension-checking from mattpocock/skills `productivity/teach`
- `skills/interrogate/` — SKILL.md adapted: reviewer spawn re-pointed at `scripts/panel.sh` families with the two-family honesty rule; `references/` vendored substantially unmodified
- `skills/blast-radius/` — vendored substantially unmodified
- `skills/arena/` — SKILL.md adapted: runner and cross-judge model slugs re-pointed at panel families; references to non-vendored principle skills removed
- `skills/figure-it-out/` — SKILL.md adapted: dangling pstack playbooks and non-vendored principle leaves removed or re-pointed at vendored skills (`arena`, `show-me-your-work`, `principle-fix-root-causes`, `principle-prove-it-works`, `principle-laziness-protocol`, `principle-sequence-verifiable-units`); debugging trigger added

## mattpocock/skills — Copyright (c) 2026 Matt Pocock

<https://github.com/mattpocock/skills>

Adapted here:
- `skills/writing-for-agents/` — vendored substantially unmodified
- `skills/grilling/` — vendored from `productivity/grilling`; `disable-model-invocation` set so the interview runs through `grill-with-docs`
- `skills/domain-modeling/` — vendored substantially unmodified, including `CONTEXT-FORMAT.md` and `ADR-FORMAT.md`
- `skills/grill-with-docs/` — adapted from the one-line upstream wrapper: body names the two sibling skills so a harness without Claude Code's Skill tool still loads them; auto-invocable to replace `grill`
- `skills/teach/` — checking-for-understanding portion adapted into abbestack's `teach` skill (the exercise-scaffold workspace was not vendored)

---

Both projects are MIT licensed. Full license text: see `LICENSE`, which is
the same MIT terms. Neither author endorses this fork.
