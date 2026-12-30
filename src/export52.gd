# Offline standalone converter. The Unity player only loads the resulting archive.
extends Node
var f
var meshes={}
var shapes=[]
var copies=[]
var signs=[]
var base
var game
const Hero=preload("res://actor.gd")
const Mob=preload("res://survivor.gd")
func _ready():call_deferred("export_all")
func vec(v):
	f.store_float(v.x)
	f.store_float(v.y)
	f.store_float(v.z)
func blob(b):
	f.store_32(b.size())
	f.store_buffer(b)
func tint(m):
	if m is StandardMaterial3D:return m.albedo_color
	if m is ShaderMaterial:
		var col=m.get_shader_parameter("paint")
		if col is Color:return col
	return Color.WHITE
func place(mesh,t,col):
	if not mesh or mesh.get_surface_count()==0:return
	if not meshes.has(mesh):
		meshes[mesh]=shapes.size()
		shapes.append(mesh)
	copies.append([meshes[mesh],t,col])
func walk(n,t,first=false):
	if n is Node3D and not first:
		if not n.visible:return
		t=t*n.transform
	if n is Label3D:
		signs.append([n.text,t.origin,t.basis.z,n.modulate,n.pixel_size*n.font_size])
	elif n is MultiMeshInstance3D and n.multimesh:
		var mm=n.multimesh
		var col=tint(n.material_override)
		var cpu=n.get_meta("placements",[])
		for j in mm.instance_count:
			var local=cpu[j] if cpu.size()==mm.instance_count else mm.get_instance_transform(j)
			place(mm.mesh,t*local,col*mm.get_instance_color(j) if mm.use_colors else col)
	elif n is MeshInstance3D and n.mesh and n.mesh.get_surface_count()>0:
		place(n.mesh,t,tint(n.get_active_material(0)))
	for child in n.get_children():walk(child,t)
func static_group(n):
	meshes.clear()
	shapes.clear()
	copies.clear()
	signs.clear()
	walk(n,Transform3D.IDENTITY,true)
	f.store_32(shapes.size())
	for mesh in shapes:
		var a=mesh.surface_get_arrays(0)
		var verts=a[Mesh.ARRAY_VERTEX]
		var colors=a[Mesh.ARRAY_COLOR]
		var idx=a[Mesh.ARRAY_INDEX]
		f.store_32(verts.size())
		for j in verts.size():
			vec(verts[j])
			f.store_32(colors[j].to_rgba32() if colors else 4294967295)
		f.store_32(idx.size() if idx else 0)
		if idx:f.store_buffer(idx.to_byte_array())
	f.store_32(copies.size())
	for entry in copies:
		f.store_32(entry[0])
		var t=entry[1]
		vec(t.basis.x)
		vec(t.basis.y)
		vec(t.basis.z)
		vec(t.origin)
		f.store_32(entry[2].to_rgba32())
	f.store_32(signs.size())
	for sign in signs:
		f.store_pascal_string(sign[0])
		vec(sign[1])
		vec(sign[2])
		f.store_32(sign[3].to_rgba32())
		f.store_float(sign[4])
	print(n.name," shapes ",shapes.size()," copies ",copies.size()," signs ",signs.size())
func actor(m,player):
	var a=m.mesh.surface_get_arrays(0)
	var pos=a[Mesh.ARRAY_VERTEX]
	var colors=a[Mesh.ARRAY_COLOR]
	var ids=a[Mesh.ARRAY_TEX_UV2]
	var uv=a[Mesh.ARRAY_TEX_UV]
	var idx=a[Mesh.ARRAY_INDEX]
	f.store_32(pos.size())
	for j in pos.size():
		f.store_32(int(ids[j].x))
		f.store_32(colors[j].to_rgba32())
		f.store_float(uv[j].x if uv else 0.)
		f.store_float(uv[j].y if uv else 0.)
	f.store_32(idx.size())
	f.store_buffer(idx.to_byte_array())
	var frames=m.mat.get_shader_parameter("frames").get_image()
	frames.convert(Image.FORMAT_RGBH)
	f.store_32(frames.get_width())
	f.store_32(frames.get_height())
	blob(frames.get_data())
	print("Animated ",pos.size()," verts ",frames.get_width()," x ",frames.get_height())
	if player:
		blob(m.mat.get_shader_parameter("atlas").get_image().save_png_to_buffer())
		blob(m.expression(false).get_image().save_png_to_buffer())
		f.store_32(m.grips.size())
		for v in m.grips:vec(v)
	m.free()
func export_all():
	var src=ProjectSettings.globalize_path("res://") if OS.has_feature("editor") else OS.get_executable_path().get_base_dir()
	base=src.path_join("../Unity/Assets/StreamingAssets").simplify_path()+"/"
	if "--inspect52" in OS.get_cmdline_user_args():base=src.path_join("../../CheckExport52").simplify_path()+"/"
	DirAccess.make_dir_recursive_absolute(base)
	game=get_parent()
	await get_tree().process_frame
	game.set_process(false)
	game.play_now()
	game.reset()
	f=FileAccess.open(base+"Kisaragi.tmp",FileAccess.WRITE)
	f.store_32(31752)
	static_group(game.city)
	static_group(game.staged)
	static_group(game.gun.frame)
	static_group(game.gun.stock)
	var blade=preload("res://blade29.gd").new()
	get_tree().root.add_child(blade)
	static_group(blade)
	blade.queue_free()
	f.store_32(game.city.walls.size())
	for j in game.city.walls.size():
		var wall=game.city.walls[j]
		var h=game.city.height_map.get(j,wall.end.y)
		vec(Vector3(wall.get_center().x,h*.5,wall.get_center().z))
		vec(Vector3(wall.size.x,h,wall.size.z))
	for places in [game.cases,game.calls.PLACES,game.circuit.STOPS,game.traps.STOPS,game.courier.SITES]:
		f.store_32(places.size())
		for p in places:vec(p.position if p is Node3D else p)
	for s in game.rewards:f.store_pascal_string(s)
	for i in 3:actor(Hero.new(i==1,i==2),true)
	for i in 9:
		var m=Mob.new()
		m.build(i==3,[0,1,2,3,2,1,0,1,2][i],i==4,i==5,i>=6)
		actor(m,false)
	f.store_32(game.soundbank.clips.size())
	for id in game.soundbank.clips:
		f.store_pascal_string(id)
		blob(game.soundbank.clips[id].data)
	print("Audio ",game.soundbank.clips.keys())
	preload("res://stock52.gd").prepare()
	blob(preload("res://stock52.gd").stock.get_image().save_png_to_buffer())
	f.store_32(52317)
	print("Export bytes ",f.get_position())
	f.close()
	if DirAccess.rename_absolute(base+"Kisaragi.tmp",base+"Kisaragi.bin")!=OK:
		get_tree().quit(1)
		return
	get_tree().quit()
