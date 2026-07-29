extends Node

signal profile_changed(profile: Dictionary)
signal save_warning(message: String)
signal connectivity_changed(is_offline: bool)

var profile: Dictionary = {}
var current_case: Dictionary = {}
var selected_tools: Array[String] = ["signal_meter", "recorder", "camera"]
var last_report: Dictionary = {}
var is_offline := false
var pending_warning := ""
var connectivity_check_elapsed := 0.0

func _ready() -> void:
	load_game()
	if OS.has_feature("web"):
		if not OS.is_userfs_persistent():
			pending_warning = "This browser may not keep local saves after the session ends. Avoid private browsing and allow site storage."
		_refresh_connectivity()
		set_process(true)
	else:
		set_process(false)

func _process(delta: float) -> void:
	connectivity_check_elapsed += delta
	if connectivity_check_elapsed >= 2.0:
		connectivity_check_elapsed = 0.0
		_refresh_connectivity()

func _refresh_connectivity() -> void:
	if not OS.has_feature("web"):
		return
	var was_offline := is_offline
	is_offline = not bool(JavaScriptBridge.eval("navigator.onLine === true"))
	if was_offline != is_offline:
		connectivity_changed.emit(is_offline)

func load_game() -> void:
	var result := SaveService.load_profile()
	if result.ok:
		profile = result.profile
		SettingsService.load_from_profile(profile)
		AudioService.apply_settings(SettingsService.values)
		current_case = profile.get("active_case", {}).duplicate(true)
		if not current_case.is_empty():
			var restored_tools: Array = current_case.get("selected_tools", selected_tools)
			selected_tools.assign(restored_tools)
		if not str(result.warning).is_empty():
			pending_warning = str(result.warning)
	else:
		profile = SaveService.default_profile()
		pending_warning = str(result.warning)
	profile_changed.emit(profile)

func new_game() -> void:
	profile = SaveService.default_profile()
	current_case = {}
	last_report = {}
	SettingsService.load_from_profile(profile)
	save_game()
	profile_changed.emit(profile)

func save_game() -> bool:
	profile["active_case"] = current_case.duplicate(true)
	profile["settings"] = SettingsService.values.duplicate(true)
	var result := SaveService.save_profile(profile)
	if not result.ok:
		save_warning.emit(result.error)
		return false
	profile_changed.emit(profile)
	return true

func begin_case(case_data: Dictionary, tools: Array[String]) -> void:
	current_case = case_data.duplicate(true)
	current_case["selected_tools"] = tools.duplicate()
	current_case["runtime"] = {
		"pressure": 0,
		"player_zone": int(case_data.get("entrance_zone", 0)),
		"collected_evidence": [],
		"triggered_thresholds": [],
		"wrong_attempts": 0,
	}
	selected_tools = tools.duplicate()
	save_game()

func apply_case_report(report: Dictionary) -> void:
	last_report = report.duplicate(true)
	var case_id := str(report.get("case_id", ""))
	if not case_id.is_empty() and not profile.completed_case_ids.has(case_id):
		profile.completed_case_ids.append(case_id)
	profile.reputation = int(profile.reputation) + int(report.get("reputation", 0))
	profile.research_points = int(profile.research_points) + int(report.get("research", 0))

	var resident_id := str(report.get("resident_id", ""))
	if profile.residents.has(resident_id):
		var resident: Dictionary = profile.residents[resident_id]
		resident.trust = int(resident.trust) + int(report.get("trust", 0))
		resident.history.append({"case_id": case_id, "outcome": report.get("outcome", "unknown")})
		resident.memory = report.get("resident_memory", "")

	var artifact_id := str(report.get("artifact_id", ""))
	if not artifact_id.is_empty() and not profile.artifacts.has(artifact_id):
		profile.artifacts.append(artifact_id)

	if bool(report.get("radio_fragment", false)) and profile.radio_fragments.size() < 3:
		profile.radio_fragments.append("fragment_%d" % (profile.radio_fragments.size() + 1))

	if report.get("outcome", "") == "full_containment":
		profile.town.resolved_incidents.append(case_id)
	else:
		profile.town.unresolved_incidents.append(case_id)

	if profile.completed_case_ids.size() >= 2:
		profile.headquarters.radio_repaired = true

	current_case = {}
	save_game()

func mark_station_visited(station_id: String) -> void:
	var visited: Array = profile.headquarters.visited_stations
	if not visited.has(station_id):
		visited.append(station_id)
		save_game()
