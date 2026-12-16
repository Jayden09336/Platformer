extends CharacterBody2D


const SPEED = 15.0
const MAX_SPEED = 150.0
const JUMP_VELOCITY = -300.0
var coinCollected = 0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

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
		animated_sprite.flip_h = false
	elif direction < 0:
		animated_sprite.flip_h = true
		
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

func add_coin():
	coinCollected += 1
	var hand := Cards.new()
	var claws := MouseTraps.new()
	hand.add_card(claws)
	print(hand.front().damage())
