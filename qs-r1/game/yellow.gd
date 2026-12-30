extends RefCounted
const X=-10.55
const Z=14.5
const PERSON=Vector2(-9.18,11.88)
var packer=preload("res://packing.gd").new()
var parts={}
var amount=1.
var zoom=1.
var open=true
var previous=Vector2(X,12.)
var entry=0.
var focus=Vector4.ZERO

func attach(s):
	for key in ["Room","Thatch","RoomBack","RoomFace"]:
		var n=MeshInstance3D.new()
		n.mesh=s.static_props.OpenRoom if key=="Room" else s.static_props[key]
		n.material_override=s.shades[1 if key=="Room" else 2].duplicate()
		if key!="Room":n.material_override.set_shader_parameter("house_screen",true)
		n.position=Vector3(X,0,Z)
		n.name=key
		s.market.add_child(n)
		parts[key]=n
	packer.setup(s,Vector3(PERSON.x,.3,PERSON.y))

func replace_row(r):
	if r[0]=="Grove" and r[1]>=-16.1 and r[1]<-7.4 and r[3]<18. and r[3]>=5.:
		if r[3]<=10.4:
			r[3]=minf(r[3],7.97)
			r.resize(8)
			r[5]=.48 if r[3]>7.3 else .74
			r[6]=.53 if r[3]>7.3 else .8
			r[7]=r[6]
		else:
			r[1]-=1.13
			r.resize(8)
			r[5]=.81
			r[6]=.81
			r[7]=.79
	return r[1]>=-13.56 and r[1]<=-7.54 and (absf(r[3]-Z)<.01 or absf(r[3]-11.44)<.01) and r[0] in ["Pad","Frame","Gable","Shutter","HearthEave","Roof0","Post","Door","HearthValance"]

func level(x,z):
	return .3*clampf((15.43-z)/.88,0.,1.) if absf(x-X)<3. and z>=9.19 and z<15.43 else 0.

func allows(x,z):
	var u=x-X
	if absf(u)>2.51:return false
	if z>13.83 and absf(u)>.59:return false
	if u< -.94 and z<13.07:return false
	if u< -1.7 and z>=13.07 and z<13.94:return false
	if z<10.75:return false
	if u>1.43 and z>11.3:return false
	if PERSON.distance_squared_to(Vector2(x,z))<.42:return false
	return true

func update(s,dt):
	var p=s.actor.position
	var q=Vector2(p.x,p.z)
	var centered=absf(p.x-X)<=.61
	var dz=p.z-previous.y
	if not s.woods and p.z<=Z+.04 and absf(p.x-X)<3. and p.z>=9.19:
		open=true
	elif s.woods or p.z>15.77 or not centered:
		open=false
	elif not open and dz<-.001 and p.z<15.55:
		entry-=dz
		if entry>.085 and p.z<15.39:open=true
	if not centered or dz>.001:entry=0.
	previous=q
	var near=clampf((16.08-p.z)/2.65,0.,1.) if open else 0.
	amount=move_toward(amount,1. if open else 0.,dt*(5.6 if open else 3.7))
	zoom=move_toward(zoom,near,dt*1.96)
	if not s.woods and absf(p.x-X)<8. and absf(p.z-Z)<9. and (s.hidden or not s.web):packer.update(s,dt)

func frame(s):
	var reverse=s.view==1
	var a=s.actor.position
	var protect=Vector4(a.x,a.y,a.z,1.) if not s.woods and a.x< -6.9 and a.x> -14. and a.z>9. and a.z<20. else Vector4.ZERO
	if protect!=focus:
		focus=protect
		for k in ["RoomFace","RoomBack","Thatch"]:
			parts[k].material_override.set_shader_parameter("subject",focus)
			parts[k].material_override.set_shader_parameter("footing",focus)
	var t=smoothstep(0.,1.,amount)
	for k in ["RoomFace","RoomBack","Thatch"]:
		var hide=t if (k=="Thatch" or (k=="RoomBack")==reverse) else 0.
		parts[k].visible=true
		parts[k].material_override.set_shader_parameter("away",hide)
	if s.view!=2:s.cam.size=lerpf(s.HEIGHTS[s.lens],6.85,smoothstep(0.,1.,zoom))
	var p=s.actor.position
	return Vector3(lerpf(X,p.x,.22),1.04,lerpf(11.22,p.z,.36))







# Project occlusion onto the visible surface itself. Use the actual lowest end
# of each shoe for clearance, not the character origin (especially on steps).
var active=false
func light_sample(s):
	var p=s.actor.position
	var local_area=not s.woods and p.x> -29. and p.x<22. and p.z> -7. and p.z<35.
	if not local_area and not active:return
	active=local_area
	var shoes=[Vector4.ZERO,Vector4.ZERO]
	if active:
		for i in 2:
			var boot=s.gait.limbs[i][2]
			var heel=boot.to_global(Vector3(0,-.101,-.114))
			var toe=boot.to_global(Vector3(0,-.101,.194))
			var sole=heel.lerp(toe,.5)
			var gap=minf(heel.y-s.height(heel.x,heel.z),toe.y-s.height(toe.x,toe.z))
			shoes[i]=Vector4(sole.x,sole.z,minf(heel.y,toe.y),1.-smoothstep(.02,.29,gap))
	for m in [s.shades[1],s.shades[2],parts.Room.material_override]:
		m.set_shader_parameter("boot_a",shoes[0])
		m.set_shader_parameter("boot_b",shoes[1])
	for m in [s.shades[1],s.shades[2],parts.Room.material_override,parts.RoomFace.material_override,parts.RoomBack.material_override,s.shades[0],s.gait.coat]+s.gait.sleeves:
		m.set_shader_parameter("morning_ray",s.solar.direction if active else Vector3.ZERO)
