import "./styles.css";
import { scenes } from "./content/scenes.js";
import { deriveSceneView } from "./deriveSceneView.js";
import { createInitialState } from "./state/createInitialState.js";

const scene = scenes.qiongsang_chongmang_intro;
const state = createInitialState();
const app = document.querySelector("#app");

function chooseAction(actionId) {
  state.run.selectedActionIds = [...state.run.selectedActionIds, actionId];
  render();
}

function setEastSeaKnowledge(isKnown) {
  state.metaKnowledge.facts.chongmang_dies_in_east_sea = isKnown;
  state.run.selectedActionIds = [];
  render();
}

function render() {
  const view = deriveSceneView(scene, state);

  app.innerHTML = `
    <section class="shell">
      <header class="topbar">
        <div>
          <p class="eyebrow">Phase 0 Runtime Skeleton</p>
          <h1>大荒轮回录 2.0</h1>
        </div>
        <label class="knowledge-toggle">
          <input
            type="checkbox"
            data-knowledge-toggle
            ${state.metaKnowledge.facts.chongmang_dies_in_east_sea ? "checked" : ""}
          />
          <span>已知：重芒陨落于东海</span>
        </label>
      </header>

      <section class="scene" aria-label="测试场景">
        <p class="location">${view.location}</p>
        <div class="dialogue">
          <p class="speaker">${view.speaker}</p>
          <p class="line">“${view.line}”</p>
        </div>

        <div class="actions" aria-label="可选行动">
          ${view.actions
            .map(
              (action) => `
                <button type="button" data-action-id="${action.id}">
                  ${action.label}
                </button>
              `
            )
            .join("")}
        </div>

        <div class="responses" aria-live="polite">
          ${view.selectedResponses.map((response) => `<p>${response}</p>`).join("")}
        </div>
      </section>

      <details class="state-panel">
        <summary>State Snapshot</summary>
        <pre>${JSON.stringify(view.debugState, null, 2)}</pre>
      </details>
    </section>
  `;

  app.querySelector("[data-knowledge-toggle]").addEventListener("change", (event) => {
    setEastSeaKnowledge(event.target.checked);
  });

  app.querySelectorAll("[data-action-id]").forEach((button) => {
    button.addEventListener("click", () => chooseAction(button.dataset.actionId));
  });
}

render();
