class_name KitchenGame
extends Control

const VIEW := Vector2(640.0, 360.0)
const FLOOR := Rect2(36.0, 70.0, 568.0, 260.0)
const PLAYER_SPEED := 112.0
const PLAYER_ACCELERATION := 680.0
const PLAYER_FRICTION := 840.0
const INTERACT_RANGE := 48.0
const ROUND_SECONDS := 125.0
const CHOPPABLE := ["tomato", "lettuce", "onion"]
const COOKABLE := ["fish", "shrimp", "mushroom", "steak"]
const INGREDIENTS := ["tomato", "lettuce", "fish", "onion", "shrimp", "mushroom", "steak"]
const RECIPES := {
	"salad": ["tomato", "lettuce"],
	"fish_plate": ["fish", "tomato"],
	"shrimp_plate": ["shrimp", "lettuce"],
	"mushroom_bowl": ["mushroom", "onion"],
	"steak_plate": ["steak", "tomato"],
}
const LEVELS := [
	{
		"name": "FIRST ORDERS", "subtitle": "LEARN THE DINER",
		"short": "FIRST ORDERS", "hazard": "CALM KITCHEN",
		"duration": 90.0, "goal": 350, "order_time": 48.0,
		"cadence": 13.0, "max_orders": 2, "recipes": ["salad"],
	},
	{
		"name": "HARBOR HEAT", "subtitle": "RAINY FISH DOCK",
		"short": "HARBOR HEAT", "hazard": "CALM KITCHEN",
		"duration": 110.0, "goal": 650, "order_time": 43.0,
		"cadence": 11.0, "max_orders": 3, "recipes": ["salad", "fish_plate"],
	},
	{
		"name": "SUNSET SHRIMP", "subtitle": "COURTYARD SERVICE",
		"short": "SUNSET SHRIMP", "hazard": "CALM KITCHEN",
		"duration": 120.0, "goal": 850, "order_time": 39.0,
		"cadence": 9.5, "max_orders": 3, "recipes": ["shrimp_plate", "fish_plate", "shrimp_plate"],
	},
	{
		"name": "GREENHOUSE", "subtitle": "MARKET NIGHT",
		"short": "GREENHOUSE", "hazard": "CALM KITCHEN",
		"duration": 125.0, "goal": 1100, "order_time": 36.0,
		"cadence": 8.0, "max_orders": 4, "recipes": ["mushroom_bowl", "shrimp_plate"],
	},
	{
		"name": "ROOFTOP FEAST", "subtitle": "NEON CITY SERVICE",
		"short": "ROOFTOP", "hazard": "CALM KITCHEN",
		"duration": 135.0, "goal": 1450, "order_time": 32.0,
		"cadence": 6.8, "max_orders": 4, "recipes": ["steak_plate", "mushroom_bowl", "shrimp_plate"],
	},
	{
		"name": "FERRY FRENZY", "subtitle": "SWAYING OCEAN DECK",
		"short": "FERRY FRENZY", "hazard": "SWAY + CART",
		"duration": 140.0, "goal": 1650, "order_time": 31.0,
		"cadence": 6.5, "max_orders": 4, "recipes": ["fish_plate", "shrimp_plate", "salad"],
	},
	{
		"name": "BAZAAR ROLL", "subtitle": "CARTS CROSS THE MARKET",
		"short": "BAZAAR ROLL", "hazard": "CROSSING CART",
		"duration": 145.0, "goal": 1850, "order_time": 30.0,
		"cadence": 6.1, "max_orders": 4, "recipes": ["steak_plate", "shrimp_plate", "salad"],
	},
	{
		"name": "ICE LODGE", "subtitle": "SLIPPERY SERVICE",
		"short": "ICE LODGE", "hazard": "SLIDE + CART",
		"duration": 150.0, "goal": 2050, "order_time": 29.0,
		"cadence": 5.8, "max_orders": 4, "recipes": ["mushroom_bowl", "steak_plate"],
	},
	{
		"name": "NIGHT EXPRESS", "subtitle": "THE WHOLE TRAIN LURCHES",
		"short": "NIGHT TRAIN", "hazard": "LURCH + CART",
		"duration": 155.0, "goal": 2300, "order_time": 28.0,
		"cadence": 5.5, "max_orders": 4, "recipes": ["fish_plate", "steak_plate", "mushroom_bowl"],
	},
	{
		"name": "SKYSHIP STORM", "subtitle": "THE GALE-FORCE FINALE",
		"short": "SKYSHIP", "hazard": "WIND + CART",
		"duration": 165.0, "goal": 2600, "order_time": 27.0,
		"cadence": 5.2, "max_orders": 4, "recipes": ["shrimp_plate", "mushroom_bowl", "steak_plate"],
	},
]
const LEVEL_LAYOUTS := [
	{
		"tomato": Vector2(72, 126), "lettuce": Vector2(72, 206),
		"board": Vector2(194, 119), "assembly": Vector2(454, 127),
		"serve": Vector2(550, 88), "sink": Vector2(552, 222), "trash": Vector2(397, 292),
	},
	{
		"fish": Vector2(76, 116), "tomato": Vector2(72, 205), "lettuce": Vector2(165, 292),
		"board": Vector2(218, 108), "pan": Vector2(360, 111), "assembly": Vector2(486, 148),
		"serve": Vector2(558, 86), "sink": Vector2(552, 239), "trash": Vector2(362, 294),
	},
	{
		"shrimp": Vector2(76, 118), "lettuce": Vector2(72, 218),
		"fish": Vector2(178, 294), "tomato": Vector2(288, 298),
		"board": Vector2(220, 105), "pan": Vector2(365, 112), "assembly": Vector2(493, 145),
		"serve": Vector2(560, 84), "sink": Vector2(554, 238), "trash": Vector2(410, 295),
	},
	{
		"mushroom": Vector2(82, 115), "onion": Vector2(76, 214),
		"shrimp": Vector2(183, 294), "lettuce": Vector2(294, 298),
		"board": Vector2(229, 105), "pan": Vector2(385, 111), "assembly": Vector2(505, 146),
		"serve": Vector2(563, 84), "sink": Vector2(555, 238), "trash": Vector2(420, 296),
	},
	{
		"steak": Vector2(76, 112), "tomato": Vector2(72, 202), "mushroom": Vector2(78, 278),
		"onion": Vector2(190, 298), "shrimp": Vector2(303, 298), "lettuce": Vector2(414, 298),
		"board": Vector2(205, 106), "pan": Vector2(350, 108), "assembly": Vector2(482, 138),
		"serve": Vector2(558, 84), "sink": Vector2(553, 225), "trash": Vector2(451, 276),
	},
	{
		"fish": Vector2(74, 112), "shrimp": Vector2(72, 207),
		"tomato": Vector2(174, 298), "lettuce": Vector2(287, 298),
		"board": Vector2(205, 108), "pan": Vector2(351, 114), "assembly": Vector2(474, 146),
		"serve": Vector2(558, 84), "sink": Vector2(554, 235), "trash": Vector2(408, 297),
	},
	{
		"steak": Vector2(74, 112), "tomato": Vector2(72, 211),
		"shrimp": Vector2(181, 299), "lettuce": Vector2(296, 299),
		"board": Vector2(214, 106), "pan": Vector2(383, 112), "assembly": Vector2(504, 157),
		"serve": Vector2(561, 84), "sink": Vector2(554, 239), "trash": Vector2(418, 298),
	},
	{
		"mushroom": Vector2(75, 111), "onion": Vector2(72, 205),
		"steak": Vector2(188, 298), "tomato": Vector2(305, 298),
		"board": Vector2(219, 109), "pan": Vector2(386, 114), "assembly": Vector2(505, 148),
		"serve": Vector2(561, 84), "sink": Vector2(554, 235), "trash": Vector2(421, 297),
	},
	{
		"fish": Vector2(73, 111), "tomato": Vector2(72, 205),
		"steak": Vector2(185, 298), "mushroom": Vector2(300, 298), "onion": Vector2(414, 298),
		"board": Vector2(207, 106), "pan": Vector2(356, 111), "assembly": Vector2(491, 145),
		"serve": Vector2(560, 84), "sink": Vector2(553, 232), "trash": Vector2(451, 286),
	},
	{
		"shrimp": Vector2(73, 111), "lettuce": Vector2(72, 202), "mushroom": Vector2(76, 277),
		"onion": Vector2(187, 298), "steak": Vector2(301, 298), "tomato": Vector2(416, 298),
		"board": Vector2(211, 106), "pan": Vector2(359, 110), "assembly": Vector2(492, 144),
		"serve": Vector2(560, 84), "sink": Vector2(552, 230), "trash": Vector2(454, 282),
	},
]
const LEVEL_STARTS := [
	Vector2(317, 265), Vector2(315, 254), Vector2(330, 250), Vector2(320, 252), Vector2(325, 245),
	Vector2(326, 254), Vector2(320, 251), Vector2(324, 246), Vector2(325, 250), Vector2(320, 247),
]

