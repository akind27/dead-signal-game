class_name LocationCanvas
extends Control

signal zone_reached(zone_id: int)
signal hotspot_requested(hotspot: Dictionary)

const ROOM_SIZE := Vector2(104, 54)
const WORLD_ORIGIN := Vector2(65, 34)
const WORLD_STEP := Vector2(126, 68)
const GRID_WIDTH := 4
const GRID_HEIGHT := 3

var case_data: Dictionary
var zones: Array = []
var hotspots: Array = []
var collected_ids: Array = []
var player_zone := 0
var player_draw_position := Vector2.ZERO
var movement_points: Array[Vector2] = []
var movement_zone_ids: Array[int] = []
var pulse := 0.0
var pressure := 0
var anchor_revealed := false
var astar := AStarGrid2D.new()

func configure(data: Dictionary, runtime: Dictionary) -> void:
	case_data = data
	zones = data.get("zones", [])
	hotspots = data.get("evidence", []).duplicate(true)
	hotspots.append_array(data.get("decoys", []).duplicate(true))
	collected_ids = runtime.get("collected_evidence", []).duplicate()
	player_zone = int(runtime.get("player_zone", data.get("entrance_zone", 0)))
	player_draw_position = _zone_center(player_zone) + Vector2(0, 17)
	pressure = int(runtime.get("pressure", 0))
	anchor_revealed = (
		str(GameState.profile.equipment.signal_meter_upgrade) == "wide_coil"
		or runtime.get("observations", []).size() >= 2
	)
	_build_astar()
	queue_redraw()

func update_runtime(runtime: Dictionary) -> void:
	collected_ids = runtime.get("collected_evidence", []).duplicate()
	pressure = int(runtime.get("pressure", pressure))
	queue_redraw()

func set_anchor_revealed(revealed: bool) -> void:
	anchor_revealed = revealed
	queue_redraw()

func current_hotspot() -> Dictionary:
	for hotspot: Dictionary in hotspots:
		if int(hotspot.get("zone", -1)) == player_zone and not collected_ids.has(hotspot.get("id", "")):
			return hotspot
	return {}

func move_direction(direction: Vector2i) -> void:
	var current_coord := _zone_coord(player_zone)
	var target_coord := current_coord + direction
	for zone: Dictionary in zones:
		if int(zone.x) == target_coord.x and int(zone.y) == target_coord.y:
			_move_to_zone(int(zone.id))
			return

func _ready() -> void:
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	set_process(true)

func _process(delta: float) -> void:
	pulse += delta
	if not movement_points.is_empty():
		var target: Vector2 = movement_points[0]
		player_draw_position = player_draw_position.move_toward(target, delta * 190.0)
		if player_draw_position.distance_to(target) < 1.0:
			player_draw_position = target
			player_zone = movement_zone_ids.pop_front()
			movement_points.pop_front()
			if movement_points.is_empty():
				zone_reached.emit(player_zone)
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	var point := Vector2(-999, -999)
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		point = event.position
	elif event is InputEventScreenTouch and event.pressed:
		point = event.position
	if point.x < -100:
		return

	for zone: Dictionary in zones:
		var zone_id := int(zone.id)
		var rect := Rect2(_zone_top_left(zone_id) - Vector2(8, 9), ROOM_SIZE + Vector2(16, 26))
		if rect.has_point(point):
			if zone_id == player_zone and not current_hotspot().is_empty():
				hotspot_requested.emit(current_hotspot())
			else:
				_move_to_zone(zone_id)
			accept_event()
			return

func _move_to_zone(target_zone: int) -> void:
	if target_zone == player_zone or not movement_points.is_empty():
		return
	var from := _zone_coord(player_zone)
	var to := _zone_coord(target_zone)
	var id_path: Array[Vector2i] = astar.get_id_path(from, to)
	if id_path.is_empty():
		return
	movement_points.clear()
	movement_zone_ids.clear()
	for index: int in range(1, id_path.size()):
		var coord: Vector2i = id_path[index]
		var zone_id := _zone_id_at(coord)
		if zone_id >= 0:
			movement_points.append(_zone_center(zone_id) + Vector2(0, 17))
			movement_zone_ids.append(zone_id)

func _build_astar() -> void:
	astar = AStarGrid2D.new()
	astar.region = Rect2i(0, 0, GRID_WIDTH, GRID_HEIGHT)
	astar.cell_size = Vector2.ONE
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	astar.update()
	for y: int in range(GRID_HEIGHT):
		for x: int in range(GRID_WIDTH):
			astar.set_point_solid(Vector2i(x, y), true)
	for zone: Dictionary in zones:
		astar.set_point_solid(Vector2i(int(zone.x), int(zone.y)), false)

