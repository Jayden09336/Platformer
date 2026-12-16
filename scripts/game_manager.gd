extends Node

var coinsCollected : int = 0
var card_queue: Cards = Cards.new()

func _ready() -> void:
	add_to_group("game_manager")

func add_coin()->void:
	coinsCollected += 1
	