const CREAM := Color("#fff1c7")
const INK := Color("#102328")
const TEAL := Color("#55d7c8")
const ORANGE := Color("#f29a38")
const RED := Color("#e64b3c")
const GREEN := Color("#81c94b")
const BLUE := Color("#63a8de")
const WOOD := Color("#714027")
const WOOD_TOP := Color("#aa6840")
const SHADOW := Color(0.02, 0.04, 0.05, 0.72)

enum Screen { MENU, LEVEL_SELECT, PLAYING, RESULTS }

var screen := Screen.MENU
var assist_mode := false
var player := Vector2(320.0, 268.0)
var move_vector := Vector2.ZERO
var velocity := Vector2.ZERO
var moving := false
var facing_direction := 0
var walk_cycle := 0.0
var dash_cooldown := 0.0
var dash_time := 0.0
var action_held := false
var elapsed := 0.0
var round_left := ROUND_SECONDS
var score := 0
var combo := 1
var served := 0
var missed := 0
var best_score := 0
var active_level := 0
var unlocked_level := 1
var level_stars: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
var level_passed := false
var clean_plates := 2
var dirty_plates := 0
var wash_progress := 0.0
var held := {}
var board := {}
var board_progress := 0.0
var pan := {}
var pan_time := 0.0
var assembly: Array[String] = []
var assembly_has_plate := false
var ready_dish := ""
var orders: Array[Dictionary] = []
var order_serial := 0
var next_order_in := 8.0
var first_delivery := false
var first_pickup := false
var feedback := ""
var feedback_time := 0.0
var feedback_color := CREAM
var touch_joystick := -1
var touch_action := -1
var joystick_value := Vector2.ZERO
var active_station := ""
var rng := RandomNumberGenerator.new()
var hazard_position := Vector2(-200.0, -200.0)
var hazard_previous := Vector2(-200.0, -200.0)
var hazard_velocity := Vector2.ZERO
var hazard_hit_cooldown := 0.0
var hazard_intro_time := 0.0
var lurch_strength := 0.0

var station_positions: Dictionary = LEVEL_LAYOUTS[0].duplicate()
var base_station_positions: Dictionary = LEVEL_LAYOUTS[0].duplicate()

@onready var kitchen_textures: Array = [
	load("res://assets/art/diner-kitchen.png"),
	load("res://assets/art/kitchen-dock.png"),
	load("res://assets/art/kitchen-courtyard.png"),
	load("res://assets/art/kitchen-greenhouse.png"),
	load("res://assets/art/kitchen-rooftop.png"),
	load("res://assets/art/kitchen-ferry.png"),
	load("res://assets/art/kitchen-bazaar.png"),
	load("res://assets/art/kitchen-ice-lodge.png"),
	load("res://assets/art/kitchen-night-train.png"),
	load("res://assets/art/kitchen-skyship.png"),
]
@onready var chef_walk_texture: Texture2D = load("res://assets/art/chef-walk-atlas.png")
@onready var food_texture: Texture2D = load("res://assets/art/food-atlas.png")
@onready var extra_food_texture: Texture2D = load("res://assets/art/ingredients-extra-atlas.png")
@onready var station_texture: Texture2D = load("res://assets/art/stations-atlas.png")


func _ready() -> void:
	set_process(true)
	set_process_unhandled_input(true)
	rng.randomize()
	_load_best()
	queue_redraw()


func open_level_select(use_assist := false) -> void:
	screen = Screen.LEVEL_SELECT
	assist_mode = use_assist
	queue_redraw()


func start_game(use_assist := false, level_index := -1) -> void:
	screen = Screen.PLAYING
	assist_mode = use_assist
	if level_index >= 0:
		active_level = clampi(level_index, 0, LEVELS.size() - 1)
	var level: Dictionary = LEVELS[active_level]
	base_station_positions = LEVEL_LAYOUTS[active_level].duplicate()
	station_positions = base_station_positions.duplicate()
	player = LEVEL_STARTS[active_level]
	velocity = Vector2.ZERO
	move_vector = Vector2.ZERO
	facing_direction = 0
	walk_cycle = 0.0
	held = {}
	board = {}
	pan = {}
	assembly.clear()
	assembly_has_plate = false
	ready_dish = ""
	orders.clear()
	score = 0
	combo = 1
	served = 0
	missed = 0
	clean_plates = 2
	dirty_plates = 0
	wash_progress = 0.0
	board_progress = 0.0
	pan_time = 0.0
	elapsed = 0.0
	round_left = float(level["duration"]) + (25.0 if assist_mode else 0.0)
	next_order_in = float(level["cadence"])
	first_delivery = false
	first_pickup = false
	level_passed = false
	hazard_hit_cooldown = 0.0
	hazard_intro_time = 4.5 if active_level >= 5 else 0.0
	lurch_strength = 0.0
	order_serial = 0
	_update_level_hazards(0.0)
	hazard_previous = hazard_position
	_spawn_order(str(level["recipes"][0]), float(level["order_time"]) + (10.0 if assist_mode else 0.0))
	queue_redraw()


func _process(delta: float) -> void:
	elapsed += delta
	feedback_time = maxf(0.0, feedback_time - delta)
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	dash_time = maxf(0.0, dash_time - delta)
	hazard_hit_cooldown = maxf(0.0, hazard_hit_cooldown - delta)
	hazard_intro_time = maxf(0.0, hazard_intro_time - delta)
	if screen != Screen.PLAYING:
		queue_redraw()
		return

	_update_level_hazards(delta)
	_update_movement(delta)
	_check_hazard_collision()
	_update_station_focus()
	_update_hold_actions(delta)
	_update_pan(delta)
	_update_orders(delta)
	queue_redraw()


