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
var solar=preload("res://solar_trial.gd").new()
var flock=preload("res://flock.gd").new()
var woods:=false
var transfer:=0
var gate_lock:=false
var veil:=ColorRect.new()
var crossings:=0
var probe:=false
var last_hint:=""
var district:=""
var crowd:=1
var bodies=[]
var bounds={}
var vertical_speed:=0.0
var airborne:=false
var stage=Node3D.new()
var speech=preload("res://conversation.gd").new()
var last_ui:=""
var group_test:=false
var vendors=preload("res://vendors.gd").new()
# Static adult-sized fit gauges. No navigation, social state or dialogue.
const REGULAR=[
	Vector3(14.94,2.25,-1.57),Vector3(14.99,3.62,-1.57),
	Vector3(23.7,1.26,1.57),Vector3(23.57,2.67,1.57),
	Vector3(13.57,5.68,0),Vector3(24.15,5.55,0),
	Vector3(1.92,-5.64,-.62),Vector3(4.12,-5.73,.9),Vector3(6.23,-3.82,2.41),Vector3(8.42,-3.77,-.83),
	Vector3(12.17,-3.23,2.83),Vector3(16.23,-2.89,2.81),
	Vector3(2.52,14.2,1.3),Vector3(6.94,15.04,-1.5),Vector3(10.62,18.94,2.21),
	Vector3(23.47,15.52,3),Vector3(28.38,12.47,1.65),Vector3(20.3,11.9,1.55)]
func set_crowd(mode):
	speech.leave(vendors)
	crowd=mode
	bodies.clear()
	for item in stage.get_children():
		stage.remove_child(item)
		item.queue_free()
	for k in 4:
		var people=[]
		for j in range(k,18,4):
			if mode==0:break
			if mode==1 and (vendors.replaces(j) or speech.locals.replaces(j)):continue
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
		# Residents remain opaque even when they pass in front of the courier.
		node.material_override=shades[1]
		stage.add_child(node)
	vendors.layout(mode,bodies)
	speech.locals.layout(mode,bodies,group_test)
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

var hidden := true
var web := OS.has_feature("web")
var target := Vector3.ZERO
var phase := 0.0
var time := 0.0
var jump := 0.0
var auto_tick := -1
var hold := false
var foley=preload("res://foley.gd").new()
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
	load_shapes("res://hollow.bin")
	load_shapes("res://birds.bin")
	load_shapes("res://fair.bin")
	load_shapes("res://kit.bin")
	load_shapes("res://borrow.bin")
	load_shapes("res://residents.bin")
	market.add_child(vendors)
	vendors.build(static_props,shades[0])
	speech.locals.build(market,static_props,shades[1])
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
		mi.material_override=shades[1 if key in ["field","Track","Paving","Dial","Steps","Slab0","Slab1","Slab2","Slab3","Curb","Insignia","Lane"] else 2]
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
		for file in ["hud","dialogue"]:
			JavaScriptBridge.eval(FileAccess.get_file_as_string("res://"+file+".js"),true)
		foley.setup()
	place_actor(ORIGIN,PI)
	if not DisplayServer.get_name()=="headless":
		# Submit the market materials once during startup, without moving player or lens.
		var warm=market.find_children("*","GeometryInstance3D",true,false)
		for part in warm:part.extra_cull_margin=38.
		await RenderingServer.frame_post_draw
		for part in warm:part.extra_cull_margin=0.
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
	for i in 4:
		var m=ShaderMaterial.new()
		m.shader=preload("res://forest.gdshader")
		m.set_shader_parameter("mode",i)
		land.append(m)
	solar.setup($Sun,$Sky.environment,shades,land)
	var plots=[{},{}]
	var rows=[]
	for r in JSON.parse_string(FileAccess.get_file_as_string("res://plants.bin")):
		# Replace only the decorative backdrop behind the original root opening.
		if r[6]==0 and r[3]< -10.35 and r[1]>-4 and r[1]<20:continue
		# Gently set the foreground boughs back from the two return banners.
		if r[0]=="Tree0" and r[1]==-2 and absf(r[3]-16.4)<.01:
			r[3]+=1.28
			r[4]*=.83
		if r[0]=="Tree3" and absf(r[1]+2.148)<.01 and absf(r[3]-21.318)<.01:
			r[3]+=1.78
		if r[0]=="Tree2" and absf(r[1]-3.43)<.01 and r[3]>17.:
			r[3]+=.56
		if not str(r[0]).begins_with("Bird"):rows.append(r)
	rows.append_array(JSON.parse_string(FileAccess.get_file_as_string("res://hollow_plants.bin")))
	rows.append(["Waterside",0,0,0,1,0,0])
	for row in rows:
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
			if key=="Sunbank":node.material_override=land[3]
			if side==1:market.add_child(node)
			else:forest.add_child(node)
	forest.add_child(flock)
	flock.build(static_props,shades[0],Vector2(7.85,-14.25),2.22,[
		[Vector3(6.98,1.612,-15.7),Vector3(9.58,.665,-17.51),0.,.68,.62,.75,1.08,1.22],
		[Vector3(5.84,1.685,-15.7),Vector3(13.99,1.565,-19.56),.21,1.82,1.78,.35,-.86,1.09],
		[Vector3(6.4,1.65,-15.7),Vector3(11.56,1.275,-20.67),.34,1.77,1.39,-.49,1.22,1.18],
		[Vector3(5.25,1.686,-15.66),Vector3(13.58,1.595,-22.51),.48,1.96,1.68,.82,-.64,1.16]
	])

