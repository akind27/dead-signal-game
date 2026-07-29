class_name SignalShiftCanvas
extends Control

signal shift_over(result: Dictionary)
signal cue_changed(text: String, color: Color)
signal action_context_changed(label: String, color: Color)

const BACKGROUND := preload("res://assets/visual/generated/headquarters.png")
const INVESTIGATOR := preload("res://assets/visual/generated/investigator.png")
const ROUND_SECONDS := 100.0
const ORDER_SECONDS := 42.0
const MOVE_SPEED := 122.0
const PLAYER_RADIUS := 9.0
const INTERACT_RADIUS := 38.0
const PROCESS_SECONDS := 1.25
const JOYSTICK_CENTER := Vector2(66, 298)
const JOYSTICK_RADIUS := 43.0

const KIND_DATA := {
	"echo": {"color": Color("#d679a0"), "recipe": ["scan", "tune"]},
	"root": {"color": Color("#9fc85f"), "recipe": ["scan", "seal"]},
	"borrower": {"color": Color("#a88bd8"), "recipe": ["tune", "seal"]},
}
const SOURCES := {
	"echo": Vector2(92, 171),
	"root": Vector2(145, 171),
	"borrower": Vector2(198, 171),
}
const STATIONS := {
	"scan": Vector2(278, 169),
	"tune": Vector2(366, 169),
	"seal": Vector2(416, 216),
	"send": Vector2(504, 309),
}
const BLOCKERS := [
	Rect2(22, 42, 158, 112),
	Rect2(188, 42, 137, 112),
	Rect2(336, 34, 140, 120),
	Rect2(488, 42, 137, 126),
	Rect2(433, 180, 190, 111),
	Rect2(18, 288, 205, 72),
	Rect2(366, 326, 177, 34),
]

var rng := RandomNumberGenerator.new()
var running := false
var shift_paused := false
var practice := false
var time_left := ROUND_SECONDS
var spawn_elapsed := 0.0
var next_order_id := 1
var score := 0
var deliveries := 0
var streak := 0
var tickets: Array[Dictionary] = []
var held_item: Dictionary = {}
var dropped_items: Array[Dictionary] = []
var station_positions: Dictionary = STATIONS.duplicate()
var player_position := Vector2(324, 258)
var player_moving := false
var player_facing_right := true
var touch_vector := Vector2.ZERO
var joystick_touch_id := -1
var mouse_joystick := false
var mobile_action_held := false
var keyboard_action_was_held := false
var active_station := ""
var process_progress := 0.0
var pulse := 0.0
var cue_text := "FOLLOW THE ICONS"
var cue_color := Color("#d8cfb2")
var cue_time := 0.0
var disabled_station := ""
var surge_time := 0.0
var surge_elapsed := 0.0
var action_context := "PICK"
var action_context_color := Color("#d8cfb2")


func configure(is_practice: bool) -> void:
	practice = is_practice


func start_shift() -> void:
	if practice:
		var practice_count := int(GameState.profile.daily.practice_count)
		rng.seed = SeedService.practice_seed(str(GameState.profile.profile_id), practice_count)
		GameState.profile.daily.practice_count = practice_count + 1
		GameState.save_game()
	else:
		rng.seed = SeedService.daily_seed()
	_build_station_layout()
	running = true
	shift_paused = false
	time_left = 120.0 if practice else ROUND_SECONDS
	spawn_elapsed = 0.0
	next_order_id = 1
	score = 0
	deliveries = 0
	streak = 0
	tickets.clear()
	held_item.clear()
	dropped_items.clear()
	player_position = Vector2(324, 258)
	player_moving = false
	player_facing_right = true
	disabled_station = ""
	surge_time = 0.0
	surge_elapsed = 0.0
	_spawn_order()
	_set_cue("FOLLOW THE ARROW", Color("#7ee4d6"), 2.5)
	_update_action_context(true)
	queue_redraw()


func stop_shift() -> void:
	if running:
		_finish_shift()


