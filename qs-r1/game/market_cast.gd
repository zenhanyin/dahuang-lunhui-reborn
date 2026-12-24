extends RefCounted
# In this trial the two available outfits are independent of occupation.
const PEOPLE=[
 {"id":"A","hair":"Braid","outfit":"River","mark":0},
 {"id":"B","hair":"Knot","outfit":"Sun","mark":0}
]
const JOBS={"fishmonger":{"stall":"catch","slot":0},"potter":{"stall":"clay","slot":2}}
const CAST={"fishmonger":0,"potter":1}
const STALLS={
 "catch":{"home":Vector2(14.56,2.08),"table":Vector2(13.97,2.08),"rest":Vector2(13.95,.85)},
 "clay":{"home":Vector2(24.25,1.62),"table":Vector2(24.86,1.62)}
}
const POINTS={
 "mid":Vector2(19.47,1.08),"returning":Vector2(19.12,1.08),"closer":Vector2(20.87,1.08),
 "fish_wait":Vector2(15.98,1.08),"pot_wait":Vector2(17.14,1.08),
 "pot_lane":Vector2(23.55,1.08),"shade":Vector2(14.56,.85)
}

const NAMES={"fishmonger":"鱼贩","potter":"陶商"}
