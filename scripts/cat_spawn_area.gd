extends Node2D

@export var spawn_size := Vector2(160.0, 80.0)

func _ready() -> void:
	add_to_group("cat_spawn_area")
