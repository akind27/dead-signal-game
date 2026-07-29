extends Control

var daily_case: Dictionary
var practice_case: Dictionary

func _ready() -> void:
	DeadSignalUI.background(self, "", Color("#11151b"))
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
	top.add_child(DeadSignalUI.button("SEED DEBUG", func() -> void: SceneRouter.go("generator_debug"), Vector2(108, 38)))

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
	column.add_theme_constant_override("separation", 7)
	panel.add_child(column)
	column.add_child(DeadSignalUI.label(heading, 11, DeadSignalUI.CYAN if featured else DeadSignalUI.MUTED))
	column.add_child(DeadSignalUI.label(case_data.location_name, 18, DeadSignalUI.PAPER))
	column.add_child(DeadSignalUI.label("%s • %s" % [case_data.district, case_data.complexity], 11, DeadSignalUI.AMBER))
	var briefing := DeadSignalUI.label(case_data.briefing, 13, DeadSignalUI.PAPER)
	briefing.custom_minimum_size.y = 66
	column.add_child(briefing)
	column.add_child(DeadSignalUI.label("REPORTER  %s" % case_data.resident_name.to_upper(), 11, DeadSignalUI.MUTED))
	column.add_child(DeadSignalUI.label("COMPLICATION  %s" % case_data.complication.to_upper(), 10, DeadSignalUI.MUTED))
	var button_text := "OPEN FEATURED CASE" if featured else "OPEN PRACTICE CASE"
	column.add_child(DeadSignalUI.button(button_text, func() -> void:
		SceneRouter.go("briefing", {"case": case_data, "practice": not featured})
	, Vector2(0, 44)))
	return panel
