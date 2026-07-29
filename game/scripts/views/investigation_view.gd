extends Control

var case_data: Dictionary
var runtime: Dictionary
var world: ImmersiveLocationCanvas
var pressure_bar: ProgressBar
var pressure_label: Label
var objective_label: Label
var status_label: Label
var use_button: Button
var selected_tool := ""
var tool_buttons: Dictionary = {}
var journal_overlay: Control

func _ready() -> void:
	case_data = GameState.current_case
	runtime = case_data.get("runtime", {})
	if case_data.is_empty() or runtime.is_empty():
		SceneRouter.go("incident_board")
		return

	DeadSignalUI.background(self, "", Color("#11151b"))
	world = ImmersiveLocationCanvas.new()
	world.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	world.configure(case_data, runtime)
	world.zone_reached.connect(_zone_reached)
	world.hotspot_requested.connect(func(_hotspot: Dictionary) -> void: _use_selected_tool())
	add_child(world)
	_build_header()
	_build_toolbar()
	if not GameState.selected_tools.is_empty():
		_select_tool(str(GameState.selected_tools[0]))
	_refresh()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("open_journal"):
		_open_journal()
	elif event.is_action_pressed("move_up"):
		world.move_direction(Vector2i.UP)
	elif event.is_action_pressed("move_down"):
		world.move_direction(Vector2i.DOWN)
	elif event.is_action_pressed("move_left"):
		world.move_direction(Vector2i.LEFT)
	elif event.is_action_pressed("move_right"):
		world.move_direction(Vector2i.RIGHT)

func _build_header() -> void:
	var header := PanelContainer.new()
	header.position = Vector2(8, 8)
	header.size = Vector2(624, 38)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#081014dc")
	style.border_color = Color("#65756f")
	style.set_border_width_all(1)
	style.corner_radius_top_left = 3
	style.corner_radius_top_right = 3
	style.corner_radius_bottom_left = 3
	style.corner_radius_bottom_right = 3
	style.content_margin_left = 8
	style.content_margin_right = 6
	header.add_theme_stylebox_override("panel", style)
	add_child(header)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	header.add_child(row)
	var pressure_copy := VBoxContainer.new()
	pressure_copy.custom_minimum_size = Vector2(142, 32)
	row.add_child(pressure_copy)
	pressure_label = DeadSignalUI.label("SIGNAL 00", 9, DeadSignalUI.CYAN)
	pressure_copy.add_child(pressure_label)
	pressure_bar = ProgressBar.new()
	pressure_bar.max_value = 100
	pressure_bar.show_percentage = false
	pressure_bar.custom_minimum_size = Vector2(138, 8)
	pressure_copy.add_child(pressure_bar)
	objective_label = DeadSignalUI.label("◇ 0  •  ANCHOR HIDDEN", 10, DeadSignalUI.PAPER)
	objective_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(objective_label)
	row.add_child(DeadSignalUI.button("?", func() -> void:
		SceneRouter.go("how_to_play", {"return_route": "investigation"})
	, Vector2(34, 30)))
	row.add_child(DeadSignalUI.button("▤", _open_journal, Vector2(38, 30)))
	row.add_child(DeadSignalUI.button("Ⅱ", _open_pause, Vector2(38, 30)))

