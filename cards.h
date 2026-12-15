#include <deque>
#include <string>

class Card{
	public:
	virtual std::string imageDirectory() { return ""; }
	virtual int damage() { return 0; }
	virtual int poisonDamage() { return 0; }
};

class Claws : public Card {
	public:
	int damage() override { return 15; }
};

class MouseTraps : public Card {
	public:
	int damage() override { return 50; }
};

class RatPoison : public Card {
	public:
	int damage() override { return 25; }
	int poisonDamage() override { return 10; }
};

class RatLauncher : public Card {
	public:
	int damage() override { return 35; }
};

class Cards {
	std::deque<Card*> cards;
	public:
	Card& front(){
		return *cards.front();
	}
	Card& back(){
		return *cards.back();
	}
	void addCard(Card* card){
		cards.push_back(card);
	}
};
