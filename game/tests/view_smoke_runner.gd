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
		{"return_route": "signal_shift", "first_time": true, "practice": true},
		"how-to-play"
	)
	_expect(bool(mounted_view.first_time), "first-time guide receives its launch context")
	_expect(_label_width("PICK A PACKAGE") >= 100.0, "guide headings remain horizontal")
	_expect(_label_width("FOLLOW THE ICONS") >= 100.0, "guide cards have readable copy width")

	await _mount_payload_view(
		preload("res://scripts/views/signal_shift_view.gd"),
		{"practice": true},
		"signal-shift"
	)
	_expect(mounted_view.world.running, "signal shift starts immediately")
	_expect(mounted_view.world.tickets.size() == 1, "signal shift starts with one focused visual ticket")
	var first_target: Dictionary = mounted_view.world.call("_guide_target")
	_expect(int(first_target.get("step", 0)) == 1, "shift begins by pointing to the package pickup")
	var start_x: float = mounted_view.world.player_position.x
	mounted_view.world.call("_move_player", Vector2.RIGHT, 0.1)
	_expect(mounted_view.world.player_position.x > start_x, "signal shift uses continuous direct movement")
	_expect(mounted_view.world.player_moving, "movement activates the character walk animation")
	_expect(mounted_view.world.player_facing_right, "character animation follows movement direction")
	mounted_view.world.call("_move_player", Vector2.LEFT, 0.01)
	_expect(not mounted_view.world.player_facing_right, "character turns toward the movement direction")
	var order_kind := str(mounted_view.world.tickets[0].kind)
	mounted_view.world.player_position = SignalShiftCanvas.SOURCES[order_kind]
	mounted_view.world.action_started()
	mounted_view.world.action_ended()
	_expect(str(mounted_view.world.held_item.get("kind", "")) == order_kind, "action button picks up the matching package")
	var recipe: Array = SignalShiftCanvas.KIND_DATA[order_kind].recipe
	var work_target: Dictionary = mounted_view.world.call("_guide_target")
	_expect(str(work_target.get("label", "")).contains(str(recipe[0]).to_upper()), "guide names the first required station")
	_expect(str(mounted_view.world.action_context) == "HOLD", "action button changes from PICK to HOLD")
	for station_id: String in recipe:
		mounted_view.world.player_position = mounted_view.world.station_positions[station_id]
		mounted_view.world.action_started()
		mounted_view.world.call("_process_at_station", SignalShiftCanvas.PROCESS_SECONDS + 0.1)
		mounted_view.world.action_ended()
	var send_target: Dictionary = mounted_view.world.call("_guide_target")
	_expect(int(send_target.get("step", 0)) == 4, "guide advances to dispatch after both stations")
	_expect(str(mounted_view.world.action_context) == "SEND", "action button changes to SEND")
	mounted_view.world.player_position = mounted_view.world.station_positions.send
	mounted_view.world.action_started()
	mounted_view.world.action_ended()
	_expect(mounted_view.world.deliveries == 1, "processed package can be dispatched")
	_expect(mounted_view.world.score > 0, "dispatch awards a timed score")
	_expect(mounted_view.world.tickets.size() == 2, "overlapping tickets begin only after the first guided delivery")
	mounted_view.world.stop_shift()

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
		print("PASS: Signal Shift movement, task chain, delivery, and archive views mounted successfully")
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
