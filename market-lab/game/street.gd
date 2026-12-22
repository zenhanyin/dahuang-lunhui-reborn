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
const Trail=preload("res://trail.gd")
var market:=Node3D.new()
var forest:=Node3D.new()
var woods:=false
var transfer:=0
var gate_lock:=false
var veil:=ColorRect.new()
var crossings:=0
var probe:=false
var last_hint:=""
var crowd:=1
var bodies=[]
var bounds=[]
var stage=Node3D.new()
# Static adult-sized fit gauges. No navigation, social state or dialogue.
const REGULAR=[
	Vector3(14.94,2.25,-1.57),Vector3(14.99,3.62,-1.57),
	Vector3(23.7,1.26,1.57),Vector3(23.57,2.67,1.57),
	Vector3(13.57,5.68,0),Vector3(24.15,5.55,0),
	Vector3(1.92,-5.64,-.62),Vector3(4.12,-5.73,.9),Vector3(6.23,-3.82,2.41),Vector3(8.42,-3.77,-.83),
	Vector3(12.17,-3.23,2.83),Vector3(14.87,-3.53,2.6),
	Vector3(16.23,-2.89,2.81),Vector3(17.23,-2.12,2.95),
	Vector3(19.15,-3.23,-2.86),Vector3(20.18,-2.35,-2.89),
	Vector3(21.33,-1.75,-2.83),Vector3(23.54,-2.93,-2.65)]
func set_crowd(mode):
	crowd=mode
	bodies.clear()
	for item in stage.get_children():
		stage.remove_child(item)
		item.queue_free()
	for k in 4:
		var people=[]
		for j in range(k,18,4):
			if mode==0:break
			var p=REGULAR[j]
			if mode==2:
				var r=floori(j/6.0)
				p=Vector3(15.05+1.145*(j%6)+.38*(r%2),-4.02+r*1.18+.12*sin(j*2),PI+.1*(j%6-2))
			bodies.append(Vector2(p.x,p.y))
			people.append(Transform3D(Basis(Vector3.UP,p.z),Vector3(p.x,.025,p.y)))
		if people.is_empty():continue
		var mesh=MultiMesh.new()
		mesh.transform_format=MultiMesh.TRANSFORM_3D
		mesh.mesh=static_props["Scale"+str(k)]
		mesh.instance_count=people.size()
		for j in people.size():mesh.set_instance_transform(j,people[j])
		var node=MultiMeshInstance3D.new()
		node.multimesh=mesh
		node.material_override=shades[2]
		stage.add_child(node)
func safe_space():
	if woods or free_at(actor.position.x,actor.position.z):return
	# Find the nearest legal point when changing presets or placing the ceremony stand.
	for ring in range(1,51):
		for i in 32:
			var offset=Vector2.from_angle(i*TAU/32.)*(ring*.08)
			var p=Vector2(actor.position.x,actor.position.z)+offset
			if free_at(p.x,p.y) and absf(height(p.x,p.y)-actor.position.y)<.04:
				place_actor(p,actor.rotation.y)
				return


var rest:=0

var route_id:=0
var tick_start:=0
var draw_peak:=0
var prim_peak:=0
var frame_last:=0
var travel=[]

var returning:=false

var static_props={}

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
	add_child(market)
	add_child(forest)
	forest.hide()
	load_shapes("res://street.bin")
	load_shapes("res://wood.bin")
	load_shapes("res://fair.bin")
	bounds=JSON.parse_string(FileAccess.get_file_as_string("res://bounds.bin"))
	market.add_child(stage)
	set_crowd(1)
	plant()
	var groups={}
	for row in JSON.parse_string(FileAccess.get_file_as_string("res://arcade.bin")):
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
		mi.material_override=shades[1 if key in ["field","Track","Paving","Dial","Steps","Slab0","Slab1","Slab2","Slab3","Curb","Insignia"] else 2]
		market.add_child(mi)
		pieces[key]=mi
	var overlay=CanvasLayer.new()
	add_child(overlay)
	overlay.add_child(veil)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter=Control.MOUSE_FILTER_IGNORE
	veil.color=Color(0.067,0.148,0.132,0)
	probe=web and JavaScriptBridge.eval("location.search.includes('qa=1')",true)
	if web:
		JavaScriptBridge.eval(FileAccess.get_file_as_string("res://hud.js"),true)
	reset()
	select(0)
	if not DisplayServer.get_name()=="headless": await RenderingServer.frame_post_draw
	print("LAB_READY")
	if "--audit" in OS.get_cmdline_user_args(): tour(false)

func load_shapes(path):
	var f=FileAccess.open(path,FileAccess.READ)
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

