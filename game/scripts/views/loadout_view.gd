extends Control

var case_data: Dictionary
var is_practice := false
var selected: Array[String] = ["signal_meter", "recorder", "camera"]
var status_label: Label
var tool_buttons: Dictionary = {}

func configure(payload: Dictionary) -> void:
	case_data = payload.get("case", {})
	is_practice = bool(payload.get("practice", false))

func _ready() -> void:
	DeadSignalUI.background(self, "", Color("#11151b"))
	var title := DeadSignalUI.title("EQUIPMENT LOADOUT")
	title.position = Vector2(22, 14)
	title.size = Vector2(400, 40)
	add_child(title)
	var instruction := DeadSignalUI.wrapped_label("Choose exactly three tools. Every case preserves at least two fair evidence routes.", 12, DeadSignalUI.MUTED)
	instruction.position = Vector2(24, 49)
	instruction.size = Vector2(580, 34)
	add_child(instruction)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.position = Vector2(22, 88)
	grid.size = Vector2(596, 188)
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	add_child(grid)
	for tool: Dictionary in ContentDatabase.TOOLS:
		var card := _tool_card(tool)
		grid.add_child(card)

	status_label = DeadSignalUI.label("", 12, DeadSignalUI.AMBER)
	status_label.position = Vector2(22, 286)
	status_label.size = Vector2(300, 36)
	add_child(status_label)
	_refresh()

	var back := DeadSignalUI.button("BACK", func() -> void: SceneRouter.go("briefing", {"case": case_data, "practice": is_practice}), Vector2(100, 44))
	back.position = Vector2(370, 298)
	add_child(back)
	var start := DeadSignalUI.button("BEGIN CASE", _start_case, Vector2(140, 44))
	start.position = Vector2(478, 298)
	start.name = "StartButton"
	add_child(start)

func _tool_card(tool: Dictionary) -> Control:
	var button := Button.new()
	button.toggle_mode = true
	button.button_pressed = selected.has(tool.id)
	button.custom_minimum_size = Vector2(286, 82)
	button.pressed.connect(_toggle.bind(tool.id))
	tool_buttons[tool.id] = button
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 8)
	button.add_child(row)
	row.add_child(DeadSignalUI.texture_icon(tool.icon, Vector2(42, 42)))
	var copy := VBoxContainer.new()
	copy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	copy.add_child(DeadSignalUI.label(tool.name, 14, DeadSignalUI.PAPER))
	var description := DeadSignalUI.wrapped_label(tool.description, 10, DeadSignalUI.MUTED)
	description.custom_minimum_size = Vector2(215, 34)
	copy.add_child(description)
	row.add_child(copy)
	return button

func _toggle(tool_id: String) -> void:
	if selected.has(tool_id):
		selected.erase(tool_id)
	elif selected.size() < 3:
		selected.append(tool_id)
	else:
		tool_buttons[tool_id].button_pressed = false
	_refresh()

func _refresh() -> void:
	status_label.text = "%d / 3 SELECTED" % selected.size()
	if has_node("StartButton"):
		get_node("StartButton").disabled = selected.size() != 3

func _start_case() -> void:
	if selected.size() != 3:
		return
	if is_practice:
		GameState.profile.daily.practice_count = int(GameState.profile.daily.practice_count) + 1
	case_data["is_practice"] = is_practice
	GameState.begin_case(case_data, selected)
	SceneRouter.go("investigation")