func switch_area(dest:bool):
	speech.leave(vendors)
	if dest:speech.locals.update_departures(actor.position,0.,speech.heard,true)
	woods=dest
	vendors.close=0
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
	if woods:
		flock.tick(actor.position,dt)
		if web:foley.grove(actor.position,flock.elapsed,dt)
	if not gate_lock and Trail.crosses(woods,actor.position):
		transfer=20

const ORIGIN=Vector2(0,3.5)
const WALK=[Vector2(0,-6.49),Vector2(6.5,-6.49),Vector2(11.38,-6.49),Vector2(11.38,-5.23),Vector2(18,-5.23),Vector2(22.5,-5.23),Vector2(22.5,-11.2),Vector2(18,-11.25)]
const BACK=[Vector2(13.5,-11.25),Vector2(13.5,-5.23),Vector2(11.38,-5.23),Vector2(11.38,-6.49),Vector2(0,-6.49),ORIGIN]
const MARKS=[ORIGIN,Vector2(0,-6.38),Vector2(18,-6.98),Vector2(18,-11.25),Vector2(10.95,-6.42)]
func focus_stalls():
	gate_lock=false
	switch_area(false)
	rite=false
	set_crowd(1)
	place_actor(Vector2(19.4,5.32),PI)

func select(k):
	lens=k
	cam.size=HEIGHTS[lens] if view!=2 else 37.
	pieces.Rite.visible=rite
	cam.rotation.y=[0.0,PI,2.34][view]
	if web:
		var values=[lens,view,hidden,rite,woods,crowd,vendors.swap,vendors.cheeks,vendors.close,hold]
		JavaScriptBridge.eval("window.setLab(..."+JSON.stringify(values)+")",true)
	update_camera(1.0)
	cam.reset_physics_interpolation()

