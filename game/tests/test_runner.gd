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
	_expect(game.LEVELS.size() == 5, "campaign contains five levels")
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

	# Fish cooks, then burns if ignored.
	_move_and_interact(game, "fish")
	_move_and_interact(game, "pan")
	game._update_pan(3.5)
	_expect(game.pan.state == "cooked", "fish becomes cooked")
	game._update_pan(4.0)
	_expect(game.pan.state == "burnt", "ignored fish burns")

	# Each campaign level has distinct pacing and recipe pressure.
	game.start_game(false, 1)
	_expect(game.round_left == 110.0, "level two has a longer shift")
	_expect(game._next_recipe() == "fish_plate", "level two introduces cooked fish orders")
	game.start_game(true, 4)
	_expect(game.round_left == 160.0, "easy campaign grants extra level time")
	_expect(game.LEVELS[4].goal == 1450, "final level has the highest score goal")
	game.active_level = 0
	game.unlocked_level = 1
	game.level_stars = [0, 0, 0, 0, 0]
	game.score = 350
	game._finish_round()
	_expect(game.level_passed, "reaching the goal clears the level")
	_expect(game.unlocked_level == 2, "clearing a level unlocks the next shift")
	_expect(game.level_stars[0] == 1, "earned stars persist per level")

	if failures.is_empty():
		print("PASS: five levels, progression rules, movement, and full kitchen loop")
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
