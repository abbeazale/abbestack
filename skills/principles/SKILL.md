---
name: principles
description: Routing index for the ten curated engineering principle leaves. Use when deciding which principle applies to the work at hand.
---

# Principles

Ten curated principle leaves. Each row is the trigger line from that leaf's
own `description:`; follow the link to load the full skill.

| Leaf | Apply when |
|---|---|
| [principle-fix-root-causes](../principle-fix-root-causes/SKILL.md) | Debugging. Trace each symptom to its root cause and fix it there. |
| [principle-prove-it-works](../principle-prove-it-works/SKILL.md) | After completing a task, before declaring done. Verify against the real artifact. |
| [principle-laziness-protocol](../principle-laziness-protocol/SKILL.md) | Refactoring or evaluating diff size. Bias toward deletion and the smallest change. |
| [principle-type-system-discipline](../principle-type-system-discipline/SKILL.md) | Designing types or signatures. Make illegal states unrepresentable. |
| [principle-guard-the-context-window](../principle-guard-the-context-window/SKILL.md) | Context filling up: large outputs, long files, fan-out planning. Route bulk to subagents. |
| [principle-model-the-domain](../principle-model-the-domain/SKILL.md) | Writing stateful or heavily branched logic. Encode the domain in a structure. |
| [principle-minimize-reader-load](../principle-minimize-reader-load/SKILL.md) | Reviewing code that is hard to trace. Collapse wrappers, shrink mutable scope. |
| [principle-build-the-lever](../principle-build-the-lever/SKILL.md) | Any non-trivial work. Build the tool that does it or proves it instead of working by hand. |
| [principle-sequence-verifiable-units](../principle-sequence-verifiable-units/SKILL.md) | Multi-step work. Break into units that each end in a verifiable state. |
| [principle-boundary-discipline](../principle-boundary-discipline/SKILL.md) | Wiring validation, error handling, adapters. Concentrate guards at system boundaries. |

## Deliberately absent

pstack's `never-block-on-the-human` is **not** vendored here. It assumes an
unattended agent loop where blocking on the human is always wrong. abbestack
runs attended sessions where the approval gate is a feature, not friction.
See `notes/vault/projects/agent-setup/2026-08-25-abbestack-design.md` for the
full reasoning.
