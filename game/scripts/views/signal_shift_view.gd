extends Control

var practice := false
var world: SignalShiftCanvas
var action_button: Button
var result_overlay: Control


func configure(payload: Dictionary) -> void:
	practice = bool(payload.get("practice", false))


func _ready() -> void:
	world = SignalShiftCanvas.new()
	world.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	world.configure(practice)
	world.shift_over.connect(_show_result)
	world.action_context_changed.connect(_set_action_context)
	add_child(world)

	action_button = Button.new()
	action_button.text = "A\nPICK"
	action_button.position = Vector2(554, 266)
	action_button.size = Vector2(72, 72)
	action_button.add_theme_font_size_override("font_size", 14)
	action_button.add_theme_color_override("font_color", DeadSignalUI.PAPER)
	action_button.add_theme_color_override("font_pressed_color", DeadSignalUI.AMBER)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#111a20d9")
	normal.border_color = Color("#d8cfb2aa")
	normal.set_border_width_all(2)
	normal.corner_radius_top_left = 36
	normal.corner_radius_top_right = 36
	normal.corner_radius_bottom_left = 36
	normal.corner_radius_bottom_right = 36
	var pressed := normal.duplicate()
	pressed.bg_color = Color("#2b383c")
	pressed.border_color = DeadSignalUI.AMBER
	action_button.add_theme_stylebox_override("normal", normal)
	action_button.add_theme_stylebox_override("hover", normal)
	action_button.add_theme_stylebox_override("pressed", pressed)
	action_button.button_down.connect(world.action_started)
	action_button.button_up.connect(world.action_ended)
	add_child(action_button)

	var help := DeadSignalUI.button("?", _show_quick_help, Vector2(34, 32))
	help.position = Vector2(561, 61)
	add_child(help)
	var exit := DeadSignalUI.button("Ⅱ", _confirm_exit, Vector2(34, 32))
	exit.position = Vector2(599, 61)
	add_child(exit)

	world.start_shift()


func _set_action_context(label: String, color: Color) -> void:
	action_button.text = "A\n%s" % label
	action_button.add_theme_color_override("font_color", color)


func _show_result(result: Dictionary) -> void:
	action_button.disabled = true
	result_overlay = ColorRect.new()
	result_overlay.color = Color("#071014e8")
	result_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(result_overlay)

	var panel := DeadSignalUI.panel()
	panel.position = Vector2(154, 54)
	panel.size = Vector2(332, 252)
	result_overlay.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	panel.add_child(column)

	var heading := DeadSignalUI.title("SHIFT COMPLETE")
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(heading)
	var stars := int(result.stars)
	var stars_label := DeadSignalUI.label(
		("★".repeat(stars) + "☆".repeat(3 - stars)),
		30,
		DeadSignalUI.AMBER
	)
	stars_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(stars_label)
	var score_label := DeadSignalUI.label("%04d" % int(result.score), 28, DeadSignalUI.PAPER)
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(score_label)
	var stats := DeadSignalUI.label(
		"◈ %d SENT     BEST %04d" % [int(result.deliveries), int(result.best_score)],
		11,
		DeadSignalUI.CYAN
	)
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(stats)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(spacer)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	column.add_child(row)
	row.add_child(DeadSignalUI.button("MENU", func() -> void: SceneRouter.go("main_menu"), Vector2(92, 42)))
	var replay := DeadSignalUI.button("PLAY AGAIN", func() -> void:
		SceneRouter.go("signal_shift", {"practice": practice})
	, Vector2(170, 42))
	replay.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(replay)


func _show_quick_help() -> void:
	world.set_shift_paused(true)
	action_button.disabled = true
	var overlay := ColorRect.new()
	overlay.color = Color("#071014e8")
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)
	var panel := DeadSignalUI.panel()
	panel.position = Vector2(116, 48)
	panel.size = Vector2(408, 264)
	overlay.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	panel.add_child(column)
	column.add_child(DeadSignalUI.title("QUICK GUIDE"))
	for line: String in [
		"① MOVE  —  joystick / WASD / arrows",
		"② FOLLOW  —  arrow points to your next stop",
		"③ ACT  —  press or hold the labeled A button",
		"④ REPEAT  —  PICK → WORK → WORK → SEND",
	]:
		column.add_child(DeadSignalUI.label(line, 12, DeadSignalUI.PAPER))
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(spacer)
	column.add_child(DeadSignalUI.button("RESUME", func() -> void:
		overlay.queue_free()
		action_button.disabled = false
		world.set_shift_paused(false)
	, Vector2(0, 42)))


func _confirm_exit() -> void:
	world.set_shift_paused(true)
	var dialog := ConfirmationDialog.new()
	dialog.title = "End this shift?"
	dialog.dialog_text = "The current score will be saved."
	dialog.ok_button_text = "END SHIFT"
	dialog.confirmed.connect(func() -> void: world.stop_shift())
	dialog.canceled.connect(func() -> void: world.set_shift_paused(false))
	add_child(dialog)
	dialog.popup_centered(Vector2i(360, 150))
