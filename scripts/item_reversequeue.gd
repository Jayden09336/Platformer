extends Area2D

@onready var game_manager: Node = get_tree().get_first_node_in_group("game_manager")

func _on_body_entered(body: Node2D) -> void:
	game_manager.card_queue.rotate_front()
	queue_free()
