extends Node

signal settings_changed(settings: Dictionary)

const DEFAULTS := {
	"master_volume": 0.8,
	"music_volume": 0.55,
	"effects_volume": 0.8,
	"text_scale": 1.0,
	"reduced_flashing": false,
	"reduced_shake": false,
	"high_contrast_markers": true,
	"vibration": false,
}

var values: Dictionary = DEFAULTS.duplicate(true)

func load_from_profile(profile: Dictionary) -> void:
	values = DEFAULTS.duplicate(true)
	var saved: Dictionary = profile.get("settings", {})
	for key: String in saved:
		if values.has(key):
			values[key] = saved[key]
	settings_changed.emit(values)

func set_value(key: String, value: Variant) -> void:
	if not values.has(key):
		push_warning("Ignoring unknown setting: %s" % key)
		return
	values[key] = value
	settings_changed.emit(values)

func get_value(key: String, fallback: Variant = null) -> Variant:
	return values.get(key, fallback)
