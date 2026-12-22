extends Node3D
# Scale and palette tests only. Jointed mock-up stays independent of P0-01.
const HEIGHTS = [12.0,9.0]
const PAINT = preload("res://paint.gdshader")
const SPAWN := Vector3(0,0,3.5)
const PIVOTS = {
 "body":Vector3.ZERO,"head":Vector3(0,1.45,0),
 "tail":Vector3(0,1.736,-.199),"silk":Vector3(.134,1.2,-.14),
 "leg1":Vector3(.106,.78,0),"leg-1":Vector3(-.106,.78,0),
 "arm1":Vector3(.201,1.128,0),"arm-1":Vector3(-.201,1.128,0)}
@onready var cam: Camera3D = $Lens
@onready var actor: Node3D = $Actor
var pieces = {}
var shades = []
var lens := 0
var view:=0
var rite:=false
var landmark:=0
var rest:=0
var fail:=false
var route_id:=0
var tick_start:=0
var draw_peak:=0
var prim_peak:=0
var frame_last:=0
var travel=[]
var profile:=false
var returning:=false
var press_js=false
var static_props={}
var dial_names=["Dial","Steps","Banner"]
var hidden := false
var web := OS.has_feature("web")
var target := Vector3.ZERO
var phase := 0.0
var time := 0.0
var jump := 0.0
var auto_tick := -1
var hold := false
var stats := []
var hits := 0


func _ready():
	for j in 3:
		var m=ShaderMaterial.new()
		m.shader=PAINT
		m.set_shader_parameter("actor",j==0)
		m.set_shader_parameter("cutaway",j==2)
		shades.append(m)
	var f=FileAccess.open("res://street.bin",FileAccess.READ)
	while f.get_position()<f.get_length():
		var key=f.get_buffer(f.get_32()).get_string_from_ascii()
		var count=f.get_32()
		var a=[]
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX]=f.get_buffer(count*12).to_vector3_array()
		a[Mesh.ARRAY_NORMAL]=f.get_buffer(count*12).to_vector3_array()
		var colors=PackedColorArray()
		var raw=f.get_buffer(count*4)
		colors.resize(count)
		for i in count:
			colors[i]=Color8(raw[4*i],raw[4*i+1],raw[4*i+2])
		a[Mesh.ARRAY_COLOR]=colors
		var part=MeshInstance3D.new()
		part.name=key
		part.mesh=ArrayMesh.new()
		part.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
		part.material_override=shades[0 if key in PIVOTS else (2 if key in ["trunk","crown","canopy","gate","stall","stone","relief"] else 1)]
		if key in PIVOTS:
			actor.add_child(part)
			part.position=PIVOTS[key]
			if key=="head":part.rotation.x=-.28
			pieces[key]=part
		else:
			static_props[key]=part.mesh
			part.free()
	var groups={}
	for row in JSON.parse_string(FileAccess.get_file_as_string("res://layout.bin")):
		var name_key=row[0]
		if not groups.has(name_key): groups[name_key]=[]
		groups[name_key].append(Transform3D(Basis(Vector3.UP,row[4]),Vector3(row[1],row[2],row[3])))
	for key in groups:
		var mi=MultiMeshInstance3D.new()
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=static_props[key]
		mm.instance_count=groups[key].size()
		for i in mm.instance_count:mm.set_instance_transform(i,groups[key][i])
		mi.multimesh=mm
		mi.name=key
		mi.material_override=shades[1 if key in ["field","Track","Paving","Dial","Steps"] else 2]
		add_child(mi)
		pieces[key]=mi
	if web:
		JavaScriptBridge.eval(FileAccess.get_file_as_string("res://hud.js"),true)
	reset()
	select(0)
	if not DisplayServer.get_name()=="headless": await RenderingServer.frame_post_draw
	print("LAB_READY")
	if "--audit" in OS.get_cmdline_user_args(): tour(false)

const ORIGIN=Vector2(0,3.5)
const WALK=[Vector2(0,-6.45),Vector2(6.5,-6.45),Vector2(11.38,-6.45),Vector2(11.38,-5.24),Vector2(14.5,-4.15),Vector2(18,-6.98),Vector2(22.5,-4.15),Vector2(22.5,-11.2),Vector2(18,-11.25)]
const BACK=[Vector2(13.5,-11.25),Vector2(13.5,-4.4),Vector2(11.42,-5.25),Vector2(11.42,-6.45),Vector2(0,-6.45),ORIGIN]
const MARKS=[ORIGIN,Vector2(0,-6.38),Vector2(18,-6.98),Vector2(18,-11.25),Vector2(10.95,-6.42)]
func select(k):
	lens=k
	cam.size=HEIGHTS[lens] if view!=2 else 31.
	pieces.Rite.visible=rite
	cam.rotation.y=[0.0,PI,2.34][view]
	if web: JavaScriptBridge.eval("window.setLab(%d,%d,%s,%s)"%[lens,view,str(hidden),str(rite)],true)
	update_camera(1.0)
	cam.reset_physics_interpolation()

