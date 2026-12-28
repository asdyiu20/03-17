extends SceneTree
# Only run in a separate tools process. The base pack also contains obsolete
# scene remaps that would otherwise shadow edited scripts during F5.
const FILES=["actor.bin","akama.bin","akamaAtlas.bin","atlas.bin","bind24_0.bin","bind24_1.bin","bind24_2.bin","bind24_3.bin","bind25_1.bin","bind25_2.bin","bind25_3.bin","crew25_1.bin","crew25_2.bin","crew25_3.bin","foe0.bin","foe1.bin","foe2.bin","foe3.bin","foley.bin","lain.bin","lainAtlas.bin","local32_0.bin","local32_1.bin","local32_2.bin","localbind32_0.bin","localbind32_1.bin","localbind32_2.bin","pistol.bin","turret.bin"]
func _initialize():
	if not OS.has_feature("editor") or not "--extract47" in OS.get_cmdline_user_args():
		quit(1)
		return
	var root_path=ProjectSettings.globalize_path("res://")
	var pack=root_path.path_join("../Night0317/Assets.pck").simplify_path()
	if not ProjectSettings.load_resource_pack(pack,false):
		quit(2)
		return
	for key in FILES:
		var output=root_path.path_join(key)
		if FileAccess.file_exists(output):continue
		var bytes=FileAccess.get_file_as_bytes("res://"+key)
		var dest=FileAccess.open(output+".tmp",FileAccess.WRITE)
		if not dest or bytes.is_empty() or not dest.store_buffer(bytes):
			quit(3)
			return
		dest.close()
		if DirAccess.rename_absolute(output+".tmp",output)!=OK:
			quit(4)
			return
	quit(0)