func _build_toolbar() -> void:
	var toolbar := PanelContainer.new()
	toolbar.position = Vector2(8, 300)
	toolbar.size = Vector2(624, 52)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#081014e8")
	style.border_color = Color("#65756f")
	style.set_border_width_all(1)
	style.corner_radius_top_left = 3
	style.corner_radius_top_right = 3
	style.corner_radius_bottom_left = 3
	style.corner_radius_bottom_right = 3
	style.content_margin_left = 6
	style.content_margin_right = 6
	toolbar.add_theme_stylebox_override("panel", style)
	add_child(toolbar)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	toolbar.add_child(row)
	for tool_id: String in GameState.selected_tools:
		var tool := ContentDatabase.get_tool(tool_id)
		var button := Button.new()
		button.toggle_mode = true
		button.custom_minimum_size = Vector2(58, 42)
		button.tooltip_text = str(tool.name)
		button.pressed.connect(_select_tool.bind(tool_id))
		tool_buttons[tool_id] = button
		var icon := DeadSignalUI.texture_icon(tool.icon, Vector2(34, 34))
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE, 2)
		button.add_child(icon)
		row.add_child(button)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	use_button = DeadSignalUI.button("SCAN", _use_selected_tool, Vector2(92, 42))
	row.add_child(use_button)
	row.add_child(DeadSignalUI.button("↩", _confirm_leave, Vector2(48, 42)))

	var toast := PanelContainer.new()
	toast.position = Vector2(82, 264)
	toast.size = Vector2(476, 28)
	var toast_style := StyleBoxFlat.new()
	toast_style.bg_color = Color("#081014d9")
	toast_style.corner_radius_top_left = 3
	toast_style.corner_radius_top_right = 3
	toast_style.corner_radius_bottom_left = 3
	toast_style.corner_radius_bottom_right = 3
	toast_style.content_margin_left = 8
	toast_style.content_margin_right = 8
	toast.add_theme_stylebox_override("panel", toast_style)
	add_child(toast)
	status_label = DeadSignalUI.label("Select a tool • tap a glowing location • scan its trace.", 10, DeadSignalUI.PAPER)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast.add_child(status_label)

func _select_tool(tool_id: String) -> void:
	selected_tool = tool_id
	for id: String in tool_buttons:
		tool_buttons[id].button_pressed = id == tool_id
	var tool := ContentDatabase.get_tool(tool_id)
	status_label.text = "%s selected. Move to a marked zone, then scan." % tool.name
	_refresh()

func _zone_reached(zone_id: int) -> void:
	runtime.player_zone = zone_id
	_add_pressure(3, "Entering a new zone draws attention.")
	GameState.current_case.runtime = runtime
	GameState.save_game()
	var hotspot := world.current_hotspot()
	status_label.text = "Zone %02d reached. %s" % [
		zone_id + 1,
		"An unresolved trace is nearby." if not hotspot.is_empty() else "No unresolved trace here.",
	]
	_refresh()

func _use_selected_tool() -> void:
	if selected_tool.is_empty():
		status_label.text = "Select one of your three tools first."
		return
	var hotspot := world.current_hotspot()
	if hotspot.is_empty():
		status_label.text = "No unresolved trace in the current zone."
		return
	var tool := ContentDatabase.get_tool(selected_tool)
	var detects: bool = hotspot.methods.has(selected_tool)
	var cost := int(tool.pressure_cost)
	if selected_tool == "signal_meter" and GameState.profile.equipment.signal_meter_upgrade == "quiet_circuit":
		cost = maxi(3, cost - 3)
	if detects:
		runtime.collected_evidence.append(hotspot.id)
		var observation := {
			"id": hotspot.id,
			"category": hotspot.category,
			"category_name": hotspot.category_name,
			"text": hotspot.text,
			"is_decoy": hotspot.is_decoy,
			"tool_id": selected_tool,
		}
		if not runtime.has("observations"):
			runtime["observations"] = []
		runtime.observations.append(observation)
		if not bool(hotspot.is_decoy) and not GameState.profile.journal.evidence.has(hotspot.category):
			GameState.profile.journal.evidence.append(hotspot.category)
		status_label.text = "%s — %s" % [hotspot.category_name.to_upper(), hotspot.text]
		AudioService.play_evidence()
	else:
		cost += 5
		status_label.text = "%s returns an inconclusive trace. Pressure rises." % tool.name
	_add_pressure(cost, "Powered equipment disturbs the location.")
	GameState.current_case.runtime = runtime
	GameState.save_game()
	world.update_runtime(runtime)
	_refresh()

func _add_pressure(amount: int, _reason: String) -> void:
	var previous := int(runtime.pressure)
	runtime.pressure = mini(100, previous + amount)
	for threshold: int in [30, 60, 85]:
		if previous < threshold and int(runtime.pressure) >= threshold and not runtime.triggered_thresholds.has(threshold):
			runtime.triggered_thresholds.append(threshold)
			var events: Dictionary = case_data.pressure_events
			var event_text := str(events.get(threshold, events.get(str(threshold), "The signal changes.")))
			status_label.text = "⚠ " + event_text
			AudioService.play_warning()
			break
	if int(runtime.pressure) >= 100:
		_finish_case("extraction", false, false)

