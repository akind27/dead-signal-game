extends Node

signal audio_unlocked

var is_unlocked := false
var ambience_player: AudioStreamPlayer
var effects_player: AudioStreamPlayer

const AMBIENCE := preload("res://assets/audio/agency_ambience.wav")
const UI_CLICK := preload("res://assets/audio/ui_click.wav")
const EVIDENCE := preload("res://assets/audio/evidence.wav")
const WARNING := preload("res://assets/audio/warning.wav")

func _ready() -> void:
	ambience_player = AudioStreamPlayer.new()
	ambience_player.stream = AMBIENCE
	ambience_player.volume_db = -7.0
	ambience_player.finished.connect(func() -> void:
		if is_unlocked:
			ambience_player.play()
	)
	add_child(ambience_player)
	effects_player = AudioStreamPlayer.new()
	add_child(effects_player)

func unlock() -> void:
	if is_unlocked:
		return
	is_unlocked = true
	ambience_player.play()
	audio_unlocked.emit()

func play_click() -> void:
	_play_effect(UI_CLICK, -5.0)

func play_evidence() -> void:
	_play_effect(EVIDENCE, -2.0)

func play_warning() -> void:
	_play_effect(WARNING, -1.0)

func _play_effect(stream: AudioStream, volume_db: float) -> void:
	if not is_unlocked or effects_player == null:
		return
	effects_player.stream = stream
	effects_player.volume_db = volume_db
	effects_player.play()

func apply_settings(settings: Dictionary) -> void:
	var master_db := linear_to_db(clampf(float(settings.get("master_volume", 0.8)), 0.0, 1.0))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), master_db)
