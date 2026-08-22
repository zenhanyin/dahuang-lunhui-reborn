const conditionChecks = {
  knows_chongmang_dies_in_east_sea(state) {
    return state.metaKnowledge.facts.chongmang_dies_in_east_sea === true;
  }
};

export function isConditionMet(conditionId, state) {
  if (!conditionId) {
    return true;
  }

  const check = conditionChecks[conditionId];
  return check ? check(state) : false;
}
