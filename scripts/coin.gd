extends Area2D



func _on_body_entered(player: Node2D) -> void:
	player.add_coin()
	print(player.coinCollected)
	
	queue_free()