func place_actor(p,angle):
	foley.quiet()
	jump=0.
	airborne=false
	vertical_speed=0.0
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
	if web:
		if k==KEY_P:
			hold=not hold
			select(lens)
			return
		if hold:return
		if k in [KEY_C,KEY_M,KEY_N,KEY_F,KEY_T,KEY_B,KEY_J,KEY_I,KEY_K,KEY_O,KEY_R,KEY_L,KEY_X,KEY_Y,KEY_Z,KEY_G,KEY_U,KEY_0,KEY_BACKSLASH] or (k>=KEY_3 and k<=KEY_9):return
	if solar.key(k):return
	if k==KEY_N:
		group_test=false
		speech.restart(vendors)
	# Only automated layout checks can stage the first speaker by the stalls.
	if probe and k==KEY_BACKSLASH:
		group_test=not group_test
		focus_stalls()
		return
	for book in speech.Locals.Book.PEOPLE:
		if k==book.key:
			group_test=false
			gate_lock=false
			switch_area(false)
			rite=false
			set_crowd(1)
			place_actor(book.arrival,atan2(book.at.x-book.arrival.x,book.at.y-book.arrival.y))
			return
	if hold and k==KEY_E and speech.target>=0:
		hold=false
		select(lens)
	if k==KEY_SEMICOLON:
		if not woods and not airborne and not hold and speech.talker<0 and foley.at_dial(actor.position):foley.sound("chime")
		return
	var was_talking=speech.talker>=0
	if not woods and vendors.visible and not vendors.close and view!=2 and speech.key(vendors,k):
		if not was_talking and speech.talker>=0:foley.sound("open")
		elif k in [KEY_UP,KEY_DOWN,KEY_Q]:foley.sound("pick")
		elif k in [KEY_E,KEY_ENTER,KEY_KP_ENTER] or k>=600 and k<700:foley.sound("ok")
		return
	if k==KEY_F or k==KEY_N:
		if k==KEY_N:vendors.restart()
		focus_stalls()
		return
	if not woods and vendors.visible and k in [KEY_X,KEY_L,KEY_Z]:
		auto_tick=-1
		view=0
		vendors.preview(k)
		select(lens)
		return
	if vendors.close and k not in [KEY_P,KEY_H,KEY_SPACE]:
		vendors.close=0
		select(lens)
	var keep_plan=hold and cam.size==34.0 and k in [KEY_C,KEY_H,KEY_M]
	if k==KEY_SPACE and not hold and not airborne and auto_tick<0:
		foley.sound("lift")
		foley.peak=actor.position.y
		jump=.62
		vertical_speed=8.1
		airborne=true
	if k in [KEY_J,KEY_K,KEY_I]:
		switch_area(false)
		gate_lock=false
		var stops={KEY_J:Vector2(14,19.36),KEY_K:Vector2(5,2.18),KEY_I:Vector2(19,17.6)}
		view=int(k==KEY_K)
		place_actor(stops[k],0 if k==KEY_K else PI)
		return
	if k==KEY_C:
		rite=false
		set_crowd((crowd+1)%3)
		safe_space()
		select(lens)
	if k in [KEY_8,KEY_9,KEY_0]:
		switch_area(false)
		view=0
		var pos={KEY_8:Vector2(18,-5.23),KEY_9:Vector2(5.11,-5.48),KEY_0:Vector2(18,-5.23)}
		jump=0.0
		place_actor(pos[k],PI)
		safe_space()
		if k==KEY_0:
			cam.size=34.0
			shades[2].set_shader_parameter("radius",.001)
			cam.position=Vector3(14.5,1,3.3)+cam.basis.z*35.0
			cam.reset_physics_interpolation()
			hold=true
		return
	if k==KEY_1 or k==KEY_2:
		hold=false
		view=0
		select(k-KEY_1)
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
		hold=false
		var next=1 if k==KEY_V else 2
		view=0 if view==next else next
		select(lens)
	if k==KEY_M:
		rite=not rite
		set_crowd(2 if rite else 1)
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
		var resume=hold
		hold=false
		if resume:select(lens)
		if view==2:
			view=0
			select(lens)

	if keep_plan:action(KEY_0)

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo: action(e.physical_keycode)

func pose(speed,dt):
	var weight=minf(1,speed/2.5)
	var run=clampf((speed-2.48)/2.32,0,1)
	var air=sin(jump/.62*PI)
	phase+=dt*speed*4.36
	var step=sin(phase)*weight*(.47+.27*run)
	var up=.057*absf(step)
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
	target=target.lerp((Vector3(7,1,0) if woods else Vector3(14,1,3.5)) if view==2 else actor.position+offset,f)
	if vendors.close:
		var person=vendors.pair[vendors.close-1].body
		target=person.position+Vector3.UP
		cam.size=3.4
	cam.position=target+cam.basis.z*35.
	var center=actor.position+Vector3.UP*(.98)
	var mat=shades[2]
	mat.set_shader_parameter("focus",cam.unproject_position(center)/get_viewport().get_visible_rect().size)
	mat.set_shader_parameter("radius",1.46/cam.size)
	mat.set_shader_parameter("hero_depth",-cam.to_local(center).z)

func covers(r,x,z):
	return x>=r[0] and x<=r[2] and z>=r[1] and z<=r[3]

func height(x,z):
	if woods:return Trail.height(x,z)
	if z<=-9.55:return 1.5
	if z< -6.22 and abs(abs(x-18)-4.5)<1.31:return clampf((-z-6.29)/3.26,0,1)*1.5
	for r in bounds.decks:
		if covers(r,x,z):return r[4]-r[5]*absf(z-(r[1]+r[3])*.5)
	return 0.

