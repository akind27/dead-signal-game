extends Control

var return_route := "main_menu"
var first_time := false


func configure(payload: Dictionary) -> void:
	return_route = str(payload.get("return_route", "main_menu"))
	first_time = bool(payload.get("first_time", false))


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
	header.add_child(DeadSignalUI.label("SOLVE THE CASE BEFORE SIGNAL 100", 10, DeadSignalUI.CYAN))

	var grid := GridContainer.new()
	grid.columns = 2
	grid.position = Vector2(18, 66)
	grid.size = Vector2(604, 232)
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	add_child(grid)
	grid.add_child(_step_card(
		"1", "CHOOSE AN INCIDENT",
		"At headquarters, tap the glowing incident board. Pick Today's Frequency for the daily case or Practice for another case.",
		DeadSignalUI.AMBER
	))
	grid.add_child(_step_card(
		"2", "PACK THREE TOOLS",
		"Choose three instruments. Each detects different evidence. The Signal Meter, Recorder, and Camera are a reliable first loadout.",
		DeadSignalUI.CYAN
	))
	grid.add_child(_step_card(
		"3", "MOVE, SELECT, SCAN",
		"Tap glowing locations to walk. Select a tool at the bottom, then tap a trace or SCAN. Every move and scan raises Signal Pressure.",
		DeadSignalUI.GREEN
	))
	grid.add_child(_step_card(
		"4", "DIAGNOSE & CONTAIN",
		"Open the Journal. Match the anomaly, its anchor, and the containment protocol from your evidence. Finish containment before Signal reaches 100.",
		DeadSignalUI.DANGER
	))

	var footer := HBoxContainer.new()
	footer.position = Vector2(18, 310)
	footer.size = Vector2(604, 42)
	footer.add_theme_constant_override("separation", 10)
	add_child(footer)
	footer.add_child(DeadSignalUI.wrapped_label(
		"Daily cases build reputation, research, artifacts, resident trust, and radio fragments.",
		10,
		DeadSignalUI.MUTED
	))
	var action_text := "GO TO HEADQUARTERS →" if first_time else "BACK TO GAME →"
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
	SceneRouter.go(return_route)
