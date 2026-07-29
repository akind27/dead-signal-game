class_name ImmersiveLocationCanvas
extends Control

signal zone_reached(zone_id: int)
signal hotspot_requested(hotspot: Dictionary)

const GRID_WIDTH := 4
const GRID_HEIGHT := 3
const HIT_RADIUS := 42.0
const INVESTIGATOR := preload("res://assets/visual/generated/investigator.png")
const LOCATION_TEXTURES := {
	"motel": preload("res://assets/visual/generated/motel.png"),
	"farm": preload("res://assets/visual/generated/farm.png"),
	"radio_station": preload("res://assets/visual/generated/radio-station.png"),
}
const LOCATION_ANCHORS := {
	"motel": [
		Vector2(92, 294), Vector2(218, 294), Vector2(348, 290), Vector2(510, 292),
		Vector2(98, 214), Vector2(230, 214), Vector2(360, 212), Vector2(516, 210),
		Vector2(112, 132), Vector2(236, 132), Vector2(365, 130), Vector2(508, 132),
	],
	"farm": [
		Vector2(96, 302), Vector2(226, 300), Vector2(374, 298), Vector2(518, 295),
		Vector2(104, 220), Vector2(230, 220), Vector2(370, 218), Vector2(522, 218),
		Vector2(112, 132), Vector2(238, 130), Vector2(382, 130), Vector2(520, 132),
	],
	"radio_station": [
		Vector2(98, 300), Vector2(226, 300), Vector2(374, 296), Vector2(520, 296),
		Vector2(104, 220), Vector2(234, 218), Vector2(372, 216), Vector2(520, 214),
		Vector2(112, 132), Vector2(240, 130), Vector2(382, 132), Vector2(518, 134),
	],
}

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
	player_draw_position = _zone_center(player_zone)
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
	var target_coord := _zone_coord(player_zone) + direction
	for zone: Dictionary in zones:
		if int(zone.x) == target_coord.x and int(zone.y) == target_coord.y:
			_move_to_zone(int(zone.id))
			return


func _ready() -> void:
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(true)


func _process(delta: float) -> void:
	pulse += delta
	if not movement_points.is_empty():
		var target: Vector2 = movement_points[0]
		player_draw_position = player_draw_position.move_toward(target, delta * 175.0)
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

	var closest_zone := -1
	var closest_distance := INF
	for zone: Dictionary in zones:
		var zone_id := int(zone.id)
		var distance := point.distance_to(_zone_center(zone_id))
		if distance < closest_distance:
			closest_zone = zone_id
			closest_distance = distance
	if closest_zone < 0 or closest_distance > HIT_RADIUS:
		return
	if closest_zone == player_zone and not current_hotspot().is_empty():
		hotspot_requested.emit(current_hotspot())
	else:
		_move_to_zone(closest_zone)
	accept_event()


func _move_to_zone(target_zone: int) -> void:
	if target_zone == player_zone or not movement_points.is_empty():
		return
	var id_path: Array[Vector2i] = astar.get_id_path(_zone_coord(player_zone), _zone_coord(target_zone))
	if id_path.is_empty():
		return
	movement_points.clear()
	movement_zone_ids.clear()
	for index: int in range(1, id_path.size()):
		var zone_id := _zone_id_at(id_path[index])
		if zone_id >= 0:
			movement_points.append(_zone_center(zone_id))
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
	var background: Texture2D = LOCATION_TEXTURES.get(location_id, LOCATION_TEXTURES.motel)
	draw_texture_rect(background, Rect2(Vector2.ZERO, size), false)

	for edge: Array in case_data.get("edges", []):
		_draw_route(_zone_center(int(edge[0])), _zone_center(int(edge[1])))

	for zone: Dictionary in zones:
		var zone_id := int(zone.id)
		var center := _zone_center(zone_id)
		var is_current := zone_id == player_zone
		var ring_color := Color("#f0b85a") if is_current else Color("#7ee4d6")
		var ring_alpha := 0.86 if is_current else 0.22
		draw_circle(center, 13.0 + sin(pulse * 2.4 + zone_id) * 1.2, Color(ring_color, ring_alpha), false, 2.0)
		if is_current:
			draw_circle(center, 18.0, Color(0.04, 0.06, 0.07, 0.36))

	for hotspot: Dictionary in hotspots:
		if not collected_ids.has(hotspot.get("id", "")):
			_draw_hotspot(hotspot)

	if anchor_revealed:
		_draw_anchor()
	_draw_player(player_draw_position)
	_draw_pressure_vignette()


