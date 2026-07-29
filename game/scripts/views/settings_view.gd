extends Control

var return_route := "main_menu"

func configure(payload: Dictionary) -> void:
	return_route = str(payload.get("return_route", "main_menu"))

func _ready() -> void:
	DeadSignalUI.background(self, "", Color("#11151b"))
	var panel := DeadSignalUI.panel()
	panel.position = Vector2(78, 24)
	panel.size = Vector2(484, 314)
	add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 7)
	panel.add_child(column)
	column.add_child(DeadSignalUI.title("ACCESSIBILITY & AUDIO"))
	column.add_child(_slider_row("MASTER VOLUME", float(SettingsService.get_value("master_volume")), func(value: float) -> void:
		SettingsService.set_value("master_volume", value)
		AudioService.apply_settings(SettingsService.values)
	))
	column.add_child(_slider_row("TEXT SIZE", float(SettingsService.get_value("text_scale")), func(value: float) -> void:
		SettingsService.set_value("text_scale", value)
	))
	column.add_child(_toggle("REDUCED FLASHING", "reduced_flashing"))
	column.add_child(_toggle("REDUCED SCREEN SHAKE", "reduced_shake"))
	column.add_child(_toggle("HIGH-CONTRAST MARKERS", "high_contrast_markers"))
	column.add_child(DeadSignalUI.wrapped_label("Icons accompany evidence colors. Vibration is disabled by default and never required.", 10, DeadSignalUI.MUTED))
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(spacer)
	column.add_child(DeadSignalUI.button("SAVE & RETURN", func() -> void:
		GameState.save_game()
		SceneRouter.go(return_route)
	, Vector2(0, 42)))

func _slider_row(caption: String, value: float, callback: Callable) -> Control:
	var row := HBoxContainer.new()
	var caption_label := DeadSignalUI.label(caption, 11, DeadSignalUI.PAPER)
	caption_label.custom_minimum_size.x = 132
	row.add_child(caption_label)
	var slider := HSlider.new()
	slider.custom_minimum_size.x = 250
	slider.min_value = 0.5 if caption == "TEXT SIZE" else 0.0
	slider.max_value = 1.5 if caption == "TEXT SIZE" else 1.0
	slider.step = 0.05
	slider.value = value
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(callback)
	row.add_child(slider)
	return row

func _toggle(caption: String, key: String) -> CheckButton:
	var toggle := CheckButton.new()
	toggle.text = caption
	toggle.button_pressed = bool(SettingsService.get_value(key))
	toggle.toggled.connect(func(enabled: bool) -> void: SettingsService.set_value(key, enabled))
	return toggle