func _update_movement(delta: float) -> void:
	var keyboard := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	move_vector = joystick_value if joystick_value.length() > 0.08 else keyboard
	if move_vector.length() > 1.0:
		move_vector = move_vector.normalized()
	var has_input := move_vector.length() > 0.05
	var speed_multiplier := 1.72 if dash_time > 0.0 else 1.0
	var target_velocity := move_vector * PLAYER_SPEED * speed_multiplier
	var response := PLAYER_ACCELERATION * (1.45 if dash_time > 0.0 else 1.0)
	if has_input:
		velocity = velocity.move_toward(target_velocity, response * delta)
		if absf(move_vector.x) > absf(move_vector.y):
			facing_direction = 1 if move_vector.x < 0.0 else 3
		else:
			facing_direction = 2 if move_vector.y < 0.0 else 0
	else:
		var friction := 72.0 if active_level == 7 else PLAYER_FRICTION
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
	_apply_environment_force(delta)
	moving = velocity.length() > 7.0
	if moving:
		walk_cycle += delta * 7.8 * maxf(0.55, velocity.length() / PLAYER_SPEED)
	player += velocity * delta
	var clamped := Vector2(
		clampf(player.x, FLOOR.position.x, FLOOR.end.x),
		clampf(player.y, FLOOR.position.y + 28.0, FLOOR.end.y)
	)
	if not is_equal_approx(clamped.x, player.x):
		velocity.x = 0.0
	if not is_equal_approx(clamped.y, player.y):
		velocity.y = 0.0
	player = clamped


func _update_level_hazards(delta: float) -> void:
	station_positions = base_station_positions.duplicate()
	lurch_strength = 0.0
	if active_level < 5:
		hazard_position = Vector2(-200.0, -200.0)
		hazard_velocity = Vector2.ZERO
		return

	match active_level:
		5:
			_offset_station("assembly", Vector2(sin(elapsed * 1.25) * 34.0, 0.0))
			_offset_station("board", Vector2(0.0, sin(elapsed * 1.55) * 18.0))
			hazard_position = Vector2(320.0 + sin(elapsed * 1.18 - PI / 2.0) * 220.0, 237.0)
		6:
			_offset_station("board", Vector2(0.0, sin(elapsed * 1.35) * 31.0))
			_offset_station("pan", Vector2(cos(elapsed * 1.05) * 38.0, 0.0))
			hazard_position = Vector2(326.0, 192.0 + sin(elapsed * 1.42) * 99.0)
		7:
			_offset_station("pan", Vector2(sin(elapsed * 0.92) * 43.0, 0.0))
			_offset_station("assembly", Vector2(sin(elapsed * 0.78 + 2.0) * 35.0, 0.0))
			var ice_phase := (sin(elapsed * 0.92) + 1.0) * 0.5
			hazard_position = Vector2(112.0 + ice_phase * 420.0, 276.0 - ice_phase * 145.0)
		8:
			var pulse := sin(elapsed * 2.15)
			lurch_strength = signf(pulse) * pow(absf(pulse), 8.0)
			var train_shift := Vector2(lurch_strength * 27.0, 0.0)
			_offset_station("board", train_shift)
			_offset_station("pan", train_shift)
			_offset_station("assembly", train_shift)
			hazard_position = Vector2(320.0 + sin(elapsed * 1.72) * 232.0, 190.0)
		9:
			_offset_station("board", Vector2(sin(elapsed * 1.15) * 36.0, cos(elapsed * 0.82) * 12.0))
			_offset_station("pan", Vector2(cos(elapsed * 1.28) * 32.0, 0.0))
			_offset_station("assembly", Vector2(sin(elapsed * 0.95 + 1.7) * 39.0, 0.0))
			hazard_position = Vector2(
				320.0 + sin(elapsed * 1.27) * 218.0,
				192.0 + cos(elapsed * 1.63) * 92.0
			)

	if delta > 0.0:
		hazard_velocity = (hazard_position - hazard_previous) / delta
	hazard_previous = hazard_position


func _offset_station(station: String, offset: Vector2) -> void:
	if base_station_positions.has(station):
		station_positions[station] = Vector2(base_station_positions[station]) + offset


func _apply_environment_force(delta: float) -> void:
	match active_level:
		5:
			velocity.x += sin(elapsed * 1.7) * 58.0 * delta
		8:
			velocity.x += lurch_strength * 245.0 * delta
		9:
			velocity += Vector2(sin(elapsed * 0.86) * 118.0, cos(elapsed * 0.63) * 23.0) * delta


func _check_hazard_collision() -> void:
	if active_level < 5 or hazard_hit_cooldown > 0.0:
		return
	if player.distance_to(hazard_position) > 31.0:
		return
	hazard_hit_cooldown = 1.15
	var impact_direction := hazard_velocity.normalized()
	if impact_direction.length() < 0.1:
		impact_direction = (player - hazard_position).normalized()
	if impact_direction.length() < 0.1:
		impact_direction = Vector2.RIGHT
	velocity = impact_direction * 185.0
	player += impact_direction * 17.0
	player.x = clampf(player.x, FLOOR.position.x, FLOOR.end.x)
	player.y = clampf(player.y, FLOOR.position.y + 28.0, FLOOR.end.y)
	if held.is_empty():
		_show_feedback("DODGE THE MOVING CART!", RED)
	else:
		var dropped_dish: bool = held.get("kind", "") == "dish"
		held = {}
		combo = 1
		if dropped_dish:
			dirty_plates += 1
			_show_feedback("DISH DROPPED — PLATE IS DIRTY!", RED)
		else:
			_show_feedback("FOOD DROPPED!", RED)
	feedback_time = 2.0


func _update_station_focus() -> void:
	active_station = ""
	var nearest := INTERACT_RANGE
	for station: String in station_positions:
		var distance := player.distance_to(station_positions[station])
		if distance < nearest:
			nearest = distance
			active_station = station


func _update_hold_actions(delta: float) -> void:
	if not action_held:
		wash_progress = maxf(0.0, wash_progress - delta * 0.8)
		return
	if active_station == "board" and held.is_empty() and not board.is_empty() and board.get("state") == "raw":
		board_progress += delta * (1.45 if assist_mode else 1.0)
		if board_progress >= 1.0:
			board["state"] = "chopped"
			board_progress = 0.0
			action_held = false
			_show_feedback("CHOPPED!", GREEN)
	elif active_station == "sink" and held.is_empty() and dirty_plates > 0:
		wash_progress += delta * (1.4 if assist_mode else 1.0)
		if wash_progress >= 1.25:
			dirty_plates -= 1
			clean_plates += 1
			wash_progress = 0.0
			action_held = false
			_show_feedback("PLATE READY!", TEAL)


func _update_pan(delta: float) -> void:
	if pan.is_empty():
		return
	pan_time += delta * (0.82 if assist_mode else 1.0)
	if pan.get("state") == "raw" and pan_time >= 3.4:
		pan["state"] = "cooked"
		_show_feedback(str(pan.get("kind", "FOOD")).to_upper() + " READY!", ORANGE)
	elif pan.get("state") == "cooked" and pan_time >= 7.2:
		pan["state"] = "burnt"
		combo = 1
		_show_feedback("BURNT! TRASH IT!", RED)


func _update_orders(delta: float) -> void:
	if not first_pickup:
		return
	var level: Dictionary = LEVELS[active_level]
	round_left -= delta
	for order in orders:
		order["time"] = float(order["time"]) - delta
	for index in range(orders.size() - 1, -1, -1):
		if float(orders[index]["time"]) <= 0.0:
			orders.remove_at(index)
			missed += 1
			combo = 1
			_show_feedback("ORDER MISSED", RED)
	if round_left <= 0.0:
		_finish_round()
		return
	if first_delivery:
		next_order_in -= delta
		var order_limit := int(level["max_orders"]) - (1 if assist_mode and int(level["max_orders"]) > 2 else 0)
		if next_order_in <= 0.0 and orders.size() < order_limit:
			_spawn_order(_next_recipe())
			next_order_in = float(level["cadence"]) + (2.5 if assist_mode else 0.0)
	if orders.is_empty():
		_spawn_order(_next_recipe())


