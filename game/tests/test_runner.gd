extends SceneTree

var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var scene: PackedScene = load("res://scenes/main.tscn")
	var game: KitchenGame = scene.instantiate()
	root.add_child(game)
	await process_frame
	game.start_game()
	_expect(game.orders.size() == 1, "round begins with one guided order")
	_expect(game.orders[0].recipe == "salad", "first order is a salad")
	_expect(game.round_left == 125.0, "standard shift lasts 125 seconds")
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

	if failures.is_empty():
		print("PASS: kitchen loop, scoring, dishes, and burn state")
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
