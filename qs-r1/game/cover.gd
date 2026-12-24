extends RefCounted
# The paired depth fields are baked from the placed broad meshes, not collision.
# The 9/12 m lenses share the same orthographic rays. Re-bake after kit/angle edits.
const PATH="res://cover.bin"
const DENSITY=12
const ORIGIN=Vector2(-18.,-36.)
const SIZE=Vector2i(672,768)
const BROAD=["Roof0","Roof1","Roof2","Frame","Gable","HearthEave","HearthValance","Counter","Door","Shutter","DryLoft","WallCap","Lean","ShadeClay","ShadeSea","canopy","crown","Grove","Tree0","Tree1","Tree2","Tree3","Ancestor","ShadeWing","Wash"]
const SAMPLES=[Vector2(0,1.54),Vector2(-.19,1.22),Vector2(.19,1.22),Vector2(0,.96),Vector2(-.14,.55),Vector2(.14,.55),Vector2(0,.15)]
var pages:Array=[]
var slope:=0.
var previous=Vector3.INF
var page:=-1
var covered:=false
var strength:=0.
var last=Vector4.ZERO
var uploaded:=0
var sampled:=0
var dwell:=0
var companion:=Vector4.ZERO
var grounded:=false
var blocked_sole:=false
var contact_ticks:=0
var contact:=Vector4.ZERO

# Wash is a composite. Cloth spans up to +/-1.49 m. Posts and rail
# use the outer endpoints, at least 1.58 m from its centre.
const CLOTH_EDGE=1.52

func setup(camera):
	slope=camera.basis.z.z/camera.basis.z.y
	if not FileAccess.file_exists(PATH):return
	var f=FileAccess.open(PATH,FileAccess.READ)
	var header=f.get_var()
	assert(header==[DENSITY,ORIGIN,SIZE,slope])
	for i in 4:
		pages.append(f.get_buffer(f.get_32()).decompress(SIZE.x*SIZE.y,FileAccess.COMPRESSION_DEFLATE))

func hit(bytes:PackedByteArray,x:int,z:int,y:float)->bool:
	return x>=0 and z>=0 and x<SIZE.x and z<SIZE.y and bytes[z*SIZE.x+x]>(y+.21)*16.

func test(p:Vector3,side:int)->bool:
	var bytes:PackedByteArray=pages[side]
	var lean=slope if side%2==0 else -slope
	var score:=0
	for offset in SAMPLES:
		var y:float=p.y+offset.y
		var x=floori((p.x+offset.x-ORIGIN.x)*DENSITY)
		var z=floori((p.z-lean*y-ORIGIN.y)*DENSITY)
		if hit(bytes,x,z,y):
			score+=1
	return score>=(2 if covered and page==side else 3)

# A broad surface must cover both the sole and ankle in the same column.
# These probes follow the stance, never the animation of an individual boot.
func foot_obscured(p:Vector3,side:int)->bool:
	var bytes:PackedByteArray=pages[side]
	var lean=slope if side%2==0 else -slope
	var sole=floori((p.z-lean*p.y-ORIGIN.y)*DENSITY)
	var ankle=floori((p.z-lean*(p.y+.14)-ORIGIN.y)*DENSITY)
	var center=(p.x-ORIGIN.x)*DENSITY
	for i in range(-1,2):
		var x=floori(center+i*.14*DENSITY)
		if hit(bytes,x,sole,p.y) and hit(bytes,x,ankle,p.y+.14):return true
	return false

func update(s):
	var side:int=(2 if s.woods else 0)+s.view
	var p:Vector3=s.actor.position
	var active:bool=not pages.is_empty() and s.view<2 and s.cam.size<30. and s.vendors.close==0
	var reset:bool=not active or page!=side
	if reset:
		previous=Vector3.INF
		strength=0.
		covered=false
		dwell=0
		grounded=false
		blocked_sole=false
		contact_ticks=0
		page=side if active else -1
	var on_floor:bool=active and not s.airborne
	var changed:bool=active and (p!=previous or grounded!=on_floor)
	if changed:
		previous=p
		grounded=on_floor
		covered=test(p,side)
		blocked_sole=grounded and foot_obscured(p,side)
		sampled+=1
	# Require sustained contact. Fade at takeoff using the last ground point,
	# and drop the old anchor immediately on a camera or map switch.
	contact_ticks=mini(6,contact_ticks+1) if blocked_sole else 0
	var weight_at_floor=move_toward(contact.w,1. if contact_ticks==6 else 0.,.10 if on_floor else .17)
	var floor_focus:=Vector4.ZERO
	if weight_at_floor>0. and not reset:
		floor_focus=Vector4(p.x,p.y,p.z,weight_at_floor) if grounded else Vector4(contact.x,contact.y,contact.z,weight_at_floor)
	if contact!=floor_focus:
		contact=floor_focus
		s.shades[2].set_shader_parameter("footing",contact)
		s.vendors.awning.set_shader_parameter("footing",contact)
		uploaded+=2
	# 60 Hz, ramp across several physics ticks instead of popping at silhouette edges.
	dwell=mini(3,dwell+1) if covered else 0
	strength=move_toward(strength,1. if dwell==3 else 0.,.125 if covered else .087)
	var focus=Vector4(p.x,p.y,p.z,strength) if strength>0. else Vector4.ZERO
	if last!=focus:
		last=focus
		s.shades[2].set_shader_parameter("subject",focus)
		s.vendors.awning.set_shader_parameter("subject",focus)
		uploaded+=2
	# Only the designated shoulder under the actor-study canopy may be revealed.
	var npc:=Vector4.ZERO
	if active and not s.woods and s.view==0 and s.study.mode==0 and s.study.spot==s.study.SHADE:
		var q:Vector3=s.study.spot
		var weight=1.-smoothstep(2.7,4.,p.distance_to(q))
		if weight>0.:npc=Vector4(q.x,q.y,q.z,weight)
	if companion!=npc:
		companion=npc
		s.vendors.awning.set_shader_parameter("companion",npc)
		uploaded+=1
