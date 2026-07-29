extends Control

var case_data: Dictionary
var is_practice := false

func configure(payload: Dictionary) -> void:
	case_data = payload.get("case", {})
	is_practice = bool(payload.get("practice", false))

func _ready() -> void:
	DeadSignalUI.background(self, _location_art(str(case_data.get("location_id", "motel"))), Color(0.02, 0.035, 0.045, 0.54))
	var panel := DeadSignalUI.panel()
	panel.position = Vector2(38, 112)
	panel.size = Vector2(564, 224)
	add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	panel.add_child(column)
	column.add_child(DeadSignalUI.label("PRACTICE ARCHIVE" if is_practice else "FEATURED DAILY CASE", 11, DeadSignalUI.CYAN))
	column.add_child(DeadSignalUI.label(case_data.location_name, 24, DeadSignalUI.PAPER))
	column.add_child(DeadSignalUI.label("◉ %s  •  ☎ %s  •  △ %s" % [
		case_data.district, case_data.resident_name, str(case_data.complexity).to_upper()
	], 11, DeadSignalUI.AMBER))
	var briefing := DeadSignalUI.wrapped_label(case_data.briefing, 13, DeadSignalUI.PAPER)
	briefing.custom_minimum_size.y = 42
	column.add_child(briefing)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	column.add_child(row)
	row.add_child(DeadSignalUI.button("←", func() -> void: SceneRouter.go("incident_board"), Vector2(60, 42)))
	var proceed := DeadSignalUI.button("CHOOSE GEAR →", func() -> void:
		SceneRouter.go("loadout", {"case": case_data, "practice": is_practice})
	, Vector2(220, 42))
	proceed.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(proceed)

func _location_art(location_id: String) -> String:
	match location_id:
		"farm":
			return "res://assets/visual/generated/farm.png"
		"radio_station":
			return "res://assets/visual/generated/radio-station.png"
		_:
			return "res://assets/visual/generated/motel.png"
