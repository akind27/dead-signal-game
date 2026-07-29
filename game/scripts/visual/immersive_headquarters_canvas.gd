class_name ImmersiveHeadquartersCanvas
extends Control

signal station_selected(station_id: String)

const BACKGROUND := preload("res://assets/visual/generated/headquarters.png")
const INVESTIGATOR := preload("res://assets/visual/generated/investigator.png")
const STATIONS := {
	"incident_board": Rect2(38, 54, 142, 108),
	"radio": Rect2(181, 62, 141, 96),
	"town_map": Rect2(329, 48, 151, 114),
	"artifacts": Rect2(492, 74, 128, 116),
	"journal": Rect2(38, 165, 170, 116),
	"workbench": Rect2(420, 172, 194, 122),
}
const DESTINATIONS := {
	"incident_board": Vector2(177, 190),
	"radio": Vector2(275, 187),
	"town_map": Vector2(385, 188),
	"artifacts": Vector2(500, 213),
	"journal": Vector2(205, 267),
	"workbench": Vector2(426, 272),
}

var player_position := Vector2(322, 280)
var target_station := ""
var repaired := false
var pulse := 0.0


func configure(is_repaired: bool) -> void:
	repaired = is_repaired
	queue_redraw()


func _ready() -> void:
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(true)


func _process(delta: float) -> void:
	pulse += delta
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_select_at(event.position)
	elif event is InputEventScreenTouch and event.pressed:
		_select_at(event.position)


func _select_at(point: Vector2) -> void:
	for station_id: String in STATIONS:
		if STATIONS[station_id].grow(8).has_point(point):
			target_station = station_id
			var tween := create_tween()
			tween.set_trans(Tween.TRANS_SINE)
			tween.set_ease(Tween.EASE_IN_OUT)
			tween.tween_property(self, "player_position", DESTINATIONS[station_id], 0.38)
			tween.tween_callback(func() -> void: station_selected.emit(station_id))
			accept_event()
			return


func _draw() -> void:
	draw_texture_rect(BACKGROUND, Rect2(Vector2.ZERO, size), false)
	for station_id: String in STATIONS:
		_draw_station_marker(station_id)
	_draw_player()
	if repaired:
		var glow := 0.22 + sin(pulse * 3.0) * 0.06
		draw_circle(Vector2(257, 116), 24.0, Color(0.37, 0.84, 0.79, glow))
		draw_polyline(PackedVector2Array([
			Vector2(235, 118), Vector2(242, 112), Vector2(248, 121),
			Vector2(255, 106), Vector2(262, 122), Vector2(269, 112), Vector2(278, 118),
		]), Color("#7cf2e2"), 2.0)


func _draw_station_marker(station_id: String) -> void:
	var rect: Rect2 = STATIONS[station_id]
	var center := rect.get_center()
	var active := station_id == target_station
	var color := Color("#f0b85a") if active else Color("#7ee4d6")
	var radius := 11.0 + sin(pulse * 2.2 + center.x) * 1.3
	draw_circle(center, radius + 7.0, Color(color, 0.08))
	draw_circle(center, radius, Color(color, 0.46 if active else 0.26), false, 2.0)
	draw_circle(center, 2.5, color)


func _draw_player() -> void:
	draw_set_transform(player_position + Vector2(0, 3), 0.0, Vector2(1.0, 0.38))
	draw_circle(Vector2.ZERO, 13.0, Color(0.02, 0.03, 0.04, 0.62))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_texture_rect(INVESTIGATOR, Rect2(player_position + Vector2(-20, -60), Vector2(40, 64)), false)
