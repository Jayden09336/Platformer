extends Area2D

@onready var game_manager: Node = %GameManager

func _on_body_entered(player: Node2D) -> void:
	game_manager.add_coin()
	print(game_manager.coinsCollected)
	
	game_manager.card_queue.add_card(MouseTraps.new())
	var front_card = game_manager.card_queue.front()
	if front_card != null:
		print(front_card.damage())
	
	queue_free()
