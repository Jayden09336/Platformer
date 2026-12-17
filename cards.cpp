#include "cards.h"

#include <godot_cpp/core/class_db.hpp>

namespace godot {

void Card::_bind_methods() {
	ClassDB::bind_method(D_METHOD("image_directory"), &Card::image_directory);
	ClassDB::bind_method(D_METHOD("damage"), &Card::damage);
	ClassDB::bind_method(D_METHOD("poison_damage"), &Card::poison_damage);
}

String Card::image_directory() const {
	return String();
}

int Card::damage() const {
	return 0;
}

int Card::poison_damage() const {
	return 0;
}

String Claws::image_directory() const {
	return "res://assets/sprites/CardsItem/clawCard.png";
}

String MouseTraps::image_directory() const {
	return "res://assets/sprites/CardsItem/mousetrapCard.png";
}

String RatPoison::image_directory() const {
	return "res://assets/sprites/CardsItem/ratpoisonCard.png";
}

String RatLauncher::image_directory() const {
	return "res://assets/sprites/CardsItem/ratlauncherCard.png";
}

void Cards::_bind_methods() {
	ClassDB::bind_method(D_METHOD("add_card", "card"), &Cards::add_card);
	ClassDB::bind_method(D_METHOD("pop_front"), &Cards::pop_front);
	ClassDB::bind_method(D_METHOD("rotate_front"), &Cards::rotate_front);
	ClassDB::bind_method(D_METHOD("front"), &Cards::front);
	ClassDB::bind_method(D_METHOD("back"), &Cards::back);
	ClassDB::bind_method(D_METHOD("get_card", "index"), &Cards::get_card);
	ClassDB::bind_method(D_METHOD("size"), &Cards::size);
	ClassDB::bind_method(D_METHOD("clear"), &Cards::clear);
}

void Cards::add_card(const Ref<Card> &card) {
	if (card.is_valid()) {
		cards.push_back(card);
	}
}

Ref<Card> Cards::pop_front() {
	if (cards.empty()) {
		return Ref<Card>();
	}
	Ref<Card> card = cards.front();
	cards.pop_front();
	return card;
}

Ref<Card> Cards::pop_back() {
	if (cards.empty()) {
		return Ref<Card>();
	}
	Ref<Card> card = cards.back();
	cards.pop_back();
	return card;
}

void Cards::rotate_front() {
	if (cards.size() > 1) {
		cards.pop_front();
		cards.push_front(cards.back());
		cards.pop_back();
	}
}

Ref<Card> Cards::front() const {
	return cards.empty() ? Ref<Card>() : cards.front();
}

Ref<Card> Cards::back() const {
	return cards.empty() ? Ref<Card>() : cards.back();
}

Ref<Card> Cards::get_card(int index) const {
	return index < 0 || index >= static_cast<int>(cards.size()) ? Ref<Card>() : cards[index];
}

int Cards::size() const {
	return static_cast<int>(cards.size());
}

void Cards::clear() {
	cards.clear();
}

} // namespace godot
