extends Node

func _init():
	if OS.has_feature("editor"):
		if "--extract47" in OS.get_cmdline_user_args():return
		for key in preload("res://unpack47.gd").FILES:
			if not FileAccess.file_exists("res://"+key):
				var root_path=ProjectSettings.globalize_path("res://").trim_suffix("/")
				var output=[]
				var args=["--headless","--path",root_path,"--script","res://unpack47.gd","--log-file",root_path+"/extract47.log","--","--extract47"]
				var code=OS.execute(OS.get_executable_path(),args,output,true)
				if code!=0:
					push_error("Не удалось распаковать Assets.pck (%d) "%code+str(output))
					Engine.get_main_loop().quit(1)
				break
		return
	var path=preload("res://poses45.gd").distribution_dir().path_join("Assets.pck")
	if not ProjectSettings.load_resource_pack(path,false):
		push_error("Не найден файл "+path)
		if DisplayServer.get_name()!="headless":
			OS.alert("Распакуй папку игры целиком. Рядом с Night0317.exe нужен Assets.pck.", "03:17")
		Engine.get_main_loop().quit(1)
