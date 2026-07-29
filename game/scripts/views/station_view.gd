extends Control

var station_id := ""

func configure(payload: Dictionary) -> void:
	station_id = str(payload.get("station_id", "radio"))

func _ready() -> void:
	DeadSignalUI.background(self, "", Color("#11151b"))
	var panel := DeadSignalUI.panel()
	panel.position = Vector2(44, 28)
	panel.size = Vector2(552, 304)
	add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	panel.add_child(column)
	match station_id:
		"radio":
			_build_radio(column)
		"artifacts":
			_build_artifacts(column)
		"town_map":
			_build_town(column)
		_:
			column.add_child(DeadSignalUI.title("AGENCY STATION"))
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(spacer)
	column.add_child(DeadSignalUI.button("RETURN TO HEADQUARTERS", func() -> void: SceneRouter.go("headquarters"), Vector2(0, 42)))

func _build_radio(column: VBoxContainer) -> void:
	column.add_child(DeadSignalUI.title("RADIO DESK"))
	var repaired := bool(GameState.profile.headquarters.radio_repaired)
	column.add_child(DeadSignalUI.wrapped_label(
		"REPAIRED • stable waveform display online" if repaired else "UNREPAIRED • complete two cases to rebuild the receiver",
		11,
		DeadSignalUI.CYAN if repaired else DeadSignalUI.MUTED
	))
	column.add_child(DeadSignalUI.label("BLACK FREQUENCY FRAGMENTS  %d / 3" % GameState.profile.radio_fragments.size(), 14, DeadSignalUI.AMBER))
	for index: int in range(3):
		var text := "▰ Fragment %d recovered" % (index + 1) if index < GameState.profile.radio_fragments.size() else "▱ No coherent signal"
		column.add_child(DeadSignalUI.label(text, 12, DeadSignalUI.PAPER if index < GameState.profile.radio_fragments.size() else DeadSignalUI.MUTED))
	if GameState.profile.radio_fragments.size() >= 3:
		column.add_child(DeadSignalUI.wrapped_label("TEASER: All three fragments contain the same hidden fourth voice.", 12, DeadSignalUI.DANGER))

func _build_artifacts(column: VBoxContainer) -> void:
	column.add_child(DeadSignalUI.title("ARTIFACT SHELF"))
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	column.add_child(grid)
	for artifact: Dictionary in ContentDatabase.ARTIFACTS:
		var slot := DeadSignalUI.panel()
		slot.custom_minimum_size = Vector2(160, 82)
		var row := HBoxContainer.new()
		slot.add_child(row)
		row.add_child(DeadSignalUI.texture_icon(artifact.icon, Vector2(38, 38)))
		var found: bool = GameState.profile.artifacts.has(artifact.id)
		var copy := DeadSignalUI.wrapped_label(
			"%s\n%s" % [artifact.name if found else "Empty position", artifact.description if found else "Recovered artifacts appear here."],
			9,
			DeadSignalUI.PAPER if found else DeadSignalUI.MUTED
		)
		copy.custom_minimum_size.x = 108
		row.add_child(copy)
		grid.add_child(slot)

func _build_town(column: VBoxContainer) -> void:
	column.add_child(DeadSignalUI.title("TOWN MAP"))
	for location: Dictionary in ContentDatabase.LOCATIONS:
		var condition := str(GameState.profile.town.locations.get(location.id, "unknown")).to_upper()
		column.add_child(DeadSignalUI.label("%s  •  %s  •  %s" % [location.district.to_upper(), location.name, condition], 12, DeadSignalUI.PAPER))
	column.add_child(HSeparator.new())
	for resident_id: String in ContentDatabase.RESIDENTS:
		var resident: Dictionary = ContentDatabase.RESIDENTS[resident_id]
		var state: Dictionary = GameState.profile.residents[resident_id]
		var memory := str(state.memory)
		column.add_child(DeadSignalUI.wrapped_label("%s • TRUST %d\n%s" % [
			resident.name, int(state.trust), memory if not memory.is_empty() else state.current_concern
		], 10, DeadSignalUI.MUTED))
