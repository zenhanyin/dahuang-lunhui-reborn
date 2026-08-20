# 《大荒轮回录 2.0》Vertical Slice Spec

## Status

Phase 1 draft. This document captures the intended product direction and first vertical slice scope. It is not a runtime implementation plan.

## Product Positioning

《大荒轮回录 2.0》 is a narrative-first **causal mystery + reincarnation intervention** game.

The player is not primarily optimizing combat, stats, or map completion. The main emotional and intellectual drive is to experience events, notice what was missed, carry knowledge across reincarnations, and use that knowledge to alter earlier choices.

## Core Experience Loop

```text
Unknown
-> Curiosity
-> Experience
-> Regret
-> Reincarnation
-> Retained knowledge
-> Use retained knowledge to intervene in the past
-> Historical deviation
-> New unknowns
```

The first vertical slice should validate whether the player naturally forms the question:

> If I had done something differently back then, what would have happened?

## Technical Direction

The current technical direction is tentatively **Web**.

For this phase:

- Do not implement runtime systems.
- Do not build a complex architecture.
- Do not migrate the old `dahuang-lunhui` runtime.
- Do not refactor from the old project as a foundation.

The old `dahuang-lunhui` may be referenced only for prototype learnings, worldbuilding, and story content.

## Vertical Slice Focus

The first vertical slice centers on **重芒之死**.

The goal is not content volume. The goal is to prove the reincarnation-intervention hook through one compact narrative arc.

## First Life Flow

1. 穷桑初见。
2. The player meets 重芒.
3. The player searches for materials for the great ritual and explores 穷桑.
4. The player enters a three-layer narrative exploration ruin.
5. The player discovers an unknown fragment.
6. The fragment actively flies toward the player and loses its glow.
7. The player tells 重芒 what happened.
8. 重芒 realizes the situation is serious and goes to find 少昊.
9. After this, the player gradually becomes unable to meet 重芒.
10. One year later, the player learns that 重芒 died at the East Sea ruin.
11. The first life ends.

## Second Life Flow

1. The player returns to the original 穷桑.
2. The player again meets 重芒, who has already died once from the player's perspective.
3. The player retains knowledge from the first life.
4. Because the player's knowledge has changed, new investigation, dialogue, and action possibilities become available for the first time.

## Validation Goal

The most important validation target for this vertical slice:

- After the first life ends, the player should actively want to replay or continue into the second life to test alternate choices.
- The desired impulse is: **"If I had handled that differently, could 重芒's fate change?"**

Secondary validation questions:

- Does the player understand that knowledge, not character power, is the main retained resource?
- Does 重芒's disappearance and later death create curiosity rather than simple confusion?
- Does the second-life return to 穷桑 feel meaningfully different despite reusing the same starting place?

## Explicit Non-Goals

Do not build or design toward these in the current phase:

- Combat.
- Tactical battle systems.
- Full RPG free-roam movement.
- Complex numerical progression.
- Open world structure.
- The complete 大荒 world.
- AI or LLM integration.

## State Concepts To Preserve

These concepts should remain visible in future design and architecture discussions, but should not be over-engineered during Phase 1.

### Run State

The events, choices, discoveries, flags, and local consequences that exist within the current life.

Example direction:

- What the player did in this life.
- Which conversations happened in this life.
- Whether the fragment event has occurred in this life.

### Meta / Knowledge State

The player's retained cognition across reincarnations.

Example direction:

- The player knows 重芒 previously died at the East Sea ruin.
- The player remembers the fragment losing its glow.
- The player has learned that telling 重芒 may lead him to seek 少昊.

### World State

The objective state of characters, history, and the current timeline.

Example direction:

- Whether 重芒 is currently alive in this timeline.
- Whether 少昊 has been informed.
- Whether the East Sea ruin incident has happened yet.

## Open Questions / Risks

1. **What exactly is the "three-layer narrative exploration ruin"?**
   The phrase is directionally clear, but the interaction model is not yet defined. It may mean spatial layers, memory layers, text-investigation layers, or layered narrative evidence.

2. **What are the player's possible first-life choices before 重芒's death?**
   If the first life is too linear, the later regret may feel imposed. If it branches too much, the scope may expand beyond a vertical slice.

3. **What knowledge is retained mechanically versus only remembered by the player?**
   The design distinguishes Meta / Knowledge State, but the future UX needs to decide what is explicitly tracked, surfaced, or left implicit.

4. **How much should the second life reveal immediately?**
   The second life needs to feel different because of retained cognition, but should not collapse the mystery too quickly.

5. **How should old-world content be referenced without inheriting old runtime assumptions?**
   The old project is useful as story/world reference, but migration boundaries should remain explicit to prevent accidental architecture carryover.

6. **What is the minimum interactive form needed to validate the hook?**
   The project currently targets Web, but Phase 1 intentionally avoids runtime work. The next phase should decide whether validation requires text interaction, node-based scenes, scripted exploration, or another lightweight form.
