extends Control

var return_route := "main_menu"
var first_time := false
var practice := false


func configure(payload: Dictionary) -> void:
	return_route = str(payload.get("return_route", "main_menu"))
	first_time = bool(payload.get("first_time", false))
	practice = bool(payload.get("practice", false))


func _ready() -> void:
	DeadSignalUI.background(self, "res://assets/visual/generated/headquarters.png", Color(0.02, 0.035, 0.045, 0.78))

	var header := HBoxContainer.new()
	header.position = Vector2(18, 12)
	header.size = Vector2(604, 44)
	header.add_theme_constant_override("separation", 10)
	add_child(header)
	header.add_child(DeadSignalUI.button("←", _return_to_game, Vector2(48, 38)))
	header.add_child(DeadSignalUI.title("HOW TO PLAY"))
	var header_spacer := Control.new()
	header_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(header_spacer)
	header.add_child(DeadSignalUI.label("FILL TICKETS BEFORE 00", 10, DeadSignalUI.CYAN))

	var grid := GridContainer.new()
	grid.columns = 2
	grid.position = Vector2(18, 66)
	grid.size = Vector2(604, 232)
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	add_child(grid)
	grid.add_child(_step_card(
		"1", "MOVE",
		"Use WASD or arrow keys. On mobile, drag the round joystick at the lower left.",
		DeadSignalUI.AMBER
	))
	grid.add_child(_step_card(
		"2", "PICK A PACKAGE",
		"Match a ticket's color. Walk to that colored intake bin and press A, Space, or E.",
		DeadSignalUI.CYAN
	))
	grid.add_child(_step_card(
		"3", "FOLLOW THE ICONS",
		"Tickets read left to right. Carry the package to each matching station and hold the action button until its ring fills.",
		DeadSignalUI.GREEN
	))
	grid.add_child(_step_card(
		"4", "SEND & COMBO",
		"Take the finished package to the green dispatch station. Fast consecutive deliveries increase the score combo.",
		DeadSignalUI.DANGER
	))

	var footer := HBoxContainer.new()
	footer.position = Vector2(18, 310)
	footer.size = Vector2(604, 42)
	footer.add_theme_constant_override("separation", 10)
	add_child(footer)
	footer.add_child(DeadSignalUI.wrapped_label(
		"ONE BUTTON: pick up • hold to work • drop • send",
		10,
		DeadSignalUI.MUTED
	))
	var action_text := "START SHIFT →" if first_time else "BACK →"
	footer.add_child(DeadSignalUI.button(action_text, _return_to_game, Vector2(188, 40)))


func _step_card(number: String, heading: String, body: String, accent: Color) -> Control:
	var panel := DeadSignalUI.panel()
	panel.custom_minimum_size = Vector2(297, 111)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	panel.add_child(row)

	var number_label := DeadSignalUI.label(number, 30, accent)
	number_label.custom_minimum_size = Vector2(30, 42)
	number_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	row.add_child(number_label)

	var copy := VBoxContainer.new()
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy.add_theme_constant_override("separation", 4)
	row.add_child(copy)
	copy.add_child(DeadSignalUI.label(heading, 12, accent))
	var body_label := DeadSignalUI.wrapped_label(body, 10, DeadSignalUI.PAPER)
	body_label.custom_minimum_size.y = 64
	copy.add_child(body_label)
	return panel


func _return_to_game() -> void:
	SceneRouter.go(return_route, {"practice": practice} if return_route == "signal_shift" else {})
