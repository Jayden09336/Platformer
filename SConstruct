#!/usr/bin/env python

import os

from SCons.Script import ARGUMENTS, Glob, SConscript


godot_cpp_path = ARGUMENTS.get("godot-cpp", "godot-cpp")
env = SConscript(os.path.join(godot_cpp_path, "SConstruct"))

env.Append(CPPPATH=["."])
sources = Glob("cards.cpp") + Glob("register_types.cpp")

target = env.get("target", "template_debug")
platform = env.get("platform", "linux")
arch = env.get("arch", "x86_64")
library_name = "bin/libcards.{0}.{1}.{2}".format(platform, target, arch)

env.SharedLibrary(library_name, source=sources)
