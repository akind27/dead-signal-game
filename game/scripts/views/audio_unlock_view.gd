extends Control

func _ready() -> void:
	DeadSignalUI.background(self, "res://assets/placeholder/generated/dead_signal_key_art.png", Color(0.03, 0.05, 0.07, 0.62))
	var band := ColorRect.new()
	band.color = Color("#0b1014d9")
	band.position = Vector2(0, 116)
	band.size = Vector2(640, 132)
	add_child(band)
	var label := DeadSignalUI.title("DEAD SIGNAL")
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = Vector2(0, 128)
	label.size = Vector2(640, 48)
	label.add_theme_font_size_override("font_size", 38)
	add_child(label)
	var copy := DeadSignalUI.label("Audio begins only after your first tap.\nNo microphone or camera permission is used.", 12, DeadSignalUI.MUTED)
	copy.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	copy.position = Vector2(100, 174)
	copy.size = Vector2(440, 44)
	add_child(copy)
	var button := DeadSignalUI.button("TAP TO TUNE IN", _unlock, Vector2(200, 48))
	button.position = Vector2(220, 244)
	button.size = Vector2(200, 48)
	add_child(button)

func _unlock() -> void:
	AudioService.unlock()
	SceneRouter.go("main_menu")