func set_shift_paused(value: bool) -> void:
	shift_paused = value
	if value:
		mobile_action_held = false
		touch_vector = Vector2.ZERO
		active_station = ""
		process_progress = 0.0


func action_started() -> void:
	if not running:
		return
	mobile_action_held = true
	_action_pressed()


func action_ended() -> void:
	mobile_action_held = false
	active_station = ""
	process_progress = 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	set_process(true)


func _process(delta: float) -> void:
	pulse += delta
	if cue_time > 0.0:
		cue_time -= delta
	if not running:
		queue_redraw()
		return
	if shift_paused:
		queue_redraw()
		return

	var keyboard_vector := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var move_vector := touch_vector if touch_vector.length() > keyboard_vector.length() else keyboard_vector
	_move_player(move_vector, delta)

	var keyboard_action := Input.is_action_pressed("interact")
	if keyboard_action and not keyboard_action_was_held:
		_action_pressed()
	keyboard_action_was_held = keyboard_action
	if keyboard_action or mobile_action_held:
		_process_at_station(delta)
	else:
		active_station = ""
		process_progress = 0.0

	time_left = maxf(0.0, time_left - delta)
	spawn_elapsed += delta
	if deliveries > 0 and spawn_elapsed >= 11.0 and tickets.size() < 4:
		spawn_elapsed = 0.0
		_spawn_order()
	_update_tickets(delta)
	_update_surge(delta)
	_update_action_context()
	if time_left <= 0.0:
		_finish_shift()
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x < 155.0 and event.position.y > 210.0 and joystick_touch_id < 0:
			joystick_touch_id = event.index
			_update_joystick(event.position)
			accept_event()
		elif not event.pressed and event.index == joystick_touch_id:
			joystick_touch_id = -1
			touch_vector = Vector2.ZERO
			accept_event()
	elif event is InputEventScreenDrag and event.index == joystick_touch_id:
		_update_joystick(event.position)
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and event.position.x < 155.0 and event.position.y > 210.0:
			mouse_joystick = true
			_update_joystick(event.position)
			accept_event()
		elif not event.pressed and mouse_joystick:
			mouse_joystick = false
			touch_vector = Vector2.ZERO
			accept_event()
	elif event is InputEventMouseMotion and mouse_joystick:
		_update_joystick(event.position)
		accept_event()


func _update_joystick(point: Vector2) -> void:
	touch_vector = (point - JOYSTICK_CENTER) / JOYSTICK_RADIUS
	if touch_vector.length() > 1.0:
		touch_vector = touch_vector.normalized()


func _move_player(direction: Vector2, delta: float) -> void:
	if direction.length() < 0.08:
		player_moving = false
		return
	player_moving = true
	if absf(direction.x) > 0.05:
		player_facing_right = direction.x > 0.0
	var velocity := direction.normalized() * MOVE_SPEED * delta
	var candidate_x := player_position + Vector2(velocity.x, 0)
	if _position_is_free(candidate_x):
		player_position.x = candidate_x.x
	var candidate_y := player_position + Vector2(0, velocity.y)
	if _position_is_free(candidate_y):
		player_position.y = candidate_y.y


func _position_is_free(position: Vector2) -> bool:
	if position.x < 20.0 or position.x > 620.0 or position.y < 58.0 or position.y > 344.0:
		return false
	for blocker: Rect2 in BLOCKERS:
		if blocker.grow(PLAYER_RADIUS).has_point(position):
			return false
	return true


func _action_pressed() -> void:
	if held_item.is_empty():
		var dropped_index := _nearest_dropped_item()
		if dropped_index >= 0:
			held_item = dropped_items.pop_at(dropped_index)
			_set_cue("PICKED UP", held_item.color, 1.0)
			_update_action_context()
			return
		var source_kind := _nearest_source()
		if not source_kind.is_empty():
			held_item = {
				"kind": source_kind,
				"stage": 0,
				"color": KIND_DATA[source_kind].color,
			}
			_set_cue("PACKAGE READY", held_item.color, 1.0)
			_update_action_context()
		return

	if held_item.is_empty():
		return
	if player_position.distance_to(station_positions.send) <= INTERACT_RADIUS:
		_deliver_item()
		return
	var expected_station := _expected_station()
	if not expected_station.is_empty() and player_position.distance_to(station_positions[expected_station]) <= INTERACT_RADIUS:
		return
	_drop_item()


