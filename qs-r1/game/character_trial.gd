extends RefCounted
var skin=Node3D.new()
var neck

func part(parent,key,s,idx=0):
	var p=MeshInstance3D.new()
	p.name=key
	p.mesh=s.static_props[key]
	p.material_override=s.shades[idx]
	parent.add_child(p)
	return p

func setup_player(s):
	neck=part(skin,"Collar",s)
	register_variant(s.pieces.tail,"CutTail",s)
	register_variant(s.pieces.silk,"SilkA",s)
	silk_b=part(skin,"SilkB",s)

var silk_b
var momentum:=0.
var last_yaw:=0.
var follow:=0.
var sweep:=0.
var previous_speed:=0.
func register_variant(piece,key,s):
	piece.mesh=s.static_props[key]

func sweep_cloth(s,dt,weight,step,up,air):
	var silk=s.pieces.silk
	var yaw=s.actor.rotation.y
	if dt<=0:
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

	var near=0.
	var base=-.21+.63*previous_speed+.08*air+.052*sin(s.time*5.4)+step*.115
	silk.rotation=Vector3(base,.07*sin(s.time*4.4)+near-sweep*.46,sweep*.09)
	silk_b.position=silk.position
	silk_b.rotation=Vector3(base-.08+.073*sin(s.time*6.2-.8)-step*.107,.05*sin(s.time*4.1)+near*.94-follow*.6,-.07*follow)
	silk_b.scale=silk.scale
	s.pieces.tail.rotation.z=-.047*step+.074*sweep