func plant():
	var land=[]
	for i in 3:
		var m=ShaderMaterial.new()
		m.shader=preload("res://forest.gdshader")
		m.set_shader_parameter("mode",i)
		land.append(m)
	var plots=[{},{}]
	for row in JSON.parse_string(FileAccess.get_file_as_string("res://plants.bin")):
		var plot=plots[int(row[6])]
		if row[6]==1:row[1]+=2.0
		var key=row[0]
		if not plot.has(key):plot[key]=[]
		plot[key].append(Transform3D(Basis(Vector3.UP,row[5]).scaled(Vector3.ONE*row[4]),Vector3(row[1],row[2],row[3])))
	for side in 2:
		for key in plots[side]:
			var group=plots[side][key]
			var node=MultiMeshInstance3D.new()
			var mesh=MultiMesh.new()
			mesh.transform_format=MultiMesh.TRANSFORM_3D
			mesh.mesh=static_props[key]
			mesh.instance_count=group.size()
			for i in group.size():mesh.set_instance_transform(i,group[i])
			node.multimesh=mesh
			node.name="Wild"+key
			node.material_override=shades[2]
			if key in ["Lawn","Brook","Verge"]:
				node.material_override=land[["Lawn","Brook","Verge"].find(key)]
			if key in ["Lawn","Brook","Verge","Foam"]:node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if side==1:market.add_child(node)
			else:forest.add_child(node)

func switch_area(dest:bool):
	woods=dest
	market.visible=not woods
	forest.visible=woods
	view=0

func travel_tick():
	# Physical time is frozen for 10 frames on either side of the covered cut.
	transfer-=1
	veil.color.a=1.0-absf(transfer-10)/10.0
	if transfer==10:
		switch_area(not woods)
		place_actor(Trail.TREES if woods else Trail.CITY, PI/2 if woods else -PI/2)
		crossings+=1
		gate_lock=true
		print("CROSS ",crossings," forest=",woods," at=",actor.position," yaw=",actor.rotation.y," lens=",cam.size," rite=",rite)

func walk(dir,speed,dt):
	if gate_lock:
		# A held key after a reverse-view transition must never undo the trip.
		if dir.x==0 or (actor.position.x>2 if woods else actor.position.x<27.8):gate_lock=false
		elif (dir.x<0)==woods:dir.x=0.0
	move_actor(dir,speed,dt)
	if not gate_lock and Trail.crosses(woods,actor.position):
		transfer=20

const ORIGIN=Vector2(0,3.5)
const WALK=[Vector2(0,-6.49),Vector2(6.5,-6.49),Vector2(11.38,-6.49),Vector2(11.38,-5.23),Vector2(18,-5.23),Vector2(22.5,-5.23),Vector2(22.5,-11.2),Vector2(18,-11.25)]
const BACK=[Vector2(13.5,-11.25),Vector2(13.5,-5.23),Vector2(11.38,-5.23),Vector2(11.38,-6.49),Vector2(0,-6.49),ORIGIN]
const MARKS=[ORIGIN,Vector2(0,-6.38),Vector2(18,-6.98),Vector2(18,-11.25),Vector2(10.95,-6.42)]
func select(k):
	lens=k
	cam.size=HEIGHTS[lens] if view!=2 else 31.
	pieces.Rite.visible=rite
	cam.rotation.y=[0.0,PI,2.34][view]
	if web: JavaScriptBridge.eval("window.setLab(%d,%d,%s,%s,%s,%d)"%[lens,view,str(hidden),str(rite),str(woods),crowd],true)
	update_camera(1.0)
	cam.reset_physics_interpolation()

func place_actor(p,angle):
	jump=0.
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
	gate_lock=false
	switch_area(false)
	place_actor(ORIGIN,PI)

func tour(back):
	gate_lock=false
	switch_area(false)
	returning=back
	view=1 if back else 0
	place_actor(Vector2(18,-11.25) if back else ORIGIN,0 if back else PI)
	travel=BACK.duplicate() if back else WALK.duplicate()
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
	if transfer>0:return
	var keep_plan=hold and cam.size==20.0 and k in [KEY_C,KEY_H,KEY_M]
	if k==KEY_SPACE and not hold and jump<=0:jump=.56
	if k==KEY_C:
		set_crowd((crowd+1)%3)
		safe_space()
		select(lens)
	if k in [KEY_8,KEY_9,KEY_0]:
		switch_area(false)
		view=0
		var pos={KEY_8:Vector2(18,-2.15),KEY_9:Vector2(5.11,-5.48),KEY_0:Vector2(18,-2.15)}
		jump=0.0
		place_actor(pos[k],PI)
		safe_space()
		if k==KEY_0:
			cam.size=20.0
			shades[2].set_shader_parameter("radius",.001)
			cam.position=Vector3(18.4,1,-1.05)+cam.basis.z*35.0
			cam.reset_physics_interpolation()
			hold=true
		return
	if k==KEY_1 or k==KEY_2:select(k-KEY_1)
	if k==KEY_H:
		hidden=not hidden
		select(lens)
	if k==KEY_R:reset()
	if k==KEY_T:tour(false)
	if k==KEY_B:tour(true)
	if k==KEY_P:
		hold=not hold
		select(lens)
	if k==KEY_V or k==KEY_O:
		var next=1 if k==KEY_V else 2
		view=0 if view==next else next
		select(lens)
	if k==KEY_M:
		rite=not rite
		safe_space()
		auto_tick=-1
		select(lens)
	if k>=KEY_3 and k<=KEY_7:
		gate_lock=false
		switch_area(false)
		view=1 if k==KEY_6 else 0
		var loc=MARKS[k-KEY_3]
		if k==KEY_5:loc=Vector2(18,-5.23)
		place_actor(loc,0 if k==KEY_6 else (-PI/2 if k in [KEY_4,KEY_7] else PI))
	if k in [KEY_A,KEY_D,KEY_W,KEY_S]:
		cam.size=HEIGHTS[lens]
		auto_tick=-1
		hold=false
		if view==2:
			view=0
			select(lens)

	if keep_plan:action(KEY_0)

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
	if woods:
		offset.z=2.1 if view==1 else (-2.32 if lens==0 else -1.77)
	target=target.lerp((Vector3(7,1,0) if woods else Vector3(14,1,-1.6)) if view==2 else actor.position+offset,f)
	cam.position=target+cam.basis.z*35.
	var center=actor.position+Vector3.UP*(.98+.55*sin(jump/.56*PI))
	var mat=shades[2]
	mat.set_shader_parameter("focus",cam.unproject_position(center)/get_viewport().get_visible_rect().size)
	mat.set_shader_parameter("radius",1.46/cam.size)
	mat.set_shader_parameter("hero_depth",-cam.to_local(center).z)

