extends Node2D

@export var cat_scene: PackedScene
@export_range(0.01, 60.0, 0.01) var starting_interval := 5.0
@export_range(1.0, 300.0, 1.0) var interval_ramp_seconds := 20.0
@export_range(0.01, 1.0, 0.01) var interval_multiplier := 0.9

var _elapsed := 0.0
var _time_until_spawn := 0.0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	_time_until_spawn = starting_interval

func _process(delta: float) -> void:
	_elapsed += delta
	_time_until_spawn -= delta
	if _time_until_spawn <= 0.0:
		_spawn_cat()
		_time_until_spawn += _current_interval()

func _current_interval() -> float:
	var ramp_count := floori(_elapsed / interval_ramp_seconds)
	return starting_interval * pow(interval_multiplier, ramp_count)

func _spawn_cat() -> void:
	if cat_scene == null:
		return
	var areas: Array[Node] = get_tree().get_nodes_in_group("cat_spawn_area")
	if areas.is_empty():
		return
	var area := areas[_rng.randi_range(0, areas.size() - 1)] as Node2D
	if area == null:
		return
	var size: Vector2 = area.get("spawn_size")
	var cat := cat_scene.instantiate() as Node2D
	get_parent().add_child(cat)
	cat.global_position = area.global_position + Vector2(
		_rng.randf_range(-size.x * 0.5, size.x * 0.5),
		_rng.randf_range(-size.y * 0.5, size.y * 0.5)
	)
