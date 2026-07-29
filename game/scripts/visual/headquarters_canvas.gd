class_name HeadquartersCanvas
extends Control

signal station_selected(station_id: String)

const STATIONS := {
	"incident_board": Rect2(54, 38, 92, 72),
	"journal": Rect2(184, 45, 74, 62),
	"radio": Rect2(304, 34, 86, 74),
	"workbench": Rect2(430, 42, 110, 65),
	"artifacts": Rect2(74, 160, 115, 56),
	"town_map": Rect2(405, 154, 118, 62),
}

var player_position := Vector2(315, 168)
var target_station := ""
var repaired := false
var pulse := 0.0

func configure(is_repaired: bool) -> void:
	repaired = is_repaired
	queue_redraw()

func _ready() -> void:
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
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
		var rect: Rect2 = STATIONS[station_id]
		if rect.grow(10).has_point(point):
			target_station = station_id
			var destination := Vector2(rect.get_center().x, rect.end.y + 18)
			var tween := create_tween()
			tween.set_trans(Tween.TRANS_SINE)
			tween.set_ease(Tween.EASE_IN_OUT)
			tween.tween_property(self, "player_position", destination, 0.32)
			tween.tween_callback(func() -> void: station_selected.emit(station_id))
			accept_event()
			return

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#242a2b"))
	# Timber floor with worn boards.
	for y: int in range(0, int(size.y), 24):
		draw_rect(Rect2(0, y, size.x, 22), Color("#4b4035") if (y / 24 as int) % 2 == 0 else Color("#433a32"))
		draw_line(Vector2(0, y + 22), Vector2(size.x, y + 22), Color("#201d1c"), 2)
	for x: int in range(18, int(size.x), 80):
		draw_line(Vector2(x, 0), Vector2(x - 10, size.y), Color("#62534455"), 1)

	# Back wall and patched lower face.
	draw_rect(Rect2(0, 0, size.x, 30), Color("#171b1e"))
	draw_rect(Rect2(0, 25, size.x, 12), Color("#30393b"))
	draw_line(Vector2(0, 36), Vector2(size.x, 36), Color("#0d1012"), 3)

	_draw_station("incident_board", Color("#796148"), "INCIDENTS")
	_draw_station("journal", Color("#5d5546"), "JOURNAL")
	_draw_station("radio", Color("#303d42"), "RADIO")
	_draw_station("workbench", Color("#59483b"), "WORKBENCH")
	_draw_station("artifacts", Color("#433b36"), "ARTIFACTS")
	_draw_station("town_map", Color("#455246"), "TOWN MAP")

	# Loose cables, rug, and warm light pools.
	draw_colored_polygon(PackedVector2Array([Vector2(240, 138), Vector2(396, 138), Vector2(418, 226), Vector2(218, 226)]), Color("#332d31"))
	for i: int in range(5):
		draw_line(Vector2(236 + i * 34, 144), Vector2(224 + i * 40, 220), Color("#58454a"), 2)
	draw_arc(Vector2(345, 125), 62, 0, PI, 24, Color("#e8a84c28"), 28)

	# Player sprite.
	_draw_character(player_position, Color("#d39b45"))

	# Radio improvement has a visible cyan waveform.
	if repaired:
		var glow := 0.55 + sin(pulse * 3.0) * 0.2
		draw_circle(Vector2(347, 70), 22, Color(0.37, 0.84, 0.79, glow * 0.18))
		draw_polyline(PackedVector2Array([
			Vector2(324, 72), Vector2(331, 66), Vector2(337, 75),
			Vector2(344, 60), Vector2(351, 76), Vector2(358, 67), Vector2(368, 72),
		]), Color("#5fd6ca"), 2)

func _draw_station(id: String, color: Color, caption: String) -> void:
	var rect: Rect2 = STATIONS[id]
	var active := id == target_station
	draw_rect(rect.grow(3), Color("#0d1012"))
	draw_rect(rect, color)
	draw_rect(Rect2(rect.position + Vector2(5, 6), Vector2(rect.size.x - 10, rect.size.y - 20)), color.lightened(0.12))
	draw_line(rect.position + Vector2(5, rect.size.y - 15), rect.end - Vector2(5, 15), Color("#171617"), 2)
	var marker_color := Color("#e8a84c") if active else Color("#5fd6ca")
	draw_circle(rect.position + Vector2(rect.size.x - 9, 9), 3.5 + sin(pulse * 2.0) * 0.8, marker_color)
	draw_string(ThemeDB.fallback_font, rect.position + Vector2(6, rect.size.y - 4), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#e7dfc8"))

func _draw_character(position: Vector2, coat: Color) -> void:
	var p := position.round()
	_draw_ellipse_rect(Rect2(p - Vector2(5, 28), Vector2(10, 10)), Color("#15131a"))
	draw_circle(p - Vector2(0, 23), 4, Color("#a9724f"))
	draw_rect(Rect2(p - Vector2(7, 18), Vector2(14, 16)), Color("#15131a"))
	draw_rect(Rect2(p - Vector2(5, 17), Vector2(10, 12)), coat)
	draw_rect(Rect2(p - Vector2(6, 3), Vector2(5, 7)), Color("#15131a"))
	draw_rect(Rect2(p + Vector2(1, -3), Vector2(5, 7)), Color("#15131a"))

func _draw_ellipse_rect(rect: Rect2, color: Color) -> void:
	draw_set_transform(rect.get_center(), 0.0, rect.size * 0.5)
	draw_circle(Vector2.ZERO, 1.0, color)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
