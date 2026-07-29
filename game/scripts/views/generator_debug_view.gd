extends Control

var seed_input: LineEdit
var output: RichTextLabel

func _ready() -> void:
	DeadSignalUI.background(self, "", Color("#11151b"))
	var header := HBoxContainer.new()
	header.position = Vector2(18, 12)
	header.size = Vector2(604, 42)
	add_child(header)
	header.add_child(DeadSignalUI.button("← BOARD", func() -> void: SceneRouter.go("incident_board"), Vector2(92, 38)))
	header.add_child(DeadSignalUI.title("GENERATOR DEBUG"))

	var row := HBoxContainer.new()
	row.position = Vector2(20, 62)
	row.size = Vector2(600, 40)
	row.add_theme_constant_override("separation", 8)
	add_child(row)
	seed_input = LineEdit.new()
	seed_input.placeholder_text = "Enter integer seed"
	seed_input.text = str(SeedService.daily_seed())
	seed_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(seed_input)
	row.add_child(DeadSignalUI.button("GENERATE", _generate, Vector2(110, 38)))

	output = RichTextLabel.new()
	output.bbcode_enabled = true
	output.position = Vector2(20, 112)
	output.size = Vector2(600, 226)
	output.add_theme_font_size_override("normal_font_size", 11)
	output.add_theme_color_override("default_color", DeadSignalUI.PAPER)
	add_child(output)
	_generate()

func _generate() -> void:
	var seed := int(seed_input.text)
	var generator := DeadSignalCaseGenerator.new(ContentDatabase.get_catalog())
	var started := Time.get_ticks_usec()
	var case_data := generator.generate(seed)
	var elapsed := Time.get_ticks_usec() - started
	var grid := _graph_text(case_data.zones)
	output.text = (
		"[color=#5fd6ca]SEED[/color] %d  [color=#8f9a91]CODE[/color] %s\n"
		+ "[color=#5fd6ca]TRUTH[/color] %s at %s\n"
		+ "[color=#5fd6ca]ANCHOR[/color] %s • zone %02d\n"
		+ "[color=#5fd6ca]EVIDENCE[/color] %s\n"
		+ "[color=#5fd6ca]CONTAINMENT[/color] %s\n"
		+ "[color=#5fd6ca]GRAPH[/color]\n%s\n"
		+ "[color=#5fd6ca]VALIDATION[/color] %s • reachable %d/%d • unique %s\n"
		+ "[color=#8f9a91]retry %d • fallback %s • generation %.2f ms[/color]"
	) % [
		seed, SeedService.case_code(seed),
		case_data.anomaly_name, case_data.location_name,
		case_data.anchor.name, int(case_data.anchor.zone) + 1,
		", ".join(case_data.evidence.map(func(item: Dictionary) -> String: return item.category_name)),
		case_data.containment_label,
		grid,
		"PASS" if case_data.validation.valid else "FAIL: " + ", ".join(case_data.validation.errors),
		int(case_data.validation.reachable_zones), case_data.zones.size(),
		"YES" if case_data.validation.unique_solution else "NO",
		int(case_data.retry_count), str(case_data.is_fallback),
		elapsed / 1000.0,
	]

func _graph_text(zones: Array) -> String:
	var lines: Array[String] = []
	for y: int in range(3):
		var cells: Array[String] = []
		for x: int in range(4):
			var cell := " · "
			for zone: Dictionary in zones:
				if int(zone.x) == x and int(zone.y) == y:
					var marker := "A" if zone.role == "anchor" else ("E" if zone.role == "evidence" else str(int(zone.id) + 1))
					cell = marker.pad_zeros(2) + " "
					break
			cells.append(cell)
		lines.append("".join(cells))
	return "\n".join(lines)
