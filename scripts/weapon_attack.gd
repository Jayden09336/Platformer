extends Area2D

@export var projectile := false
@export var speed := 480.0
@export var lifetime := 1.2

var direction := Vector2.RIGHT

func _ready() -> void:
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
