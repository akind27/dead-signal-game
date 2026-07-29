extends Node

var failures: Array[String] = []
var mounted_view: Control

func _ready() -> void:
	print("\nDead Signal view smoke test")
	GameState.new_game()
	var generator := DeadSignalCaseGenerator.new(ContentDatabase.get_catalog())
	var case_data: Dictionary = generator.generate(SeedService.stable_seed("view-smoke"))

	await _mount_payload_view(preload("res://scripts/views/headquarters_view.gd"), {}, "headquarters")
	_expect(mounted_view.world is ImmersiveHeadquartersCanvas, "headquarters mounts the illustrated interactive world")

	await _mount_payload_view(preload("res://scripts/views/incident_board_view.gd"), {}, "incident-board")
	_expect(mounted_view.daily_case.has("location_id"), "incident board creates an illustrated daily case card")

	await _mount_payload_view(
		preload("res://scripts/views/briefing_view.gd"),
		{"case": case_data, "practice": true},
		"briefing"
	)
	_expect(mounted_view.case_data.get("case_id", "") == case_data.case_id, "briefing receives its payload before _ready")

	await _mount_payload_view(
		preload("res://scripts/views/loadout_view.gd"),
		{"case": case_data, "practice": true},
		"loadout"
	)
	_expect(bool(mounted_view.is_practice), "loadout preserves practice mode")

	await _mount_payload_view(
		preload("res://scripts/views/settings_view.gd"),
		{"return_route": "headquarters"},
		"settings"
	)
	_expect(str(mounted_view.return_route) == "headquarters", "settings preserves its return route")
	_expect(_label_width("MASTER VOLUME") >= 120.0, "settings captions keep a readable horizontal width")
	_expect(_label_width("TEXT SIZE") >= 120.0, "text-size caption does not wrap vertically")

	await _mount_payload_view(
		preload("res://scripts/views/how_to_play_view.gd"),
		{"return_route": "headquarters", "first_time": true},
		"how-to-play"
	)
	_expect(bool(mounted_view.first_time), "first-time guide receives its launch context")
	_expect(_label_width("CHOOSE AN INCIDENT") >= 100.0, "guide headings remain horizontal")
	_expect(_label_width("PACK THREE TOOLS") >= 100.0, "guide cards have readable copy width")

	GameState.begin_case(case_data, ["signal_meter", "recorder", "camera"])
	await _mount_payload_view(preload("res://scripts/views/investigation_view.gd"), {}, "investigation")
	_expect(mounted_view.world != null, "investigation creates the generated location canvas")
	_expect(mounted_view.runtime.get("pressure", -1) == 0, "investigation restores runtime state")
	for anomaly_id: String in ["echo", "borrower", "root_signal"]:
		var challenge: Dictionary = mounted_view.call("_containment_challenge", anomaly_id)
		_expect(not challenge.get("expected", []).is_empty(), "%s has a containment interaction" % anomaly_id)

	if is_instance_valid(mounted_view):
		mounted_view.queue_free()
	await get_tree().process_frame
	if failures.is_empty():
		print("PASS: illustrated headquarters, case flow, and investigation views mounted successfully")
		get_tree().quit(0)
	else:
		for failure: String in failures:
			push_error(failure)
		get_tree().quit(1)

func _mount_payload_view(script: Script, payload: Dictionary, label: String) -> void:
	if is_instance_valid(mounted_view):
		mounted_view.queue_free()
		await get_tree().process_frame
	mounted_view = script.new()
	mounted_view.name = label
	mounted_view.size = Vector2(640, 360)
	mounted_view.theme = DeadSignalUI.make_theme()
	if mounted_view.has_method("configure"):
		mounted_view.configure(payload)
	add_child(mounted_view)
	await get_tree().process_frame

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _label_width(text: String) -> float:
	for node: Node in mounted_view.find_children("*", "Label", true, false):
		var label := node as Label
		if label.text == text:
			return label.size.x
	return 0.0