func height(x,z):
	if woods:return Trail.height(x,z)
	if z<=-9.55:return 1.5
	if abs(abs(x-18)-4.5)<1.31:return clampf((-z-6.29)/3.26,0,1)*1.5
	return 0.

func free_at(x,z):
	if woods:return Trail.free_at(x,z)
	if x>27.3:return x<31.5 and absf(z+4.5)<1.18
	for p in bodies:
		if absf(x-p.x)<.62 and Vector2(x,z).distance_squared_to(p)<.3844:return false
	if x>=11.5 and z>=-6.22:
		if z>9.25:return false
		for b in bounds:
			if x>b[0] and x<b[2] and z>b[1] and z<b[3]:return false
		if rite and absf(x-18)<2.12 and absf(z-1.64)<1.55:return false
		for fx in [17.15,20.63]:
			if Vector2(x-fx,z-8.01).length()<.37:return false
		return true
	if x>24.6 and z< -6.22 and z> -9.55:return false
	var d=abs(x-18.)
	if z<=-9.55:
		if d<2.99 and z> -9.98:return false
		if d<.30 and z> -11.03 and z< -10.4:return false
		if d>6.12 or z< -14.38:return false
		if Vector2(d,minf(0,z+12)/.54).length()>5.02 and z< -11.1:return false
		if d>5.04 and z< -10.65:return false
		return true
	if z< -6.22 and abs(d-4.5)<1.185:return true
	if z< -9.19:return false
	if z< -6.22 and abs(d-4.5)<1.82:return false
	if Vector2(x-1.03,z+4.64).length()<.33:return false
	if Vector2(x-9.78,z+7.21).length()<.33:return false
	if z< -7.31 and x> -2.1 and x< -.07:return false
	if z< -8.03 and x<12.22:return false
	if z< -7.29 and ((x>2.26 and x<4.37) or (x>6.8 and x<8.91) or (x>9.75 and x<11.61)):return false
	if x< -4.42 or x>27.3 or z>6.27:return false
	if x< -2.46 and z> -5.87 and z< -2.45:return false
	if x>1.15 and x<4.85 and z> -5.14 and z< -.45:return false
	if x>5.68 and x<10.33 and z> -2.27 and z<1.54:return false
	if x>10.18 and z> -.27:return false
	if x>3.08 and x<7.03 and z>-.19 and z<2.78:return false
	if x>7.91 and z>2.58:return false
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
	if transfer>0:
		travel_tick()
		return
	if hold:return
	time+=dt
	jump=maxf(0,jump-dt)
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
	walk(d,speed,dt)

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
	if web and transfer==0:
		var p=actor.position
		var hint=""
		if woods:
			hint="古树拱根" if p.z< -4.1 else ("溪畔　·　倒木与踏石" if p.z<5.95 else ("← 日晷市场" if p.x<4.8 else "林缘　·　循径向溪"))
		elif p.x>11 and p.z> -9.55:hint="千鸟森 →" if view!=1 else "← 千鸟森"
		else:hint="沿街至市场东口"
		if woods and view==1:hint=hint.replace("← 日晷市场","日晷市场 →")
		if hint!=last_hint:
			last_hint=hint
			JavaScriptBridge.eval("window.pathLabel.textContent="+JSON.stringify(hint),true)
	if probe and Engine.get_process_frames()%2==0:
		JavaScriptBridge.eval("window.trailState="+JSON.stringify([woods,actor.position.x,actor.position.z,actor.position.y,lens,rite,transfer,crossings,auto_tick,actor.rotation.y,gate_lock,crowd,jump,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)]),true)
	if auto_tick>=0 and not hold:
		var now=Time.get_ticks_usec()
		var ms=(now-frame_last)/1000.
		frame_last=now
		stats.append(ms)
		if ms>50:hits+=1
		draw_peak=maxi(draw_peak,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		prim_peak=maxi(prim_peak,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
