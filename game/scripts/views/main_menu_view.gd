extends Control

func _ready() -> void:
	DeadSignalUI.background(self, "res://assets/placeholder/generated/dead_signal_key_art.png", Color(0.04, 0.055, 0.07, 0.38))
	var left := VBoxContainer.new()
	left.position = Vector2(28, 18)
	left.size = Vector2(292, 326)
	left.add_theme_constant_override("separation", 6)
	add_child(left)

	var eyebrow := DeadSignalUI.label("ONE-PERSON PARANORMAL DISPATCH", 10, DeadSignalUI.CYAN)
	left.add_child(eyebrow)
	var title := DeadSignalUI.title("SIGNAL\nSHIFT")
	title.add_theme_font_size_override("font_size", 36)
	left.add_child(title)
	var subtitle := DeadSignalUI.label("MOVE • PROCESS • CONTAIN • SEND", 12, DeadSignalUI.PAPER)
	subtitle.custom_minimum_size.y = 26
	left.add_child(subtitle)

	var daily_button := DeadSignalUI.button("PLAY DAILY SHIFT", func() -> void:
		SceneRouter.go("signal_shift", {"practice": false})
	, Vector2(246, 42))
	left.add_child(daily_button)
	var practice_button := DeadSignalUI.button("CALM PRACTICE", func() -> void:
		SceneRouter.go("signal_shift", {"practice": true})
	, Vector2(246, 38))
	left.add_child(practice_button)
	var guide_button := DeadSignalUI.button("HOW TO PLAY", func() -> void:
		SceneRouter.go("how_to_play", {"return_route": "main_menu"})
	, Vector2(230, 38))
	left.add_child(guide_button)
	var secondary := HBoxContainer.new()
	secondary.add_theme_constant_override("separation", 6)
	left.add_child(secondary)
	secondary.add_child(DeadSignalUI.button("ARCHIVE", func() -> void: SceneRouter.go("headquarters"), Vector2(120, 36)))
	secondary.add_child(DeadSignalUI.button("SETTINGS", func() -> void:
		SceneRouter.go("settings", {"return_route": "main_menu"})
	, Vector2(120, 36)))

	var shift_stats: Dictionary = GameState.profile.get("signal_shift", {})
	var status := "BEST %04d  •  %s" % [
		int(shift_stats.get("best_score", 0)),
		"OFFLINE SAVE" if GameState.is_offline else "DAILY SHIFT",
	]
	var footer := DeadSignalUI.label(status, 10, DeadSignalUI.DANGER if GameState.is_offline else DeadSignalUI.MUTED)
	footer.position = Vector2(420, 334)
	footer.size = Vector2(205, 20)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(footer)
