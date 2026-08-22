import { isConditionMet } from "./conditions.js";

export function deriveSceneView(scene, state) {
  return {
    location: scene.location,
    speaker: scene.speaker,
    line: scene.line,
    actions: scene.actions
      .filter((action) => isConditionMet(action.condition, state))
      .map((action) => ({
        id: action.id,
        label: action.label
      })),
    selectedResponses: state.run.selectedActionIds
      .map((actionId) => scene.actions.find((action) => action.id === actionId))
      .filter(Boolean)
      .map((action) => action.response),
    debugState: {
      run: state.run,
      metaKnowledge: state.metaKnowledge,
      world: state.world
    }
  };
}
