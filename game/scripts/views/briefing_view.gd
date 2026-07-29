extends Control

var case_data: Dictionary
var is_practice := false

func configure(payload: Dictionary) -> void:
	case_data = payload.get("case", {})
	is_practice = bool(payload.get("practice", false))

func _ready() -> void:
	DeadSignalUI.background(self, "res://assets/placeholder/generated/dead_signal_key_art.png", Color(0.04, 0.055, 0.07, 0.7))
	var panel := DeadSignalUI.panel()
	panel.position = Vector2(50, 30)
	panel.size = Vector2(540, 300)
	add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 7)
	panel.add_child(column)
	column.add_child(DeadSignalUI.label("PRACTICE ARCHIVE" if is_practice else "FEATURED DAILY CASE", 11, DeadSignalUI.CYAN))
	column.add_child(DeadSignalUI.title(case_data.location_name))
	column.add_child(DeadSignalUI.label("%s • CASE %s" % [case_data.district, SeedService.case_code(int(case_data.seed))], 11, DeadSignalUI.AMBER))
	var rule := HSeparator.new()
	column.add_child(rule)
	column.add_child(DeadSignalUI.label(case_data.briefing, 16, DeadSignalUI.PAPER))
	column.add_child(DeadSignalUI.label("Reporter: %s\nKnown risk: Signal pressure response\nComplication: %s\nEstimated complexity: %s" % [
		case_data.resident_name, case_data.complication, case_data.complexity
	], 12, DeadSignalUI.MUTED))
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 8
	column.add_child(spacer)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	column.add_child(row)
	row.add_child(DeadSignalUI.button("BACK", func() -> void: SceneRouter.go("incident_board"), Vector2(110, 44)))
	var proceed := DeadSignalUI.button("SELECT EQUIPMENT →", func() -> void:
		SceneRouter.go("loadout", {"case": case_data, "practice": is_practice})
	, Vector2(240, 44))
	proceed.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(proceed)
