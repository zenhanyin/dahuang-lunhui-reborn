extends Node

# Explicit opt-in only. No triggers, waypoints or hints are added to the field.
@onready var main := get_parent()
@onready var hero := main.get_node("Traveler")
@onready var cam := main.get_node("Camera")
var frames: Array[float] = []
var last := 0
var failed := 0
var recording := false
var obscured := {}
var peak := 0.0
var elapsed := 0.0

func _process(_dt: float) -> void:
	var now := Time.get_ticks_usec()
	if recording and last:
		var ms := float(now-last)/1000.0
		frames.append(ms)
		peak = maxf(peak,ms)
		elapsed += ms
		if ms > 50.0:
			print("HITCH ",ms," at ",hero.position)
	last = now

func _physics_process(_dt: float) -> void:
	if recording:
		for body in cam.hits:
			for group in body.get_groups():
				if group in cam.FILTERS: obscured[group] = true

func _shot(tag: String) -> void:
	hero.simulated_axis = Vector2.ZERO
	await get_tree().create_timer(0.48).timeout
	print("SHOT ",tag," ",hero.position," ",cam.hits.keys().map(func(b): return b.name))
	if not OS.has_feature("web") and DisplayServer.get_name() != "headless":
		var args := OS.get_cmdline_user_args()
		if args.size() == 3 and args[1] == "--shots" and not FileAccess.file_exists(args[2].path_join(tag+".png")):
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(args[2].path_join(tag+".png"))
	await get_tree().create_timer(0.35).timeout

func _walk(points: Array) -> void:
	for point in points:
		var goal := Vector2(point[0],point[1])
		var start := Engine.get_physics_frames()
		while true:
			var offset := goal - Vector2(hero.position.x,hero.position.z)
			if offset.length() < 0.105: break
			hero.simulated_axis = Vector2(signf(offset.x) if absf(offset.x) > 0.073 else 0.0,signf(offset.y) if absf(offset.y) > 0.073 else 0.0)
			await get_tree().physics_frame
			if Engine.get_physics_frames()-start > 6 * Engine.physics_ticks_per_second:
				failed += 1
				print("STUCK ",hero.position," -> ",goal)
				hero.simulated_axis = Vector2.ZERO
				return
		hero.simulated_axis = Vector2.ZERO
		if point.size() > 2: await _shot(point[2])

func _ready() -> void:
	hero.simulation = true
	await get_tree().create_timer(0.5).timeout
	print("READY ",Time.get_ticks_msec()," ",get_viewport().get_visible_rect().size," ",RenderingServer.get_video_adapter_name())
	await _shot("start")
	recording = true
	await _walk([[0,7.5],[5.5,7.5],[5.5,2,"ramp"],[5.5,-4],[5.5,-11.5,"lookout"],[5.5,7.5],[0,7.5],[0,12.8]])
	print("MAIN_RETURN ",hero.position)
	main.reset_field()
	await get_tree().physics_frame
	await _walk([[0,7.5],[-6.1,7.5],[-6.1,2.6],[-8.25,2.6],[-8.25,-2.7],[-6.1,-2.7,"tree"],[-6.1,-5],[5.5,-5,"cross"],[-6.1,-5],[-8.25,-3],[-8.25,2.6],[-6.1,2.6],[-6.1,7.5],[0,7.5],[0,12.8]])
	print("BRANCH_RETURN ",hero.position)
	main.reset_field()
	await get_tree().physics_frame
	await _walk([[0,7.5],[-6,7.5],[-6,3.2],[-9,3.2,"wall"],[-6,3.2],[-6,7.5],[5.5,7.5],[5.5,-4],[3.4,-4,"pillar"],[5.5,-4],[5.5,11],[10,11],[10,6,"steps"],[10,11]])
	recording = false
	hero.simulated_axis = Vector2.ZERO
	frames.sort()
	if obscured.size() != cam.FILTERS.size():
		failed += 1
	print("RESULT fail=",failed," hit=",obscured," frames=",frames.size()," ms=",elapsed," fps=",1000*frames.size()/elapsed," p95=",frames[int(frames.size()*.95)]," max=",peak)
	main.reset_field()
	hero.simulation = false
	if not OS.has_feature("web"): get_tree().quit(failed)
