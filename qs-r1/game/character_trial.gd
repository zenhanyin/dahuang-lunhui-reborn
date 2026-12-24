extends RefCounted
# Slot 1 remains part of the original collision list. No new quest actors.
var skin=Node3D.new()
var mang=Node3D.new()
var elbow=Node3D.new()

var jewel:MeshInstance3D
var staff:MeshInstance3D
var mode:=0
var clear_view:=false
const AISLE=Vector3(14.57,.006,3.62)
const SHADE=Vector3(14.57,.006,-.18)
var spot=AISLE
var slot=-1
var tuck:=0.0
const JOINT=Vector3(.329,1.071,.026)

func part(parent,key,s,idx=0):
	var p=MeshInstance3D.new()
	p.name=key
	p.mesh=s.static_props[key]
	p.material_override=s.shades[idx]
	parent.add_child(p)
	return p

func setup(s):
	s.market.add_child(mang)
	mang.name="Chongmang"
	part(mang,"Mang",s)
	jewel=part(mang,"MangPendant",s)
	mang.add_child(elbow)
	elbow.position=JOINT
	part(elbow,"Grip",s).position=-JOINT
	staff=part(elbow,"Sunrod",s)
	staff.position=-JOINT
	build_group(s)
	build_variant(s)
	finish()

func finish():
	mode=0
	mang.show()
	mang.position=spot
	mang.rotation.y=.42
	mang.reset_physics_interpolation()

func turn_rod(angle):
	# Rotate about the shaft axis in the closed grip. Keep ferrule and grip fixed.
	var axis=Vector3(.456,0,.309)
	staff.rotation.y=angle
	staff.position=axis-JOINT-staff.basis*axis

func tick(dt,player,moving):
	var delta=player-spot
	var d=delta.length()
	tuck=move_toward(tuck,.58*(1.-smoothstep(.97,1.55,d)),dt*5.)
	var yaw=.42
	if d<2.45 and delta.x>-.1:
		yaw=clampf(atan2(delta.x,delta.z),-.35,1.33)
		# Open the passing side before a close encounter on the aisle.
		yaw=lerpf(yaw,clampf(1.05+delta.z*2.4,-.24,1.38),1.-smoothstep(.9,1.4,d))
	mang.rotation.y=lerp_angle(mang.rotation.y,yaw,1.-exp(-5.*dt))
	# Turn the forearm around the elbow, keeping grip, staff and ferrule together.
	elbow.rotation.y=move_toward(elbow.rotation.y,-.81*(1.-smoothstep(.86,1.92,d)),3.8*dt)

	# Seen from the north aisle: let the birds turn edge-on as the boy stops nearby.
	var near=(1.-smoothstep(1.15,1.48,d))*smoothstep(.16,.52,-delta.z)
	var twist=near*(-1.24-elbow.rotation.y-mang.rotation.y)
	turn_rod(move_toward(staff.rotation.y,twist,dt*3.1))

var neck
func build_group(s):
	neck=part(skin,"Collar",s)
	for i in [-1,1]:part(mang,"Sandal"+str(i),s)

var folds=[]
var silk_b
var momentum:=0.
var last_yaw:=0.
var follow:=0.
var sweep:=0.
var previous_speed:=0.
func register_variant(piece,key,s):
	piece.mesh=s.static_props[key]

func build_variant(s):
	register_variant(s.pieces.tail,"CutTail",s)
	register_variant(s.pieces.silk,"SilkA",s)
	register_variant(mang.get_node("Mang"),"Robe",s)
	register_variant(elbow.get_node("Grip"),"Holding",s)
	register_variant(staff,"TwinBird",s)
	for key in ["FoldR","FoldL"]:
		var hem=part(mang,key,s)
		hem.position.y=.936
		folds.append(hem)
	silk_b=part(skin,"SilkB",s)
func sweep_cloth(s,dt,weight,step,up,air):
	var silk=s.pieces.silk
	var yaw=s.actor.rotation.y
	if dt<=0 or mode:
		last_yaw=yaw
		momentum=0.
		follow=0.
		sweep=0.
		previous_speed=0.
	var turn=clampf(angle_difference(last_yaw,yaw)*4.,-.85,.85)
	last_yaw=yaw
	# Short damped recovery, delayed second ribbon. No change to displacement.
	if dt>0:
		momentum+=((turn-sweep)*128.-momentum*17.)*dt
		sweep+=momentum*dt
		follow=lerpf(follow,sweep,1.-exp(-11.*dt))
		previous_speed=lerpf(previous_speed,weight,1.-exp(-10.*dt))

	var near=0. if s.woods else tuck
	var base=-.21+.63*previous_speed+.08*air+.052*sin(s.time*5.4)+step*.115
	silk.rotation=Vector3(base,.07*sin(s.time*4.4)+near-sweep*.46,sweep*.09)
	silk_b.position=silk.position
	silk_b.rotation=Vector3(base-.08+.073*sin(s.time*6.2-.8)-step*.107,.05*sin(s.time*4.1)+near*.94-follow*.6,-.07*follow)
	silk_b.scale=silk.scale
	s.pieces.tail.rotation.z=-.047*step+.074*sweep