func _process_at_station(delta: float) -> void:
	if held_item.is_empty():
		active_station = ""
		process_progress = 0.0
		return
	var expected_station := _expected_station()
	if expected_station.is_empty():
		active_station = ""
		process_progress = 0.0
		return
	if player_position.distance_to(station_positions[expected_station]) > INTERACT_RADIUS:
		active_station = ""
		process_progress = 0.0
		return
	if expected_station == disabled_station:
		active_station = ""
		process_progress = 0.0
		_set_cue("STATION SURGE", Color("#e56b84"), 0.4)
		return
	if active_station != expected_station:
		active_station = expected_station
		process_progress = 0.0
	process_progress += delta
	if process_progress >= PROCESS_SECONDS:
		held_item.stage = int(held_item.stage) + 1
		active_station = ""
		process_progress = 0.0
		AudioService.play_evidence()
		if _expected_station().is_empty():
			_set_cue("READY TO SEND", Color("#f0b85a"), 1.5)
		else:
			_set_cue("NEXT STATION", held_item.color, 1.0)
		_update_action_context()


func _drop_item() -> void:
	var dropped := held_item.duplicate(true)
	dropped["position"] = player_position + Vector2(0, 8)
	dropped_items.append(dropped)
	held_item.clear()
	_set_cue("DROPPED", Color("#a3aaa5"), 0.8)
	_update_action_context()


func _deliver_item() -> void:
	if not _expected_station().is_empty():
		_set_cue("NOT READY", Color("#e56b84"), 0.8)
		return
	var match_index := -1
	var best_time := -1.0
	for index: int in range(tickets.size()):
		if str(tickets[index].kind) == str(held_item.kind) and float(tickets[index].time_left) > best_time:
			match_index = index
			best_time = float(tickets[index].time_left)
	if match_index < 0:
		_set_cue("NO MATCHING TICKET", Color("#e56b84"), 0.8)
		return
	var delivered_ticket: Dictionary = tickets.pop_at(match_index)
	streak += 1
	deliveries += 1
	var earned := 100 + roundi(float(delivered_ticket.time_left) * 2.0) + (streak - 1) * 25
	score += earned
	held_item.clear()
	AudioService.play_evidence()
	_set_cue("+%d  COMBO x%d" % [earned, streak], Color("#9fc85f"), 1.4)
	while tickets.size() < 2 and time_left > 8.0:
		_spawn_order()
	_update_action_context()


func _nearest_source() -> String:
	var nearest := ""
	var distance := INTERACT_RADIUS
	for kind: String in SOURCES:
		var candidate := player_position.distance_to(SOURCES[kind])
		if candidate <= distance:
			distance = candidate
			nearest = kind
	return nearest


func _build_station_layout() -> void:
	var slots := [
		Vector2(278, 169),
		Vector2(366, 169),
		Vector2(416, 216),
	]
	for index: int in range(slots.size() - 1, 0, -1):
		var swap_index := rng.randi_range(0, index)
		var temporary: Vector2 = slots[index]
		slots[index] = slots[swap_index]
		slots[swap_index] = temporary
	station_positions = {"send": STATIONS.send}
	for index: int in range(3):
		station_positions[["scan", "tune", "seal"][index]] = slots[index]


func _nearest_dropped_item() -> int:
	var nearest_index := -1
	var distance := 26.0
	for index: int in range(dropped_items.size()):
		var candidate := player_position.distance_to(dropped_items[index].position)
		if candidate <= distance:
			distance = candidate
			nearest_index = index
	return nearest_index


func _expected_station() -> String:
	if held_item.is_empty():
		return ""
	var recipe: Array = KIND_DATA[str(held_item.kind)].recipe
	var stage := int(held_item.stage)
	return str(recipe[stage]) if stage < recipe.size() else ""


