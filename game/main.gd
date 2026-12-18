extends Node3D

@onready var spawn: Vector3 = $Traveler.position
var probe := false

func _ready() -> void:
	$Camera.snap()
	$HUD.setup(self)
	probe = "--probe" in OS.get_cmdline_user_args()
	if OS.has_feature("web"):
		probe = JavaScriptBridge.eval("new URLSearchParams(location.search).get('probe') === 'route'")
	if probe:
		add_child(preload("res://qa/route.gd").new())

func reset_field() -> void:
	$Traveler.respawn(spawn)
	$Camera.snap()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT] and is_node_ready():
		$Traveler.release_input()
		get_viewport().gui_release_focus()

func _unhandled_key_input(event: InputEvent) -> void:
	if event.pressed and not event.echo:
		match event.keycode:
			KEY_R: reset_field()
			KEY_TAB, KEY_F2: $HUD.toggle()
			KEY_ESCAPE: $HUD.close_panel()
