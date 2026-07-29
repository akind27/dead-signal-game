extends SceneTree

const TEST_PRIMARY := "user://dead_signal_test_primary.json"
const TEST_BACKUP := "user://dead_signal_test_backup.json"
const ContentDatabaseScript := preload("res://scripts/autoload/content_database.gd")
const SaveServiceScript := preload("res://scripts/autoload/save_service.gd")
const GeneratorScript := preload("res://scripts/generation/case_generator.gd")

var failures: Array[String] = []
var content_database: Node
var save_service: Node

func _initialize() -> void:
	content_database = ContentDatabaseScript.new()
	save_service = SaveServiceScript.new()
	print("Dead Signal automated validation")
	_run_generator_tests()
	_run_save_tests()
	_cleanup_test_saves()
	content_database.free()
	save_service.free()
	if failures.is_empty():
		print("PASS: all automated checks completed")
		quit(0)
	else:
		for failure: String in failures:
			push_error(failure)
		print("FAIL: %d checks failed" % failures.size())
		quit(1)

func _run_generator_tests() -> void:
	var generator: RefCounted = GeneratorScript.new(content_database.get_catalog())
	var started := Time.get_ticks_usec()
	var fallback_count := 0
	var location_layouts := {
		"motel": {},
		"farm": {},
		"radio_station": {},
	}
	var combinations: Dictionary = {}
	var log_lines: Array[String] = ["seed,generation_us,retry_count,failure_category,result"]
	for index: int in range(1000):
		var seed := 100003 + index * 7919
		var case_started := Time.get_ticks_usec()
		var case_data: Dictionary = generator.generate(seed)
		var case_elapsed := Time.get_ticks_usec() - case_started
		var second: Dictionary = generator.generate(seed)
		var validation_errors: Array = case_data.validation.get("errors", [])
		var failure_category := "none" if validation_errors.is_empty() else "|".join(validation_errors)
		log_lines.append("%d,%d,%d,%s,%s" % [
			seed,
			case_elapsed,
			int(case_data.retry_count),
			failure_category.replace(",", ";"),
			"fallback" if bool(case_data.is_fallback) else "valid",
		])
		_expect(bool(case_data.validation.valid), "seed %d failed validation: %s" % [seed, str(case_data.validation.errors)])
		_expect(generator.digest(case_data) == generator.digest(second), "seed %d is not deterministic" % seed)
		_expect(int(case_data.seed) == seed, "seed %d changed its public seed" % seed)
		_expect(case_data.zones.size() >= 6 and case_data.zones.size() <= 9, "seed %d has invalid zone count" % seed)
		_expect(bool(case_data.validation.unique_solution), "seed %d does not have a unique solution" % seed)
		if bool(case_data.is_fallback):
			fallback_count += 1
		var layout_key := _layout_key(case_data.zones)
		location_layouts[case_data.location_id][layout_key] = true
		var combination := "%s|%s|%s|%s" % [
			case_data.anomaly_id,
			case_data.location_id,
			case_data.anchor.id,
			layout_key,
		]
		combinations[combination] = true

	for location_id: String in location_layouts:
		_expect(location_layouts[location_id].size() >= 8, "%s produced fewer than eight layouts" % location_id)
	_expect(combinations.size() >= 24, "generator produced fewer than 24 explicit combinations")
	_expect(fallback_count == 0, "%d seeds required the authored fallback" % fallback_count)
	_write_generator_log(log_lines)
	var elapsed_ms := (Time.get_ticks_usec() - started) / 1000.0
	print("Generator: 1000 seeds, %d combinations, %d fallback, %.2f ms" % [combinations.size(), fallback_count, elapsed_ms])

func _write_generator_log(lines: Array[String]) -> void:
	var report_dir := ProjectSettings.globalize_path("res://test-reports")
	DirAccess.make_dir_recursive_absolute(report_dir)
	var report := FileAccess.open(report_dir.path_join("generator-seeds.csv"), FileAccess.WRITE)
	_expect(report != null, "generator report could not be opened")
	if report != null:
		report.store_string("\n".join(lines) + "\n")
		report.close()

func _run_save_tests() -> void:
	_cleanup_test_saves()
	var profile: Dictionary = save_service.default_profile()
	profile.profile_id = "automated-test-profile"
	profile.reputation = 5
	var first_save: Dictionary = save_service.save_profile(profile, TEST_PRIMARY, TEST_BACKUP)
	_expect(bool(first_save.ok), "new save failed: %s" % str(first_save.error))

	profile.reputation = 9
	profile.settings.reduced_flashing = true
	profile.active_case = {
		"seed": 424242,
		"selected_tools": ["signal_meter", "seal", "camera"],
		"runtime": {"pressure": 37},
	}
	var second_save: Dictionary = save_service.save_profile(profile, TEST_PRIMARY, TEST_BACKUP)
	_expect(bool(second_save.ok), "second save failed: %s" % str(second_save.error))
	var loaded: Dictionary = save_service.load_profile(TEST_PRIMARY, TEST_BACKUP)
	_expect(bool(loaded.ok), "saved profile did not load")
	if loaded.ok:
		_expect(int(loaded.profile.reputation) == 9, "loaded reputation changed")
		_expect(bool(loaded.profile.settings.reduced_flashing), "settings did not persist")
		_expect(int(loaded.profile.get("active_case", {}).get("seed", -1)) == 424242, "active case did not restore")
		_expect(
			loaded.profile.get("active_case", {}).get("selected_tools", []).has("seal"),
			"active-case loadout did not restore"
		)

	var corrupt := FileAccess.open(TEST_PRIMARY, FileAccess.WRITE)
	_expect(corrupt != null, "could not open test save for corruption test")
	if corrupt != null:
		corrupt.store_string("{not valid JSON")
		corrupt.close()
	var recovered: Dictionary = save_service.load_profile(TEST_PRIMARY, TEST_BACKUP)
	_expect(bool(recovered.ok), "valid backup was not recovered")
	if recovered.ok:
		_expect(str(recovered.source) == "backup", "corrupt primary did not select backup")
		_expect(int(recovered.profile.reputation) == 5, "backup did not preserve last-known-good data")

	var older: Dictionary = save_service.default_profile()
	older.erase("radio_fragments")
	older.erase("equipment")
	var migrated: Dictionary = save_service.migrate_profile(older)
	_expect(migrated.has("radio_fragments"), "migration did not restore missing optional array")
	_expect(migrated.has("equipment"), "migration did not restore missing equipment data")
	print("Save system: new/save/load/backup/migration/settings/active-case checks complete")

func _layout_key(zones: Array) -> String:
	var coords: Array[String] = []
	for zone: Dictionary in zones:
		coords.append("%d:%d" % [int(zone.x), int(zone.y)])
	coords.sort()
	return ",".join(coords)

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _cleanup_test_saves() -> void:
	save_service.reset_save(TEST_PRIMARY, TEST_BACKUP)