func _active_ticket_index() -> int:
	if tickets.is_empty():
		return -1
	if not held_item.is_empty():
		for index: int in range(tickets.size()):
			if str(tickets[index].kind) == str(held_item.kind):
				return index
	return 0


func _guide_target() -> Dictionary:
	var ticket_index := _active_ticket_index()
	if ticket_index < 0:
		return {}
	if held_item.is_empty():
		var kind := str(tickets[ticket_index].kind)
		return {
			"position": SOURCES[kind],
			"color": KIND_DATA[kind].color,
			"step": 1,
			"label": "PICK %s PACKAGE" % kind.to_upper(),
			"short_label": "PICK",
		}
	var expected_station := _expected_station()
	if not expected_station.is_empty():
		var station_color := Color("#e56b84") if expected_station == disabled_station else _station_color(expected_station)
		return {
			"position": station_positions[expected_station],
			"color": station_color,
			"step": int(held_item.stage) + 2,
			"label": (
				"WAIT • %s REBOOTING" % expected_station.to_upper()
				if expected_station == disabled_station
				else "HOLD A AT %s" % expected_station.to_upper()
			),
			"short_label": "HOLD",
		}
	return {
		"position": station_positions.send,
		"color": _station_color("send"),
		"step": 4,
		"label": "SEND PACKAGE",
		"short_label": "SEND",
	}


func _update_action_context(force: bool = false) -> void:
	var target := _guide_target()
	var next_context := str(target.get("short_label", "WAIT"))
	var next_color: Color = target.get("color", Color("#d8cfb2"))
	if force or next_context != action_context or next_color != action_context_color:
		action_context = next_context
		action_context_color = next_color
		action_context_changed.emit(action_context, action_context_color)


func _spawn_order() -> void:
	var kinds := ["echo", "root", "borrower"]
	var kind: String = kinds[rng.randi_range(0, kinds.size() - 1)]
	if tickets.size() >= 2 and str(tickets[-1].kind) == kind and str(tickets[-2].kind) == kind:
		kind = kinds[(kinds.find(kind) + 1) % kinds.size()]
	tickets.append({
		"id": next_order_id,
		"kind": kind,
		"time_left": ORDER_SECONDS if not practice else 60.0,
		"max_time": ORDER_SECONDS if not practice else 60.0,
	})
	next_order_id += 1


func _update_tickets(delta: float) -> void:
	for index: int in range(tickets.size() - 1, -1, -1):
		tickets[index].time_left = float(tickets[index].time_left) - delta
		if float(tickets[index].time_left) <= 0.0:
			tickets.remove_at(index)
			streak = 0
			AudioService.play_warning()
			_set_cue("TICKET LOST", Color("#e56b84"), 1.2)


func _update_surge(delta: float) -> void:
	if practice:
		return
	if surge_time > 0.0:
		surge_time -= delta
		if surge_time <= 0.0:
			disabled_station = ""
			_set_cue("STATION ONLINE", Color("#7ee4d6"), 1.0)
		return
	surge_elapsed += delta
	if surge_elapsed >= 23.0:
		surge_elapsed = 0.0
		var station_ids := ["scan", "tune", "seal"]
		disabled_station = station_ids[rng.randi_range(0, station_ids.size() - 1)]
		surge_time = 5.0
		AudioService.play_warning()
		_set_cue("SIGNAL SURGE", Color("#e56b84"), 1.2)


func _finish_shift() -> void:
	if not running:
		return
	running = false
	mobile_action_held = false
	touch_vector = Vector2.ZERO
	var stars := 3 if score >= 900 else (2 if score >= 550 else (1 if score >= 250 else 0))
	var stats: Dictionary = GameState.profile.get("signal_shift", {
		"best_score": 0,
		"daily_seed": 0,
		"daily_best": 0,
		"total_deliveries": 0,
	})
	stats.best_score = maxi(int(stats.get("best_score", 0)), score)
	stats.total_deliveries = int(stats.get("total_deliveries", 0)) + deliveries
	if not practice:
		var today_seed := SeedService.daily_seed()
		if int(stats.get("daily_seed", 0)) != today_seed:
			stats.daily_seed = today_seed
			stats.daily_best = score
		else:
			stats.daily_best = maxi(int(stats.get("daily_best", 0)), score)
	GameState.profile["signal_shift"] = stats
	GameState.profile.reputation = int(GameState.profile.reputation) + deliveries
	GameState.save_game()
	shift_over.emit({
		"score": score,
		"stars": stars,
		"deliveries": deliveries,
		"best_score": int(stats.best_score),
		"practice": practice,
	})
	queue_redraw()