func _spawn_order(recipe: String, override_time := -1.0) -> void:
	order_serial += 1
	var duration := override_time
	if duration < 0.0:
		duration = float(LEVELS[active_level]["order_time"]) + (9.0 if assist_mode else 0.0)
	orders.append({
		"id": order_serial,
		"recipe": recipe,
		"time": duration,
		"max_time": duration,
	})


func _next_recipe() -> String:
	var recipes: Array = LEVELS[active_level]["recipes"]
	return str(recipes[order_serial % recipes.size()])


func _finish_round() -> void:
	screen = Screen.RESULTS
	best_score = maxi(best_score, score)
	level_passed = score >= int(LEVELS[active_level]["goal"])
	if level_passed:
		var earned_stars := _stars_for_score(score, int(LEVELS[active_level]["goal"]))
		level_stars[active_level] = maxi(level_stars[active_level], earned_stars)
		unlocked_level = mini(LEVELS.size(), maxi(unlocked_level, active_level + 2))
	var file := FileAccess.open("user://midnight_diner_save.json", FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({
			"best_score": best_score,
			"unlocked_level": unlocked_level,
			"level_stars": level_stars,
		}))


func _stars_for_score(value: int, goal: int) -> int:
	if value < goal:
		return 0
	if value >= int(goal * 1.65):
		return 3
	if value >= int(goal * 1.3):
		return 2
	return 1


func _load_best() -> void:
	if not FileAccess.file_exists("user://midnight_diner_save.json"):
		return
	var file := FileAccess.open("user://midnight_diner_save.json", FileAccess.READ)
	if not file:
		return
	var decoded = JSON.parse_string(file.get_as_text())
	if decoded is Dictionary:
		best_score = int(decoded.get("best_score", 0))
		unlocked_level = clampi(int(decoded.get("unlocked_level", 1)), 1, LEVELS.size())
		var saved_stars = decoded.get("level_stars", [])
		if saved_stars is Array:
			for index in mini(saved_stars.size(), level_stars.size()):
				level_stars[index] = clampi(int(saved_stars[index]), 0, 3)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.is_action_pressed("interact"):
			action_held = true
			_interact()
		elif event.is_action_released("interact"):
			action_held = false
		if event.is_action_pressed("dash"):
			_dash()
	elif event is InputEventMouseButton and event.pressed:
		_handle_tap(event.position)
	elif event is InputEventScreenTouch:
		_handle_touch(event)
	elif event is InputEventScreenDrag and event.index == touch_joystick:
		joystick_value = ((event.position - Vector2(75, 291)) / 38.0).limit_length(1.0)


func _handle_tap(position: Vector2) -> void:
	if screen == Screen.MENU:
		if Rect2(213, 234, 214, 48).has_point(position):
			open_level_select(false)
		elif Rect2(246, 292, 148, 31).has_point(position):
			open_level_select(true)
	elif screen == Screen.LEVEL_SELECT:
		for index in LEVELS.size():
			if _level_card_rect(index).has_point(position):
				if index < unlocked_level:
					start_game(assist_mode, index)
				else:
					_show_feedback("CLEAR THE PREVIOUS LEVEL", RED)
				return
		if Rect2(20, 307, 92, 32).has_point(position):
			screen = Screen.MENU
	elif screen == Screen.RESULTS:
		if Rect2(215, 257, 210, 42).has_point(position):
			if level_passed and active_level + 1 < LEVELS.size():
				start_game(assist_mode, active_level + 1)
			else:
				start_game(assist_mode, active_level)
		elif Rect2(241, 306, 158, 28).has_point(position):
			open_level_select(assist_mode)
	elif screen == Screen.PLAYING:
		if position.distance_to(Vector2(568, 289)) < 47:
			action_held = true
			_interact()
			action_held = false
		elif position.distance_to(Vector2(492, 317)) < 27:
			_dash()


func _handle_touch(event: InputEventScreenTouch) -> void:
	if event.pressed:
		if screen != Screen.PLAYING:
			_handle_tap(event.position)
			return
		if event.position.x < 180.0 and event.position.y > 215.0 and touch_joystick == -1:
			touch_joystick = event.index
			joystick_value = ((event.position - Vector2(75, 291)) / 38.0).limit_length(1.0)
		elif event.position.distance_to(Vector2(568, 289)) < 55.0:
			touch_action = event.index
			action_held = true
			_interact()
		elif event.position.distance_to(Vector2(492, 317)) < 34.0:
			_dash()
	else:
		if event.index == touch_joystick:
			touch_joystick = -1
			joystick_value = Vector2.ZERO
		if event.index == touch_action:
			touch_action = -1
			action_held = false


func _dash() -> void:
	if dash_cooldown <= 0.0 and screen == Screen.PLAYING:
		dash_time = 0.22
		dash_cooldown = 0.9
		if move_vector.length() > 0.05:
			velocity += move_vector.normalized() * 34.0


func _interact() -> void:
	if screen != Screen.PLAYING or active_station.is_empty():
		return
	if active_station in INGREDIENTS:
		if held.is_empty():
			held = {"kind": active_station, "state": "raw"}
			first_pickup = true
			_show_feedback("GOT " + active_station.to_upper(), CREAM)
		return
	match active_station:
		"board":
			_use_board()
		"pan":
			_use_pan()
		"assembly":
			_use_assembly()
		"serve":
			_use_serve()
		"sink":
			if dirty_plates > 0 and held.is_empty():
				wash_progress = maxf(wash_progress, 0.01)
			elif dirty_plates <= 0:
				_show_feedback("NO DIRTY PLATES", CREAM)
		"trash":
			if not held.is_empty():
				held = {}
				_show_feedback("TRASHED", RED)


func _use_board() -> void:
	if board.is_empty() and not held.is_empty() and held.get("kind") in CHOPPABLE and held.get("state") == "raw":
		board = held.duplicate()
		held = {}
		board_progress = 0.0
	elif held.is_empty() and not board.is_empty() and board.get("state") == "chopped":
		held = board.duplicate()
		board = {}
	elif held.is_empty() and not board.is_empty() and board.get("state") == "raw":
		board_progress = maxf(board_progress, 0.01)
	else:
		_show_feedback("CHOP VEGETABLES HERE", CREAM)


func _use_pan() -> void:
	if pan.is_empty() and not held.is_empty() and held.get("kind") in COOKABLE and held.get("state") == "raw":
		pan = held.duplicate()
		held = {}
		pan_time = 0.0
	elif held.is_empty() and not pan.is_empty() and pan.get("state") == "cooked":
		held = pan.duplicate()
		pan = {}
		pan_time = 0.0
	elif held.is_empty() and not pan.is_empty() and pan.get("state") == "burnt":
		held = pan.duplicate()
		pan = {}
		pan_time = 0.0
	else:
		_show_feedback("COOK PROTEIN HERE", CREAM)


