extends Node2D

@export var item_scenes: Array[PackedScene] = []
@export_range(0.01, 60.0, 0.01) var spawn_interval := 10.0
@export var spawn_area_group := "item_spawn_area"

var _time_until_spawn := 0.0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	_time_until_spawn = spawn_interval

func _process(delta: float) -> void:
	_time_until_spawn -= delta
	if _time_until_spawn <= 0.0:
		_spawn_item()
		_time_until_spawn += spawn_interval

func _spawn_item() -> void:
	if item_scenes.is_empty():
		return
	var areas: Array[Node] = get_tree().get_nodes_in_group(spawn_area_group)
	if areas.is_empty():
		return
	var area := areas[_rng.randi_range(0, areas.size() - 1)] as Node2D
	if area == null:
		return
	var item_scene := item_scenes[_rng.randi_range(0, item_scenes.size() - 1)]
	if item_scene == null:
		return
	var item := item_scene.instantiate() as Node2D
	get_parent().add_child(item)
	item.global_position = area.global_position
