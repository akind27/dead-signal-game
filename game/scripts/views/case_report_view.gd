extends Control

func _ready() -> void:
	DeadSignalUI.background(self, "", Color("#11151b"))
	var report: Dictionary = GameState.last_report
	if report.is_empty():
		SceneRouter.go("headquarters")
		return

	var panel := DeadSignalUI.panel()
	panel.position = Vector2(36, 20)
	panel.size = Vector2(568, 320)
	add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	panel.add_child(column)

	var success := bool(report.contained)
	column.add_child(DeadSignalUI.label("CASE REPORT • %s" % str(report.case_id).to_upper(), 10, DeadSignalUI.CYAN))
	column.add_child(DeadSignalUI.title("CONTAINED" if success else "INCIDENT UNRESOLVED"))
	var outcome_color := DeadSignalUI.GREEN if success else DeadSignalUI.AMBER
	column.add_child(DeadSignalUI.label(str(report.outcome).replace("_", " ").to_upper(), 12, outcome_color))
	column.add_child(HSeparator.new())

	var truth := DeadSignalUI.label(
		"TRUTH\n%s • %s\n%s" % [report.correct_anomaly, report.correct_anchor, report.correct_containment],
		12,
		DeadSignalUI.PAPER
	)
	truth.custom_minimum_size.y = 62
	column.add_child(truth)

	var observations: Array = report.get("observations", [])
	var evidence_line := "%d observations documented. Signal pressure ended at %d." % [observations.size(), int(report.pressure)]
	column.add_child(DeadSignalUI.wrapped_label(evidence_line, 11, DeadSignalUI.MUTED))

	var reward := "AGENCY +%d   RESEARCH +%d" % [int(report.reputation), int(report.research)]
	if not str(report.artifact_name).is_empty():
		reward += "   ARTIFACT: %s" % str(report.artifact_name).to_upper()
	column.add_child(DeadSignalUI.wrapped_label(reward, 11, DeadSignalUI.AMBER))
	column.add_child(DeadSignalUI.wrapped_label(report.resident_memory, 11, DeadSignalUI.CYAN))

	if GameState.profile.radio_fragments.size() >= 3:
		var teaser := DeadSignalUI.panel()
		var teaser_copy := DeadSignalUI.wrapped_label("BLACK FREQUENCY\nAll three fragments overlap at 04:13. A fourth voice is underneath them.", 11, DeadSignalUI.DANGER)
		teaser.add_child(teaser_copy)
		column.add_child(teaser)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(spacer)
	column.add_child(DeadSignalUI.button("RETURN TO HEADQUARTERS", func() -> void: SceneRouter.go("headquarters"), Vector2(0, 44)))
