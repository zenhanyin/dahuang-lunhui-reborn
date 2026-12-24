extends RefCounted
const Book=preload("res://visits.gd")
var bodies=[]
# A cue is consumed for this visit as soon as it starts or the player interrupts.
var shown={}
var away={}
const EXIT_PAD=1.0
const AWAY_SECONDS=.6
var focus:=-1
var waiting:=0.

func build(parent,shapes,material):
	for entry in Book.PEOPLE:
		var a=MeshInstance3D.new()
		a.name=entry.id
		a.mesh=shapes["Scale"+str(entry.slot%4)]
		a.material_override=material
		parent.add_child(a)
		a.rotation.y=entry.yaw
		bodies.append(a)

func replaces(slot):
	return Book.PEOPLE.any(func(e):return e.slot==slot)

func layout(mode,positions,group_test):
	for i in bodies.size():
		var a=bodies[i]
		var e=Book.PEOPLE[i]
		a.visible=mode==1
		var pos=Vector2(17.34,3.34) if group_test and i==0 else e.at
		a.position=Vector3(pos.x,.025,pos.y)
		a.rotation.y=e.yaw
		a.reset_physics_interpolation()
		if a.visible:positions.append(pos)

func clear_pending():
	focus=-1
	waiting=0.

func reset():
	clear_pending()
	shown.clear()
	away.clear()

# Only a real departure can re-arm a missed cue. A map cut counts as departure;
# local camera/preset changes and starting or closing a dialogue do not.
func update_departures(player,dt,heard,other_map=false):
	for i in bodies.size():
		var book=Book.PEOPLE[i]
		var cue=book.cue
		if cue.get("on_miss","once")!="revisit" or not shown.has(book.id) or heard.has(cue.topic):
			away.erase(book.id)
			continue
		if not other_map and player.distance_to(bodies[i].position)<cue.radius+EXIT_PAD:
			away.erase(book.id)
			continue
		away[book.id]=away.get(book.id,0.)+dt
		if other_map or away[book.id]+.000001>=AWAY_SECONDS:
			shown.erase(book.id)
			away.erase(book.id)

func poll(player,dt):
	var best=-1
	var distance=INF
	for i in bodies.size():
		var entry=Book.PEOPLE[i]
		if shown.has(entry.id):continue
		var d=player.distance_to(bodies[i].position)
		if d<distance and d<=entry.cue.radius:
			best=i
			distance=d
	if focus!=best:
		focus=best
		waiting=0.
	if best<0:return -1
	waiting+=dt
	if waiting<.35:return -1
	return best

