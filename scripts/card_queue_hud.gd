extends Control

const CARD_SIZE := Vector2(64, 88)
const CARD_SPACING := 28.0
const EMPTY_QUEUE_CARD := preload("res://assets/sprites/CardsItem/clawCard.png")

@onready var game_manager: Node = get_tree().get_first_node_in_group("game_manager")

var _displayed_cards: Array[TextureRect] = []
var _last_signature: Array[String] = []

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	position = Vector2(16, 16)
	_refresh_cards()

func _process(_delta: float) -> void:
	if game_manager == null or not is_instance_valid(game_manager):
		game_manager = get_tree().get_first_node_in_group("game_manager")
		if game_manager == null:
			return
	var signature := _get_card_paths()
	if signature != _last_signature:
		_last_signature = signature
		_refresh_cards()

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
		card_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		card_view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		card_view.size = CARD_SIZE
		card_view.position = Vector2(draw_index * CARD_SPACING, 0)
		card_view.z_index = deque_index
		add_child(card_view)
		_displayed_cards.append(card_view)