func place_actor(p,angle):
	actor.position=Vector3(p.x,height(p.x,p.y),p.y)
	actor.rotation.y=angle
	time=0
	phase=0
	hold=false
	auto_tick=-1
	pose(0,0)
	select(lens)
	actor.reset_physics_interpolation()

func reset():
	view=0
	place_actor(ORIGIN,PI)

func tour(back):
	returning=back
	view=1 if back else 0
	place_actor(Vector2(18,-11.25) if back else ORIGIN,0 if back else PI)
	travel=BACK.duplicate() if back else WALK.duplicate()
	if not back: travel.insert(6,Vector2(21.3,-4.86))
	route_id=0
	auto_tick=0
	stats.clear()
	hits=0
	rest=0
	tick_start=Time.get_ticks_usec()
	frame_last=tick_start
	draw_peak=0
	prim_peak=0
	print("TOUR ",lens," back=",back," rite=",rite)

func action(k):
	if k==KEY_1 or k==KEY_2:select(k-KEY_1)
	if k==KEY_H:
		hidden=not hidden
		select(lens)
	if k==KEY_R:reset()
	if k==KEY_T:tour(false)
	if k==KEY_B:tour(true)
	if k==KEY_P:hold=not hold
	if k==KEY_V or k==KEY_O:
		var next=1 if k==KEY_V else 2
		view=0 if view==next else next
		select(lens)
	if k==KEY_M:
		rite=not rite
		if rite and abs(actor.position.x-18)<2.16 and abs(actor.position.z+4.25)<1.58:
			actor.position.z=-2.55
		auto_tick=-1
		select(lens)
	if k>=KEY_3 and k<=KEY_7:
		view=1 if k==KEY_6 else 0
		var loc=MARKS[k-KEY_3]
		if k==KEY_5 and rite:loc=Vector2(18,-2.41)
		place_actor(loc,0 if k==KEY_6 else (-PI/2 if k in [KEY_4,KEY_7] else PI))
	if k in [KEY_A,KEY_D,KEY_W,KEY_S]:
		auto_tick=-1
		hold=false
		if view==2:
			view=0
			select(lens)

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo: action(e.physical_keycode)

func pose(speed,dt):
	var weight=minf(1,speed/2.5)
	var run=clampf((speed-2.48)/2.32,0,1)
	var air=sin(jump/.56*PI)
	phase+=dt*speed*4.36
	var step=sin(phase)*weight*(.47+.27*run)
	var up=.057*absf(step)+.55*air
	for key in PIVOTS:
		pieces[key].position.y=PIVOTS[key].y+up
	for i in [-1,1]:
		pieces["leg"+str(i)].rotation.x=step*i+air*(i*.47-.2)
		pieces["arm"+str(i)].rotation.x=-step*i*1.11+air*.42
		pieces["arm"+str(i)].rotation.z=i*(air*.82+run*.09)
	pieces.tail.rotation.x=.18*step+.23*air
	pieces.silk.rotation.x=-.56+.54*weight+sin(time*6.3)*.085+step*.22
	pieces.silk.rotation.y=.17*sin(time*5.2)

func update_camera(f):
	var offset=Vector3(0,1.16,2.575 if view==1 else (-3.53 if lens==0 else -2.58))
	target=target.lerp(Vector3(9,1,-5.1) if view==2 else actor.position+offset,f)
	cam.position=target+cam.basis.z*35.
	var center=actor.position+Vector3.UP*(.98+.55*sin(jump/.56*PI))
	var mat=shades[2]
	mat.set_shader_parameter("focus",cam.unproject_position(center)/get_viewport().get_visible_rect().size)
	mat.set_shader_parameter("radius",1.46/cam.size)
	mat.set_shader_parameter("hero_depth",-cam.to_local(center).z)

func height(x,z):
	if z<=-9.55:return 1.5
	if abs(abs(x-18)-4.5)<1.31:return clampf((-z-6.29)/3.26,0,1)*1.5
	return 0.

