extends SceneTree

var scene
var hero
var cam
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(test: bool, message: String) -> void:
	if not test:
		failures += 1
		push_error(message)

func ticks(count: int) -> void:
	for i in count:
		await physics_frame

func key_event(down: bool) -> void:
	var key := InputEventKey.new()
	key.keycode = KEY_W
	key.physical_keycode = KEY_W
	key.pressed = down
	Input.parse_input_event(key)
	Input.flush_buffered_events()

func place(x: float, y: float, z: float) -> void:
	hero.respawn(Vector3(x,y,z))
	cam.snap()
	await ticks(25)

func run() -> void:
	scene = load("res://main.tscn").instantiate()
	root.add_child(scene)
	hero = scene.get_node("Traveler")
	cam = scene.get_node("Camera")
	hero.simulation = true
	for i in 8:
		await place(0,0.05,7.6)
		var axis := Vector2.RIGHT.rotated(i * PI/4).round()
		var start: Vector3 = hero.position
		hero.simulated_axis = axis
		await ticks(20)
		hero.simulated_axis = Vector2.ZERO
		var travel: Vector3 = hero.position - start
		var expected: Vector2 = axis.normalized() * hero.speed / 3.0
		check(Vector2(travel.x,travel.z).distance_to(expected) < 0.01,"direction: "+str(i))
	print("8 axes / 20 ticks per direction verified")
	await place(5.5,1.28,2)
	var top: Vector3 = hero.position
	await ticks(100)
	check(hero.position.distance_to(top)<0.02,"slope slide")
	await place(10,0.91,6)
	hero.simulated_axis = Vector2.RIGHT
	await ticks(36)
	hero.simulated_axis = Vector2.ZERO
	await ticks(24)
	print("After stepping off low platform ",hero.position)
	check(hero.position.x > 12.4 and hero.position.y<0.2,"plinth edge")
	for item in [[-6.1,0,-2.7,"trunk"],[-8.1,0,-3.6,"crown"],[-9,0,3.2,"wall"],[3.4,2.42,-4,"pillar"]]:
		await place(item[0],item[1]+0.05,item[2])
		check(cam.active.keys().any(func(b):return b.is_in_group(item[3])),"miss: "+item[3])
		var start_z: float = hero.position.z
		hero.simulated_axis = Vector2.DOWN
		await ticks(30)
		if item[3]!="crown":check(hero.position.z < start_z+2.1,"penetration: "+item[3])
		hero.simulated_axis = Vector2.LEFT
		await ticks(65)
		hero.simulated_axis = Vector2.ZERO
		await ticks(16)
		scene.reset_field()
		check(cam.active.is_empty() and hero.position.is_equal_approx(scene.spawn),"reset")
		for body in cam.originals:
			for mesh in cam.originals[body]:
				check(mesh.material_override == cam.originals[body][mesh][0],"restore")
	var hud = scene.get_node("HUD")
	hud.toggle()
	var sliders = hud.find_children("*","HSlider",true,false)
	check(sliders.size()==5,"controls")
	for i in sliders.size():
		sliders[i].value = [45,16,5,4,0.73][i]
	scene.reset_field()
	check(cam.pitch==45 and cam.size==16 and cam.follow_rate==5 and hero.speed==4 and is_equal_approx(cam.fade,0.73),"retained settings")
	hero.simulation = false
	await ticks(15)
	key_event(true)
	await ticks(12)
	check(hero.position.z < scene.spawn.z - 0.4,"no physical key motion")
	scene.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT)
	var stopped: float = hero.position.z
	await ticks(12)
	check(absf(hero.position.z - stopped)<0.01,"movement after loss of focus")
	key_event(false)
	scene.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_IN)
	key_event(true)
	await ticks(12)
	check(hero.position.z < stopped - 0.4,"no movement after focus regained")
	key_event(false)
	print("FIELD_CHECK failures=", failures)
	quit(failures)
