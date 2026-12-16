extends Area2D

@onready var game_manager: Node = %GameManager

func _on_body_entered(player: Node2D) -> void:
	game_manager.add_coin()
	print(game_manager.coinsCollected)
	
	queue_free()