func free_at(x,z):
	var d=abs(x-18.)
	if z<=-9.55:
		if d<2.99 and z> -9.98:return false
		if d<.30 and z> -11.03 and z< -10.4:return false
		if d>6.12 or z< -14.38:return false
		if Vector2(d,minf(0,z+12)/.54).length()>5.02 and z< -11.1:return false
		if d>5.04 and z< -10.65:return false
		return true
	if z< -6.23 and abs(d-4.5)<1.185:return true
	if z< -9.19:return false
	if z< -6.22 and abs(d-4.5)<1.82:return false
	if Vector2(x-1.03,z+5.18).length()<.33:return false
	if Vector2(x-9.78,z+7.21).length()<.33:return false
	if z< -7.31 and x> -2.1 and x< -.07:return false
	if z< -8.03 and x<12.22:return false
	if z< -7.29 and ((x>2.26 and x<4.37) or (x>6.8 and x<8.91) or (x>9.75 and x<11.61)):return false
	if x< -4.42 or x>25.3 or z>6.27:return false
	if x< -2.46 and z> -5.87 and z< -2.45:return false
	if x>1.15 and x<4.85 and z> -5.86 and z< -1.17:return false
	if x>5.68 and x<10.33 and z> -3.37 and z<.44:return false
	if x>10.18 and x<14.83 and z> -1.92 and z<1.86:return false
	if x>14.64 and z>.55:return false
	if x>3.08 and x<7.03 and z>-.19 and z<2.78:return false
	if x>7.91 and z>2.58:return false
	if x>15.18 and x<19.17 and z> -1.12:return false
	if x>21.88 and z> -3.1:return false
	if rite and d<2.12 and abs(z+4.25)<1.55:return false
	if Vector2(x+4.93,z).length()<1.63: return false
	for j in 7:
		if abs(x+3.52+abs(j-3)*.165)<.559 and abs(z-.28-j*.71)<.585:return false
	return true

func legal(from,x,z):
	return free_at(x,z) and abs(height(x,z)-from.y)<.088

func move_actor(dir,speed,dt):
	var p=actor.position
	var d=dir*speed*dt
	if legal(p,p.x+d.x,p.z): p.x+=d.x
	if legal(p,p.x,p.z+d.y): p.z+=d.y
	p.y=height(p.x,p.z)
	if dir.length_squared()>.001:
		actor.rotation.y=lerp_angle(actor.rotation.y,atan2(dir.x,dir.y),1.-exp(-24.*dt))
	var actual=p.distance_to(actor.position)/dt
	actor.position=p
	pose(actual,dt)
	update_camera(1.-exp(-7.*dt))

func _physics_process(dt):
	if web:
		var pick=JavaScriptBridge.eval("window.pickLab",true)
		if pick!=null and pick>0:
			JavaScriptBridge.eval("window.pickLab=-1",true)
			action(int(pick))
	if hold:return
	time+=dt
	var d=Vector2(int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A)),int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W))).normalized()
	if view==1:d=-d
	var speed=4.8 if Input.is_physical_key_pressed(KEY_SHIFT) else 2.5
	if auto_tick>=0:
		auto_tick+=1
		if auto_tick>2200:
			push_error("Blocked at "+str(actor.position))
			auto_tick=-1
			if not web:get_tree().quit(1)
			return
		var delta:Vector2=travel[route_id]-Vector2(actor.position.x,actor.position.z)
		d=delta.normalized()
		speed=minf(2.8,delta.length()/dt)
		if delta.length()<.012:
			rest+=1
			speed=0
			if rest==1:print("CHECK ",route_id," ",actor.position)
			if rest>=(49 if route_id==travel.size()-1 else (27 if route_id in [0,2,5] else 1)):
				rest=0
				route_id+=1
				if route_id>=travel.size():end_tour()
	move_actor(d,speed,dt)

func end_tour():
	auto_tick=-1
	stats.sort()
	var elapsed=(Time.get_ticks_usec()-tick_start)/1000000.
	if stats.size():
		print("TOUR_END lens=",cam.size," back=",returning," ritual=",rite," seconds=",elapsed," fps=",stats.size()/elapsed," p95=",stats[int(.95*stats.size())]," max=",stats.back()," long=",hits," draws=",draw_peak," primitives=",prim_peak)
	if "--audit" in OS.get_cmdline_user_args():
		if returning:get_tree().quit(0)
		else:tour(true)

func _process(_dt):
	if auto_tick>=0 and not hold:
		var now=Time.get_ticks_usec()
		var ms=(now-frame_last)/1000.
		frame_last=now
		stats.append(ms)
		if ms>50:hits+=1
		draw_peak=maxi(draw_peak,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		prim_peak=maxi(prim_peak,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