func _refresh() -> void:
	if pressure_bar == null:
		return
	pressure_bar.value = int(runtime.pressure)
	pressure_label.text = "SIGNAL %02d" % int(runtime.pressure)
	if int(runtime.pressure) >= 85:
		pressure_label.add_theme_color_override("font_color", DeadSignalUI.DANGER)
	elif int(runtime.pressure) >= 60:
		pressure_label.add_theme_color_override("font_color", DeadSignalUI.AMBER)
	else:
		pressure_label.add_theme_color_override("font_color", DeadSignalUI.CYAN)
	var unresolved := not world.current_hotspot().is_empty() if world != null else false
	use_button.disabled = selected_tool.is_empty() or not unresolved
	var observation_count: int = runtime.get("observations", []).size()
	var anchor_revealed := (
		str(GameState.profile.equipment.signal_meter_upgrade) == "wide_coil"
		or observation_count >= 2
	)
	objective_label.text = (
		"◇ %d  •  ANCHOR %02d" % [observation_count, int(case_data.anchor.zone) + 1]
		if anchor_revealed
		else "◇ %d  •  ANCHOR HIDDEN" % observation_count
	)
	if world != null:
		world.set_anchor_revealed(anchor_revealed)
		world.update_runtime(runtime)

func _open_journal() -> void:
	if is_instance_valid(journal_overlay):
		journal_overlay.queue_free()
	journal_overlay = _build_journal_overlay()
	add_child(journal_overlay)

func _build_journal_overlay() -> Control:
	var overlay := ColorRect.new()
	overlay.color = Color("#0b0f12e8")
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := DeadSignalUI.panel()
	panel.position = Vector2(34, 20)
	panel.size = Vector2(572, 320)
	overlay.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	panel.add_child(column)
	var title_row := HBoxContainer.new()
	column.add_child(title_row)
	title_row.add_child(DeadSignalUI.title("FIELD JOURNAL"))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(spacer)
	title_row.add_child(DeadSignalUI.button("CLOSE", func() -> void: overlay.queue_free(), Vector2(74, 36)))

	var observations: Array = runtime.get("observations", [])
	var evidence_copy := "No confirmed observations. Submitting now is possible but risky."
	if not observations.is_empty():
		var lines: Array[String] = []
		for observation: Dictionary in observations:
			var prefix: String = "POSSIBLE DECOY" if bool(observation.is_decoy) else observation.category_name.to_upper()
			lines.append("• %s — %s" % [prefix, observation.text])
		evidence_copy = "\n".join(lines)
	var evidence_label := DeadSignalUI.wrapped_label(evidence_copy, 11, DeadSignalUI.PAPER)
	evidence_label.custom_minimum_size.y = 74
	column.add_child(evidence_label)

	var selectors := GridContainer.new()
	selectors.columns = 2
	selectors.add_theme_constant_override("h_separation", 10)
	selectors.add_theme_constant_override("v_separation", 6)
	column.add_child(selectors)
	selectors.add_child(DeadSignalUI.label("SUSPECTED ANOMALY", 10, DeadSignalUI.MUTED))
	var anomaly_option := OptionButton.new()
	anomaly_option.add_item("Select anomaly…")
	anomaly_option.set_item_metadata(0, "")
	for anomaly: Dictionary in ContentDatabase.ANOMALIES:
		anomaly_option.add_item(anomaly.name)
		anomaly_option.set_item_metadata(anomaly_option.item_count - 1, anomaly.id)
	selectors.add_child(anomaly_option)

	selectors.add_child(DeadSignalUI.label("SUSPECTED ANCHOR", 10, DeadSignalUI.MUTED))
	var anchor_option := OptionButton.new()
	anchor_option.add_item("Select anchor…")
	anchor_option.set_item_metadata(0, "")
	var anchors := _anchor_choices()
	for anchor: Dictionary in anchors:
		anchor_option.add_item(anchor.name)
		anchor_option.set_item_metadata(anchor_option.item_count - 1, anchor.id)
	selectors.add_child(anchor_option)

	selectors.add_child(DeadSignalUI.label("CONTAINMENT", 10, DeadSignalUI.MUTED))
	var containment_option := OptionButton.new()
	containment_option.add_item("Select protocol…")
	containment_option.set_item_metadata(0, "")
	for anomaly: Dictionary in ContentDatabase.ANOMALIES:
		containment_option.add_item(anomaly.containment_label)
		containment_option.set_item_metadata(containment_option.item_count - 1, anomaly.containment_id)
	selectors.add_child(containment_option)

	var submit := DeadSignalUI.button("SUBMIT DIAGNOSIS", func() -> void:
		var anomaly_id := str(anomaly_option.get_item_metadata(anomaly_option.selected))
		var anchor_id := str(anchor_option.get_item_metadata(anchor_option.selected))
		var containment_id := str(containment_option.get_item_metadata(containment_option.selected))
		if anomaly_id.is_empty() or anchor_id.is_empty() or containment_id.is_empty():
			status_label.text = "The report needs an anomaly, anchor, and containment protocol."
			overlay.queue_free()
			return
		_submit_diagnosis(anomaly_id, anchor_id, containment_id)
		overlay.queue_free()
	, Vector2(0, 42))
	column.add_child(submit)
	return overlay

