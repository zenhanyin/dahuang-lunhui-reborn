extends Node3D
# Shared gait and posture. Every species uses the same attachment points.
var torso:Node3D
var face:MeshInstance3D
var feet:MeshInstance3D
var contact:MeshInstance3D
var folded=[]
var fans=[]
var width:float
var shoulder:float
var props
var mat

func part(parent,key,p):
	var node=MeshInstance3D.new()
	node.mesh=props[key]
	node.material_override=mat
	node.position=p
	parent.add_child(node)
	return node

func build(shapes,material,kind):
	props=shapes
	mat=material
	torso=Node3D.new()
	add_child(torso)
	shoulder={"Snow":.248,"Finch":.238,"Creek":.256}[kind]
	width={"Snow":.144,"Finch":.154,"Creek":.124}[kind]
	torso.position.y=shoulder
	part(torso,kind+"Core",Vector3.DOWN*shoulder)
	face=part(torso,kind+"Face",Vector3(0,.181 if kind!="Creek" else .161,.192))
	feet=part(self,"Feet",Vector3.ZERO)
	contact=part(self,"Contact",Vector3.UP*.004)
	contact.scale=Vector3(1.,1.,.58)
	contact.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for side in [-1,1]:
		var hinge=Vector3(width*side,.035,.015)
		var cap=part(torso,kind+"Fold"+("Left" if side==-1 else ""),hinge)
		
		folded.append(cap)
		fans.append(part(torso,kind+"Fan"+("Left" if side==-1 else ""),hinge))
	pose(0,0,0,0,0,0)

func pose(spread,stroke,tuck,pitch,bob,look):
	torso.position.y=shoulder+bob
	torso.rotation.x=pitch
	face.rotation.y=look
	face.rotation.x=-pitch*.62
	feet.rotation.x=tuck*1.08
	feet.position=Vector3(0,.175*tuck,-.1*tuck)
	contact.visible=spread<.035 and tuck<.05
	for i in 2:
		var side=2*i-1
		folded[i].visible=spread<.89
		var fan=fans[i]
		fan.visible=spread>.025
		var basis_out=Basis(Vector3.FORWARD,-side*stroke)*Basis(Vector3.UP,side*(1.-spread)*1.13)
		fan.basis=basis_out*Basis.from_scale(Vector3((.21+.79*spread),1.,.38+.62*spread))

func rest(t,offset):
	pose(0.,0.,0.,0.,.005*sin(t*2.6+offset),.28*sin(t*1.6+offset)*sin(t*.71+offset))

func fly(t,seconds,idx):
	var spread=smoothstep(0.,.115,t)*(1.-smoothstep(.868,1.,t))
	var tuck=smoothstep(.02,.19,t)*(1.-smoothstep(.72,.91,t))
	var glide=smoothstep(.34,.46,t)*(1.-smoothstep(.61,.73,t))
	var stroke=.18+.94*sin(seconds*(26.+idx*1.46)+.26*idx)
	stroke=lerpf(stroke,.095,glide)
	stroke=lerpf(stroke,1.02,smoothstep(.8,.915,t))
	var pitch=.42*tuck-.18*sin(PI*t)-.21*sin(PI*smoothstep(.72,1.,t))
	pose(spread,stroke,tuck,pitch,.016*tuck*stroke,0.)


