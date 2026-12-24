extends RefCounted
# id, duration, fish destination, pot destination, fish yaw, pot yaw (degrees).
# Null yaw follows the direction of travel. Destinations are local to this sketch.
const STEPS=[
 ["sort",.92,"fish","pot",-90,0],
 ["look",1.3,"fish","pot",74,-86],
 ["take",1.3,"fish","pot",74,90],
 ["turn",.85,"fish","pot",74,-90],
 ["depart",.8,"fish","pot_lane",74,null],
 ["cross",3.5,"fish","mid",74,-90],
 ["meet",1.65,"fish_wait","pot_wait",90,-90],
 ["offer",1.3,"fish_wait","pot_wait",90,-90],
 ["accept",.95,"fish_wait","pot_wait",90,-90],
 ["part",.85,"fish_wait","pot_wait",-90,90],
 ["carry",1.4,"shade","returning",null,90],
 ["set_down",1.25,"shade","closer",-90,90],
 ["home",2.0,"fish","pot_lane",null,90],
 ["settle",1.1,"fish","pot",-90,90],
 ["done",0.,"fish","pot",-90,90]
]
const LABELS={
 "sort":"理筐","look":"相望","take":"取盆","turn":"取盆","depart":"送盆","cross":"送盆",
 "meet":"迎上前","offer":"递盆","accept":"接盆","part":"转身","carry":"移到背阴处",
 "set_down":"放盆","home":"归摊","settle":"归摊","done":"借盆已毕"
}