func free_at(x,z):
	if woods:return Trail.free_at(x,z)
	for p in bodies:
		if absf(x-p.x)<.62 and Vector2(x,z).distance_squared_to(p)<.3844:return false
	if vendors.visible:
		var bowl=vendors.basin.position
		if Vector2(x-bowl.x,z-bowl.z).length()<.57:return false
		for bench in [vendors.stall(0).table,vendors.stall(0).rest,vendors.stall(1).table]:
			if absf(x-bench.x)<.49 and absf(z-bench.y)<.49:return false
	if rite and absf(x-18)<2.12 and absf(z-1.64)<1.55:return false
	if z< -6.22 and x>11.64:
		var d=abs(x-18.)
		if z<=-9.55:
			if d<2.99 and z> -9.98:return false
			if d<.30 and z> -11.03 and z< -10.4:return false
			if d>6.12 or z< -14.38:return false
			if Vector2(d,minf(0,z+12)/.54).length()>5.02 and z< -11.1:return false
			if d>5.04 and z< -10.65:return false
			return true
		return abs(d-4.5)<1.185
	for r in bounds.land:
		if covers(r,x,z):
			for obstacle in bounds.blocks:
				if covers(obstacle,x,z):return false
			return true
	return false

func legal(from,x,z):
	return free_at(x,z) and height(x,z)<=from.y+.086

func move_actor(dir,speed,dt):
	var was_air=airborne
	var prior_phase=phase
	var p=actor.position
	var d=dir*speed*dt
	if legal(p,p.x+d.x,p.z):p.x+=d.x
	if legal(p,p.x,p.z+d.y):p.z+=d.y
	var floor_y:float=height(p.x,p.z)
	if p.y-floor_y>.09:airborne=true
	if airborne:
		vertical_speed-=25.0*dt
		p.y+=vertical_speed*dt
		if p.y<=floor_y and vertical_speed<=0:
			airborne=false
			vertical_speed=0.
			jump=0.
		elif p.y<floor_y:p.y=floor_y
	if not airborne:p.y=floor_y
	if dir.length_squared()>.001:
		actor.rotation.y=lerp_angle(actor.rotation.y,atan2(dir.x,dir.y),1.-exp(-24.*dt))
	var actual=Vector2(p.x-actor.position.x,p.z-actor.position.z).length()/dt
	actor.position=p
	pose(actual,dt)
	if web:foley.motion(p,woods,airborne,was_air,actual,prior_phase,phase)
	update_camera(1.-exp(-7.*dt))

func _physics_process(dt):
	if not hold:solar.advance()
	if web:
		var pick=JavaScriptBridge.eval("window.pickLab",true)
		if pick!=null and pick>0:
			JavaScriptBridge.eval("window.pickLab=-1",true)
			action(int(pick))
	if transfer>0:
		travel_tick()
		return
	if hold:return
	if not woods:
		var prior=vendors.holder
		var before=vendors.elapsed
		vendors.tick(dt,Vector2(actor.position.x,actor.position.z),bodies)
		if web and vendors.visible:foley.trade(vendors,actor.position,prior,before)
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
	if not woods and vendors.visible:
		if transfer>0 or vendors.close or view==2:
			speech.leave(vendors)
		else:speech.tick(vendors,actor.position,dt,not airborne and auto_tick<0,cam)

func end_tour():
	auto_tick=-1
	stats.sort()
	var elapsed=(Time.get_ticks_usec()-tick_start)/1000000.
	if stats.size():
		print("TOUR_END lens=",cam.size," back=",returning," ritual=",rite," seconds=",elapsed," fps=",stats.size()/elapsed," p95=",stats[int(.95*stats.size())]," max=",stats.back()," long=",hits," draws=",draw_peak," primitives=",prim_peak)
	if "--audit" in OS.get_cmdline_user_args():
		if returning:get_tree().quit(0)
		else:tour(true)

