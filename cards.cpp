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

void Cards::_bind_methods() {
	ClassDB::bind_method(D_METHOD("add_card", "card"), &Cards::add_card);
	ClassDB::bind_method(D_METHOD("front"), &Cards::front);
	ClassDB::bind_method(D_METHOD("back"), &Cards::back);
	ClassDB::bind_method(D_METHOD("size"), &Cards::size);
	ClassDB::bind_method(D_METHOD("clear"), &Cards::clear);
}

void Cards::add_card(const Ref<Card> &card) {
	if (card.is_valid()) {
		cards.push_back(card);
	}
}

Ref<Card> Cards::front() const {
	return cards.empty() ? Ref<Card>() : cards.front();
}

Ref<Card> Cards::back() const {
	return cards.empty() ? Ref<Card>() : cards.back();
}

int Cards::size() const {
	return static_cast<int>(cards.size());
}

void Cards::clear() {
	cards.clear();
}

} // namespace godot
