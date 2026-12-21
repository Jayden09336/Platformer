extends CharacterBody2D

const CLAWS_SCENE: PackedScene = preload("res://scenes/weapons/clawsAttack.tscn")
const MOUSETRAP_SCENE: PackedScene = preload("res://scenes/weapons/mousetrapAttack.tscn")
const RATPOISON_SCENE: PackedScene = preload("res://scenes/weapons/ratpoisonAttack.tscn")


const SPEED = 15.0
const MAX_SPEED = 150.0
const JUMP_VELOCITY = -300.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var game_manager: Node = get_tree().get_first_node_in_group("game_manager")

const WEAPON_AMMO := {"mousetraps": 15, "ratpoison": 20}
const WEAPON_FIRE_RATES := {"claws": 0.5, "mousetraps": 0.55, "ratpoison": 0.2}

var _fire_cooldown := 0.0
var _cooldown_duration := WEAPON_FIRE_RATES["claws"]
var _card_ammo: Dictionary = {}

func _ready() -> void:
	add_to_group("player")

func _process(delta: float) -> void:
	_fire_cooldown = maxf(0.0, _fire_cooldown - delta)

func get_fire_progress() -> float:
	return 1.0 - (_fire_cooldown / _cooldown_duration) if _cooldown_duration > 0.0 else 1.0

func get_current_ammo_text() -> String:
	if game_manager == null or game_manager.card_queue.size() == 0:
		return "Ammo: ∞"
	var weapon = game_manager.card_queue.front()
	if weapon is MouseTraps or weapon is RatPoison:
		var maximum: int = WEAPON_AMMO["mousetraps"] if weapon is MouseTraps else WEAPON_AMMO["ratpoison"]
		var remaining: int = _card_ammo.get(weapon.get_instance_id(), maximum)
		return "Ammo: %d / %d" % [remaining, maximum]
	return "Ammo: ∞"

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("shoot"):
		_attack()
	elif event.is_action_pressed("cycle_weapon") and game_manager != null:
		game_manager.card_queue.pop_front()

func _attack() -> void:
	if _fire_cooldown > 0.0:
		return
	if game_manager == null:
		game_manager = get_tree().get_first_node_in_group("game_manager")
	if game_manager == null:
		return

	var weapon = game_manager.card_queue.front()
	var attack_scene: PackedScene = CLAWS_SCENE
	var weapon_key := "claws"
	if weapon is MouseTraps:
		attack_scene = MOUSETRAP_SCENE
		weapon_key = "mousetraps"
	elif weapon is RatPoison:
		attack_scene = RATPOISON_SCENE
		weapon_key = "ratpoison"

	var ammo_left := -1
	if weapon != null:
		var card_id: int = weapon.get_instance_id()
		if not _card_ammo.has(card_id):
			_card_ammo[card_id] = WEAPON_AMMO[weapon_key]
		_card_ammo[card_id] -= 1
		ammo_left = _card_ammo[card_id]

	var attack = attack_scene.instantiate()
	get_tree().current_scene.add_child(attack)
	attack.global_position = global_position
	attack.aim_at(get_global_mouse_position())
	_fire_cooldown = WEAPON_FIRE_RATES[weapon_key]
	_cooldown_duration = WEAPON_FIRE_RATES[weapon_key]
	if ammo_left == 0:
		game_manager.card_queue.pop_front()
		_card_ammo.erase(weapon.get_instance_id())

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