func _set_cue(text: String, color: Color, duration: float) -> void:
	cue_text = text
	cue_color = color
	cue_time = duration
	cue_changed.emit(text, color)


func _draw() -> void:
	draw_texture_rect(BACKGROUND, Rect2(Vector2.ZERO, size), false)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.01, 0.02, 0.025, 0.18))
	_draw_blocker_edges()
	_draw_guide_path()
	_draw_sources()
	_draw_stations()
	_draw_dropped_items()
	_draw_player()
	_draw_hud()
	_draw_joystick()


func _draw_blocker_edges() -> void:
	for blocker: Rect2 in BLOCKERS:
		draw_line(blocker.position + Vector2(0, blocker.size.y), blocker.end, Color(0.08, 0.10, 0.10, 0.38), 2.0)


func _draw_guide_path() -> void:
	var target := _guide_target()
	if target.is_empty():
		return
	var target_position: Vector2 = target.position
	var color: Color = target.color
	var route := target_position - player_position
	var route_length := route.length()
	if route_length > 1.0:
		var direction := route / route_length
		var start := player_position + direction * 18.0
		var finish := target_position - direction * 28.0
		var visible_length := start.distance_to(finish)
		var distance := 0.0
		while distance < visible_length:
			var dash_start := start + direction * distance
			var dash_end := start + direction * minf(distance + 7.0, visible_length)
			draw_line(dash_start, dash_end, Color(color, 0.72), 2.5)
			distance += 13.0
		var arrow_tip := target_position - direction * 25.0
		var side := direction.rotated(PI * 0.5)
		draw_colored_polygon(PackedVector2Array([
			arrow_tip,
			arrow_tip - direction * 10.0 + side * 6.0,
			arrow_tip - direction * 10.0 - side * 6.0,
		]), Color(color, 0.92))
	var pulse_radius := 30.0 + sin(pulse * 5.0) * 3.0
	draw_circle(target_position, pulse_radius, Color(color, 0.09))
	draw_arc(target_position, pulse_radius, 0.0, TAU, 32, Color(color, 0.95), 3.0)
	var step_position := target_position + Vector2(-pulse_radius + 2.0, -pulse_radius + 2.0)
	draw_circle(step_position, 10.0, Color("#0b1114"))
	draw_circle(step_position, 10.0, color, false, 2.0)
	draw_string(
		ThemeDB.fallback_font,
		step_position + Vector2(-4, 4),
		str(int(target.step)),
		HORIZONTAL_ALIGNMENT_CENTER,
		8,
		10,
		color
	)


func _draw_world_label(text: String, center: Vector2, color: Color) -> void:
	var text_width := ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
	var rect := Rect2(center - Vector2(text_width * 0.5 + 5.0, 7.0), Vector2(text_width + 10.0, 14.0))
	draw_rect(rect, Color(0.02, 0.03, 0.04, 0.84))
	draw_rect(rect, Color(color, 0.82), false, 1.0)
	draw_string(ThemeDB.fallback_font, rect.position + Vector2(5, 10), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, color)


func _draw_sources() -> void:
	var source_index := 0
	for kind: String in SOURCES:
		var hover := sin(pulse * 3.0 + float(source_index) * 1.7) * 1.4
		var position: Vector2 = SOURCES[kind] + Vector2(0, hover)
		var color: Color = KIND_DATA[kind].color
		draw_circle(position, 20.0, Color(0.03, 0.04, 0.05, 0.82))
		draw_circle(position, 17.0, Color(color, 0.28))
		draw_circle(position, 14.0, color, false, 2.0)
		_draw_kind_icon(kind, position, 0.82)
		_draw_world_label(kind.to_upper(), SOURCES[kind] + Vector2(0, 30), color)
		source_index += 1


