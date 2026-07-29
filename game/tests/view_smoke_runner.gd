extends Node


func _ready() -> void:
	var game := get_node("../MidnightDinerRush") as KitchenGame
	await get_tree().process_frame
	game.start_game()
	await get_tree().process_frame
	await get_tree().process_frame
	if game.screen != KitchenGame.Screen.PLAYING or game.size.x < 600.0:
		push_error("Gameplay view did not initialize")
		get_tree().quit(1)
		return
	print("PASS: gameplay view initialized at " + str(game.size))
	get_tree().quit(0)
