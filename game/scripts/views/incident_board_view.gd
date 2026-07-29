extends Control

var daily_case: Dictionary
var practice_case: Dictionary

func _ready() -> void:
	DeadSignalUI.background(self, "res://assets/visual/generated/headquarters.png", Color(0.02, 0.035, 0.045, 0.72))
	var generator := DeadSignalCaseGenerator.new(ContentDatabase.get_catalog())
	daily_case = generator.generate(SeedService.daily_seed())
	var practice_index := int(GameState.profile.daily.practice_count)
	practice_case = generator.generate(SeedService.practice_seed(str(GameState.profile.profile_id), practice_index))

	var top := HBoxContainer.new()
	top.position = Vector2(18, 14)
	top.size = Vector2(604, 44)
	add_child(top)
	top.add_child(DeadSignalUI.button("← HQ", func() -> void: SceneRouter.go("headquarters"), Vector2(74, 38)))
	top.add_child(DeadSignalUI.title("INCIDENT BOARD"))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)
	top.add_child(DeadSignalUI.button("⚙", func() -> void: SceneRouter.go("generator_debug"), Vector2(42, 38)))

	var cards := HBoxContainer.new()
	cards.position = Vector2(18, 72)
	cards.size = Vector2(604, 260)
	cards.add_theme_constant_override("separation", 14)
	add_child(cards)
	cards.add_child(_case_card(daily_case, "TODAY'S FREQUENCY", true))
	cards.add_child(_case_card(practice_case, "PRACTICE ARCHIVE", false))

func _case_card(case_data: Dictionary, heading: String, featured: bool) -> Control:
	var panel := DeadSignalUI.panel()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	panel.add_child(column)
	column.add_child(DeadSignalUI.label(heading, 11, DeadSignalUI.CYAN if featured else DeadSignalUI.MUTED))
	var preview := TextureRect.new()
	preview.texture = load(_location_art(str(case_data.location_id)))
	preview.custom_minimum_size = Vector2(0, 122)
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	column.add_child(preview)
	var title_row := HBoxContainer.new()
	title_row.add_child(DeadSignalUI.label(case_data.location_name, 16, DeadSignalUI.PAPER))
	var title_spacer := Control.new()
	title_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(title_spacer)
	title_row.add_child(DeadSignalUI.label(str(case_data.complexity).to_upper(), 9, DeadSignalUI.AMBER))
	column.add_child(title_row)
	column.add_child(DeadSignalUI.label("◉ %s  •  ☎ %s" % [case_data.district, case_data.resident_name], 10, DeadSignalUI.MUTED))
	var button_text := "INVESTIGATE" if featured else "PRACTICE"
	column.add_child(DeadSignalUI.button(button_text, func() -> void:
		SceneRouter.go("briefing", {"case": case_data, "practice": not featured})
	, Vector2(0, 40)))
	return panel

func _location_art(location_id: String) -> String:
	match location_id:
		"farm":
			return "res://assets/visual/generated/farm.png"
		"radio_station":
			return "res://assets/visual/generated/radio-station.png"
		_:
			return "res://assets/visual/generated/motel.png"