func _use_assembly() -> void:
	if ready_dish != "" and held.is_empty():
		held = {"kind": "dish", "recipe": ready_dish}
		ready_dish = ""
		assembly.clear()
		assembly_has_plate = false
		return
	if held.is_empty():
		_show_feedback("BRING PREPARED FOOD", CREAM)
		return
	var ingredient := ""
	if held.get("kind") in CHOPPABLE and held.get("state") == "chopped":
		ingredient = str(held.get("kind"))
	elif held.get("kind") in COOKABLE and held.get("state") == "cooked":
		ingredient = str(held.get("kind"))
	if ingredient.is_empty():
		_show_feedback("PREP IT FIRST", RED)
		return
	if ingredient in assembly:
		_show_feedback("ALREADY ON PLATE", RED)
		return
	if not assembly_has_plate:
		if clean_plates <= 0:
			_show_feedback("WASH A PLATE!", RED)
			return
		clean_plates -= 1
		assembly_has_plate = true
	assembly.append(ingredient)
	held = {}
	_check_assembled_dish()


func _check_assembled_dish() -> void:
	for recipe: String in RECIPES:
		var needed := _recipe_ingredients(recipe)
		if _same_ingredients(assembly, needed):
			ready_dish = recipe
			_show_feedback("DISH READY!", GREEN)
			return


func _same_ingredients(a: Array[String], b: Array[String]) -> bool:
	if a.size() != b.size():
		return false
	for item in a:
		if item not in b:
			return false
	return true


func _use_serve() -> void:
	if held.get("kind", "") != "dish":
		_show_feedback("BRING A FINISHED PLATE", CREAM)
		return
	var recipe := str(held.get("recipe", ""))
	var matched := -1
	for index in orders.size():
		if orders[index].get("recipe") == recipe:
			matched = index
			break
	if matched < 0:
		_show_feedback("NOT ORDERED!", RED)
		return
	var remaining_ratio := float(orders[matched]["time"]) / float(orders[matched]["max_time"])
	var earned := 100 + int(remaining_ratio * 70.0)
	score += earned * combo
	combo = mini(combo + 1, 5)
	served += 1
	dirty_plates += 1
	orders.remove_at(matched)
	held = {}
	if not first_delivery:
		first_delivery = true
		next_order_in = 3.0
		_spawn_order(_next_recipe())
	_show_feedback("SERVED! +" + str(earned * (combo - 1)), GREEN)


func _recipe_ingredients(recipe: String) -> Array[String]:
	var ingredients: Array[String] = []
	for ingredient in RECIPES.get(recipe, RECIPES["salad"]):
		ingredients.append(str(ingredient))
	return ingredients


func _prepared_state_for(ingredient: String) -> String:
	return "chopped" if ingredient in CHOPPABLE else "cooked"


func _show_feedback(message: String, color: Color) -> void:
	feedback = message
	feedback_color = color
	feedback_time = 1.4


func _draw() -> void:
	draw_texture_rect(kitchen_textures[active_level], Rect2(Vector2.ZERO, VIEW), false)
	draw_rect(Rect2(Vector2.ZERO, VIEW), Color(0.02, 0.05, 0.055, 0.16))
	if screen == Screen.MENU:
		_draw_menu()
	elif screen == Screen.LEVEL_SELECT:
		_draw_level_select()
	elif screen == Screen.RESULTS:
		_draw_kitchen()
		_draw_results()
	else:
		_draw_kitchen()


func _draw_menu() -> void:
	draw_rect(Rect2(Vector2.ZERO, VIEW), Color(0.02, 0.07, 0.075, 0.72))
	draw_rect(Rect2(107, 45, 426, 278), Color(0.03, 0.10, 0.11, 0.94))
	draw_rect(Rect2(107, 45, 426, 278), ORANGE, false, 3.0)
	_draw_centered("MIDNIGHT", Rect2(120, 64, 400, 42), 34, CREAM)
	_draw_centered("DINER RUSH", Rect2(120, 101, 400, 50), 42, ORANGE)
	_draw_centered("10 LEVEL COOKING CAMPAIGN", Rect2(120, 162, 400, 24), 14, TEAL)
	_draw_button(Rect2(213, 234, 214, 48), "CHOOSE LEVEL", ORANGE)
	_draw_button(Rect2(246, 292, 148, 31), "EASY CAMPAIGN", TEAL, 12)
	_draw_centered("CHOP  •  COOK  •  SERVE", Rect2(160, 202, 320, 20), 11, Color("#b6c9bd"))


func _draw_level_select() -> void:
	draw_rect(Rect2(Vector2.ZERO, VIEW), Color(0.02, 0.06, 0.07, 0.80))
	_draw_centered("CHOOSE YOUR SHIFT", Rect2(90, 20, 460, 39), 27, CREAM)
	_draw_centered(
		"EASY MODE — MORE TIME, FEWER ORDERS" if assist_mode else "CLEAR A SHIFT TO UNLOCK THE NEXT",
		Rect2(100, 57, 440, 20), 10, TEAL
	)
	for index in LEVELS.size():
		_draw_level_card(index, _level_card_rect(index))
	_draw_button(Rect2(20, 307, 92, 32), "BACK", TEAL, 11)
	if feedback_time > 0.0:
		_draw_centered(feedback, Rect2(155, 329, 330, 22), 11, feedback_color)


func _level_card_rect(index: int) -> Rect2:
	var column := index % 5
	var row := index / 5
	return Rect2(18 + column * 122, 84 + row * 105, 116, 89)


func _draw_level_card(index: int, rect: Rect2) -> void:
	var level: Dictionary = LEVELS[index]
	var unlocked := index < unlocked_level
	var fill := Color(0.04, 0.14, 0.145, 0.96) if unlocked else Color(0.035, 0.07, 0.075, 0.96)
	var border := (RED if index >= 5 else ORANGE) if unlocked else Color("#405353")
	draw_rect(rect, fill)
	draw_rect(rect, border, false, 2.0)
	draw_circle(rect.position + Vector2(17, 17), 11, border if unlocked else Color("#405353"))
	_draw_centered(str(index + 1) if unlocked else "×", Rect2(rect.position + Vector2(6, 6), Vector2(22, 22)), 11, INK if unlocked else CREAM)
	_draw_centered(str(level["short"]), Rect2(rect.position + Vector2(31, 7), Vector2(80, 20)), 9, CREAM if unlocked else Color("#71807d"))
	_draw_centered(str(level["hazard"]), Rect2(rect.position + Vector2(5, 33), Vector2(106, 16)), 7, RED if unlocked and index >= 5 else (TEAL if unlocked else Color("#53615e")))
	_draw_centered("GOAL " + str(level["goal"]), Rect2(rect.position + Vector2(7, 51), Vector2(102, 16)), 9, CREAM if unlocked else Color("#53615e"))
	for star_index in 3:
		_draw_star(
			rect.position + Vector2(42 + star_index * 16, 77),
			6,
			ORANGE if star_index < level_stars[index] else Color("#344946")
		)


func _draw_kitchen() -> void:
	_draw_top_hud()
	_draw_hazard_lane()
	var drawables: Array[Dictionary] = []
	var station_names: Array = station_positions.keys()
	for station: String in station_names:
		drawables.append({"kind": "station", "name": station, "y": station_positions[station].y})
	drawables.append({"kind": "player", "y": player.y})
	if active_level >= 5:
		drawables.append({"kind": "hazard", "y": hazard_position.y})
	drawables.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["y"]) < float(b["y"])
	)
	for drawable in drawables:
		match drawable["kind"]:
			"station":
				var station_name := str(drawable["name"])
				_draw_station(station_name, station_positions[station_name])
			"player":
				_draw_player()
			"hazard":
				_draw_moving_cart()
	_draw_controls()
	if not first_delivery:
		_draw_tutorial_guide()
	if active_level >= 5:
		_draw_hazard_badge()
	if hazard_intro_time > 0.0:
		_draw_hazard_intro()
	if feedback_time > 0.0 and (first_delivery or active_level >= 5):
		var rise := (1.4 - feedback_time) * 5.0
		_draw_centered(feedback, Rect2(190, 47 - rise, 260, 24), 14, feedback_color)


