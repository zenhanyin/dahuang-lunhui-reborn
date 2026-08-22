# 大荒轮回录 2.0

`dahuang-lunhui-reborn` is the new project for **《大荒轮回录 2.0》**.

This repository is intentionally separate from the old `dahuang-lunhui` project. The old project may be used as a reference for prototype learnings, worldbuilding, and story material, but this project should not migrate the old runtime or be rebuilt directly on top of the old codebase.

## Current Phase

Phase 0 / Phase 1 is limited to project initialization, design documentation, and a minimal runtime data-flow skeleton.

- Technical direction: Web, tentative.
- Runtime implementation: minimal Vite skeleton only.
- Gameplay systems: not implemented.
- Current focus: define the first vertical slice around **重芒之死**.

## Run Phase 0 Demo

```bash
pnpm install
pnpm dev
```

`npm install && npm run dev` should also work in a normal Node.js environment.

The demo only verifies that the same content can expose different available actions when retained knowledge changes.

## Project Positioning

《大荒轮回录 2.0》 is a narrative-first game about **causal mystery solving** and **reincarnation intervention**.

Core experience loop:

> Unknown -> Curiosity -> Experience -> Regret -> Reincarnation -> Retained knowledge -> Intervene in the past with that knowledge -> Historical deviation -> New unknowns

## Repository Layout

```text
.
├── assets/  # Reserved for future visual/audio/data assets.
├── docs/    # Design documentation.
└── src/     # Reserved for future Web runtime work.
```

## Design Docs

- [Vertical Slice Spec: 重芒之死](docs/DAHUANG_2.0_VERTICAL_SLICE_SPEC.md)
- [Phase 0 Notes](docs/PHASE_0_NOTES.md)
