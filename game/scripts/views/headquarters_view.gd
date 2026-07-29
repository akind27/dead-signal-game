extends Control

var world: ImmersiveHeadquartersCanvas

func _ready() -> void:
	DeadSignalUI.background(self, "", Color("#11151b"))

	world = ImmersiveHeadquartersCanvas.new()
	world.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	world.configure(bool(GameState.profile.headquarters.radio_repaired))
	world.station_selected.connect(_open_station)
	add_child(world)

	var header := PanelContainer.new()
	header.position = Vector2(8, 8)
	header.size = Vector2(624, 36)
	var header_style := StyleBoxFlat.new()
	header_style.bg_color = Color("#081014d9")
	header_style.border_color = Color("#64736d")
	header_style.set_border_width_all(1)
	header_style.corner_radius_top_left = 3
	header_style.corner_radius_top_right = 3
	header_style.corner_radius_bottom_left = 3
	header_style.corner_radius_bottom_right = 3
	header_style.content_margin_left = 10
	header_style.content_margin_right = 6
	header.add_theme_stylebox_override("panel", header_style)
	add_child(header)

	var header_row := HBoxContainer.new()
	header_row.add_theme_constant_override("separation", 10)
	header.add_child(header_row)
	header_row.add_child(DeadSignalUI.label("DEAD SIGNAL", 13, DeadSignalUI.PAPER))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(spacer)
	header_row.add_child(DeadSignalUI.label("★ %03d" % int(GameState.profile.reputation), 11, DeadSignalUI.AMBER))
	header_row.add_child(DeadSignalUI.label("⌁ %03d" % int(GameState.profile.research_points), 11, DeadSignalUI.CYAN))
	header_row.add_child(DeadSignalUI.label("◈ %d/3" % GameState.profile.radio_fragments.size(), 11, DeadSignalUI.MUTED))
	if GameState.is_offline:
		header_row.add_child(DeadSignalUI.label("OFFLINE", 10, DeadSignalUI.DANGER))
	var guide := DeadSignalUI.button("?", func() -> void:
		SceneRouter.go("how_to_play", {"return_route": "headquarters"})
	, Vector2(34, 30))
	header_row.add_child(guide)
	var settings := DeadSignalUI.button("⚙", func() -> void: SceneRouter.go("settings", {"return_route": "headquarters"}), Vector2(34, 30))
	header_row.add_child(settings)

	var hint := DeadSignalUI.label("START: TAP THE INCIDENT BOARD • ? FOR GUIDE", 10, DeadSignalUI.PAPER)
	hint.position = Vector2(168, 332)
	hint.size = Vector2(304, 20)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_shadow_color", Color("#071014"))
	hint.add_theme_constant_override("shadow_offset_x", 1)
	hint.add_theme_constant_override("shadow_offset_y", 2)
	add_child(hint)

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