func place_name(p):
	if woods:
		if p.z< -10.35:return "鸣鸟谷"
		if p.z< -4.1:return "古树拱根"
		return "溪畔" if p.z<5.95 else "千鸟森 · 林缘"
	if p.z<(-6.38 if district=="古观象台" else -6.78) and p.x>11.64:return "古观象台"
	if p.z>13:return "井边" if p.x<9 else ("陶坊后街" if p.x>21 else "晾场")
	if p.x< (10.6 if district=="桑下驿" else 10.15):return "桑下驿"
	if p.x>27 and p.z> -3:return "东巷"
	return "日晷市场"

func _process(_dt):
	if web:
		foley.update(actor.position,woods,speech.talker>=0,hold,crowd!=0,transfer>0)
		var ui={}
		if not woods and transfer==0 and vendors.visible and not vendors.close and view!=2:
			ui=speech.model(vendors,cam,actor.position)
		var packed=JSON.stringify(ui)
		if packed!=last_ui:
			last_ui=packed
			JavaScriptBridge.eval("window.marketSpeech("+packed+")",true)
	if web and transfer==0:
		var p=actor.position
		var here=place_name(p)
		if district!=here:
			district=here
			JavaScriptBridge.eval("window.placeName.textContent="+JSON.stringify(here),true)
		var hint=""
		if woods:
			hint="鸣鸟谷" if p.z< -10.35 else "古树拱根" if p.z< -4.1 else ("溪畔　·　倒木与踏石" if p.z<5.95 else ("日晷市场" if p.x<4.8 else "林缘　·　循径向溪"))
		elif p.y>2.5:hint="屋脊　·　循檐而行"
		elif absf(p.x-14)<1.6 and p.z>13.5:hint="货箱　·　朝北逐级跳上屋顶"
		elif absf(p.x-5)<1.55 and p.z>2 and p.z<8:hint="西院　·　朝南逐级跳上屋顶"
		elif p.z>13:hint="井边" if p.x<9 else ("陶坊后街" if p.x>21 else "晾场")
		elif p.x>27 and p.z> -3:hint="东巷　·　北行至林口"
		elif p.z>7:hint="南铺"
		elif p.x<2 and p.z>0:hint="桑下驿　·　南行至井边"
		elif p.x>11 and p.z> -9.55:hint="千鸟森"
		else:hint="沿街至市场东口"
		if not woods and view==1:hint=hint.replace("朝南","向前").replace("朝北","向后")
		if here=="古观象台":hint=""
		if not woods and vendors.visible and (vendors.close or (p.x>11 and p.x<27 and p.z> -3 and p.z<8)):
			hint="借盆　·　"+("已暂停" if hold else vendors.status())
		if hint!=last_hint:
			last_hint=hint
			JavaScriptBridge.eval("window.pathLabel.textContent="+JSON.stringify(hint),true)
	if probe and Engine.get_process_frames()%2==0:
		JavaScriptBridge.eval("window.sunQA="+JSON.stringify(solar.sample()),true)
		var v=vendors
		JavaScriptBridge.eval("window.flockState="+JSON.stringify([flock.launches,flock.elapsed,airborne]),true)
		JavaScriptBridge.eval("window.chatState="+JSON.stringify([speech.talker,speech.target,speech.answer,speech.heard.has("basin"),speech.bubble,speech.nearby.size(),v.interrupted,speech.listening,speech.sample,speech.heard.keys(),speech.locals.shown.keys()]) ,true)
		var sample=[v.state,v.elapsed,v.blocked,v.holder,v.transfers,v.placements,v.swap,v.cheeks,v.pair[0].body.position.x,v.pair[1].body.position.x,v.basin.position.x,v.basin.position.z,cam.size,v.pair[1].body.rotation.y,v.pair[0].arms[0].rotation.x,v.pair[1].arms[1].rotation.x,v.pair[0].head.rotation.y,v.pair[1].head.rotation.y]
		JavaScriptBridge.eval("window.stallState="+JSON.stringify(sample),true)
		JavaScriptBridge.eval("window.trailState="+JSON.stringify([woods,actor.position.x,actor.position.z,actor.position.y,lens,rite,transfer,crossings,auto_tick,actor.rotation.y,gate_lock,crowd,jump,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)]),true)
	if auto_tick>=0 and not hold:
		var now=Time.get_ticks_usec()
		var ms=(now-frame_last)/1000.
		frame_last=now
		stats.append(ms)
		if ms>50:hits+=1
		draw_peak=maxi(draw_peak,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		prim_peak=maxi(prim_peak,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