func _draw_route(a: Vector2, b: Vector2) -> void:
	var distance := a.distance_to(b)
	if distance < 1.0:
		return
	var steps := maxi(2, floori(distance / 16.0))
	for index: int in range(1, steps):
		var t := float(index) / float(steps)
		var point := a.lerp(b, t)
		draw_circle(point, 1.4, Color(0.63, 0.91, 0.85, 0.28))


func _draw_hotspot(hotspot: Dictionary) -> void:
	var zone_id := int(hotspot.zone)
	var center := _zone_center(zone_id) + Vector2(15, -13)
	var category_id := str(hotspot.category)
	var category: Dictionary = ContentDatabase.EVIDENCE_CATEGORIES.get(category_id, ContentDatabase.EVIDENCE_CATEGORIES.signal)
	var color: Color = category.color
	var radius := 7.0 + sin(pulse * 4.0 + zone_id) * 1.2
	draw_circle(center, radius + 10.0, Color(color, 0.09))
	draw_circle(center, radius + 4.0, Color(color, 0.18), false, 2.0)
	match category_id:
		"sound":
			for ring: int in range(3):
				draw_arc(center, 4.0 + ring * 4.0, -0.8, 0.8, 10, color, 1.8)
		"temperature":
			draw_line(center + Vector2(0, -7), center + Vector2(0, 5), color, 3.0)
			draw_circle(center + Vector2(0, 7), 4.0, color)
		"physical":
			draw_colored_polygon(PackedVector2Array([
				center + Vector2(0, -8), center + Vector2(7, 5),
				center + Vector2(0, 9), center + Vector2(-7, 5),
			]), color)
		_:
			draw_polyline(PackedVector2Array([
				center + Vector2(-9, 3), center + Vector2(-4, -3),
				center + Vector2(0, 5), center + Vector2(5, -6),
				center + Vector2(9, 1),
			]), color, 2.0)


func _draw_anchor() -> void:
	var anchor: Dictionary = case_data.get("anchor", {})
	var zone_id := int(anchor.get("zone", -1))
	if zone_id < 0:
		return
	var center := _zone_center(zone_id) + Vector2(-16, -13)
	var color := Color("#d679a0") if str(case_data.get("location_id", "")) == "motel" else Color("#71e6d6")
	var size_pulse := 9.0 + sin(pulse * 3.0) * 1.5
	draw_circle(center, size_pulse + 7.0, Color(color, 0.12))
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(0, -size_pulse), center + Vector2(size_pulse, 0),
		center + Vector2(0, size_pulse), center + Vector2(-size_pulse, 0),
	]), Color(color, 0.82))
	draw_circle(center, 3.0, Color("#10151a"))


func _draw_player(position: Vector2) -> void:
	var bob := sin(pulse * 5.0) * 0.8 if not movement_points.is_empty() else 0.0
	draw_set_transform(position + Vector2(0, 2), 0.0, Vector2(1.0, 0.38))
	draw_circle(Vector2.ZERO, 13.0, Color(0.02, 0.03, 0.04, 0.62))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var rect := Rect2(position + Vector2(-20, -60 + bob), Vector2(40, 64))
	draw_texture_rect(INVESTIGATOR, rect, false)


func _draw_pressure_vignette() -> void:
	if pressure < 55:
		return
	var color := Color(0.42, 0.05, 0.16, clampf((pressure - 48.0) / 190.0, 0.05, 0.30))
	for inset: int in range(0, 18, 4):
		draw_rect(Rect2(Vector2(inset, inset), size - Vector2(inset * 2, inset * 2)), color, false, 4.0)


func _zone_center(zone_id: int) -> Vector2:
	var coord := _zone_coord(zone_id)
	var location_id := str(case_data.get("location_id", "motel"))
	var anchors: Array = LOCATION_ANCHORS.get(location_id, LOCATION_ANCHORS.motel)
	var index := clampi(coord.y * GRID_WIDTH + coord.x, 0, anchors.size() - 1)
	return anchors[index]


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