func _draw_hazard_lane() -> void:
	if active_level < 5:
		return
	var lane_color := Color(1.0, 0.28, 0.20, 0.25 + sin(elapsed * 5.0) * 0.06)
	match active_level:
		5:
			_draw_warning_line(Vector2(91, 237), Vector2(549, 237), lane_color)
		6:
			_draw_warning_line(Vector2(326, 87), Vector2(326, 306), lane_color)
		7:
			_draw_warning_line(Vector2(103, 281), Vector2(541, 126), lane_color)
		8:
			_draw_warning_line(Vector2(79, 190), Vector2(561, 190), lane_color)
		9:
			var loop := PackedVector2Array()
			for index in 33:
				var angle := TAU * index / 32.0
				loop.append(Vector2(320.0 + sin(angle) * 218.0, 192.0 + cos(angle) * 92.0))
			draw_polyline(loop, lane_color, 3.0)


func _draw_warning_line(from: Vector2, to: Vector2, color: Color) -> void:
	draw_line(from, to, Color(0.05, 0.02, 0.02, 0.38), 8.0)
	var distance := from.distance_to(to)
	var direction := (to - from).normalized()
	var segment_count := maxi(1, int(distance / 34.0))
	for index in segment_count:
		if index % 2 == 0:
			var start := from + direction * (index * distance / segment_count)
			var finish := from + direction * ((index + 0.72) * distance / segment_count)
			draw_line(start, finish, color, 4.0)


func _draw_moving_cart() -> void:
	var bob := sin(elapsed * 10.0) * 1.7
	var cart_center := hazard_position + Vector2(0, bob)
	_draw_oval(cart_center + Vector2(0, 17), Vector2(31, 7), SHADOW)
	draw_circle(cart_center + Vector2(-22, 18), 5.0, INK)
	draw_circle(cart_center + Vector2(22, 18), 5.0, INK)
	var source_size := Vector2(station_texture.get_width() / 3.0, station_texture.get_height() / 3.0)
	var source := Rect2(Vector2(0, 2) * source_size, source_size)
	draw_texture_rect_region(
		station_texture,
		Rect2(cart_center - Vector2(40, 40), Vector2(80, 58)),
		source
	)
	draw_rect(Rect2(cart_center + Vector2(-27, 6), Vector2(54, 5)), RED)
	draw_rect(Rect2(cart_center + Vector2(-17, 6), Vector2(10, 5)), CREAM)
	draw_rect(Rect2(cart_center + Vector2(7, 6), Vector2(10, 5)), CREAM)
	var motion_direction := -hazard_velocity.normalized()
	if motion_direction.length() > 0.1:
		for index in 3:
			var line_start := cart_center + motion_direction * (34.0 + index * 8.0) + Vector2(0, -10 + index * 9)
			draw_line(line_start, line_start + motion_direction * 12.0, CREAM, 2.0)
	var warning_center := cart_center + Vector2(0, -45 + sin(elapsed * 7.0) * 2.0)
	var warning_triangle := PackedVector2Array([
		warning_center + Vector2(0, -10),
		warning_center + Vector2(11, 9),
		warning_center + Vector2(-11, 9),
	])
	draw_colored_polygon(warning_triangle, ORANGE)
	draw_polyline(PackedVector2Array([
		warning_triangle[0], warning_triangle[1], warning_triangle[2], warning_triangle[0],
	]), INK, 2.0)
	_draw_centered("!", Rect2(warning_center + Vector2(-8, -7), Vector2(16, 16)), 10, INK)


func _draw_hazard_badge() -> void:
	var hazard_name := str(LEVELS[active_level]["hazard"])
	var rect := Rect2(470, 51, 162, 18)
	draw_rect(rect, Color(0.04, 0.07, 0.08, 0.88))
	draw_rect(rect, RED, false, 1.0)
	_draw_centered(hazard_name, rect, 8, CREAM)


func _draw_hazard_intro() -> void:
	var message := ""
	match active_level:
		5:
			message = "DECK SWAYS • MOVING CARTS DROP FOOD"
		6:
			message = "DODGE CROSSING CARTS • COUNTERS MOVE"
		7:
			message = "ICE KEEPS YOU SLIDING • PLAN YOUR STOP"
		8:
			message = "TRAIN LURCHES • HOLD YOUR COURSE"
		9:
			message = "GALE WINDS PUSH • CARTS LOOP THE DECK"
	var rect := Rect2(139, 53, 362, 34)
	draw_rect(rect, Color(0.03, 0.07, 0.08, 0.95))
	draw_rect(rect, RED, false, 2.0)
	_draw_centered("⚠  " + message, rect, 10, CREAM)


func _draw_top_hud() -> void:
	draw_rect(Rect2(0, 0, 640, 48), Color(0.02, 0.08, 0.085, 0.96))
	draw_line(Vector2(0, 47), Vector2(640, 47), ORANGE, 2.0)
	_draw_label("TIME", Vector2(10, 9), 9, TEAL)
	_draw_label("L" + str(active_level + 1), Vector2(43, 9), 9, ORANGE)
	_draw_label("%02d" % int(ceil(round_left)), Vector2(9, 33), 22, CREAM)
	_draw_label("SCORE / GOAL", Vector2(557, 9), 8, TEAL)
	_draw_centered(
		"%04d/%d" % [score, int(LEVELS[active_level]["goal"])],
		Rect2(535, 17, 104, 28), 14, CREAM
	)
	var x := 66.0
	for order in orders:
		_draw_order_card(order, Vector2(x, 5))
		x += 118.0


func _draw_order_card(order: Dictionary, position: Vector2) -> void:
	var size := Vector2(110, 38)
	draw_rect(Rect2(position, size), Color(0.06, 0.14, 0.14, 0.98))
	var ratio: float = clampf(float(order["time"]) / float(order["max_time"]), 0.0, 1.0)
	draw_rect(Rect2(position + Vector2(3, 31), Vector2(104, 4)), Color("#233b39"))
	draw_rect(Rect2(position + Vector2(3, 31), Vector2(104 * ratio, 4)), GREEN if ratio > 0.3 else RED)
	var ingredients := _recipe_ingredients(str(order["recipe"]))
	for index in ingredients.size():
		_draw_food_icon(ingredients[index], position + Vector2(28 + index * 35, 17), 12)
	_draw_plate(position + Vector2(92, 16), 13)


