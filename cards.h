#pragma once

#include <deque>

#include <godot_cpp/classes/ref.hpp>
#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/variant/string.hpp>

namespace godot {

class Card : public RefCounted {
	GDCLASS(Card, RefCounted)

protected:
	static void _bind_methods();

public:
	virtual String image_directory() const;
	virtual int damage() const;
	virtual int poison_damage() const;
};

class Claws : public Card {
	GDCLASS(Claws, Card)

protected:
	static void _bind_methods() {}

public:
	int damage() const override { return 15; }
	String image_directory() const override;
};

class MouseTraps : public Card {
	GDCLASS(MouseTraps, Card)

protected:
	static void _bind_methods() {}

public:
	int damage() const override { return 50; }
	String image_directory() const override;
};

class RatPoison : public Card {
	GDCLASS(RatPoison, Card)

protected:
	static void _bind_methods() {}

public:
	int damage() const override { return 25; }
	int poison_damage() const override { return 10; }
	String image_directory() const override;
};

class RatLauncher : public Card {
	GDCLASS(RatLauncher, Card)

protected:
	static void _bind_methods() {}

public:
	int damage() const override { return 35; }
	String image_directory() const override;
};

class Cards : public RefCounted {
	GDCLASS(Cards, RefCounted)

	std::deque<Ref<Card>> cards;

protected:
	static void _bind_methods();

public:
	void add_card(const Ref<Card> &card);
	void rotate_front();
	Ref<Card> pop_front();
	Ref<Card> pop_back();
	Ref<Card> front() const;
	Ref<Card> back() const;
	Ref<Card> get_card(int index) const;
	int size() const;
	void clear();
};

} // namespace godot
