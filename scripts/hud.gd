extends CanvasLayer

var player
var health_bar: ProgressBar
var health_text: Label
var ammo_label: Label
var wave_label: Label
var enemy_label: Label
var status_label: Label
var fire_button: Button
var reload_button: Button
var restart_button: Button
var jump_button: Button
var joystick_base: Panel
var joystick_knob: Panel
var move_touch_id: int = -1
var look_touch_id: int = -1
var move_origin: Vector2 = Vector2.ZERO
var move_vector: Vector2 = Vector2.ZERO
var touch_enabled: bool = false

func _ready() -> void:
	_build_ui()
	touch_enabled = OS.has_feature("mobile")
	joystick_base.visible = touch_enabled
	if touch_enabled:
		status_label.text = "LEFT SIDE MOVE  |  RIGHT SIDE AIM  |  FIRE / RELOAD"

func bind_player(value) -> void:
	player = value
	fire_button.pressed.connect(player.fire)
	reload_button.pressed.connect(player.reload)
	jump_button.pressed.connect(player.jump)

func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)

	wave_label = _label(root, "WAVE 1", Vector2(0, 18), Vector2(220, 38), 24, HORIZONTAL_ALIGNMENT_CENTER)
	wave_label.anchor_left = 0.5
	wave_label.anchor_right = 0.5
	wave_label.offset_left = -110
	wave_label.offset_right = 110
	enemy_label = _label(root, "HOSTILES 0", Vector2(0, 52), Vector2(220, 26), 14, HORIZONTAL_ALIGNMENT_CENTER)
	enemy_label.anchor_left = 0.5
	enemy_label.anchor_right = 0.5
	enemy_label.offset_left = -110
	enemy_label.offset_right = 110

	health_text = _label(root, "HEALTH 100", Vector2(24, 24), Vector2(220, 26), 16)
	health_bar = ProgressBar.new()
	health_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	health_bar.position = Vector2(24, 54)
	health_bar.size = Vector2(220, 16)
	health_bar.show_percentage = false
	health_bar.max_value = 100
	health_bar.value = 100
	root.add_child(health_bar)
	ammo_label = _label(root, "AMMO  12  /  84", Vector2(24, 82), Vector2(220, 32), 20)
	status_label = _label(root, "WASD MOVE  |  MOUSE AIM  |  CLICK FIRE  |  R RELOAD", Vector2(24, -38), Vector2(540, 26), 13)
	status_label.anchor_top = 1.0
	status_label.anchor_bottom = 1.0

	var crosshair := _label(root, "+", Vector2.ZERO, Vector2(24, 32), 28, HORIZONTAL_ALIGNMENT_CENTER)
	crosshair.anchor_left = 0.5
	crosshair.anchor_top = 0.5
	crosshair.anchor_right = 0.5
	crosshair.anchor_bottom = 0.5
	crosshair.offset_left = -12
	crosshair.offset_top = -18
	crosshair.offset_right = 12
	crosshair.offset_bottom = 14

	fire_button = _button(root, "FIRE", Vector2(-132, -150), Vector2(108, 108))
	fire_button.anchor_left = 1.0
	fire_button.anchor_top = 1.0
	fire_button.anchor_right = 1.0
	fire_button.anchor_bottom = 1.0
	reload_button = _button(root, "RELOAD", Vector2(-250, -112), Vector2(100, 64))
	reload_button.anchor_left = 1.0
	reload_button.anchor_top = 1.0
	reload_button.anchor_right = 1.0
	reload_button.anchor_bottom = 1.0

	restart_button = _button(root, "RESTART", Vector2(-90, 70), Vector2(180, 56))
	restart_button.anchor_left = 0.5
	restart_button.anchor_top = 0.5
	restart_button.anchor_right = 0.5
	restart_button.anchor_bottom = 0.5
	restart_button.offset_left = -90
	restart_button.offset_top = 70
	restart_button.offset_right = 90
	restart_button.offset_bottom = 126
	restart_button.visible = false
	restart_button.pressed.connect(_restart_game)

	joystick_base = Panel.new()
	joystick_base.position = Vector2(34, -178)
	joystick_base.size = Vector2(136, 136)
	joystick_base.anchor_top = 1.0
	joystick_base.anchor_bottom = 1.0
	joystick_base.offset_left = 34
	joystick_base.offset_top = -178
	joystick_base.offset_right = 170
	joystick_base.offset_bottom = -42
	joystick_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var base_style := StyleBoxFlat.new()
	base_style.bg_color = Color(0.12, 0.16, 0.2, 0.48)
	base_style.corner_radius_top_left = 68
	base_style.corner_radius_top_right = 68
	base_style.corner_radius_bottom_left = 68
	base_style.corner_radius_bottom_right = 68
	base_style.border_width_left = 2
	base_style.border_width_top = 2
	base_style.border_width_right = 2
	base_style.border_width_bottom = 2
	base_style.border_color = Color(0.72, 0.8, 0.88, 0.65)
	joystick_base.add_theme_stylebox_override("panel", base_style)
	root.add_child(joystick_base)

	joystick_knob = Panel.new()
	joystick_knob.position = Vector2(41, 41)
	joystick_knob.size = Vector2(54, 54)
	joystick_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var knob_style := StyleBoxFlat.new()
	knob_style.bg_color = Color(0.72, 0.8, 0.88, 0.8)
	knob_style.corner_radius_top_left = 27
	knob_style.corner_radius_top_right = 27
	knob_style.corner_radius_bottom_left = 27
	knob_style.corner_radius_bottom_right = 27
	joystick_knob.add_theme_stylebox_override("panel", knob_style)
	joystick_base.add_child(joystick_knob)

	jump_button = _button(root, "JUMP", Vector2(-250, -196), Vector2(86, 72))
	jump_button.anchor_left = 1.0
	jump_button.anchor_top = 1.0
	jump_button.anchor_right = 1.0
	jump_button.anchor_bottom = 1.0

