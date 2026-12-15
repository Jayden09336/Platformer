#!/usr/bin/env python

import os

from SCons.Script import ARGUMENTS, Default, Dir, SConscript


project_dir = Dir("#").abspath
godot_cpp_path = ARGUMENTS.get("godot-cpp", "godot-cpp")
api_version = ARGUMENTS.get("api_version", "4.8")
env = SConscript(
	os.path.join(godot_cpp_path, "SConstruct"),
	exports={"api_version": api_version},
)

env.Append(CPPPATH=[project_dir])
sources = [
	os.path.join(project_dir, "cards.cpp"),
	os.path.join(project_dir, "register_types.cpp"),
]

target = env.get("target", "template_debug")
platform = env.get("platform", "linux")
arch = env.get("arch", "x86_64")
output_dir = os.path.join(project_dir, "bin")
os.makedirs(output_dir, exist_ok=True)
library_name = os.path.join(output_dir, "libcards.{0}.{1}.{2}".format(platform, target, arch))

library = env.SharedLibrary(library_name, source=sources)
Default(library)
