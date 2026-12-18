extends Camera3D

@export_range(30, 68, 1) var pitch := 48.0
@export_range(1, 16, 0.5) var follow_rate := 7.0
@export_range(0, 1, 0.01) var fade := 0.84
@onready var traveler: CharacterBody3D = $"../Traveler"
var focus := Vector3.ZERO
var active := {}
var originals := {}
var hits := {}
const FILTERS := [&"crown", &"trunk", &"pillar", &"wall"]
const VEIL := preload("res://camera/veil.gdshader")

func _ready() -> void:
	for group in FILTERS:
		for body in get_tree().get_nodes_in_group(group):
			var materials := {}
			for child in body.get_children():
				if child is MeshInstance3D:
					var mat := ShaderMaterial.new()
					mat.shader = VEIL
					mat.set_shader_parameter("tint", child.material_override.albedo_color)
					materials[child] = [child.material_override, mat]
			originals[body] = materials
	if OS.has_feature("web"):
		_warm_up_veil()

# WebGL links the cutaway shader on first draw. Draw a small test mesh
# beneath the spawn floor once, before the player reaches the first wall.
func _warm_up_veil() -> void:
	var sample_mesh := MeshInstance3D.new()
	sample_mesh.mesh = BoxMesh.new()
	var material := ShaderMaterial.new()
	material.shader = VEIL
	material.set_shader_parameter("strength", 0.0)
	sample_mesh.material_override = material
	add_child(sample_mesh)
	sample_mesh.top_level = true
	sample_mesh.global_position = traveler.global_position - Vector3.UP
	await RenderingServer.frame_post_draw
	sample_mesh.queue_free()

func _target() -> Vector3:
	var t := traveler.global_position
	t.z = clampf(t.z - 1.4, -7.9, 9.0)
	t.x = clampf(t.x, -10.0, 10.0)
	return t

func _place() -> void:
	rotation.x = -deg_to_rad(pitch)
	# Keep the traveler inside the central 76% at slow follow / tight zoom.
	var dy := traveler.position.y + 1.0 - focus.y
	var offset := (traveler.position.z - focus.z) * sin(-rotation.x) - dy * cos(rotation.x)
	focus.z += (offset - clampf(offset, -size * 0.38, size * 0.38)) / sin(-rotation.x)
	var limit := size * get_viewport().get_visible_rect().size.aspect() * 0.38
	focus.x = clampf(focus.x, traveler.position.x - limit, traveler.position.x + limit)
	global_position = focus + basis.z * 36.0

func snap() -> void:
	for body in active:
		_restore(body)
	active.clear()
	hits.clear()
	focus = _target()
	_place()
	reset_physics_interpolation()

func _restore(body: Node3D) -> void:
	for mesh in originals[body]:
		mesh.material_override = originals[body][mesh][0]

func _physics_process(delta: float) -> void:
	focus = focus.lerp(_target(), 1.0 - exp(-follow_rate * delta))
	_place()
	hits.clear()
	var space := get_world_3d().direct_space_state
	# Orthographic rays are parallel. March from the body toward the lens,
	# excluding each hit so layered branches can fade independently.
	for h in [0.45, 1.18, 1.75]:
		var origin: Vector3 = traveler.position + Vector3.UP * float(h)
		var omit: Array[RID] = [traveler.get_rid()]
		var query := PhysicsRayQueryParameters3D.create(origin, origin + basis.z * 27.0, 3)
		query.collide_with_areas = true
		query.hit_from_inside = true
		for layer in 9:
			query.exclude = omit
			var hit := space.intersect_ray(query)
			if hit.is_empty(): break
			omit.append(hit.rid)
			var item: Node3D = hit.collider
			if originals.has(item):
				hits[item] = true
				if not active.has(item): active[item] = 0.0
	var screen := get_viewport().get_visible_rect().size
	var center := unproject_position(traveler.position + Vector3.UP) / screen
	for item in active.keys():
		var value := move_toward(float(active[item]), fade if hits.has(item) else 0.0, delta * 5)
		if value <= 0:
			_restore(item)
			active.erase(item)
			continue
		active[item] = value
		for mesh in originals[item]:
			var mat: ShaderMaterial = originals[item][mesh][1]
			if mesh.material_override != mat: mesh.material_override = mat
			mat.set_shader_parameter("center", center)
			mat.set_shader_parameter("aspect", screen.aspect())
			mat.set_shader_parameter("strength", value)