func _label(parent: Control, value: String, pos: Vector2, dimensions: Vector2, font_size: int, alignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label := Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.text = value
	label.position = pos
	label.size = dimensions
	label.horizontal_alignment = alignment
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color(0.9, 0.94, 0.98))
	parent.add_child(label)
	return label

func _button(parent: Control, value: String, pos: Vector2, dimensions: Vector2) -> Button:
	var button := Button.new()
	button.text = value
	button.position = pos
	button.size = dimensions
	button.add_theme_font_size_override("font_size", 18)
	parent.add_child(button)
	return button

func set_health(current: int, maximum: int) -> void:
	if not is_instance_valid(health_bar):
		return
	health_bar.max_value = maximum
	health_bar.value = current
	health_text.text = "HEALTH %d" % current

func set_ammo(current: int, reserve: int) -> void:
	if is_instance_valid(ammo_label):
		ammo_label.text = "AMMO  %02d  /  %02d" % [current, reserve]

func set_wave(value: int) -> void:
	wave_label.text = "WAVE %02d" % value

func set_enemy_count(value: int) -> void:
	enemy_label.text = "HOSTILES %02d" % value

func show_game_over(final_wave: int) -> void:
	status_label.text = "MISSION FAILED  |  REACHED WAVE %d" % final_wave
	status_label.add_theme_color_override("font_color", Color(1.0, 0.35, 0.25))
	restart_button.visible = true

func _restart_game() -> void:
	get_tree().reload_current_scene()

func _input(event: InputEvent) -> void:
	if not touch_enabled or not is_instance_valid(player):
		return
	var screen := get_viewport().get_visible_rect().size
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x > screen.x - 270.0 and event.position.y > screen.y - 190.0:
				return
			if event.position.x < screen.x * 0.46 and event.position.y > screen.y * 0.42:
				move_touch_id = event.index
				move_origin = event.position
				move_vector = Vector2.ZERO
				player.set_mobile_move(move_vector)
				joystick_knob.position = Vector2(41, 41)
			else:
				look_touch_id = event.index
		else:
			if event.index == move_touch_id:
				move_touch_id = -1
				move_vector = Vector2.ZERO
				player.set_mobile_move(move_vector)
				joystick_knob.position = Vector2(41, 41)
			if event.index == look_touch_id:
				look_touch_id = -1
	elif event is InputEventScreenDrag:
		if event.index == move_touch_id:
			move_vector = ((event.position - move_origin) / 72.0).limit_length(1.0)
			player.set_mobile_move(move_vector)
			joystick_knob.position = Vector2(41, 41) + move_vector * 35.0
		elif event.index == look_touch_id:
			player.rotate_from_touch(event.relative)
