extends Node

const PROVIDER_VERSION := 1

func stable_seed(value: String) -> int:
	var digest := value.sha256_text().substr(0, 15)
	return digest.hex_to_int()

func daily_seed(date_override: String = "") -> int:
	var date_text := date_override
	if date_text.is_empty():
		var utc := Time.get_datetime_dict_from_system(true)
		date_text = "%04d-%02d-%02d" % [utc.year, utc.month, utc.day]
	return stable_seed("dead-signal|daily|v%d|%s" % [PROVIDER_VERSION, date_text])

func practice_seed(profile_id: String, practice_index: int) -> int:
	return stable_seed("dead-signal|practice|v%d|%s|%d" % [PROVIDER_VERSION, profile_id, practice_index])

func case_code(seed: int) -> String:
	return "%08X" % (seed & 0xFFFFFFFF)
