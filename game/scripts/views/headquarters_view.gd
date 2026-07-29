extends Control

var world: HeadquartersCanvas

func _ready() -> void:
	DeadSignalUI.background(self, "", Color("#11151b"))

	var header := PanelContainer.new()
	header.position = Vector2(0, 0)
	header.size = Vector2(640, 42)
	var header_style := StyleBoxFlat.new()
	header_style.bg_color = Color("#10161ae8")
	header_style.border_color = Color("#39464d")
	header_style.border_width_bottom = 2
	header.add_theme_stylebox_override("panel", header_style)
	add_child(header)

	var header_row := HBoxContainer.new()
	header_row.add_theme_constant_override("separation", 12)
	header.add_child(header_row)
	header_row.add_child(DeadSignalUI.label("DEAD SIGNAL AGENCY", 16, DeadSignalUI.PAPER))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(spacer)
	header_row.add_child(DeadSignalUI.label("REP %03d" % int(GameState.profile.reputation), 12, DeadSignalUI.AMBER))
	header_row.add_child(DeadSignalUI.label("RESEARCH %03d" % int(GameState.profile.research_points), 12, DeadSignalUI.CYAN))
	header_row.add_child(DeadSignalUI.label("FRAGMENTS %d/3" % GameState.profile.radio_fragments.size(), 12, DeadSignalUI.MUTED))
	if GameState.is_offline:
		header_row.add_child(DeadSignalUI.label("OFFLINE", 10, DeadSignalUI.DANGER))
	var settings := DeadSignalUI.button("⚙", func() -> void: SceneRouter.go("settings", {"return_route": "headquarters"}), Vector2(42, 34))
	header_row.add_child(settings)

	world = HeadquartersCanvas.new()
	world.position = Vector2(0, 42)
	world.size = Vector2(640, 258)
	world.configure(bool(GameState.profile.headquarters.radio_repaired))
	world.station_selected.connect(_open_station)
	add_child(world)

	var shortcuts := HBoxContainer.new()
	shortcuts.position = Vector2(8, 306)
	shortcuts.size = Vector2(624, 46)
	shortcuts.add_theme_constant_override("separation", 6)
	add_child(shortcuts)
	for station: Dictionary in [
		{"id": "incident_board", "name": "INCIDENTS"},
		{"id": "journal", "name": "JOURNAL"},
		{"id": "radio", "name": "RADIO"},
		{"id": "workbench", "name": "WORKBENCH"},
		{"id": "artifacts", "name": "ARTIFACTS"},
		{"id": "town_map", "name": "TOWN"},
	]:
		var button := DeadSignalUI.button(station.name, _open_station.bind(station.id), Vector2(96, 42))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		shortcuts.add_child(button)

	if not GameState.profile.town.last_summary.is_empty():
		var update := DeadSignalUI.label(GameState.profile.town.last_summary, 11, DeadSignalUI.MUTED)
		update.position = Vector2(18, 282)
		update.size = Vector2(604, 18)
		update.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(update)

func _open_station(station_id: String) -> void:
	GameState.mark_station_visited(station_id)
	match station_id:
		"incident_board":
			SceneRouter.go("incident_board")
		"journal":
			SceneRouter.go("journal", {"return_route": "headquarters"})
		"workbench":
			SceneRouter.go("workbench")
		_:
			SceneRouter.go("station", {"station_id": station_id})
