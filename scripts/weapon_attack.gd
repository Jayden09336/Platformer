extends Area2D

@export var projectile := false
@export var speed := 480.0
@export var lifetime := 1.2

var direction := Vector2.RIGHT
@onready var game_manager: Node = get_tree().get_first_node_in_group("game_manager")

func _ready() -> void:
	collision_mask = 2
	area_entered.connect(_on_attack_area_entered)
	if projectile:
		get_tree().create_timer(lifetime).timeout.connect(queue_free)
	else:
		var animation := get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
		if animation != null:
			animation.animation_finished.connect(queue_free)
			animation.play()

func aim_at(target: Vector2) -> void:
	direction = (target - global_position).normalized()
	if direction == Vector2.ZERO:
		direction = Vector2.RIGHT
	rotation = direction.angle()

func _physics_process(delta: float) -> void:
	if projectile:
		global_position += direction * speed * delta

func _on_attack_area_entered(area: Area2D) -> void:
	var enemy := area.get_parent()
	if enemy != null and enemy.is_in_group("enemy") and enemy.has_method("take_damage"):
		if game_manager.card_queue.size() == 0:
			enemy.take_damage(30)
		else:
			enemy.take_damage(game_manager.card_queue.front().damage())
		if projectile:
			queue_free()
