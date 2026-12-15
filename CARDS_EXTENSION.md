# Cards GDExtension

The native classes in `cards.h` are exposed to GDScript by `cards.gdextension`.
This project does not include the `godot-cpp` dependency or a compiled library yet.

## Build on Linux

Install SCons, then clone the Godot C++ bindings beside the project files:

```sh
git clone --recurse-submodules https://github.com/godotengine/godot-cpp.git
scons platform=linux target=template_debug api_version=4.8
```

The build writes `bin/libcards.linux.template_debug.x86_64.so`. Build the release
library with `scons platform=linux target=template_release api_version=4.8`.
The project defaults to API 4.8, matching its Godot 4.8 project setting.

Open `cards.gdextension` in Godot once the matching library exists. The extension
registers `Card`, `Claws`, `MouseTraps`, `RatPoison`, `RatLauncher`, and `Cards`.

Example GDScript use after the extension has loaded:

```gdscript
var hand := Cards.new()
var claw := Claws.new()
hand.add_card(claw)
print(hand.front().damage()) # 15
```

`front()` and `back()` return `null` when the collection is empty. `Cards` keeps
strong references to cards added to it; `clear()` releases those references.
