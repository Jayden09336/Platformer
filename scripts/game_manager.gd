extends Node

var coinsCollected : int = 0
var cards_collected: int = 0
var score: int = 0
var card_queue: Cards = Cards.new()

func _ready() -> void:
	add_to_group("game_manager")

func add_coin()->void:
	coinsCollected += 1

func collect_card(card) -> void:
	card_queue.add_card(card)
	cards_collected += 1
	score += 100
	
