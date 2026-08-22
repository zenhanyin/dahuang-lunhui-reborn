export function createInitialState() {
  return {
    run: {
      currentLife: 2,
      selectedActionIds: []
    },
    metaKnowledge: {
      facts: {
        chongmang_dies_in_east_sea: false
      },
      clues: {},
      hypotheses: {}
    },
    world: {
      timeline: "phase_0_test",
      characters: {
        chongmang: {
          status: "alive",
          location: "qiongsang"
        }
      }
    }
  };
}
