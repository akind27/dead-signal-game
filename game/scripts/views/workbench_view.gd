extends Control

func _ready() -> void:
	DeadSignalUI.background(self, "", Color("#11151b"))
	var panel := DeadSignalUI.panel()
	panel.position = Vector2(72, 34)
	panel.size = Vector2(496, 292)
	add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 9)
	panel.add_child(column)
	column.add_child(DeadSignalUI.title("EQUIPMENT WORKBENCH"))
	column.add_child(DeadSignalUI.label("SIGNAL METER • ONE SLICE UPGRADE", 11, DeadSignalUI.CYAN))
	column.add_child(DeadSignalUI.wrapped_label("Choose one circuit modification. The decision is persistent and changes investigation behavior.", 12, DeadSignalUI.MUTED))
	var current := str(GameState.profile.equipment.signal_meter_upgrade)
	if current == "none":
		column.add_child(DeadSignalUI.button("QUIET CIRCUIT\nSignal Meter pressure cost −3", _choose.bind("quiet_circuit"), Vector2(0, 60)))
		column.add_child(DeadSignalUI.button("WIDE COIL\nHighlights the anchor zone from the start", _choose.bind("wide_coil"), Vector2(0, 60)))
	else:
		var copy := "QUIET CIRCUIT • pressure cost reduced" if current == "quiet_circuit" else "WIDE COIL • anchor zone highlighted"
		column.add_child(DeadSignalUI.label("INSTALLED\n" + copy, 15, DeadSignalUI.AMBER))
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(spacer)
	column.add_child(DeadSignalUI.button("RETURN TO HEADQUARTERS", func() -> void: SceneRouter.go("headquarters"), Vector2(0, 42)))

func _choose(upgrade_id: String) -> void:
	GameState.profile.equipment.signal_meter_upgrade = upgrade_id
	GameState.save_game()
	SceneRouter.go("workbench")
