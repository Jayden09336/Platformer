extends CharacterBody2D

const CLAWS_SCENE: PackedScene = preload("res://scenes/weapons/clawsAttack.tscn")
const MOUSETRAP_SCENE: PackedScene = preload("res://scenes/weapons/mousetrapAttack.tscn")
const RATPOISON_SCENE: PackedScene = preload("res://scenes/weapons/ratpoisonAttack.tscn")


const SPEED = 15.0
const MAX_SPEED = 150.0
const JUMP_VELOCITY = -300.0
const MAX_HEALTH := 3
const DAMAGE_COOLDOWN := 1.0

var SPEED_FACTOR := 1.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var game_manager: Node = get_tree().get_first_node_in_group("game_manager")

const WEAPON_AMMO := {"mousetraps": 15, "ratpoison": 20}
const WEAPON_FIRE_RATES := {"claws": 0.5, "mousetraps": 0.55, "ratpoison": 0.35}

var _fire_cooldown := 0.0
var _cooldown_duration := WEAPON_FIRE_RATES["claws"]
var _card_ammo: Dictionary = {}
var health := MAX_HEALTH
var _damage_cooldown := 0.0
var _is_dead := false

func _ready() -> void:
	add_to_group("player")
	_create_health_ui()

func _process(delta: float) -> void:
	if _is_dead:
		return
	_fire_cooldown = maxf(0.0, _fire_cooldown - delta)
	_damage_cooldown = maxf(0.0, _damage_cooldown - delta)
	if _damage_cooldown <= 0.0:
		animated_sprite.modulate = Color.WHITE
		SPEED_FACTOR = 1
	is_firing()

func take_damage() -> void:
	if _damage_cooldown > 0.0 or _is_dead:
		return

	health -= 1
	_damage_cooldown = DAMAGE_COOLDOWN
	_update_health_ui()
	animated_sprite.modulate = Color(1.0, 0.35, 0.35)
	if health == 0:
		_start_game_over()

func _start_game_over() -> void:
	_is_dead = true
	_fire_cooldown = INF
	# Keep the active camera at its current world position as the player leaves.
	var camera := $Camera2D as Camera2D
	camera.reparent(get_tree().current_scene, true)
	velocity = Vector2(-420.0 if animated_sprite.flip_h else 420.0, -220.0)
	_create_game_over_ui()

func is_dead() -> bool:
	return _is_dead

func _create_game_over_ui() -> void:
	var canvas := get_node("HealthUI") as CanvasLayer
	
	if _heart_container != null:
		_heart_container.visible = false
	get_tree().set_group("gameplay_ui", "visible", false)
		
	var game_over_rect := TextureRect.new()
	game_over_rect.name = "GameOver"
	game_over_rect.texture = load("res://assets/sprites/GAMEOVER.png")
	
	game_over_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	game_over_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	
	canvas.add_child(game_over_rect)
	game_over_rect.position = Vector2(576, 320)
	
	var target_size := Vector2(400, 400)
	game_over_rect.size = target_size
	game_over_rect.position -= target_size / 2.0

var _heart_container: HBoxContainer
var _heart_tex := preload("res://assets/sprites/Heart/Heart.png")
var _unheart_tex := preload("res://assets/sprites/Heart/Unheart.png")

func _create_health_ui() -> void:
	var canvas := CanvasLayer.new()
	canvas.name = "HealthUI"
	add_child(canvas)

	_heart_container = HBoxContainer.new()
	_heart_container.name = "Hearts"
	_heart_container.alignment = BoxContainer.ALIGNMENT_CENTER
	_heart_container.add_theme_constant_override("separation", 3)
	_heart_container.anchor_left = 0.5
	_heart_container.anchor_right = 0.5
	_heart_container.anchor_top = 1.0
	_heart_container.anchor_bottom = 1.0
	_heart_container.offset_left = -100.0
	_heart_container.offset_right = 100.0
	_heart_container.offset_top = -108.0
	_heart_container.offset_bottom = -80.0
	canvas.add_child(_heart_container)

	for i in range(MAX_HEALTH):
		var heart := TextureRect.new()
		heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		heart.custom_minimum_size = Vector2(50, 50)
		_heart_container.add_child(heart)

	_update_health_ui()

func _stopMoving() -> void:
	if game_manager.card_queue.size() == 0:
		SPEED_FACTOR = 0.2
	else:
		SPEED_FACTOR = 0

func _update_health_ui() -> void:
	if _heart_container == null:
		return
	for i in range(_heart_container.get_child_count()):
		var heart := _heart_container.get_child(i) as TextureRect
		heart.texture = _heart_tex if i < health else _unheart_tex 

func get_fire_progress() -> float:
	return 1.0 - (_fire_cooldown / _cooldown_duration) if _cooldown_duration > 0.0 else 1.0

func get_current_ammo_text() -> String:
	if game_manager == null or game_manager.card_queue.size() == 0:
		return "AMMO : ∞"
	var weapon = game_manager.card_queue.front()
	if weapon is MouseTraps or weapon is RatPoison:
		var maximum: int = WEAPON_AMMO["mousetraps"] if weapon is MouseTraps else WEAPON_AMMO["ratpoison"]
		var remaining: int = _card_ammo.get(weapon.get_instance_id(), maximum)
		return "AMMO : %d / %d" % [remaining, maximum]
	return "AMMO : ∞"

func is_firing() -> void:
	if Input.is_action_pressed("shoot"):
		_attack()
		_stopMoving()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("cycle_weapon") and game_manager != null:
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
	if _is_dead:
		velocity += get_gravity() * delta
		global_position += velocity * delta
		return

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
		if animated_sprite.animation != "jump":
			animated_sprite.play("jump")
	elif Input.is_action_pressed("shoot"):
		animated_sprite.play("attack")
	elif direction == 0:
		animated_sprite.play("idle")
	else:
		animated_sprite.play("run")
	
	# Apply movement
	if direction:
		if abs(velocity.x) >= MAX_SPEED:
			velocity.x = MAX_SPEED * direction * SPEED_FACTOR
		else: 
			velocity.x += direction * SPEED * SPEED_FACTOR
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED) 

	move_and_slide()
