---
name: to-spec
description: "Turn the current conversation into a written spec: problem, user stories, implementation decisions, test seams, and what is out of scope. Use for /to-spec, 'write this up as a spec', 'turn this into a plan', or before handing multi-part work to delegates or a future session."
disable-model-invocation: true
---

# To spec

Take what this conversation already established and write it down as a spec. This is synthesis, not discovery.

## Before you start

The spec is only as good as the thinking behind it. If the design has not been stress-tested, stop and run `grill-with-docs` first, then come back. A spec written from an ungrilled conversation records assumptions as if they were decisions.

If the design has been grilled, do not re-interview the user. You already know the answers, and asking again burns their patience and your context.

## Where this sits

`to-spec` writes down *what* to build. It is one link in a chain, and each link hands the next its input:

| Skill | Question it answers |
|---|---|
| `grill-with-docs` | Is the thinking sound? Writes glossary terms and ADRs |
| **`to-spec`** | **What are we building, and how will we know it works?** |
| `figure-it-out` | In what order, with what rigor, and what proves each step? |
| `spec-review` | Did we build what the spec said? |

`figure-it-out` Phase A should read this spec instead of re-deriving the definition of done. The user stories are the predicate.

## Process

### 1. Ground in the code

Explore the repo for the current state if you have not already. Use the project's own vocabulary from `CONTEXT.md` throughout the spec, and respect any ADRs under `docs/adr/` that touch the area. A spec that invents new names for existing concepts creates a translation problem for whoever implements it.

### 2. Sketch the test seams

Decide where this feature gets tested before deciding how it gets built. This step is why the spec is worth writing.

- Prefer an existing seam to a new one.
- Use the highest seam that can still observe the behaviour. A test at the HTTP boundary survives a refactor that a test against an internal function does not.
- Fewer seams is better. One is ideal.
- If a new seam is needed, propose it at the highest point you can.

Show the user the seams and confirm they match expectations before writing the rest. This is the one place to stop and check.

### 3. Write the spec

Use the template below. Apply `technical-writing`: this is a reference document, so describe rather than instruct, and stay dry.

Write it to the project's system of record, in this order:

1. Notion, when the project already tracks work there.
2. A GitHub issue, when the project works through issues.
3. `docs/plan.md` in the project repo, or `docs/specs/<slug>.md` when `plan.md` is already occupied.

Say where you put it. Log a row to `decisions.tsv` naming the spec path, so the next session finds it.

<spec-template>

## Problem statement

The problem the user faces, from the user's perspective. Not the technical gap. The thing that is currently painful or impossible.

## Solution

The solution, from the user's perspective. What becomes possible or easy.

## User stories

A long, numbered list. Each in the form:

1. As an <actor>, I want <feature>, so that <benefit>.

Be extensive. Cover the unhappy paths, the empty states, and the permission boundaries, not just the demo path. This list is the definition of done, so a story you leave out is work that will not get built.

## Implementation decisions

What was decided and why. Include:

- The modules that will be built or modified
- The interfaces of those modules
- Technical clarifications from the user
- Architectural decisions, schema changes, API contracts
- Specific interactions

Do not include file paths or code snippets. They go stale faster than the spec does.

One exception: if a decision is more precise as code than as prose (a state machine, a reducer, a schema, a type shape), inline that shape and note where it came from. Trim to the decision, not a working demo.

Anything here that is hard to reverse, surprising without context, and a genuine trade-off belongs in an ADR as well. Write it via `domain-modeling`, and link it from here rather than repeating it.

## Testing decisions

- The seams from step 2, and why those.
- Which modules get tested.
- Prior art: similar tests already in this codebase, by path.
- What makes a good test here: external behaviour, not implementation details.

Tests stay local unless the user asks for them to be committed.

## Out of scope

What this spec deliberately does not cover, and where that work goes instead. An explicit exclusion is what lets `spec-review` call scope creep.

## Open questions

Anything still unresolved, with who or what resolves it. Empty is a valid answer. An invented answer is not.

</spec-template>

## Rules

- Every claim about the current codebase must be true at the current commit. Check it rather than recalling it.
- If you cannot write a user story for something, you do not understand it well enough to spec it. Go back to `grill-with-docs`.
- A spec that only describes the happy path is half a spec.
