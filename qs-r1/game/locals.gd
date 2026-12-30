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
	spent.clear()
	completed.clear()
	quiet=0.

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
		if entry.has("group") or shown.has(entry.id):continue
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

# A two-person exchange is one encounter. Only the first line can start it.
var spent={}
var completed={}
var quiet:=0.
var homeward:=false
var blocked:=false

func prepare(s,dt):
	homeward=s.crossing.returned
	blocked=not s.hidden or s.crossing.scene!="" or s.crossing.cue!="" or s.crossing.thought>0. or s.crossing.greeting>0. or s.transfer>0 or s.airborne or s.actor.position.y>.35
	quiet=maxf(0.,quiet-dt)
	if blocked:quiet=maxf(quiet,.85)

func stamp(group):
	return group+("_back" if homeward else "_out")

func consume(e):
	if not e.has("group"):return
	spent[stamp(e.group)]=true
	quiet=1.5

func in_sight(i,cam):
	if not bodies[i].is_visible_in_tree():return false
	if cam==null:return true
	var size=cam.get_viewport().get_visible_rect().size
	var head=cam.unproject_position(bodies[i].global_position+Vector3.UP*1.93)/size
	var chest=cam.unproject_position(bodies[i].global_position+Vector3.UP*1.16)/size
	return head.x>.032 and head.x<.968 and head.y>.11 and chest.y<.95

func neighbor(p,cam):
	if blocked or quiet>0:return -1
	for i in bodies.size():
		var e=Book.PEOPLE[i]
		if not e.has("group") or e.cue.has("second"):continue
		var group=e.group
		if group=="oven" and not homeward:continue
		if spent.has(stamp(group)) or completed.has(group):continue
		var at=bodies[i].position
		if p.distance_squared_to(at)>e.cue.radius*e.cue.radius:continue
		if group=="well" and p.x< -1.:continue
		if group=="bird" and p.z> -1.6:continue
		if not in_sight(i,cam):continue
		if e.cue.has("pair") and not in_sight(i+1,cam):continue
		return i
	return -1

# A passing remark can turn two neighbors toward each other. Only active
# participants turn. E takes the speaker's pose back immediately.
func glance(talk,v,dt):
	var active=""
	if talk.street_voice(v):active=talk.entry(v,talk.speaker).group
	for i in bodies.size():
		var e=Book.PEOPLE[i]
		if e.get("group","") not in ["bird","oven"] or i+v.pair.size()==talk.talker:continue
		var angle=e.yaw
		var n=bodies[i]
		if active==e.group:
			var other=bodies[i+(-1 if e.cue.has("second") else 1)]
			var d=other.position-n.position
			angle=lerp_angle(e.yaw,atan2(d.x,d.z),.83)
		if absf(angle_difference(n.rotation.y,angle))>.002:
			n.rotation.y=lerp_angle(n.rotation.y,angle,1.-exp(-5.4*dt))
