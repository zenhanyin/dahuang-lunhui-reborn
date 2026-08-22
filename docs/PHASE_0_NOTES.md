# Phase 0 Notes

Phase 0 only validates this data flow:

```text
Content -> State -> Condition -> Available Action -> Player Choice -> State Change -> Presentation
```

The demo scene is intentionally tiny. It proves that the same scene content can produce a different action list when `Meta / Knowledge State` changes.

## File Responsibilities

- `src/content/scenes.js`: Scene content, action text, and action condition references.
- `src/state/createInitialState.js`: Minimal Run State, Meta / Knowledge State, and World State.
- `src/conditions.js`: Condition evaluation for action availability.
- `src/deriveSceneView.js`: Converts content plus state into the view model that Presentation can display.
- `src/app.js`: Wires state, derived view state, player choices, and rendering together.
- `src/styles.css`: Temporary Phase 0 presentation styles.
- `index.html`: Vite entry HTML.

## Current Test

The scene always shows:

- 我知道了
- 要准备什么？

When `metaKnowledge.facts.chongmang_dies_in_east_sea` is `true`, it also shows:

- 东海最近发生什么了吗？

This demonstrates:

> Same Content + different Knowledge State -> different Available Action.
