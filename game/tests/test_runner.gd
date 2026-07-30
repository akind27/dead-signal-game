extends SceneTree

var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var scene: PackedScene = load("res://scenes/main.tscn")
	var game: KitchenGame = scene.instantiate()
	root.add_child(game)
	await process_frame
	game.unlocked_level = 1
	game.open_level_select()
	_expect(game.screen == game.Screen.LEVEL_SELECT, "campaign opens the level-select screen")
	_expect(game.LEVELS.size() == 10, "campaign contains ten levels")
	_expect(game.kitchen_textures.size() == 10, "each level has its own environment texture")
	_expect(game._level_card_rect(0) != game._level_card_rect(9), "all ten levels have separate selector cards")
	game.start_game(false, 0)
	_expect(game.orders.size() == 1, "round begins with one guided order")
	_expect(game.orders[0].recipe == "salad", "first order is a salad")
	_expect(game.round_left == 90.0, "level one uses its own shift duration")
	_expect(game.LEVELS[0].goal == 350, "level one exposes a clear score goal")
	_expect(game._stars_for_score(349, 350) == 0, "score below the goal earns no stars")
	_expect(game._stars_for_score(350, 350) == 1, "reaching the goal earns one star")
	_expect(game._stars_for_score(578, 350) == 3, "high score earns three stars")
	game.joystick_value = Vector2.RIGHT
	game._update_movement(0.1)
	_expect(game.velocity.x > 0.0 and game.velocity.x < game.PLAYER_SPEED, "movement accelerates instead of snapping to full speed")
	_expect(game.facing_direction == 3, "chef faces the direction of travel")
	var moving_speed := game.velocity.length()
	game.joystick_value = Vector2.ZERO
	game._update_movement(0.05)
	_expect(game.velocity.length() < moving_speed, "movement decelerates instead of stopping like a sliding cutout")

	# Tomato: crate -> board -> chop -> assembly.
	_move_and_interact(game, "tomato")
	_expect(game.held.kind == "tomato", "tomato crate gives a tomato")
	_move_and_interact(game, "board")
	_expect(game.board.kind == "tomato", "raw tomato can be placed on board")
	game.action_held = true
	game._update_hold_actions(1.1)
	_expect(game.board.state == "chopped", "holding action chops the tomato")
	_move_and_interact(game, "board")
	_move_and_interact(game, "assembly")
	_expect(game.assembly == ["tomato"], "chopped tomato goes onto a clean plate")
	_expect(game.clean_plates == 1, "assembly consumes one clean plate")

	# Lettuce completes the salad.
	_move_and_interact(game, "lettuce")
	_move_and_interact(game, "board")
	game.action_held = true
	game._update_hold_actions(1.1)
	_move_and_interact(game, "board")
	_move_and_interact(game, "assembly")
	_expect(game.ready_dish == "salad", "tomato plus lettuce makes a salad")
	_move_and_interact(game, "assembly")
	_expect(game.held.recipe == "salad", "finished salad can be carried")
	_move_and_interact(game, "serve")
	_expect(game.served == 1, "correct order can be served")
	_expect(game.score > 0, "serving awards score")
	_expect(game.dirty_plates == 1, "served food returns a dirty plate")

	# Sink returns the used plate.
	game.held = {}
	game.player = game.station_positions.sink
	game._update_station_focus()
	game.action_held = true
	game._update_hold_actions(1.3)
	_expect(game.dirty_plates == 0 and game.clean_plates == 2, "washing restores a clean plate")

	# Level two changes environment layout and introduces the fish pan.
	var diner_board_position: Vector2 = game.LEVEL_LAYOUTS[0].board
	game.start_game(false, 1)
	_expect(game.round_left == 110.0, "level two has a longer shift")
	_expect(game.station_positions.board != diner_board_position, "level two rearranges the kitchen stations")
	_expect(game.station_positions.has("fish") and game.station_positions.has("pan"), "dock level adds fish and cooking stations")
	_expect(game._next_recipe() == "fish_plate", "level two introduces cooked fish orders")

	# Fish cooks, then burns if ignored.
	_move_and_interact(game, "fish")
	_move_and_interact(game, "pan")
	game._update_pan(3.5)
	_expect(game.pan.state == "cooked", "fish becomes cooked")
	game._update_pan(4.0)
	_expect(game.pan.state == "burnt", "ignored fish burns")

	# Later environments add new supplies, dishes, and unique layouts.
	game.start_game(false, 2)
	_expect(game.station_positions.has("shrimp"), "courtyard level introduces shrimp")
	_expect(game.orders[0].recipe == "shrimp_plate", "courtyard begins with a shrimp recipe")
	_move_and_interact(game, "shrimp")
	_move_and_interact(game, "pan")
	game._update_pan(3.5)
	_expect(game.pan.kind == "shrimp" and game.pan.state == "cooked", "shrimp cooks in the pan")

	game.start_game(false, 3)
	_expect(game.station_positions.has("mushroom") and game.station_positions.has("onion"), "greenhouse introduces mushroom and onion")
	_expect(game.orders[0].recipe == "mushroom_bowl", "greenhouse begins with its own recipe")
	_expect(game._recipe_ingredients("mushroom_bowl") == ["mushroom", "onion"], "mushroom bowl uses its new ingredients")
	_move_and_interact(game, "mushroom")
	_move_and_interact(game, "pan")
	game._update_pan(3.5)
	_move_and_interact(game, "pan")
	_move_and_interact(game, "assembly")
	_move_and_interact(game, "onion")
	_move_and_interact(game, "board")
	game.action_held = true
	game._update_hold_actions(1.1)
	_move_and_interact(game, "board")
	_move_and_interact(game, "assembly")
	_expect(game.ready_dish == "mushroom_bowl", "new greenhouse ingredients assemble into their own dish")

	game.start_game(true, 4)
	_expect(game.round_left == 160.0, "easy campaign grants extra level time")
	_expect(game.LEVELS[4].goal == 1450, "final level has the highest score goal")
	_expect(game.station_positions.has("steak"), "rooftop level introduces steak")
	_expect(game.orders[0].recipe == "steak_plate", "final shift begins with the rooftop recipe")

	# The last five levels add animated furniture and distinct physical hazards.
	game.start_game(false, 5)
	var ferry_assembly_start: Vector2 = game.base_station_positions.assembly
	game.elapsed = 0.8
	game._update_level_hazards(0.1)
	_expect(game.station_positions.assembly != ferry_assembly_start, "ferry assembly counter moves with the deck")
	_expect(game.hazard_position.x > 0.0, "ferry launches a moving service cart")
	game.held = {"kind": "dish", "recipe": "fish_plate"}
	game.dirty_plates = 0
	game.player = game.hazard_position
	game.hazard_velocity = Vector2.RIGHT * 100.0
	game.hazard_hit_cooldown = 0.0
	game._check_hazard_collision()
	_expect(game.held.is_empty(), "cart collision drops the carried dish")
	_expect(game.dirty_plates == 1, "a dropped dish returns a dirty plate")

	game.start_game(false, 6)
	_expect(game.LEVELS[6].hazard == "CROSSING CART", "bazaar clearly labels its crossing-cart hazard")
	var bazaar_board_start: Vector2 = game.base_station_positions.board
	game.elapsed = 0.9
	game._update_level_hazards(0.1)
	_expect(game.station_positions.board != bazaar_board_start, "bazaar chopping counter moves vertically")

	game.start_game(false, 7)
	game.velocity = Vector2.RIGHT * 100.0
	game.joystick_value = Vector2.ZERO
	game._update_movement(0.1)
	_expect(game.velocity.length() > 90.0, "ice lodge keeps momentum instead of stopping normally")

	game.start_game(false, 8)
	game.elapsed = PI / 4.3
	game._update_level_hazards(0.1)
	_expect(absf(game.lurch_strength) > 0.9, "night train produces a strong rhythmic lurch")
	_expect(game.station_positions.board != game.base_station_positions.board, "train lurch moves the preparation furniture")

	game.start_game(false, 9)
	game.elapsed = 1.0
	game.velocity = Vector2.ZERO
	game.joystick_value = Vector2.ZERO
	game._update_movement(0.1)
	_expect(game.velocity.length() > 0.0, "skyship wind pushes the player")
	_expect(game._moving_stations().size() == 3, "skyship animates several preparation stations")

	game.active_level = 0
	game.unlocked_level = 1
	game.level_stars = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	game.score = 350
	game._finish_round()
	_expect(game.level_passed, "reaching the goal clears the level")
	_expect(game.unlocked_level == 2, "clearing a level unlocks the next shift")
	_expect(game.level_stars[0] == 1, "earned stars persist per level")

	if failures.is_empty():
		print("PASS: ten levels, animated hazards, progression, movement, and full kitchen loop")
		quit(0)
	else:
		for failure in failures:
			push_error("FAIL: " + failure)
		quit(1)


func _move_and_interact(game: KitchenGame, station: String) -> void:
	game.player = game.station_positions[station]
	game._update_station_focus()
	game.action_held = false
	game._interact()


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