func _draw() -> void:
	var location_id := str(case_data.get("location_id", "motel"))
	var palette := _palette(location_id)
	draw_rect(Rect2(Vector2.ZERO, size), palette.background)

	# Roads, paths, and cables are drawn below modules.
	for edge: Array in case_data.get("edges", []):
		var a := _zone_center(int(edge[0]))
		var b := _zone_center(int(edge[1]))
		draw_line(a, b, Color("#101417"), 18)
		draw_line(a, b, palette.path, 12)
		if location_id == "radio_station":
			draw_line(a + Vector2(0, 6), b + Vector2(0, 6), Color("#2d6467"), 2)

	var sorted_zones := zones.duplicate()
	sorted_zones.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a.y) == int(b.y):
			return int(a.x) < int(b.x)
		return int(a.y) < int(b.y)
	)
	for zone: Dictionary in sorted_zones:
		_draw_module(zone, palette, location_id)

	for hotspot: Dictionary in hotspots:
		if collected_ids.has(hotspot.get("id", "")):
			continue
		_draw_hotspot(hotspot)

	_draw_player(player_draw_position)

	if pressure >= 60:
		var alpha := clampf((pressure - 55.0) / 100.0, 0.05, 0.32)
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.16, 0.04, 0.11, alpha), false, 2)

