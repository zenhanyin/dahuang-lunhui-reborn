# 《大荒轮回录 2.0》Vertical Slice Spec

## Status

Phase 0 / Phase 1 draft. This document captures the intended product direction, first vertical slice scope, and the first minimal runtime validation target.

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

The current technical direction is **Web**.

Phase 0 uses:

- Vite.
- Native JavaScript.
- HTML/CSS.

For the current phase:

- Do not use React.
- Do not use Phaser.
- Do not introduce a complex state management library.
- Do not build a complex architecture.
- Do not migrate the old `dahuang-lunhui` runtime.
- Do not migrate old UI code.
- Do not migrate old state structures.
- Do not migrate old event logic.
- Do not refactor from the old project as a foundation.

The old `dahuang-lunhui` may be referenced only as **Content / Lore / Art Reference**.

## Phase 0 Minimal Runtime Skeleton

Phase 0 exists only to validate this data flow:

```text
Content
-> State
-> Condition
-> Available Action
-> Player Choice
-> State Change
-> Presentation
```

The runtime skeleton should prove that the same content can expose different available actions when the player's retained knowledge is different.

Phase 0 test scene:

- Speaker: 重芒
- Line: "大祭快开始了。"
- Default actions:
  - 我知道了
  - 要准备什么？
- Knowledge-based action:
  - 东海最近发生什么了吗？

The knowledge-based action is available only when `Meta / Knowledge State` contains:

```text
chongmang_dies_in_east_sea = true
```

Phase 0 boundaries:

- Dialogue content and condition data must not be hard-coded into UI rendering.
- Presentation only displays the current derived view state.
- Do not build Manager / Service / Event System layers ahead of need.
- Do not implement formal story content.
- Do not implement reincarnation flow.
- Do not implement saves.
- Do not implement mazes.
- Do not implement final scene UI.
- Do not connect AI or LLM.
- Do not migrate old project code.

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

First-life structure decision:

- The first life may allow free exploration and local choices.
- In the current vertical slice, **重芒 eventually goes to the East Sea and is believed to have died there** remains a strong convergence point.
- The goal of the first life is to create the desire to change history.
- The goal of the first life is not to let the player immediately rewrite history.

## Second Life Flow

1. The player returns to the original 穷桑.
2. The player again meets 重芒, who has already died once from the player's perspective.
3. The player retains knowledge from the first life.
4. Because the player's knowledge has changed, new investigation, dialogue, and action possibilities become available for the first time.

Second-life opening decision:

- Do not proactively explain the reincarnation mechanism.
- Do not show large system tutorials or explanation popups.
- Reproduce the first-life 穷桑 opening as much as possible.
- Let the player feel "I know more now" through newly available Knowledge-based Actions.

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

Cross-run knowledge is divided into three categories:

- **Fact**: Objective facts confirmed and recorded by the system.
- **Clue**: Things the player directly saw or heard, recorded by the system without automatic interpretation.
- **Hypothesis**: Player-made reasoning. The system does not automatically derive these conclusions for the player.

Core principle:

> The system remembers what the player saw. The player understands what it means.

### World State

The objective state of characters, history, and the current timeline.

Example direction:

- Whether 重芒 is currently alive in this timeline.
- Whether 少昊 has been informed.
- Whether the East Sea ruin incident has happened yet.

## Open Questions / Risks

1. **How should "scene-style narrative exploration" feel moment to moment?**
   The three-layer ruin is currently defined as scene-style narrative exploration, not an RPG tilemap. It should not assume free walking, collision, or pathfinding, but its exact interaction grammar still needs definition.

2. **What are the player's meaningful local choices before the first-life convergence point?**
   The first life now has a strong convergence on 重芒 going to the East Sea and being believed dead. The remaining design challenge is making local choices feel meaningful without promising immediate history rewriting.

3. **How should Fact / Clue / Hypothesis appear in UX?**
   The categories are defined, but the future interface still needs to decide what is explicitly listed, what is searchable, and what remains in the player's own notes or memory.

4. **How much should the second life reveal through Knowledge-based Actions?**
   The second life should avoid system explanation and tutorial popups, but still needs enough changed affordances for the player to feel the power of retained knowledge.

5. **How should Content / Lore / Art Reference from the old project be reviewed and imported later?**
   The migration boundary is clear for runtime/UI/state/event logic, but future content intake may still need a review process to avoid inheriting old structural assumptions.