func _anchor_choices() -> Array[Dictionary]:
	var choices: Array[Dictionary] = [case_data.anchor.duplicate(true)]
	var extras := [
		{"id": "breaker_box", "name": "Breaker box"},
		{"id": "guest_book", "name": "Guest register"},
		{"id": "drain_pipe", "name": "Drain pipe"},
	]
	for extra: Dictionary in extras:
		if extra.id != case_data.anchor.id and choices.size() < 3:
			choices.append(extra)
	# Rotate the correct answer away from a fixed position without obscuring it.
	var shift := int(case_data.seed) % choices.size()
	for _index: int in range(shift):
		choices.append(choices.pop_front())
	return choices

func _submit_diagnosis(anomaly_id: String, anchor_id: String, containment_id: String) -> void:
	var correct := (
		anomaly_id == str(case_data.anomaly_id)
		and anchor_id == str(case_data.anchor.id)
		and containment_id == str(case_data.containment_id)
	)
	if correct:
		_start_containment()
		return
	runtime.wrong_attempts = int(runtime.wrong_attempts) + 1
	if int(runtime.wrong_attempts) == 1:
		_add_pressure(15, "The wrong protocol destabilizes the anchor.")
		status_label.text = "The protocol contradicts the observed behavior. One recovery attempt remains."
		GameState.current_case.runtime = runtime
		GameState.save_game()
	else:
		_finish_case("incorrect_diagnosis", false, false)

func _start_containment() -> void:
	var overlay := ColorRect.new()
	overlay.color = Color("#080c10f2")
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)

	var panel := DeadSignalUI.panel()
	panel.position = Vector2(76, 40)
	panel.size = Vector2(488, 280)
	overlay.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	panel.add_child(column)
	column.add_child(DeadSignalUI.title("CONTAINMENT WINDOW"))

	var challenge := _containment_challenge(str(case_data.anomaly_id))
	column.add_child(DeadSignalUI.wrapped_label(str(challenge.instruction), 12, DeadSignalUI.PAPER))
	var clue := DeadSignalUI.wrapped_label(str(challenge.clue), 11, DeadSignalUI.CYAN)
	clue.custom_minimum_size.y = 38
	column.add_child(clue)
	var progress_label := DeadSignalUI.label("SEQUENCE 0 / %d" % challenge.expected.size(), 10, DeadSignalUI.AMBER)
	column.add_child(progress_label)
	var button_column := VBoxContainer.new()
	button_column.add_theme_constant_override("separation", 6)
	column.add_child(button_column)
	for index: int in range(challenge.options.size()):
		button_column.add_child(DeadSignalUI.button(
			str(challenge.options[index]),
			_containment_step.bind(index, overlay, progress_label, challenge.expected),
			Vector2(0, 38)
		))
	runtime["containment_progress"] = 0
	status_label.text = "Diagnosis confirmed. Complete the anomaly-specific containment protocol."

