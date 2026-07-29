extends Node

const SCHEMA_VERSION := 1
const SAVE_PATH := "user://dead_signal_save.json"
const BACKUP_PATH := "user://dead_signal_save.backup.json"
const DEFAULT_SETTINGS := {
	"master_volume": 0.8,
	"music_volume": 0.55,
	"effects_volume": 0.8,
	"text_scale": 1.0,
	"reduced_flashing": false,
	"reduced_shake": false,
	"high_contrast_markers": true,
	"vibration": false,
}

func default_profile() -> Dictionary:
	return {
		"schema_version": SCHEMA_VERSION,
		"profile_id": "agency-" + str(randi()).sha256_text().substr(0, 10),
		"headquarters": {"radio_repaired": false, "visited_stations": []},
		"residents": {
			"mara": {"trust": 0, "current_concern": "The diner radio repeats tomorrow's weather.", "history": [], "memory": ""},
			"tom": {"trust": 0, "current_concern": "Relay Hill is drawing current from a dead line.", "history": [], "memory": ""},
			"june": {"trust": 0, "current_concern": "Room six appears twice in the occupancy book.", "history": [], "memory": ""},
		},
		"town": {
			"locations": {"motel": "uneasy", "farm": "overgrown", "radio_station": "offline"},
			"resolved_incidents": [],
			"unresolved_incidents": [],
			"last_summary": "The town is quiet, but Relay Hill is transmitting again.",
		},
		"journal": {"evidence": [], "anomalies": [], "behaviors": []},
		"artifacts": [],
		"equipment": {"signal_meter_upgrade": "none"},
		"completed_case_ids": [],
		"active_case": {},
		"settings": DEFAULT_SETTINGS.duplicate(true),
		"daily": {"last_seen_date": "", "practice_count": 0},
		"signal_shift": {
			"best_score": 0,
			"daily_seed": 0,
			"daily_best": 0,
			"total_deliveries": 0,
		},
		"radio_fragments": [],
		"reputation": 0,
		"research_points": 0,
	}

func save_profile(profile: Dictionary, primary_path: String = SAVE_PATH, backup_path: String = BACKUP_PATH) -> Dictionary:
	var candidate := profile.duplicate(true)
	candidate["schema_version"] = SCHEMA_VERSION
	var validation := validate_profile(candidate)
	if not validation.valid:
		return {"ok": false, "error": "Refused to save invalid profile: %s" % ", ".join(validation.errors)}

	if FileAccess.file_exists(primary_path):
		var existing_result := _read_profile(primary_path)
		if existing_result.ok:
			var backup_file := FileAccess.open(backup_path, FileAccess.WRITE)
			if backup_file == null:
				return {"ok": false, "error": "Could not open backup save for writing."}
			backup_file.store_string(JSON.stringify(existing_result.profile, "\t"))
			backup_file.close()

	var file := FileAccess.open(primary_path, FileAccess.WRITE)
	if file == null:
		return {"ok": false, "error": "Could not open primary save for writing."}
	file.store_string(JSON.stringify(candidate, "\t"))
	file.close()
	return {"ok": true, "error": ""}

func load_profile(primary_path: String = SAVE_PATH, backup_path: String = BACKUP_PATH) -> Dictionary:
	if not FileAccess.file_exists(primary_path):
		return {"ok": true, "profile": default_profile(), "source": "new", "warning": ""}

	var primary := _read_profile(primary_path)
	if primary.ok:
		return {"ok": true, "profile": migrate_profile(primary.profile), "source": "primary", "warning": ""}

	if FileAccess.file_exists(backup_path):
		var backup := _read_profile(backup_path)
		if backup.ok:
			return {
				"ok": true,
				"profile": migrate_profile(backup.profile),
				"source": "backup",
				"warning": "The latest save was malformed. A last-known-good backup was loaded.",
			}

	return {
		"ok": false,
		"profile": {},
		"source": "none",
		"warning": "Both the primary save and its backup are invalid. No data was erased.",
	}

func validate_profile(profile: Dictionary) -> Dictionary:
	var errors: Array[String] = []
	if int(profile.get("schema_version", -1)) < 1:
		errors.append("missing schema_version")
	if str(profile.get("profile_id", "")).is_empty():
		errors.append("missing profile_id")
	for required: String in ["headquarters", "residents", "town", "journal", "settings"]:
		if not profile.get(required, null) is Dictionary:
			errors.append("%s must be a dictionary" % required)
	for required_array: String in ["artifacts", "completed_case_ids", "radio_fragments"]:
		if not profile.get(required_array, null) is Array:
			errors.append("%s must be an array" % required_array)
	return {"valid": errors.is_empty(), "errors": errors}

func migrate_profile(profile: Dictionary) -> Dictionary:
	var migrated := default_profile()
	_merge_known(migrated, profile)
	migrated["schema_version"] = SCHEMA_VERSION
	return migrated

func _merge_known(target: Dictionary, source: Dictionary) -> void:
	for key: String in source:
		if not target.has(key):
			continue
		if target[key] is Dictionary and source[key] is Dictionary:
			if target[key].is_empty():
				target[key] = source[key].duplicate(true)
			else:
				_merge_known(target[key], source[key])
		else:
			target[key] = source[key]

func _read_profile(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"ok": false, "profile": {}, "error": "open failed"}
	var text := file.get_as_text()
	file.close()
	var parser := JSON.new()
	var parse_error := parser.parse(text)
	if parse_error != OK:
		return {"ok": false, "profile": {}, "error": "invalid JSON at line %d" % parser.get_error_line()}
	var parsed: Variant = parser.data
	if not parsed is Dictionary:
		return {"ok": false, "profile": {}, "error": "invalid JSON"}
	var validation := validate_profile(parsed)
	if not validation.valid:
		return {"ok": false, "profile": {}, "error": ", ".join(validation.errors)}
	return {"ok": true, "profile": parsed, "error": ""}

func reset_save(primary_path: String = SAVE_PATH, backup_path: String = BACKUP_PATH) -> void:
	for path: String in [primary_path, backup_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
