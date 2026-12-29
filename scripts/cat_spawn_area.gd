extends Node2D

@export var spawn_group := "cat_spawn_area"

@export var spawn_size := Vector2(160.0, 80.0)

func _ready() -> void:
	add_to_group(spawn_group)
