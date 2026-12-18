extends CharacterBody3D

@export_range(2, 8, 0.1) var speed := 4.8
var gait := 0.0
var blocked_keys := {}
var simulation := false
var simulated_axis := Vector2.ZERO
const KEYS := [KEY_W, KEY_A, KEY_S, KEY_D]

func release_input() -> void:
	for key in KEYS:
		if Input.is_physical_key_pressed(key):
			blocked_keys[key] = true
	velocity = Vector3.ZERO

func _input(event: InputEvent) -> void:
	if event is InputEventKey and not event.echo:
		blocked_keys.erase(event.physical_keycode)

func _held(key: Key) -> float:
	return float(not blocked_keys.has(key) and Input.is_physical_key_pressed(key))

func _physics_process(delta: float) -> void:
	var axis := Vector2(_held(KEY_D) - _held(KEY_A), _held(KEY_S) - _held(KEY_W))
	if simulation:
		axis = simulated_axis
	var direction := Vector3(axis.x, 0, axis.y).limit_length()
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	velocity.y = -0.4 if is_on_floor() else velocity.y - 23.0 * delta
	move_and_slide()
	if direction.length_squared() > 0.0:
		$Facing.rotation.y = lerp_angle($Facing.rotation.y, atan2(-direction.x, -direction.z), 1.0 - exp(-22 * delta))
	var stride := minf(get_real_velocity().length() / speed, 1.0)
	gait += delta * speed * 3.2 * stride
	var swing := sin(gait) * 0.58 * stride
	$Facing/Left.rotation.x = swing
	$Facing/Right.rotation.x = -swing
	$Facing/LeftArm.rotation.x = -swing * 0.75
	$Facing/RightArm.rotation.x = swing * 0.75
	$Facing/Scarf.rotation.x = 0.54 - 0.42 * stride + cos(gait * 2) * 0.08
	$Facing.position.y = absf(swing) * 0.08

func respawn(at: Vector3) -> void:
	release_input()
	simulated_axis = Vector2.ZERO
	position = at
	gait = 0
	$Facing.rotation.y = 0
	reset_physics_interpolation()
