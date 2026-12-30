extends RefCounted
# A standing packer, in local coordinates relative to her feet.
const BAG=Vector3(.90,.88,.16)
var root=Node3D.new()
var shirt
var face
var cloth
var knot
var ropes=[]
var arms=[]
var clock=0.
var look=0.
var folded=0.
var dip=0.
var offset=0.
var knot_pull=0.
var last_turn=0.
var props
func setup(s,at):
	s.market.add_child(root)
	root.position=at
	root.rotation.y=1.33
	s.study.part(root,"Skirt",s)
	shirt=s.study.part(root,"Shirt",s)
	face=s.study.part(shirt,"SisterFace",s)
	face.position=Vector3(0,.523,0)
	props=Node3D.new()
	s.market.add_child(props)
	props.position=at
	s.study.part(props,"Mouth",s).position=BAG
	cloth=s.study.part(props,"Fold",s)
	knot=s.study.part(props,"MorningTie",s)
	for i in 2:
		arms.append([s.study.part(props,"Purple",s),s.study.part(props,"Sleeve",s),s.study.part(props,"Fingers",s)])
		ropes.append(s.study.part(props,"Cord",s))
	update(s,.016)
func segment(node,p,q,length):
	var ray=q-p
	node.position=p
	node.basis=Basis(Quaternion(Vector3.UP,ray.normalized()))*Basis.from_scale(Vector3(1,ray.length()/length,1))
func hand(i,goal):
	var side=2*i-1
	var sh=shirt.global_position-root.global_position+shirt.global_basis*Vector3(.208*side,.362,0)
	var v=goal-sh
	var dir=v.normalized()
	var dist=clampf(v.length(),.09,.775)
	var pole=shirt.global_basis*Vector3(.73*side,-.88,-.64)
	var elbow=sh+dir*dist*.5+(pole-dir*pole.dot(dir)).normalized()*sqrt(maxf(.001,.337*.337-dist*dist*.25))
	var wrist=sh+dir*dist
	var ease=smoothstep(.49,.97,look)
	elbow=elbow.lerp(sh+shirt.global_basis*Vector3(side*.086,-.288,-.045),ease)
	segment(arms[i][0],sh,elbow,.31)
	segment(arms[i][1],elbow,wrist,.326)
	arms[i][2].position=wrist
	arms[i][2].rotation.y=shirt.global_rotation.y
func update(s,dt):
	var c=s.crossing
	var age=c.scene=="birthday"
	var ask=c.scene in ["family","home"]
	var beat=c.page
	var p=s.actor.position-root.position
	var to_boy=atan2(p.x,p.z)
	var still=age and beat>=12
	var glancing=(ask and not (c.scene=="family" and c.page==6)) or (age and beat in [0,1,4,5,8,9]) or (c.elapsed>1.24 and c.elapsed<4.8 and c.beside)
	var weight=1. if still else (.58 if glancing else 0.)
	if c.grown:
		folded=minf(5.,folded+dt)
		weight=1.-smoothstep(.03,.69,folded)
	if c.scene=="gift":
		weight=[.16,.22,1.,1.][beat]
	look=move_toward(look,weight,dt*1.85)
	clock+=dt*(1.-look)
	var turn=wrapf(to_boy-1.32,-PI,PI)
	if absf(turn)>2.81:turn=-absf(turn)
	var angle=clampf(turn,-2.98,2.98)
	last_turn=lerpf(last_turn,angle,1.-exp(-dt*8.))
	root.rotation.y=1.32+last_turn*look*.63
	shirt.rotation.y=last_turn*look*.21
	shirt.position=Vector3(.071*(1.-look),.745,.012)
	shirt.rotation.x=(.31+.047*sin(clock*2.18))*(1.-look)
	face.rotation=Vector3(.19*(1.-look)+.054*look,last_turn*look*.16,.063*look)
	var reach=smoothstep(.64,1.27,folded)
	var take=smoothstep(1.27,2.42,folded)
	var place=smoothstep(2.64,4.,folded)
	var bow=smoothstep(2.7,3.91,folded)-smoothstep(4.06,5.,folded)
	shirt.rotation.x+=bow*.485
	shirt.rotation.y-=bow*.49
	shirt.position.z+=bow*.074
	var let_go=smoothstep(3.95,4.55,folded)
	var load=reach-let_go
	var wave=.5+.5*sin(clock*2.36)
	var loose=knot_pull
	if c.grown or (age and beat>=7):loose=move_toward(loose,1.,dt*1.6)
	knot_pull=loose
	var start=BAG+Vector3(-.129,.017,.057)
	knot.position=start+Vector3(-.04*wave,.02*wave,0)+Vector3(-.113*loose,-.268*loose,.199*loose)
	knot.scale=Vector3.ONE*maxf(.01,1.-loose)
	cloth.position=BAG+Vector3(-.034-.229*take+.086*place,-.157+.548*take-.694*place-.224*smoothstep(3.97,4.22,folded),.055+.127*take+.472*place)
	cloth.rotation=Vector3(.08*take-.08*place,.31*(take-place),-.09*(take-place))
	cloth.visible=folded>.69
	for i in 2:
		var side=2*i-1
		var anchor=BAG+Vector3(-.098,.003,-side*.15)
		var end=start+Vector3(-.081*loose,-.32*loose,-side*(.218*loose+.033*wave*(1.-loose)))
		segment(ropes[i],anchor,end,1.)
		var work=start+Vector3(-.041-.049*wave,.044+.043*sin(clock*2.36+i*PI),-side*(.098+.072*wave+.052*loose))
		var idle=shirt.global_basis*Vector3(side*.309,0,.069)+Vector3.UP*.545
		var carry=cloth.position+cloth.basis*Vector3(-.035,.057+.224*smoothstep(3.97,4.22,folded),-side*.126)
		var target=work.lerp(carry,load)
		if c.grown:target=target.lerp(idle,let_go*.74)
		hand(i,target.lerp(idle,smoothstep(.13,.93,look)))
