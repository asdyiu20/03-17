extends Node

# The GitHub distribution reuses the unchanged 0.41 assets.
# Keep the current pack first for all scripts, scenes and project settings.
func _init():
	if OS.has_feature("editor"):return
	var path=OS.get_executable_path().get_base_dir().path_join("Assets.pck")
	if not ProjectSettings.load_resource_pack(path,false):
		OS.alert("Распакуй папку игры целиком. Рядом с Night0317.exe нужен Assets.pck.", "03:17")
		Engine.get_main_loop().quit(1)
