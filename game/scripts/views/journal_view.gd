extends Control

var return_route := "headquarters"

func configure(payload: Dictionary) -> void:
	return_route = str(payload.get("return_route", "headquarters"))

func _ready() -> void:
	DeadSignalUI.background(self, "", Color("#11151b"))
	var header := HBoxContainer.new()
	header.position = Vector2(20, 14)
	header.size = Vector2(600, 42)
	add_child(header)
	header.add_child(DeadSignalUI.button("← BACK", func() -> void: SceneRouter.go(return_route), Vector2(84, 38)))
	header.add_child(DeadSignalUI.title("EVIDENCE JOURNAL"))

	var body := HBoxContainer.new()
	body.position = Vector2(20, 68)
	body.size = Vector2(600, 270)
	body.add_theme_constant_override("separation", 12)
	add_child(body)

	var anomalies_panel := DeadSignalUI.panel()
	anomalies_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(anomalies_panel)
	var anomalies_column := VBoxContainer.new()
	anomalies_column.add_theme_constant_override("separation", 8)
	anomalies_panel.add_child(anomalies_column)
	anomalies_column.add_child(DeadSignalUI.label("ANOMALY FILES", 11, DeadSignalUI.CYAN))
	for anomaly: Dictionary in ContentDatabase.ANOMALIES:
		var row := HBoxContainer.new()
		row.add_child(DeadSignalUI.texture_icon(anomaly.icon, Vector2(34, 34)))
		var copy := VBoxContainer.new()
		copy.add_child(DeadSignalUI.label(anomaly.name, 14, DeadSignalUI.PAPER))
		var known_count := 0
		for category: String in anomaly.signature:
			if GameState.profile.journal.evidence.has(category):
				known_count += 1
		copy.add_child(DeadSignalUI.label("%d / 3 signature categories observed" % known_count, 10, DeadSignalUI.MUTED))
		row.add_child(copy)
		anomalies_column.add_child(row)

	var evidence_panel := DeadSignalUI.panel()
	evidence_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(evidence_panel)
	var evidence_column := VBoxContainer.new()
	evidence_column.add_theme_constant_override("separation", 7)
	evidence_panel.add_child(evidence_column)
	evidence_column.add_child(DeadSignalUI.label("DOCUMENTED EVIDENCE", 11, DeadSignalUI.AMBER))
	if GameState.profile.journal.evidence.is_empty():
		evidence_column.add_child(DeadSignalUI.label("No categories documented yet.\nPractice cases add permanent journal knowledge.", 12, DeadSignalUI.MUTED))
	else:
		for category_id: String in GameState.profile.journal.evidence:
			var category: Dictionary = ContentDatabase.EVIDENCE_CATEGORIES.get(category_id, {})
			if category.is_empty():
				continue
			var row := HBoxContainer.new()
			row.add_child(DeadSignalUI.texture_icon(category.icon, Vector2(28, 28)))
			row.add_child(DeadSignalUI.label(category.name, 12, category.color))
			evidence_column.add_child(row)