func _draw_stations() -> void:
	for station_id: String in station_positions:
		var position: Vector2 = station_positions[station_id]
		var disabled := station_id == disabled_station
		var accent := Color("#e56b84") if disabled else _station_color(station_id)
		var near := player_position.distance_to(position) <= INTERACT_RADIUS
		var radius := 22.0 + (sin(pulse * 3.0) * 1.5 if near else 0.0)
		draw_circle(position, radius + 5.0, Color(0.02, 0.03, 0.04, 0.72))
		draw_circle(position, radius, Color(accent, 0.24 if not disabled else 0.42))
		draw_circle(position, radius, Color(accent, 0.88), false, 2.0)
		_draw_station_icon(station_id, position, accent)
		_draw_world_label(station_id.to_upper(), position + Vector2(0, 34), accent)
		if disabled:
			draw_line(position + Vector2(-12, -12), position + Vector2(12, 12), accent, 3.0)
			draw_line(position + Vector2(12, -12), position + Vector2(-12, 12), accent, 3.0)
		if station_id == active_station:
			var amount := clampf(process_progress / PROCESS_SECONDS, 0.0, 1.0)
			draw_arc(position, 28.0, -PI / 2.0, -PI / 2.0 + TAU * amount, 24, Color("#ffffff"), 4.0)


func _draw_dropped_items() -> void:
	for index: int in range(dropped_items.size()):
		var item: Dictionary = dropped_items[index]
		var hover := sin(pulse * 4.0 + float(index) * 1.9) * 1.1
		_draw_package(item, item.position + Vector2(0, hover), 0.75)