func _draw_station(kind: String, position: Vector2) -> void:
	var focused := kind == active_station
	var pulse := 1.0 + sin(elapsed * 7.0) * 0.06 if focused else 1.0
	if focused:
		draw_circle(position + Vector2(0, 4), 38.0 * pulse, Color(1.0, 0.72, 0.26, 0.20))
	if kind in _moving_stations():
		var marker_color := Color(0.98, 0.34, 0.24, 0.72 + sin(elapsed * 6.0) * 0.15)
		draw_line(position + Vector2(-31, 17), position + Vector2(31, 17), marker_color, 3.0)
		for side in [-1.0, 1.0]:
			var arrow_x: float = position.x + side * 35.0
			var direction: float = side
			var arrow := PackedVector2Array([
				Vector2(arrow_x + direction * 6.0, position.y + 17),
				Vector2(arrow_x - direction * 3.0, position.y + 11),
				Vector2(arrow_x - direction * 3.0, position.y + 23),
			])
			draw_colored_polygon(arrow, marker_color)
	var station_cells := {
		"tomato": Vector2i(0, 0), "lettuce": Vector2i(1, 0), "fish": Vector2i(2, 0),
		"board": Vector2i(0, 1), "pan": Vector2i(1, 1), "assembly": Vector2i(2, 1),
		"serve": Vector2i(0, 2), "sink": Vector2i(1, 2), "trash": Vector2i(2, 2),
	}
	var target_size := Vector2(92, 68)
	if kind in ["onion", "shrimp", "mushroom", "steak"]:
		var supply_columns := {"onion": 0, "shrimp": 1, "mushroom": 2, "steak": 3}
		var extra_size := Vector2(extra_food_texture.get_width() / 4.0, extra_food_texture.get_height() / 4.0)
		var extra_source := Rect2(Vector2(int(supply_columns[kind]), 3) * extra_size, extra_size)
		draw_texture_rect_region(
			extra_food_texture,
			Rect2(position - Vector2(target_size.x * 0.5, 49), target_size),
			extra_source
		)
	else:
		var cell: Vector2i = station_cells[kind]
		var source_size := Vector2(station_texture.get_width() / 3.0, station_texture.get_height() / 3.0)
		var source := Rect2(Vector2(cell) * source_size, source_size)
		draw_texture_rect_region(
			station_texture,
			Rect2(position - Vector2(target_size.x * 0.5, 48), target_size),
			source
		)
	match kind:
		"board":
			if not board.is_empty():
				_draw_food_icon(str(board.get("kind")), position + Vector2(1, -25), 12, str(board.get("state")))
				if board.get("state") == "raw":
					_draw_progress(position + Vector2(-20, 22), board_progress, GREEN)
		"pan":
			if not pan.is_empty():
				_draw_food_icon(str(pan.get("kind")), position + Vector2(-4, -26), 11, str(pan.get("state")))
				var cook_ratio := clampf(pan_time / 7.2, 0.0, 1.0)
				_draw_progress(position + Vector2(-20, 22), cook_ratio, RED if pan.get("state") == "burnt" else ORANGE)
				if pan.get("state") == "cooked":
					for index in 3:
						var steam_x := position.x - 8 + index * 8
						draw_line(Vector2(steam_x, position.y - 38), Vector2(steam_x + sin(elapsed * 5 + index) * 2, position.y - 47), Color(0.8, 0.95, 0.9, 0.7), 1)
		"assembly":
			if ready_dish != "":
				_draw_food_icon(ready_dish, position + Vector2(0, -25), 15)
			else:
				if assembly_has_plate:
					_draw_plate(position + Vector2(0, -25), 15)
				for index in assembly.size():
					_draw_food_icon(
						assembly[index],
						position + Vector2(-7 + index * 14, -26),
						8,
						_prepared_state_for(assembly[index])
					)
		"sink":
			if dirty_plates > 0:
				_draw_food_icon("dirty_plate", position + Vector2(-2, -25), 12)
				_draw_label(str(dirty_plates), position + Vector2(19, -20), 11, CREAM)
			if wash_progress > 0.0:
				_draw_progress(position + Vector2(-20, 22), wash_progress / 1.25, TEAL)


func _moving_stations() -> PackedStringArray:
	match active_level:
		5:
			return PackedStringArray(["board", "assembly"])
		6:
			return PackedStringArray(["board", "pan"])
		7:
			return PackedStringArray(["pan", "assembly"])
		8:
			return PackedStringArray(["board", "pan", "assembly"])
		9:
			return PackedStringArray(["board", "pan", "assembly"])
	return PackedStringArray()


func _draw_player() -> void:
	var frame_row := 0
	if moving:
		frame_row = 1 + int(floor(walk_cycle)) % 2
	var bob := sin(walk_cycle * PI) * 1.1 if moving else sin(elapsed * 2.5) * 0.35
	var shadow_width := 15.0 + minf(4.0, velocity.length() / PLAYER_SPEED * 3.0)
	_draw_oval(player + Vector2(0, 21), Vector2(shadow_width, 5.5), SHADOW)
	var cell_size := Vector2(chef_walk_texture.get_width() / 4.0, chef_walk_texture.get_height() / 3.0)
	var source := Rect2(Vector2(facing_direction, frame_row) * cell_size, cell_size)
	draw_texture_rect_region(
		chef_walk_texture,
		Rect2(player + Vector2(-29, -51 + bob), Vector2(58, 72)),
		source
	)
	if not held.is_empty():
		if held.get("kind") == "dish":
			_draw_food_icon(str(held.get("recipe")), player + Vector2(0, -48 + bob), 15)
		else:
			_draw_food_icon(str(held.get("kind")), player + Vector2(0, -48 + bob), 13, str(held.get("state", "raw")))


