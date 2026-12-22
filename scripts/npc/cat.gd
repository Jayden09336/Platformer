extends CharacterBody2D

const MOVE_SPEED := 130.0
const JUMP_VELOCITY := -500.0
const ATTACK_DELAY := 0.5
const ATTACK_COOLDOWN := 1.0
const FLOOR_HEIGHT_THRESHOLD := 80.0
const PROP_HEIGHT_THRESHOLD := 25.0
const MAX_HEALTH := 50

const DAMAGE_COOLDOWN := 0.9

var SPEED_VAR := 1
var tookDamage := false

@onready var attack_area: Area2D = $Area2D
@onready var animated_sprite: AnimatedSprite2D = $Area2D/Sprite2D

var _player: CharacterBody2D
var _attack_timer := -1.0
var _attack_cooldown := 0.0
var _attack_target: Node2D
var health := MAX_HEALTH
var _is_dead := false

var _damage_timer := -1.0
var _damage_cooldown := 0.0

func _ready() -> void:
	add_to_group("enemy")
	attack_area.body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	if _is_dead:
		return

	if not is_on_floor():
		velocity += get_gravity() * delta

	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as CharacterBody2D
		if _player != null:
			add_collision_exception_with(_player)

	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	_damage_cooldown = maxf(0.0, _damage_cooldown - delta)
	if _attack_timer >= 0.0:
		SPEED_VAR = 0
		_attack_timer -= delta
		if _attack_timer <= 0.0:
			_attack_timer = -1.0
			if is_instance_valid(_attack_target) and _attack_target.has_method("take_damage"):
				_attack_target.take_damage()
			_attack_target = null
			_attack_cooldown = ATTACK_COOLDOWN
	else:
		SPEED_VAR = 1
	if tookDamage:
		_damage_timer = DAMAGE_COOLDOWN
		tookDamage = false
	if _damage_timer >= 0:
		SPEED_VAR = 0
		_damage_timer -= delta
	else:
		tookDamage = false
		SPEED_VAR = 1

	if _player != null:
		var direction := signf(_player.global_position.x - global_position.x)
		velocity.x = direction * MOVE_SPEED * SPEED_VAR
		animated_sprite.flip_h = direction < 0.0
		if _player.global_position.y < global_position.y - FLOOR_HEIGHT_THRESHOLD and is_on_floor():
			velocity.y = JUMP_VELOCITY
		elif _player.global_position.y < global_position.y - PROP_HEIGHT_THRESHOLD and is_on_floor():
			velocity.y = JUMP_VELOCITY / 2
		if _attack_timer >= 0.0:
			animated_sprite.play("claw")
		elif _player.global_position.y < global_position.y - FLOOR_HEIGHT_THRESHOLD:
			animated_sprite.play("jump")
		elif not is_zero_approx(direction):
			animated_sprite.play("run")
		else:
			animated_sprite.play("idle")

	move_and_slide()

func take_damage(damage: int = 10) -> void:
	if _is_dead:
		return
	print(damage)
	
	tookDamage = true

	health = maxi(0, health - damage)
	if health == 0:
		_is_dead = true
		velocity = Vector2.ZERO
		attack_area.monitoring = false
		$CollisionShape2D2.set_deferred("disabled", true)
		animated_sprite.play("death")
		animated_sprite.animation_finished.connect(_on_death_animation_finished, CONNECT_ONE_SHOT)

func _on_death_animation_finished() -> void:
	if animated_sprite.animation == "death":
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player") or not body.has_method("take_damage"):
		return
	if _attack_timer >= 0.0 or _attack_cooldown > 0.0:
		return
	_attack_target = body
	_attack_timer = ATTACK_DELAY
	animated_sprite.play("claw")