func _draw_player() -> void:
	var walk_wave := sin(pulse * 12.0) if player_moving else sin(pulse * 2.2) * 0.18
	var bob := -absf(walk_wave) * (2.4 if player_moving else 1.1)
	var lean := walk_wave * (0.035 if player_moving else 0.012)
	var stretch := absf(walk_wave) * (0.035 if player_moving else 0.012)
	var facing := 1.0 if player_facing_right else -1.0
	var shadow_scale := 1.0 - absf(bob) * 0.018

	draw_set_transform(player_position + Vector2(0, 3), 0.0, Vector2(shadow_scale, 0.38 * shadow_scale))
	draw_circle(Vector2.ZERO, 13.0, Color(0.01, 0.02, 0.02, 0.66))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	draw_set_transform(
		player_position + Vector2(0, bob),
		lean * facing,
		Vector2(facing * (1.0 - stretch), 1.0 + stretch)
	)
	draw_texture_rect(INVESTIGATOR, Rect2(Vector2(-20, -60), Vector2(40, 64)), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	if not held_item.is_empty():
		var package_hover := sin(pulse * 8.0) * 1.2
		_draw_package(held_item, player_position + Vector2(0, -67 + bob + package_hover), 0.9)


func _draw_package(item: Dictionary, position: Vector2, scale: float) -> void:
	var color: Color = item.color
	draw_circle(position, 11.0 * scale, Color("#101419"))
	draw_circle(position, 8.0 * scale, color)
	_draw_kind_icon(str(item.kind), position, scale * 0.72)
	var recipe: Array = KIND_DATA[str(item.kind)].recipe
	var stage := int(item.stage)
	for index: int in range(recipe.size()):
		var dot_position := position + Vector2((index - 0.5) * 8.0, 13.0)
		draw_circle(dot_position, 2.2, Color("#f0b85a") if index < stage else Color("#2a3033"))


func _draw_hud() -> void:
	draw_rect(Rect2(7, 7, 626, 55), Color(0.02, 0.035, 0.045, 0.92))
	draw_rect(Rect2(7, 7, 626, 55), Color("#64736d"), false, 1.0)
	draw_string(ThemeDB.fallback_font, Vector2(17, 28), "%02d" % ceili(time_left), HORIZONTAL_ALIGNMENT_LEFT, 42, 18, Color("#f0b85a"))
	draw_string(ThemeDB.fallback_font, Vector2(17, 45), "SHIFT", HORIZONTAL_ALIGNMENT_LEFT, 42, 9, Color("#a3aaa5"))
	draw_string(ThemeDB.fallback_font, Vector2(574, 27), "%04d" % score, HORIZONTAL_ALIGNMENT_RIGHT, 48, 15, Color("#d8cfb2"))
	draw_string(ThemeDB.fallback_font, Vector2(574, 44), "x%d" % maxi(1, streak), HORIZONTAL_ALIGNMENT_RIGHT, 48, 10, Color("#9fc85f"))

	var active_ticket := _active_ticket_index()
	for index: int in range(mini(4, tickets.size())):
		_draw_ticket(tickets[index], Vector2(75 + index * 119, 11), index == active_ticket)

	var target := _guide_target()
	if not target.is_empty():
		var goal_text := "%d  %s" % [int(target.step), str(target.label)]
		var goal_color: Color = target.color
		var width := ThemeDB.fallback_font.get_string_size(goal_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 26.0
		var cue_rect := Rect2(Vector2(320.0 - width * 0.5, 67), Vector2(width, 27))
		draw_rect(cue_rect, Color(0.02, 0.03, 0.04, 0.88))
		draw_rect(cue_rect, Color(goal_color, 0.92), false, 2.0)
		draw_string(ThemeDB.fallback_font, cue_rect.position + Vector2(13, 18), goal_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, goal_color)

	if cue_time > 0.0 and cue_text != "FOLLOW THE ARROW":
		var toast_width := ThemeDB.fallback_font.get_string_size(cue_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x + 18.0
		var toast_rect := Rect2(Vector2(320.0 - toast_width * 0.5, 98), Vector2(toast_width, 20))
		draw_rect(toast_rect, Color(0.02, 0.03, 0.04, 0.84))
		draw_string(ThemeDB.fallback_font, toast_rect.position + Vector2(9, 14), cue_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, cue_color)


func _draw_ticket(ticket: Dictionary, position: Vector2, active: bool) -> void:
	var rect := Rect2(position, Vector2(111, 46))
	var kind := str(ticket.kind)
	var color: Color = KIND_DATA[kind].color
	draw_rect(rect, Color(0.06, 0.08, 0.09, 0.98 if active else 0.88))
	draw_rect(rect, Color("#ffffff") if active else Color(color, 0.72), false, 2.0 if active else 1.0)
	draw_string(ThemeDB.fallback_font, position + Vector2(5, 10), kind.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, 58, 8, color)
	if active:
		draw_string(ThemeDB.fallback_font, position + Vector2(67, 10), "ACTIVE", HORIZONTAL_ALIGNMENT_LEFT, 40, 7, Color("#ffffff"))
	_draw_kind_icon(kind, position + Vector2(14, 27), 0.68)
	var recipe: Array = KIND_DATA[kind].recipe
	for index: int in range(recipe.size()):
		var station_position := position + Vector2(44 + index * 28, 27)
		_draw_station_icon(str(recipe[index]), station_position, _station_color(str(recipe[index])), 0.68)
	_draw_station_icon("send", position + Vector2(99, 27), _station_color("send"), 0.55)
	for arrow_x: float in [28.0, 57.0, 85.0]:
		draw_string(ThemeDB.fallback_font, position + Vector2(arrow_x, 30), "›", HORIZONTAL_ALIGNMENT_LEFT, 8, 9, Color("#a3aaa5"))
	var amount := clampf(float(ticket.time_left) / float(ticket.max_time), 0.0, 1.0)
	draw_rect(Rect2(position + Vector2(3, 41), Vector2(105, 3)), Color("#20272a"))
	draw_rect(Rect2(position + Vector2(3, 41), Vector2(105 * amount, 3)), Color("#9fc85f") if amount > 0.32 else Color("#e56b84"))


func _draw_joystick() -> void:
	draw_circle(JOYSTICK_CENTER, JOYSTICK_RADIUS, Color(0.02, 0.03, 0.04, 0.48))
	draw_circle(JOYSTICK_CENTER, JOYSTICK_RADIUS, Color(0.75, 0.82, 0.78, 0.32), false, 2.0)
	var knob_position := JOYSTICK_CENTER + touch_vector * 25.0
	draw_circle(knob_position, 17.0, Color(0.55, 0.64, 0.61, 0.52))
	draw_circle(knob_position, 17.0, Color("#d8cfb2aa"), false, 2.0)


func _draw_kind_icon(kind: String, position: Vector2, scale: float) -> void:
	var ink := Color("#101419")
	match kind:
		"root":
			draw_line(position + Vector2(0, 7) * scale, position + Vector2(0, -5) * scale, ink, maxf(1.0, 2.0 * scale))
			draw_colored_polygon(PackedVector2Array([
				position + Vector2(0, -2) * scale,
				position + Vector2(-7, -7) * scale,
				position + Vector2(-2, 2) * scale,
			]), ink)
			draw_colored_polygon(PackedVector2Array([
				position + Vector2(0, -4) * scale,
				position + Vector2(7, -8) * scale,
				position + Vector2(3, 1) * scale,
			]), ink)
		"borrower":
			draw_colored_polygon(PackedVector2Array([
				position + Vector2(0, -8) * scale,
				position + Vector2(7, 0) * scale,
				position + Vector2(0, 8) * scale,
				position + Vector2(-7, 0) * scale,
			]), ink)
			draw_circle(position, 2.0 * scale, Color("#d8cfb2"))
		_:
			draw_polyline(PackedVector2Array([
				position + Vector2(-8, 2) * scale,
				position + Vector2(-4, -4) * scale,
				position + Vector2(0, 5) * scale,
				position + Vector2(4, -5) * scale,
				position + Vector2(8, 1) * scale,
			]), ink, maxf(1.0, 2.0 * scale))


func _draw_station_icon(station_id: String, position: Vector2, color: Color, scale: float = 1.0) -> void:
	match station_id:
		"scan":
			draw_circle(position, 7.0 * scale, color, false, maxf(1.0, 2.0 * scale))
			draw_line(position + Vector2(5, 5) * scale, position + Vector2(11, 11) * scale, color, maxf(1.0, 2.0 * scale))
		"tune":
			draw_polyline(PackedVector2Array([
				position + Vector2(-10, 2) * scale,
				position + Vector2(-5, -4) * scale,
				position + Vector2(0, 5) * scale,
				position + Vector2(5, -5) * scale,
				position + Vector2(10, 1) * scale,
			]), color, maxf(1.0, 2.0 * scale))
		"seal":
			var points := PackedVector2Array()
			for index: int in range(6):
				points.append(position + Vector2.from_angle(TAU * float(index) / 6.0) * 9.0 * scale)
			draw_polyline(points + PackedVector2Array([points[0]]), color, maxf(1.0, 2.0 * scale))
			draw_circle(position, 3.0 * scale, color)
		_:
			draw_rect(Rect2(position - Vector2(9, 6) * scale, Vector2(18, 12) * scale), color, false, maxf(1.0, 2.0 * scale))
			draw_line(position + Vector2(-4, 0) * scale, position + Vector2(3, 0) * scale, color, maxf(1.0, 2.0 * scale))
			draw_line(position + Vector2(1, -3) * scale, position + Vector2(5, 0) * scale, color, maxf(1.0, 2.0 * scale))
			draw_line(position + Vector2(5, 0) * scale, position + Vector2(1, 3) * scale, color, maxf(1.0, 2.0 * scale))


func _station_color(station_id: String) -> Color:
	match station_id:
		"scan":
			return Color("#70d8d2")
		"tune":
			return Color("#7ea8ed")
		"seal":
			return Color("#f0b85a")
		_:
			return Color("#9fc85f")
