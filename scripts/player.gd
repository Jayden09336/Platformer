extends CharacterBody2D

const CLAWS_SCENE: PackedScene = preload("res://scenes/weapons/clawsAttack.tscn")
const MOUSETRAP_SCENE: PackedScene = preload("res://scenes/weapons/mousetrapAttack.tscn")
const RATPOISON_SCENE: PackedScene = preload("res://scenes/weapons/ratpoisonAttack.tscn")


const SPEED = 15.0
const MAX_SPEED = 150.0
const JUMP_VELOCITY = -300.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var game_manager: Node = get_tree().get_first_node_in_group("game_manager")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("shoot"):
		_attack()
	elif event.is_action_pressed("cycle_weapon") and game_manager != null:
		game_manager.card_queue.rotate_front()

func _attack() -> void:
	if game_manager == null:
		game_manager = get_tree().get_first_node_in_group("game_manager")
	if game_manager == null:
		return

	var weapon = game_manager.card_queue.front()
	var attack_scene: PackedScene = CLAWS_SCENE
	if weapon is MouseTraps:
		attack_scene = MOUSETRAP_SCENE
	elif weapon is RatPoison:
		attack_scene = RATPOISON_SCENE

	var attack = attack_scene.instantiate()
	get_tree().current_scene.add_child(attack)
	attack.global_position = global_position
	attack.aim_at(get_global_mouse_position())

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction: -1, 0, 1
	var direction := Input.get_axis("move_left", "move_right")
	
	# Flips the sprite
	if direction > 0:
		animated_sprite.flip_h = true
	elif direction < 0:
		animated_sprite.flip_h = false
		
	# Play animations
	if not is_on_floor():
		animated_sprite.play("jump")
	elif direction == 0:
		animated_sprite.play("idle")
	else:
		animated_sprite.play("run")
	
	# Apply movement
	if direction:
		if abs(velocity.x) >= MAX_SPEED:
			velocity.x = MAX_SPEED * direction
		else: 
			velocity.x += direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
