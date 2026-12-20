extends Node3D
# Scale and palette tests only. Jointed mock-up stays independent of P0-01.
const HEIGHTS = [17.5,12.0,9.0,7.0]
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
var lens := 1
var style := 0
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
	var f=FileAccess.open("res://village.bin",FileAccess.READ)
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
		else:
			add_child(part)
		pieces[key]=part
	if web:
		JavaScriptBridge.eval(FileAccess.get_file_as_string("res://hud.js"),true)
	reset()
	select(1)
	if not DisplayServer.get_name()=="headless": await RenderingServer.frame_post_draw
	print("LAB_READY")

func select(k):
	if k<4: lens=k
	else: style=k-4
	cam.size=HEIGHTS[lens]
	pieces.relief.visible=(style&1)>0
	for m in shades: m.set_shader_parameter("ink",style>=2)
	if web:
		JavaScriptBridge.eval("window.setLab(%d,%d,%s)"%[lens,style,str(hidden)],true)
	update_camera(0.0)

func reset():
	actor.position=SPAWN
	actor.rotation.y=PI
	time=0
	jump=0
	phase=0
	auto_tick=-1
	hold=false
	pose(0,0)
	update_camera(1.0)
	actor.reset_physics_interpolation()
	cam.reset_physics_interpolation()

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		var k=e.physical_keycode
		if k>=KEY_1 and k<=KEY_8: select(k-KEY_1)
		if k==KEY_H:
			hidden=not hidden
			select(lens)
		if k==KEY_R: reset()
		if k==KEY_SPACE and auto_tick<0: hop()
		if k==KEY_T:
			reset()
			auto_tick=0
			stats.clear()
			hits=0
			print("TOUR ",lens," ",style)
		if k==KEY_P: hold=not hold
		if k==KEY_F: actor.rotation.y=0
		if k in [KEY_A,KEY_D,KEY_W,KEY_S]: auto_tick=-1

func hop():
	if jump<=0 and actor.position.z>.4:
		jump=.56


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
	target=target.lerp(actor.position+Vector3(0,.98,-1.56),f)
	cam.position=target+cam.basis.z*34.
	var center=actor.position+Vector3.UP*(.98+.55*sin(jump/.56*PI))
	var mat=shades[2]
	mat.set_shader_parameter("focus",cam.unproject_position(center)/get_viewport().get_visible_rect().size)
	mat.set_shader_parameter("radius",1.46/cam.size)
	mat.set_shader_parameter("hero_depth",-cam.to_local(center).z)

func free_at(x,z):
	if abs(x)>7.12 or z>7.06 or z< -5.08: return false
	if z< -3.48 and abs(x)>1.84: return false
	if z< -.39 and abs(x)>1.78 and abs(x)<2.96: return false
	if z< -1.52 and abs(abs(x)-2.85)<.35 and z> -2.32:return false
	if x>3.15 and x<6.97 and z>0 and z<2.76: return false
	if Vector2(x+4.93,z).length()<1.46: return false
	for j in 7:
		if abs(x+3.52+abs(j-3)*.165)<.559 and abs(z-.28-j*.71)<.585:return false
	return true

func move_actor(dir,speed,dt):
	var p=actor.position
	var d=dir*speed*dt
	if free_at(p.x+d.x,p.z): p.x+=d.x
	if free_at(p.x,p.z+d.y): p.z+=d.y
	if jump>0 and p.z<.1: p.z=.1
	p.y=clampf((-p.z-.70)*.30,0,.9) if abs(p.x)<1.87 else 0.
	if dir.length_squared()>.001:
		actor.rotation.y=lerp_angle(actor.rotation.y,atan2(dir.x,dir.y),1.-exp(-24.*dt))
	var actual=p.distance_to(actor.position)/dt
	actor.position=p
	pose(actual,dt)
	update_camera(1.-exp(-7.*dt))

func _physics_process(dt):
	if web:
		var pick=JavaScriptBridge.eval("window.pickLab",true)
		if pick!=null and pick>=0:
			select(int(pick))
			JavaScriptBridge.eval("window.pickLab=-1",true)
	if hold:return
	time+=dt
	jump=maxf(0,jump-dt)
	var d=Vector2(int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A)),int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W))).normalized()
	var speed=4.8 if Input.is_physical_key_pressed(KEY_SHIFT) else 2.5
	if auto_tick>=0:
		var t=auto_tick
		speed=2.5
		d=Vector2.ZERO
		if t<60:d=Vector2.UP
		elif t<134:d=Vector2.LEFT
		elif t<189:d=Vector2.UP
		elif t<202:d=Vector2.LEFT
		elif t<237:d=Vector2.UP
		elif t<272:d=Vector2.DOWN
		elif t<285:d=Vector2.RIGHT
		elif t<340:d=Vector2.DOWN
		elif t<414:d=Vector2.RIGHT
		elif t<486:
			speed=4.8
			d=Vector2.UP
		elif t<506:pass
		elif t<578:
			speed=4.8
			d=Vector2.DOWN
		elif t<635:d=Vector2.RIGHT
		elif t<689:d=Vector2.DOWN
		elif t==701:hop()
		elif t>=755:
			auto_tick=-2
			stats.sort()
			if stats.size():
				print("TOUR_END ",lens," ",style," frames=",stats.size()," p95=",stats[int(.95*stats.size())]," max=",stats.back()," hitches=",hits," end=",actor.position)
		if t in [236,485,717]:print("CHECK ",t," ",actor.position," jump=",jump)
		if auto_tick>=0:auto_tick+=1
	move_actor(d,speed,dt)

func _process(dt):
	if auto_tick>=0:
		stats.append(dt*1000)
		if dt>.05:hits+=1
	if Engine.get_process_frames()%60==0 and web:
		JavaScriptBridge.eval("window.labStats=[%d,%d,%d,%d,%d,%d]"%[Engine.get_frames_per_second(),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED),auto_tick,lens],true)
