extends Node

var current_view: Control

func _ready() -> void:
	get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	get_tree().root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	SceneRouter.route_requested.connect(_show_route)
	GameState.save_warning.connect(_show_save_warning)
	if not GameState.pending_warning.is_empty():
		call_deferred("_show_save_warning", GameState.pending_warning)
		GameState.pending_warning = ""
	_show_route("audio_unlock", {})

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_CLOSE_REQUEST:
		if not GameState.profile.is_empty():
			GameState.save_game()

func _show_route(route: String, payload: Dictionary) -> void:
	if is_instance_valid(current_view):
		current_view.queue_free()
	var view_script: Script
	match route:
		"audio_unlock":
			view_script = preload("res://scripts/views/audio_unlock_view.gd")
		"main_menu":
			view_script = preload("res://scripts/views/main_menu_view.gd")
		"signal_shift":
			view_script = preload("res://scripts/views/signal_shift_view.gd")
		"headquarters":
			view_script = preload("res://scripts/views/headquarters_view.gd")
		"incident_board":
			view_script = preload("res://scripts/views/incident_board_view.gd")
		"briefing":
			view_script = preload("res://scripts/views/briefing_view.gd")
		"loadout":
			view_script = preload("res://scripts/views/loadout_view.gd")
		"investigation":
			view_script = preload("res://scripts/views/investigation_view.gd")
		"case_report":
			view_script = preload("res://scripts/views/case_report_view.gd")
		"journal":
			view_script = preload("res://scripts/views/journal_view.gd")
		"workbench":
			view_script = preload("res://scripts/views/workbench_view.gd")
		"settings":
			view_script = preload("res://scripts/views/settings_view.gd")
		"how_to_play":
			view_script = preload("res://scripts/views/how_to_play_view.gd")
		"station":
			view_script = preload("res://scripts/views/station_view.gd")
		"generator_debug":
			view_script = preload("res://scripts/views/generator_debug_view.gd")
		_:
			push_warning("Unknown route: %s" % route)
			view_script = preload("res://scripts/views/headquarters_view.gd")
	current_view = view_script.new()
	current_view.theme = DeadSignalUI.make_theme()
	current_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if current_view.has_method("configure"):
		current_view.configure(payload)
	add_child(current_view)

func _show_save_warning(message: String) -> void:
	if message.is_empty():
		return
	call_deferred("_popup_warning", message)

func _popup_warning(message: String) -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "Local save warning"
	dialog.dialog_text = message
	dialog.ok_button_text = "UNDERSTOOD"
	add_child(dialog)
	dialog.popup_centered(Vector2i(440, 180))
