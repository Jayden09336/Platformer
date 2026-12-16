extends Area2D

@onready var game_manager: Node = get_tree().get_first_node_in_group("game_manager")

func _on_body_entered(player: Node2D) -> void:
	print("collected mousetrap card")
	game_manager.card_queue.add_card(MouseTraps.new())
	var front_card = game_manager.card_queue.front()
	if front_card != null:
		print(front_card.damage())
	
	queue_free()
