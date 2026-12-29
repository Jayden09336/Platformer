extends Control

const CARD_SIZE := Vector2(64, 88)
const CARD_SPACING := 28.0
const EMPTY_QUEUE_CARD := preload("res://assets/sprites/CardsItem/clawCard.png")

@onready var game_manager: Node = get_tree().get_first_node_in_group("game_manager")

var _displayed_cards: Array[TextureRect] = []
var _last_signature: Array[String] = []
var _player: Node
var _fire_bar: ProgressBar
var _ammo_label: Label
var _card_counter: Label

func _ready() -> void:
	add_to_group("gameplay_ui")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_create_weapon_status()
	_create_card_counter()
	_refresh_cards()
	
func _process(_delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player")
	if _player != null:
		_fire_bar.value = _player.get_fire_progress() * 100.0
		_ammo_label.text = _player.get_current_ammo_text()
	if game_manager == null or not is_instance_valid(game_manager):
		game_manager = get_tree().get_first_node_in_group("game_manager")
		if game_manager == null:
			return
	_card_counter.text = "CARDS : %d   POINTS : %d" % [game_manager.cards_collected, game_manager.score]
	var signature := _get_card_paths()
	if signature != _last_signature:
		_last_signature = signature
		_refresh_cards()

func _create_weapon_status() -> void:
	_fire_bar = ProgressBar.new()
	_fire_bar.name = "FireCooldownBar"
	_fire_bar.min_value = 0.0
	_fire_bar.max_value = 50.0
	_fire_bar.value = 50.0
	_fire_bar.show_percentage = false
	_fire_bar.anchor_left = 0.5
	_fire_bar.anchor_right = 0.5
	_fire_bar.anchor_top = 1.0
	_fire_bar.anchor_bottom = 1.0
	var bar_width := 400.0
	var bar_height := 16.0
	_fire_bar.offset_left = -bar_width / 2.0
	_fire_bar.offset_right = bar_width / 2.0
	_fire_bar.offset_top = -16.0 - bar_height
	_fire_bar.offset_bottom = -16.0
	_fire_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	var bg_style := StyleBoxFlat.new()
	bg_style.bg_color = Color(0.1, 0.1, 0.1, 0.8) # Dark background
	bg_style.border_color = Color.BLACK
	bg_style.set_border_width_all(4)
	bg_style.set_corner_radius_all(10)
	_fire_bar.add_theme_stylebox_override("background", bg_style)
	
	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = Color.WHITE
	fill_style.border_color = Color.TRANSPARENT
	fill_style.set_border_width_all(4)
	fill_style.set_corner_radius_all(10)
	_fire_bar.add_theme_stylebox_override("fill", fill_style)
	
	_fire_bar.add_to_group("gameplay_ui")
	add_child(_fire_bar)

	_ammo_label = Label.new()
	_ammo_label.name = "AmmoLabel"
	_ammo_label.text = "AMMO : ∞"
	_ammo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ammo_label.anchor_left = 0.15
	_ammo_label.anchor_right = 0.85
	_ammo_label.anchor_top = 1.0
	_ammo_label.anchor_bottom = 1.0
	_ammo_label.offset_top = -62.0
	_ammo_label.offset_bottom = -38.0
	_ammo_label.add_theme_font_size_override("font_size", 20)
	_ammo_label.add_theme_constant_override("outline_size", 12)
	_ammo_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_ammo_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ammo_label.add_to_group("gameplay_ui")
	add_child(_ammo_label)

func _create_card_counter() -> void:
	_card_counter = Label.new()
	_card_counter.name = "CardCounter"
	_card_counter.text = "Cards: 0   Points: 0"
	_card_counter.anchor_left = 1.0
	_card_counter.anchor_right = 1.0
	_card_counter.anchor_top = 0.0
	_card_counter.anchor_bottom = 0.0
	_card_counter.offset_left = -250.0
	_card_counter.offset_right = -20.0
	_card_counter.offset_top = 18.0
	_card_counter.offset_bottom = 50.0
	_card_counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_card_counter.add_theme_font_size_override("font_size", 20)
	_card_counter.add_theme_constant_override("outline_size", 12)
	_card_counter.add_theme_color_override("font_outline_color", Color.BLACK)
	_card_counter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_card_counter)

func _get_card_paths() -> Array[String]:
	var paths: Array[String] = []
	if game_manager.card_queue.size() == 0:
		paths.append("res://assets/sprites/CardsItem/clawCard.png")
	else:
		for index in game_manager.card_queue.size():
			var card = game_manager.card_queue.get_card(index)
			paths.append(card.image_directory() if card != null else "")
	return paths

func _refresh_cards() -> void:
	for card_view in _displayed_cards:
		card_view.queue_free()
	_displayed_cards.clear()
	if game_manager == null:
		return

	var paths := _get_card_paths()
	for draw_index in paths.size():
		var deque_index := paths.size() - draw_index - 1
		var texture: Texture2D = EMPTY_QUEUE_CARD if paths[draw_index].is_empty() else load(paths[draw_index])
		if texture == null:
			continue
		var card_view := TextureRect.new()
		card_view.texture = texture
		card_view.expand_mode = TextureRect.EXPAND_FIT_WIDTH
		card_view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		card_view.size = CARD_SIZE
		card_view.position = Vector2(draw_index * CARD_SPACING + 20, 20)
		card_view.z_index = deque_index
		card_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(card_view)
		_displayed_cards.append(card_view)
