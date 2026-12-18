extends CanvasLayer

const CREAM := Color("fff1cb")
const TEAL := Color("8cd4c0")
const FONT := preload("res://assets/panel.ttf")
var panel: PanelContainer
var fps: Label
var menu: Button
var main: Node

func _box(bg: Color, line := Color("ffffff19")) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = bg
	b.set_border_width_all(1)
	b.border_color = line
	b.set_corner_radius_all(7)
	b.content_margin_left = 15
	b.content_margin_right = 15
	b.content_margin_top = 9
	b.content_margin_bottom = 9
	return b

func _label(parent: Control, value: String, col: Color, pt := 16) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", pt)
	label.add_theme_color_override("font_color", col)
	parent.add_child(label)
	return label

func _button(parent: Control, value: String, action: Callable) -> Button:
	var b := Button.new()
	parent.add_child(b)
	b.focus_mode = Control.FOCUS_NONE
	b.text = value
	b.pressed.connect(action)
	b.add_theme_stylebox_override("normal", _box(Color("14292af0")))
	b.add_theme_stylebox_override("hover", _box(Color("244849"), TEAL))
	b.add_theme_stylebox_override("pressed", _box(Color("316862")))
	b.add_theme_color_override("font_color", CREAM)
	return b

func _row(parent: Control, label: String, obj: Object, key: String, lo: float, hi: float, step: float, unit: String) -> void:
	var line := HBoxContainer.new()
	parent.add_child(line)
	_label(line, label, CREAM).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var readout := _label(line, "", TEAL)
	var slider := HSlider.new()
	slider.min_value = lo
	slider.max_value = hi
	slider.step = step
	slider.value = obj.get(key)
	slider.focus_mode = Control.FOCUS_NONE
	slider.custom_minimum_size.y = 22
	parent.add_child(slider)
	var bar := _box(Color("486461"))
	bar.content_margin_top = 2
	bar.content_margin_bottom = 2
	var fill := bar.duplicate()
	fill.bg_color = TEAL
	slider.add_theme_stylebox_override("slider",bar)
	slider.add_theme_stylebox_override("grabber_area",fill)
	slider.add_theme_stylebox_override("grabber_area_highlight",fill)
	var update := func(v: float) -> void:
		obj.set(key,v)
		readout.text = ("%d" % roundi(v*100) if unit=="%" else str(snappedf(v,step))) + unit
	slider.value_changed.connect(update)
	update.call(slider.value)

func _plate(parent: Control) -> PanelContainer:
	var item := PanelContainer.new()
	item.add_theme_stylebox_override("panel", _box(Color("102526ed")))
	parent.add_child(item)
	return item

func setup(scene: Node) -> void:
	main = scene
	var root := Control.new()
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = Theme.new()
	root.theme.default_font = FONT
	root.theme.default_font_size = 16
	var title := _plate(root)
	title.position = Vector2(22,20)
	var header := HBoxContainer.new()
	title.add_child(header)
	header.add_theme_constant_override("separation",13)
	_label(header,"大荒轮回录",CREAM,21)
	_label(header,"／  空间试走   P0-01",TEAL,14)
	var toolbar := HBoxContainer.new()
	root.add_child(toolbar)
	toolbar.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	toolbar.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	toolbar.offset_right = -22
	toolbar.offset_top = 20
	toolbar.add_theme_constant_override("separation",8)
	fps = _label(_plate(toolbar),"-- FPS",TEAL,15)
	fps.custom_minimum_size.x = 66
	fps.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu = _button(toolbar,"调试   Tab", toggle)
	_button(toolbar,"重置   R", main.reset_field)
	var guide := _plate(root)
	guide.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	guide.grow_vertical = Control.GROW_DIRECTION_BEGIN
	guide.offset_bottom = -20
	guide.offset_left = 22
	_label(guide,"W A S D    移动     /     组合键斜行",CREAM,15)
	panel = _plate(root)
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	panel.offset_right = -22
	panel.offset_top = 80
	var form := VBoxContainer.new()
	panel.add_child(form)
	form.custom_minimum_size.x = 263
	form.add_theme_constant_override("separation",7)
	_label(form,"试走参数",TEAL,20)
	var cam := main.get_node("Camera")
	_row(form,"镜头俯角",cam,"pitch",30,68,1,"°")
	_row(form,"正交视野高度",cam,"size",12,24,0.5," m")
	_row(form,"跟随速度",cam,"follow_rate",1,16,0.5,"")
	_row(form,"移动速度",main.get_node("Traveler"),"speed",2,8,0.1," m/s")
	_row(form,"遮挡透明度",cam,"fade",0,1,0.01,"%")
	_label(form,"重置回到出生点，保留当前参数",Color("b5c8ba"),14)
	close_panel()

func _process(_delta: float) -> void:
	fps.text = str(roundi(Engine.get_frames_per_second())) + " FPS"

func close_panel() -> void:
	panel.hide()
	menu.text = "调试   Tab"

func toggle() -> void:
	panel.visible = not panel.visible
	menu.text = "收起   Tab" if panel.visible else "调试   Tab"
