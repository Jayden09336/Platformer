#include "cards.h"

#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/godot.hpp>

using namespace godot;

void initialize_cards_extension(ModuleInitializationLevel level) {
	if (level != MODULE_INITIALIZATION_LEVEL_SCENE) {
		return;
	}

	ClassDB::register_class<Card>();
	ClassDB::register_class<Claws>();
	ClassDB::register_class<MouseTraps>();
	ClassDB::register_class<RatPoison>();
	ClassDB::register_class<RatLauncher>();
	ClassDB::register_class<Cards>();
}

void uninitialize_cards_extension(ModuleInitializationLevel level) {
	if (level == MODULE_INITIALIZATION_LEVEL_SCENE) {
		// No scene-level resources need to be released.
	}
}

extern "C" {
GDExtensionBool GDE_EXPORT cards_library_init(
		GDExtensionInterfaceGetProcAddress get_proc_address,
		GDExtensionClassLibraryPtr library,
		GDExtensionInitialization *initialization) {
	GDExtensionBinding::InitObject init_object(get_proc_address, library, initialization);
	init_object.register_initializer(initialize_cards_extension);
	init_object.register_terminator(uninitialize_cards_extension);
	init_object.set_minimum_library_initialization_level(MODULE_INITIALIZATION_LEVEL_SCENE);
	return init_object.init();
}
}
