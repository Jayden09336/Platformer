#include <iostream>
#include "cards.h"

int main(){
	Cards c;
	Card* claw = new Claws;
	Card* mousetrap = new MouseTraps;

	c.addCard(mousetrap);
	std::cout << c.front().damage();
	
	delete claw;
	delete mousetrap;
}