func _draw_oval(center: Vector2, radius: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for index in 20:
		var angle := TAU * index / 20.0
		points.append(center + Vector2(cos(angle) * radius.x, sin(angle) * radius.y))
	draw_colored_polygon(points, color)


func _draw_controls() -> void:
	var joy_center := Vector2(75, 291)
	draw_circle(joy_center, 43, Color(0.02, 0.08, 0.09, 0.68))
	draw_arc(joy_center, 43, 0, TAU, 32, Color(0.75, 0.86, 0.8, 0.55), 2)
	draw_circle(joy_center + joystick_value * 23, 17, Color(0.76, 0.82, 0.72, 0.66))
	draw_circle(Vector2(568, 289), 46, Color(0.03, 0.11, 0.12, 0.86))
	draw_arc(Vector2(568, 289), 46, 0, TAU, 32, ORANGE, 3)
	_draw_centered(_action_label(), Rect2(527, 276, 82, 24), 12, CREAM)
	draw_circle(Vector2(492, 317), 25, Color(0.03, 0.11, 0.12, 0.82))
	draw_arc(Vector2(492, 317), 25, 0, TAU, 24, TEAL if dash_cooldown <= 0.0 else Color("#536664"), 2)
	_draw_centered("DASH", Rect2(469, 309, 46, 18), 8, CREAM)


func _action_label() -> String:
	if active_station.is_empty():
		return "ACTION"
	if active_station in INGREDIENTS:
		return "PICK"
	match active_station:
		"board":
			if board.get("state", "") == "raw" and held.is_empty():
				return "HOLD"
			return "CHOP"
		"pan":
			return "COOK"
		"assembly":
			return "PLATE"
		"serve":
			return "SERVE"
		"sink":
			return "HOLD"
		"trash":
			return "TRASH"
	return "ACTION"


func _draw_tutorial_guide() -> void:
	var guide := _guide_target()
	var target: Vector2 = station_positions.get(guide.get("station", "tomato"), Vector2(72, 126))
	var bounce := sin(elapsed * 6.0) * 4.0
	var arrow := PackedVector2Array([
		target + Vector2(-8, -48 + bounce), target + Vector2(8, -48 + bounce),
		target + Vector2(8, -34 + bounce), target + Vector2(16, -34 + bounce),
		target + Vector2(0, -20 + bounce), target + Vector2(-16, -34 + bounce),
		target + Vector2(-8, -34 + bounce),
	])
	draw_colored_polygon(arrow, ORANGE)
	draw_polyline(PackedVector2Array([arrow[0], arrow[1], arrow[2], arrow[3], arrow[4], arrow[5], arrow[6], arrow[0]]), INK, 2)
	_draw_centered(str(guide.get("text", "")), Rect2(192, 50, 256, 24), 13, CREAM)


func _guide_target() -> Dictionary:
	if held.get("kind", "") == "dish":
		return {"station": "serve", "text": "TAKE IT TO SERVE"}
	if ready_dish != "":
		return {"station": "assembly", "text": "PICK UP THE DISH"}
	if not held.is_empty():
		if held.get("kind") in COOKABLE:
			if held.get("state") == "raw":
				return {"station": "pan", "text": "COOK " + str(held.get("kind")).to_upper()}
			if held.get("state") == "cooked":
				return {"station": "assembly", "text": "ADD IT TO THE PLATE"}
			return {"station": "trash", "text": "THROW BURNT FOOD AWAY"}
		if held.get("kind") in CHOPPABLE and held.get("state") == "raw":
			return {"station": "board", "text": "PUT IT ON THE BOARD"}
		return {"station": "assembly", "text": "ADD IT TO THE PLATE"}
	if not board.is_empty():
		return {"station": "board", "text": "HOLD ACTION TO CHOP" if board.get("state") == "raw" else "PICK IT UP"}
	if not pan.is_empty():
		if pan.get("state") == "raw":
			return {"station": "pan", "text": "WAIT FOR " + str(pan.get("kind")).to_upper()}
		return {"station": "pan", "text": "PICK IT UP"}
	var needed: Array[String] = ["tomato", "lettuce"]
	if not orders.is_empty():
		needed = _recipe_ingredients(str(orders[0].get("recipe", "salad")))
	for ingredient in needed:
		if ingredient not in assembly:
			return {"station": ingredient, "text": "PICK UP " + ingredient.to_upper()}
	return {"station": "assembly", "text": "FINISH THE PLATE"}


func _draw_results() -> void:
	draw_rect(Rect2(Vector2.ZERO, VIEW), Color(0.02, 0.06, 0.07, 0.76))
	draw_rect(Rect2(164, 47, 312, 296), Color(0.03, 0.11, 0.115, 0.97))
	draw_rect(Rect2(164, 47, 312, 296), GREEN if level_passed else RED, false, 3)
	_draw_centered("LEVEL CLEAR!" if level_passed else "SHIFT FAILED", Rect2(178, 61, 284, 34), 25, CREAM)
	_draw_centered(
		"LEVEL " + str(active_level + 1) + " — " + str(LEVELS[active_level]["name"]),
		Rect2(178, 95, 284, 20), 10, TEAL
	)
	var stars := _stars_for_score(score, int(LEVELS[active_level]["goal"]))
	for index in 3:
		_draw_star(Vector2(275 + index * 45, 137), 17, ORANGE if index < stars else Color("#3b514d"))
	_draw_centered("SCORE  " + str(score) + " / " + str(LEVELS[active_level]["goal"]), Rect2(190, 165, 260, 28), 18, TEAL)
	_draw_centered("SERVED " + str(served) + "    MISSED " + str(missed), Rect2(190, 199, 260, 20), 11, CREAM)
	_draw_centered(
		"NEXT SHIFT UNLOCKED" if level_passed and active_level + 1 < LEVELS.size() else ("ALL LEVELS CLEARED" if level_passed else "REACH THE GOAL TO ADVANCE"),
		Rect2(184, 224, 272, 18), 10, GREEN if level_passed else RED
	)
	var primary_text := "NEXT LEVEL" if level_passed and active_level + 1 < LEVELS.size() else "RETRY LEVEL"
	_draw_button(Rect2(215, 257, 210, 42), primary_text, ORANGE)
	_draw_button(Rect2(241, 306, 158, 28), "LEVEL SELECT", TEAL, 10)


func _draw_food_icon(kind: String, center: Vector2, radius: float, state := "raw") -> void:
	var base_cells := {
		"tomato_raw": Vector2i(0, 0), "lettuce_raw": Vector2i(1, 0), "fish_raw": Vector2i(2, 0),
		"plate_raw": Vector2i(3, 0), "tomato_chopped": Vector2i(0, 1),
		"lettuce_chopped": Vector2i(1, 1), "fish_cooked": Vector2i(2, 1),
		"dirty_plate_raw": Vector2i(3, 1), "salad_raw": Vector2i(0, 2),
		"fish_plate_raw": Vector2i(1, 2), "fish_burnt": Vector2i(2, 2),
		"plate_stack_raw": Vector2i(3, 2),
	}
	var extra_cells := {
		"onion_raw": Vector2i(0, 0), "shrimp_raw": Vector2i(1, 0),
		"mushroom_raw": Vector2i(2, 0), "steak_raw": Vector2i(3, 0),
		"onion_chopped": Vector2i(0, 1), "shrimp_cooked": Vector2i(1, 1),
		"mushroom_cooked": Vector2i(2, 1), "steak_cooked": Vector2i(3, 1),
		"shrimp_plate_raw": Vector2i(0, 2), "mushroom_bowl_raw": Vector2i(1, 2),
		"steak_plate_raw": Vector2i(2, 2), "burnt_food_raw": Vector2i(3, 2),
	}
	var lookup := kind + "_" + str(state)
	if kind in RECIPES or kind in ["dirty_plate", "plate", "plate_stack"]:
		lookup = kind + "_raw"
	if state == "burnt" and kind in ["shrimp", "mushroom", "steak"]:
		lookup = "burnt_food_raw"
	if base_cells.has(lookup):
		var base_size := Vector2(food_texture.get_width() / 4.0, food_texture.get_height() / 3.0)
		var base_source := Rect2(Vector2(base_cells[lookup]) * base_size, base_size)
		var base_target := Vector2(radius * 2.7, radius * 2.7)
		draw_texture_rect_region(food_texture, Rect2(center - base_target * 0.5, base_target), base_source)
		return
	if not extra_cells.has(lookup):
		lookup = kind + "_raw"
	if not extra_cells.has(lookup):
		return
	var cell_size := Vector2(extra_food_texture.get_width() / 4.0, extra_food_texture.get_height() / 4.0)
	var source := Rect2(Vector2(extra_cells[lookup]) * cell_size, cell_size)
	var target_size := Vector2(radius * 2.7, radius * 2.7)
	draw_texture_rect_region(extra_food_texture, Rect2(center - target_size * 0.5, target_size), source)


func _draw_plate(center: Vector2, radius: float) -> void:
	_draw_food_icon("plate", center, radius)


func _draw_progress(position: Vector2, value: float, color: Color) -> void:
	draw_rect(Rect2(position, Vector2(40, 4)), INK)
	draw_rect(Rect2(position + Vector2(1, 1), Vector2(38 * clampf(value, 0.0, 1.0), 2)), color)


func _draw_button(rect: Rect2, text: String, color: Color, size := 16) -> void:
	draw_rect(rect, Color(0.04, 0.13, 0.14, 0.96))
	draw_rect(rect, color, false, 3)
	_draw_centered(text, rect, size, CREAM)


func _draw_centered(text: String, rect: Rect2, size: int, color: Color) -> void:
	var font := ThemeDB.fallback_font
	var text_size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size)
	var position := rect.position + Vector2((rect.size.x - text_size.x) * 0.5, (rect.size.y + text_size.y) * 0.5 - 2)
	draw_string(font, position, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _draw_label(text: String, position: Vector2, size: int, color: Color) -> void:
	draw_string(ThemeDB.fallback_font, position, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _draw_star(center: Vector2, radius: float, color: Color) -> void:
	var points := PackedVector2Array()
	for index in 10:
		var r := radius if index % 2 == 0 else radius * 0.46
		var angle := -PI / 2.0 + index * PI / 5.0
		points.append(center + Vector2(cos(angle), sin(angle)) * r)
	draw_colored_polygon(points, color)