func _draw_module(zone: Dictionary, palette: Dictionary, location_id: String) -> void:
	var top_left := _zone_top_left(int(zone.id))
	var role := str(zone.get("role", "navigation"))
	var ground: Color = palette.floor
	if role == "anchor" and anchor_revealed:
		ground = ground.darkened(0.12)
	elif role == "evidence":
		ground = ground.lightened(0.05)

	# Tile slab with a visible front face.
	draw_rect(Rect2(top_left - Vector2(3, 3), ROOM_SIZE + Vector2(6, 9)), Color("#111317"))
	draw_rect(Rect2(top_left, ROOM_SIZE), ground)
	draw_colored_polygon(PackedVector2Array([
		top_left + Vector2(0, ROOM_SIZE.y),
		top_left + ROOM_SIZE,
		top_left + ROOM_SIZE + Vector2(-5, 7),
		top_left + Vector2(5, ROOM_SIZE.y + 7),
	]), ground.darkened(0.35))
	for x: int in range(0, int(ROOM_SIZE.x), 26):
		draw_line(top_left + Vector2(x, 0), top_left + Vector2(x, ROOM_SIZE.y), palette.grid, 1)
	for y: int in range(0, int(ROOM_SIZE.y), 18):
		draw_line(top_left + Vector2(0, y), top_left + Vector2(ROOM_SIZE.x, y), palette.grid, 1)

	var variant := int(zone.get("module_variant", 0))
	_draw_prop(top_left + Vector2(18 + (variant % 3) * 26, 21 + (variant % 2) * 8), variant, location_id)
	if role == "anchor" and anchor_revealed:
		_draw_anchor(top_left + Vector2(76, 28), location_id)
	elif role == "anchor":
		_draw_story_prop(top_left + Vector2(78, 28), location_id)
	elif role == "story":
		_draw_story_prop(top_left + Vector2(78, 28), location_id)

	var caption := "%02d" % (int(zone.id) + 1)
	draw_string(ThemeDB.fallback_font, top_left + Vector2(5, 13), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#e7dfc888"))

func _draw_prop(position: Vector2, variant: int, location_id: String) -> void:
	var p := position.round()
	var ink := Color("#111317")
	if location_id == "motel":
		if variant % 2 == 0:
			draw_rect(Rect2(p - Vector2(12, 8), Vector2(27, 15)), ink)
			draw_rect(Rect2(p - Vector2(10, 6), Vector2(23, 10)), Color("#7d574d"))
			draw_rect(Rect2(p - Vector2(8, 5), Vector2(9, 6)), Color("#d1c4a6"))
		else:
			draw_rect(Rect2(p - Vector2(10, 13), Vector2(20, 21)), ink)
			draw_rect(Rect2(p - Vector2(8, 11), Vector2(16, 15)), Color("#4c3f3b"))
			draw_rect(Rect2(p - Vector2(5, 8), Vector2(10, 5)), Color("#5fd6ca"))
	elif location_id == "farm":
		if variant % 2 == 0:
			draw_rect(Rect2(p - Vector2(11, 10), Vector2(22, 18)), ink)
			draw_rect(Rect2(p - Vector2(9, 8), Vector2(18, 14)), Color("#915d3e"))
			draw_line(p - Vector2(8, 4), p + Vector2(8, 4), Color("#d3b170"), 2)
		else:
			draw_rect(Rect2(p - Vector2(3, 3), Vector2(6, 15)), Color("#69452e"))
			draw_colored_polygon(PackedVector2Array([p - Vector2(13, 3), p - Vector2(2, 16), p + Vector2(12, -2)]), Color("#7c9858"))
	else:
		draw_rect(Rect2(p - Vector2(12, 10), Vector2(24, 18)), ink)
		draw_rect(Rect2(p - Vector2(10, 8), Vector2(20, 14)), Color("#303c42"))
		draw_rect(Rect2(p - Vector2(7, 5), Vector2(12, 5)), Color("#5fd6ca"))
		draw_circle(p + Vector2(7, 4), 2, Color("#e8a84c"))

func _draw_anchor(position: Vector2, location_id: String) -> void:
	var color := Color("#c45b82") if location_id == "motel" else Color("#5fd6ca")
	draw_circle(position, 13, Color("#111317"))
	draw_circle(position, 10, Color(color, 0.28 + sin(pulse * 3.0) * 0.08))
	draw_line(position - Vector2(7, 0), position + Vector2(7, 0), color, 2)
	draw_line(position - Vector2(0, 7), position + Vector2(0, 7), color, 2)

func _draw_story_prop(position: Vector2, location_id: String) -> void:
	var ink := Color("#111317")
	draw_rect(Rect2(position - Vector2(9, 12), Vector2(18, 20)), ink)
	draw_rect(Rect2(position - Vector2(7, 10), Vector2(14, 15)), Color("#6c6456"))
	if location_id == "radio_station":
		draw_line(position + Vector2(0, -12), position + Vector2(0, -24), Color("#8f4e39"), 2)
		draw_line(position + Vector2(-6, -20), position + Vector2(6, -20), Color("#d8cfb2"), 1)

func _draw_hotspot(hotspot: Dictionary) -> void:
	var zone_id := int(hotspot.zone)
	var center := _zone_center(zone_id) + Vector2(34, -6)
	var category_id := str(hotspot.category)
	var category: Dictionary = ContentDatabase.EVIDENCE_CATEGORIES.get(category_id, ContentDatabase.EVIDENCE_CATEGORIES.signal)
	var color: Color = category.color
	var radius := 10.0 + sin(pulse * 4.0 + zone_id) * 1.5
	draw_circle(center, radius + 5, Color(color, 0.13))
	draw_circle(center, radius, Color("#111317"))
	draw_circle(center, radius - 3, color)
	var glyph: String = category.name.substr(0, 1)
	draw_string(ThemeDB.fallback_font, center + Vector2(-3, 4), glyph, HORIZONTAL_ALIGNMENT_CENTER, -1, 10, Color("#111317"))

func _draw_player(position: Vector2) -> void:
	var p := position.round()
	_draw_ellipse_rect(Rect2(p - Vector2(5, 27), Vector2(10, 10)), Color("#111317"))
	draw_circle(p - Vector2(0, 22), 4, Color("#a9724f"))
	draw_rect(Rect2(p - Vector2(7, 17), Vector2(14, 15)), Color("#111317"))
	draw_rect(Rect2(p - Vector2(5, 16), Vector2(10, 11)), Color("#d39b45"))
	draw_rect(Rect2(p - Vector2(6, 3), Vector2(5, 7)), Color("#111317"))
	draw_rect(Rect2(p + Vector2(1, -3), Vector2(5, 7)), Color("#111317"))
	draw_rect(Rect2(p + Vector2(7, -14), Vector2(5, 8)), Color("#111317"))
	draw_rect(Rect2(p + Vector2(8, -13), Vector2(3, 4)), Color("#5fd6ca"))

func _palette(location_id: String) -> Dictionary:
	match location_id:
		"farm":
			return {
				"background": Color("#3a3b32"),
				"floor": Color("#6b5940"),
				"path": Color("#4d4738"),
				"grid": Color("#3d382e"),
			}
		"radio_station":
			return {
				"background": Color("#182126"),
				"floor": Color("#3b474a"),
				"path": Color("#29383d"),
				"grid": Color("#222c30"),
			}
		_:
			return {
				"background": Color("#292b2a"),
				"floor": Color("#5b5148"),
				"path": Color("#46413d"),
				"grid": Color("#39332f"),
			}

func _zone_top_left(zone_id: int) -> Vector2:
	var coord := _zone_coord(zone_id)
	return WORLD_ORIGIN + Vector2(coord.x * WORLD_STEP.x, coord.y * WORLD_STEP.y)

func _zone_center(zone_id: int) -> Vector2:
	return _zone_top_left(zone_id) + ROOM_SIZE * 0.5

func _zone_coord(zone_id: int) -> Vector2i:
	for zone: Dictionary in zones:
		if int(zone.id) == zone_id:
			return Vector2i(int(zone.x), int(zone.y))
	return Vector2i.ZERO

func _zone_id_at(coord: Vector2i) -> int:
	for zone: Dictionary in zones:
		if int(zone.x) == coord.x and int(zone.y) == coord.y:
			return int(zone.id)
	return -1

func _draw_ellipse_rect(rect: Rect2, color: Color) -> void:
	draw_set_transform(rect.get_center(), 0.0, rect.size * 0.5)
	draw_circle(Vector2.ZERO, 1.0, color)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