# Lighthead does not contain the baked upward tilt of the previous Simple mesh.
# Both pivots use one rest adjustment, preserving the original gesture and swing.
const REST_DELTA := -.22
const HEAD_LIFT := .019
# A single glance, relative to the door and the sister, never to the camera.
var glance_time := -1.
var glance_yaw := 0.
var glance_arc := 0.

func after_dream(s):
	var p=s.actor.position
	var to_door=atan2(s.house.X-p.x,s.house.Z-p.z)
	glance_yaw=s.actor.rotation.y
	glance_arc=wrapf(to_door-glance_yaw,-PI,PI)
	if absf(glance_arc)>.15:
		glance_time=0.

func boy(s,dt,speed):
	var c=s.crossing
	var age=c.scene=="birthday"
	var listening=(age or c.scene in ["home","family","gift"]) and speed<.04 and not s.airborne
	var pause=age and c.page==10
	var target=0.
	var moving=Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_D)
	if c.scene in ["pick_take","pick_reserve"] and s.speech.talker==0 and not moving and speed<.04 and not s.airborne:
		var vendor=s.vendors.pair[0].body.position
		var gaze=vendor
		if c.page in [1,5] and vendor.distance_to(s.vendors.basket.position)<1.6:
			gaze=gaze.lerp(s.vendors.basket.position,.67)
		var toward=gaze-s.actor.position
		s.actor.rotation.y=lerp_angle(s.actor.rotation.y,atan2(toward.x,toward.z),1.-exp(-6.8*dt))
	if listening:
		if not moving:
			var d=root.position-s.actor.position
			s.actor.rotation.y=lerp_angle(s.actor.rotation.y,atan2(d.x,d.z),1.-exp(-4.45*dt))
		var v=s.actor.to_local(root.position)
		# Open the near cheek slightly towards the doorway only in profile.
		# This is a room-space pose, independent of V and camera motion.
		var across=Vector2(root.position.x-s.actor.position.x,root.position.z-s.actor.position.z).normalized()
		var profile=1.-smoothstep(.14,.39,absf(across.y))
		target=clampf(atan2(v.x,v.z)-signf(across.x)*deg_to_rad(16.)*profile,-.42,.42)
	if glance_time>=0.:
		if moving or speed>.04 or s.airborne or not s.hidden or c.scene!="" or not c.beside or s.woods or s.transfer>0:
			glance_time=-1.
		else:
			glance_time+=dt
			var t=glance_time
			var turn=smoothstep(0.,.39,t)*(1.-smoothstep(.46,.98,t))
			var lead=smoothstep(0.,.25,t)*(1.-smoothstep(.4,.83,t))
			s.actor.rotation.y=glance_yaw+clampf(glance_arc*.42,-.49,.49)*turn
			var d=root.position-s.actor.position
			var back=wrapf(atan2(d.x,d.z)-glance_yaw,-PI,PI)
			target=lerpf(clampf(back,-.18,.18),clampf(glance_arc*.45,-.41,.41),lead)
			if t>=1.04:glance_time=-1.
	var waking=c.elapsed<1.42 and c.scene=="" and s.actor.position.distance_to(Vector3(-10.55,.3,12.04))<.03
	dip=lerpf(dip,.37 if (pause and listening) or waking else (-.093 if listening else 0.),1.-exp(-dt*7.5))
	offset=lerpf(offset,target,1.-exp(-dt*7.))
	var head=s.pieces.head
	var pitch_delta=dip+REST_DELTA+s.gait.head_nod
	head.position.y+=HEAD_LIFT # pose() resets all pivot heights before each call
	head.rotation=Vector3(-.19+pitch_delta,offset,0.)
	var tail=s.pieces.tail
	tail.position=head.position+Basis(Vector3.UP,offset)*Basis(Vector3.RIGHT,pitch_delta)*(s.PIVOTS.tail-s.PIVOTS.head)
	tail.rotation.x+=pitch_delta
	tail.rotation.y=offset
