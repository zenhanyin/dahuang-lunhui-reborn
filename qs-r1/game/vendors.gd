extends Node3D
const Cast=preload("res://market_cast.gd")
const Score=preload("res://borrow_score.gd")
const ROLES=["fishmonger","potter"]
var meshes
var opaque
var pair=[]
var slots=[]
var swap:=false
var cheeks:=0
const FACES=["Fisher","Potter"]
var old_faces:=true
var close:=0
var points={}
var basin:MeshInstance3D
var awning:ShaderMaterial
var basket:MeshInstance3D
var started:=false
var idle_time:=0.
var stage:=0
var elapsed:=0.0
var blocked:=false
var interrupted:=false
var holder:="shelf"
var transfers:=0
var placements:=0
var distance_walked:=[0.,0.]
var starts=[]
var bearings=[]
var state:String:
	get:return Score.STEPS[stage][0] if started else "routine"

func stall(index):
	return Cast.STALLS[Cast.JOBS[ROLES[index]].stall]

func replaces(slot):
	for role in ROLES:
		if Cast.JOBS[role].slot==slot:return true
	return false

func xyz(p,h):
	return Vector3(p.x,h,p.y)

func part(parent,key,pos):
	var piece=MeshInstance3D.new()
	piece.mesh=meshes[key]
	piece.material_override=opaque
	parent.add_child(piece)
	piece.position=pos
	return piece

func build(source,material):
	meshes=source
	opaque=material
	for role in ROLES:
		var spec=Cast.PEOPLE[Cast.CAST[role]]
		var root=Node3D.new()
		root.name=spec.id
		add_child(root)
		var head=part(root,"CommonFace",Vector3(0,1.45,0))
		head.rotation.x=-.435
		var fill=opaque.duplicate()
		fill.set_shader_parameter("portrait",true)
		head.material_override=fill
		part(head,spec.hair,Vector3.ZERO)
		var tint=part(head,"Cheeks1",Vector3.ZERO)
		var coat=part(root,spec.outfit+"Coat",Vector3.ZERO)
		var arms=[]
		var legs=[]
		for i in [-1,1]:
			var sleeve=part(root,spec.outfit+"Sleeve",Vector3(i*.221,1.128,0))
			sleeve.scale.x=i
			arms.append(sleeve)
			legs.append(part(root,"Boot",Vector3(i*.114,.708,0)))
		pair.append({"body":root,"arms":arms,"legs":legs,"head":head,"tint":tint,"coat":coat})
	dress()
	points=Cast.POINTS.duplicate()
	points.fish=stall(0).home
	points.pot=stall(1).home
	for p in [stall(0).table,stall(0).rest,stall(1).table]:
		part(self,"LowTable",xyz(p,0))
	var wing=part(self,"ShadeWing",xyz(stall(0).rest+Vector2(.15,-1.1),2.16))
	wing.material_override=opaque.duplicate()
	wing.material_override.set_shader_parameter("actor",false)
	awning=wing.material_override
	awning.set_shader_parameter("cutaway",true)
	basket=part(self,"Creel",xyz(stall(0).table,.83))
	basin=part(self,"GlazedBasin",xyz(stall(1).table,.83))
	basin.name="ShallowBasin"

func dress():
	for i in pair.size():
		var person=pair[i]
		var cloth=Cast.PEOPLE[Cast.CAST[ROLES[1-i if swap else i]]].outfit
		person.coat.mesh=meshes[cloth+"Coat"]
		for sleeve in person.arms:sleeve.mesh=meshes[cloth+"Sleeve"]
	fit_marks()

func fit_marks():
	for i in pair.size():
		var person=pair[i]
		var mark=cheeks if cheeks>0 else Cast.PEOPLE[Cast.CAST[ROLES[i]]].mark
		person.tint.visible=mark!=0
		if mark:person.tint.mesh=meshes[("Cheeks" if old_faces else FACES[i])+str(mark)]


func layout(mode,bodies):
	visible=mode==1
	close=0
	slots.clear()
	if visible:
		if starts.is_empty():restart()
		for a in pair:
			slots.append(bodies.size())
			bodies.append(Vector2(a.body.position.x,a.body.position.z))
		reset_physics_interpolation()

func restart():
	started=false
	idle_time=0.
	holder="shelf"
	transfers=0
	placements=0
	distance_walked=[0.,0.]
	interrupted=false
	blocked=false
	for i in 2:
		var p=stall(i).home
		pair[i].body.position=xyz(p,.01)
		pair[i].body.rotation.y=-PI/2 if i==0 else 0.
	begin_step(0)
	animate(0.,[0.,0.])
	reset_physics_interpolation()

func begin_step(index):
	stage=index
	elapsed=0.
	starts.clear()
	bearings.clear()
	for a in pair:
		starts.append(Vector2(a.body.position.x,a.body.position.z))
		bearings.append(a.body.rotation.y)

func set_interrupted(value):
	# Dialogue will pause this exact step without re-entering its item event.
	interrupted=value

func preview(k):
	match k:
		KEY_X:swap=not swap
		KEY_L:cheeks=(cheeks+1)%3
		KEY_Z:close=(close+1)%3
	dress()

func status():
	if not started:return "各自忙碌"
	if blocked:return "等你让路"
	return Score.LABELS[state]

# Arrival and hearing are independent. A conversation never resets the household props.
func arrive():
	if started or interrupted or not visible:return
	started=true
	for a in pair:
		a.head.rotation.y=0.
	begin_step(0)

