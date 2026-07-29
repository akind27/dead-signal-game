extends Control

func _ready() -> void:
	DeadSignalUI.background(self, "res://assets/placeholder/generated/dead_signal_key_art.png", Color(0.04, 0.055, 0.07, 0.38))
	var left := VBoxContainer.new()
	left.position = Vector2(34, 35)
	left.size = Vector2(280, 300)
	left.add_theme_constant_override("separation", 7)
	add_child(left)

	var eyebrow := DeadSignalUI.label("BLACK FREQUENCY ARCHIVE • 04:13 UTC", 11, DeadSignalUI.CYAN)
	left.add_child(eyebrow)
	var title := DeadSignalUI.title("DEAD\nSIGNAL")
	title.add_theme_font_size_override("font_size", 40)
	left.add_child(title)
	var subtitle := DeadSignalUI.label("A town remembers what the radio repeats.", 15, DeadSignalUI.PAPER)
	subtitle.custom_minimum_size.y = 46
	left.add_child(subtitle)

	var continue_button := DeadSignalUI.button("CONTINUE AGENCY", func() -> void: SceneRouter.go("headquarters"), Vector2(230, 38))
	left.add_child(continue_button)
	var new_button := DeadSignalUI.button("NEW AGENCY", _confirm_new, Vector2(230, 38))
	left.add_child(new_button)
	var guide_button := DeadSignalUI.button("HOW TO PLAY", func() -> void:
		SceneRouter.go("how_to_play", {"return_route": "main_menu"})
	, Vector2(230, 38))
	left.add_child(guide_button)
	var settings_button := DeadSignalUI.button("SETTINGS", func() -> void: SceneRouter.go("settings", {"return_route": "main_menu"}), Vector2(230, 36))
	left.add_child(settings_button)

	var status := "OFFLINE • LOCAL SAVE" if GameState.is_offline else "WEB VERTICAL SLICE • LOCAL SAVE"
	var footer := DeadSignalUI.label(status, 10, DeadSignalUI.DANGER if GameState.is_offline else DeadSignalUI.MUTED)
	footer.position = Vector2(420, 334)
	footer.size = Vector2(205, 20)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(footer)

func _confirm_new() -> void:
	var dialog := ConfirmationDialog.new()
	dialog.title = "Start a new agency?"
	dialog.dialog_text = "This replaces the current local profile. A backup of the previous valid save is kept."
	dialog.ok_button_text = "START NEW"
	dialog.cancel_button_text = "CANCEL"
	dialog.confirmed.connect(func() -> void:
		GameState.new_game()
		SceneRouter.go("how_to_play", {"return_route": "headquarters", "first_time": true})
	)
	add_child(dialog)
	dialog.popup_centered(Vector2i(410, 180))
