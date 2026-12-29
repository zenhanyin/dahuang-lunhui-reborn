extends RefCounted

var old=Node3D.new()
var model=Node3D.new()
var part={}
var formal=false
var active=false
var closeup=false
var near_view=true
var heading=0
var legacy=false
var clock=0.
var phase=0.
var walking=false
var settling=false
var stride=0.
var side=0.
var drift=0.
var lift=0.
var distance=0.
var first=false
var length_step=1.
var stop_at=0.

var cut=false
var aligned=false
var feet=[]
var start
var end
var actor
var pitch
var saved_near
var saved_lens
const SHAFT=Vector3(.456,0,.309)

func setup(s):
	actor=s.study.mang
	actor.add_child(old)
	for node in actor.get_children():
		if node!=old:node.reparent(old,false)
	actor.add_child(model)
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://anchors.bin"))
	for k in data:
		var p=data[k]
		part[k]=s.study.part(model,"Hero"+k,s)
		part[k].position=Vector3(p[0],p[1],p[2])
	old.hide()
	tick(s,0.)

func outfit(s):
	part.Sun.visible=s.study.staff.visible
	part.Pendant.visible=s.study.jewel.visible

func tick(s,dt):
	clock+=dt
	outfit(s)
	var trial=s.study
	var moving=active and (walking or settling or stride!=0.)
	var t=0. if aligned and active else clock
	var ease=1.-exp(-dt*9.)
	drift=lerpf(drift,stride,ease)
	var light=.64 if formal else 1.
	var breath=sin(2.16*t)
	var x=.012*sin(1.66*t)*light if not moving else -.027*stride
	side=lerpf(side,x,ease)
	var bob=.004*breath+.021*absf(stride)
	var yaw=.025*light*sin(1.43*t)+.093*drift
	var torso=Vector3(side,bob,0)
	for k in ["Body","DWrap"]:
		part[k].position=torso
		part[k].rotation.y=yaw
	var face_yaw=yaw+light*(.118*sin(t*1.15)+.049*sin(2.54*t))
	for k in ["Face"]:
		part[k].position=torso+Vector3.UP*1.49
		part[k].rotation=Vector3(-.044+.025*breath,face_yaw,-side*.77)
	part.Tail.position=part.Face.position+part.Face.basis*Vector3(0,.06,-.224)
	part.Tail.rotation=Vector3(.061+.19*absf(drift)+.04*sin(2.16*t-.7),face_yaw,.18*drift+.035*sin(1.66*t-.6))
	for k in ["Hem"]:
		part[k].position=torso+Vector3.UP*.96
		part[k].rotation=Vector3(-.042*absf(stride),-.116*drift,.064*drift)
	part.Pendant.position=torso+Vector3(-.096,1.006,.204)
	part.Pendant.rotation=Vector3(-.045-.17*absf(drift),0,.21*drift+.035*sin(1.66*t-1.))
	for i in 2:
		var sign_x=2*i-1
		var key="Left" if i else "Right"
		for k in (["Right","DRight"] if i==0 else []):
			part[k].position=torso+Vector3(.242*sign_x,1.32,0.)
			part[k].rotation=Vector3(sign_x*(.033*breath+.34*light*cos(PI*phase)*minf(1.,lift*12.)),yaw*.42,.016*sign_x*breath)
		var boot=part["Boot"+str(sign_x)]
		boot.transform=Transform3D(Basis.IDENTITY,Vector3(sign_x*.131,0.,0.))
		var shin=part["Shin"+str(sign_x)]
		shin.position=boot.position+Vector3.UP*.119
		var hip=Vector3(.111*sign_x,.719,.0)+torso
		shin.basis=Basis(Quaternion(Vector3.UP,(hip-shin.position).normalized()))*boot.basis
	# Carry through turns. Touch down only after the last recovery step.
	var target=.094+.022*absf(drift) if moving else 0.
	if not active:target=trial.elbow.position.y-trial.JOINT.y+.058*minf(1.,absf(trial.elbow.rotation.y)*6.)
	lift=move_toward(lift,target,dt*.52)
	var turn=trial.elbow.rotation.y
	var joint=trial.JOINT+Vector3.UP*lift
	part.Hand.position=joint
	part.Hand.rotation.y=turn
	part.Sun.position=joint+(SHAFT-trial.JOINT).rotated(Vector3.UP,turn)
	part.Sun.rotation.y=turn+trial.staff.rotation.y
	for k in ["DHold"]:
		part[k].position=Vector3(.242,1.32,0)+torso*.64+Vector3.UP*lift*.27
		part[k].rotation=Vector3(-.22*lift,turn*.55,0.)