func tend(dt):
	idle_time+=dt
	for i in 2:
		var a=pair[i]
		var t=idle_time*(1.13 if i==0 else .87)+i*2.3
		var lean=pow(maxf(0.,sin(t)),2.)
		var glance=sin(t*.74)
		a.head.rotation=Vector3(-.39+.22*lean,.25*glance,0)
		a.head.position.z=.07*lean
		a.coat.rotation.x=.08*lean
		a.coat.position.z=-.034*lean
		for j in 2:
			var reach=lean*(.9 if j==i else .43)
			a.arms[j].rotation.x=-reach+.044*sin(t*1.52+j)
			a.arms[j].rotation.z=(1-2*j)*reach*.16
			a.arms[j].position.z=-.028*lean
		if i==0:
			basket.rotation.z=.043*sin(t*3.2)*lean
			basket.position.y=.83+.036*lean

func tick(dt,hero,bodies):
	if not visible or interrupted:return
	if not started or state=="done":
		tend(dt)
		return
	var row=Score.STEPS[stage]
	var next=minf(row[1],elapsed+dt)
	var f=next/row[1]
	var dest=[]
	var speeds=[]
	# Validate both displacements before committing either, including the return trip.
	for i in 2:
		var point=starts[i].lerp(points[row[2+i]],f)
		var old=bodies[slots[i]]
		if point.distance_to(hero)<.62 and point.distance_squared_to(hero)<old.distance_squared_to(hero):
			blocked=true
			return
		if (i==1 and holder=="potter") or (i==0 and holder=="fishmonger"):
			var carried=Vector2(basin.position.x,basin.position.z)
			if (carried+point-old).distance_to(hero)<.61 and (carried+point-old).distance_to(hero)<carried.distance_to(hero):
				blocked=true
				return
		dest.append(point)
		speeds.append(old.distance_to(point)/dt)
	blocked=false
	elapsed=next
	for i in 2:
		distance_walked[i]+=speeds[i]*dt
		pair[i].body.position=xyz(dest[i],.01)
		bodies[slots[i]]=dest[i]
	if state=="take" and f>=.52 and holder=="shelf":holder="potter"
	if state=="offer" and f>=.58 and holder=="potter":
		holder="fishmonger"
		transfers+=1
	if state=="set_down" and f>=.88 and holder=="fishmonger":
		holder="shade"
		placements+=1
	animate(f,speeds)
	if f>=1.:
		begin_step(stage+1)
		if state=="done":animate(0.,[0.,0.])

func hand(i):
	var body=pair[i].body
	return body.position+body.basis.z*.472+Vector3.UP*.945

func animate(f,speeds):
	var row=Score.STEPS[stage]
	var sort_wave=sin(f*PI*4.)*sin(f*PI) if state=="sort" else 0.
	var give=smoothstep(0.,.75,f)
	var grip=[0.,0.]
	if state=="sort":grip[0]=sin(PI*f)*(.72+sort_wave*.23)
	if state=="take":grip[1]=smoothstep(.28,.63,f)
	if state in ["turn","depart","cross","meet","offer"]:grip[1]=1.
	if state=="offer":grip[0]=give
	if state=="accept":grip[1]=1.-smoothstep(0.,.8,f)
	if state in ["accept","part","carry"]:grip[0]=1.
	if state=="set_down":grip[0]=1.-smoothstep(.7,1.,f)
	for i in 2:
		var a=pair[i]
		var offset=points[row[i+2]]-starts[i]
		var yaw=atan2(offset.x,offset.y) if row[i+4]==null else deg_to_rad(row[i+4])
		var rotation_time=.65 if state in ["turn","part","look"] else .34
		a.body.rotation.y=lerp_angle(bearings[i],yaw,smoothstep(0.,rotation_time,elapsed))
		var stride=sin(distance_walked[i]*6.5)*.426*minf(1.,speeds[i])
		if state=="home" and i==0:stride*=1.-smoothstep(.75,1.,f)
		a.body.position.y=.01+.05*absf(stride)
		var bow=0.
		if state=="sort" and i==0:bow=sin(f*PI)*.19+sort_wave*.085
		if state=="take" and i==1:bow=.24*sin(smoothstep(.27,.95,f)*PI)
		if state=="set_down" and i==0:bow=.23*sin(f*PI)
		if state=="offer":bow=.12*sin(f*PI)
		a.head.rotation.x=-.395+bow
		a.head.position.z=bow*.62
		a.coat.rotation.x=bow*.42
		a.coat.position.z=-.36*bow
		for j in 2:
			var swing=stride*(2*j-1)
			a.legs[j].rotation.x=swing
			a.arms[j].rotation.x=lerpf(-swing,-1.27+bow*.4,grip[i])
			a.arms[j].rotation.z=-(2*j-1)*grip[i]*.12
			a.arms[j].position.z=bow*.22
	basket.rotation.z=.19*sort_wave
	basket.position.y=.83+absf(sort_wave)*.115
	var location=hand(1)
	match state:
		"routine","sort","look":location=xyz(stall(1).table,.83)
		"take":location=xyz(stall(1).table,.83).lerp(hand(1),smoothstep(.52,.94,f))
		"offer":location=hand(1).lerp(hand(0),smoothstep(.16,.98,f))+Vector3.UP*.07*sin(f*PI)
		"accept","part","carry":location=hand(0)
		"set_down":location=hand(0).lerp(xyz(stall(0).rest,.83),smoothstep(.16,.88,f))
		"home","settle","done":location=xyz(stall(0).rest,.83)
	basin.position=location