func _containment_challenge(anomaly_id: String) -> Dictionary:
	match anomaly_id:
		"echo":
			return {
				"instruction": "The Echo repeats causality out of order. Restore the original event.",
				"clue": "FIELD NOTE: object first, voice last, exit between them.",
				"options": ["RETURN THE OBJECT", "PLAY THE FINAL VOICE", "OPEN THE EXIT"],
				"expected": [0, 2, 1],
			}
		"borrower":
			return {
				"instruction": "The Borrower survives inside a consistent story. Isolate the contradiction.",
				"clue": "Two statements agree: June arrived at dusk, and the hall light was already on.",
				"options": [
					"JUNE ARRIVED AT DUSK",
					"THE HALL WAS DARK UNTIL MIDNIGHT",
					"THE HALL LIGHT WAS ALREADY ON",
				],
				"expected": [1],
			}
		_:
			return {
				"instruction": "The Root Signal follows the buried feeder. Close the relays in traced order.",
				"clue": "CABLE TRACE: north branch → east spur → west return.",
				"options": ["CLOSE NORTH RELAY", "CLOSE EAST RELAY", "CLOSE WEST RELAY"],
				"expected": [0, 1, 2],
			}

func _containment_step(choice_index: int, overlay: Control, progress_label: Label, expected: Array) -> void:
	var progress := int(runtime.get("containment_progress", 0))
	if progress >= expected.size():
		return
	if choice_index != int(expected[progress]):
		runtime.containment_progress = 0
		AudioService.play_warning()
		_add_pressure(12, "The containment sequence fell out of phase.")
		if int(runtime.pressure) >= 100:
			if is_instance_valid(overlay):
				overlay.queue_free()
			return
		progress_label.text = "SEQUENCE RESET • SIGNAL PRESSURE +12"
		progress_label.add_theme_color_override("font_color", DeadSignalUI.DANGER)
		GameState.current_case.runtime = runtime
		GameState.save_game()
		return

	progress += 1
	runtime.containment_progress = progress
	progress_label.add_theme_color_override("font_color", DeadSignalUI.AMBER)
	progress_label.text = "SEQUENCE %d / %d" % [progress, expected.size()]
	if progress == expected.size():
		overlay.queue_free()
		_finish_case("full_containment", true, true)
	else:
		GameState.current_case.runtime = runtime
		GameState.save_game()

func _finish_case(outcome: String, identified: bool, contained: bool) -> void:
	var artifact: Dictionary = ContentDatabase.ARTIFACTS[int(case_data.artifact_index)]
	var observations: Array = runtime.get("observations", [])
	var reward_scale := 1.0 if contained else (0.55 if identified else 0.3)
	var report := {
		"case_id": case_data.case_id,
		"resident_id": case_data.resident_id,
		"outcome": outcome,
		"identified": identified,
		"contained": contained,
		"correct_anomaly": case_data.anomaly_name,
		"correct_anchor": case_data.anchor.name,
		"correct_containment": case_data.containment_label,
		"observations": observations,
		"pressure": int(runtime.pressure),
		"reputation": int(round(12 * reward_scale)),
		"research": int(round(8 * reward_scale)),
		"trust": 2 if contained else 1,
		"artifact_id": artifact.id if contained else "",
		"artifact_name": artifact.name if contained else "",
		"radio_fragment": contained and not bool(case_data.get("is_practice", false)),
		"resident_memory": _resident_memory(outcome),
	}
	GameState.apply_case_report(report)
	SceneRouter.go("case_report")

func _resident_memory(outcome: String) -> String:
	match outcome:
		"full_containment":
			return "%s remembers that you stayed long enough to explain the evidence." % case_data.resident_name
		"extraction":
			return "%s remembers that you chose evidence over bravado and came back alive." % case_data.resident_name
		_:
			return "%s remembers the signal escaping after the diagnosis." % case_data.resident_name

func _confirm_leave() -> void:
	var dialog := ConfirmationDialog.new()
	dialog.title = "Leave this case?"
	dialog.dialog_text = "You keep documented evidence. The incident remains unresolved."
	dialog.ok_button_text = "LEAVE CASE"
	dialog.confirmed.connect(func() -> void: _finish_case("voluntary_exit", false, false))
	add_child(dialog)
	dialog.popup_centered(Vector2i(390, 170))

func _open_pause() -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "Investigation paused"
	dialog.dialog_text = "The signal pressure is action-driven. Nothing escalates while this menu is open."
	dialog.ok_button_text = "RESUME"
	add_child(dialog)
	dialog.popup_centered(Vector2i(390, 150))
