extends SceneTree
var g
func _initialize():call_deferred("run")

func press(code):
	var k=InputEventKey.new()
	k.physical_keycode=code
	k.pressed=true
	g._input(k)

func snap(n):
	if not "--snap52" in OS.get_cmdline_user_args():return
	for j in 4:await process_frame
	await RenderingServer.frame_post_draw
	var image=root.get_texture().get_image()
	image.resize(896,504)
	image.save_png(ProjectSettings.globalize_path("res://../../"+n+"52.png"))

func run():
	g=load("res://street.tscn").instantiate()
	root.add_child(g)
	await process_frame
	await snap("menu")
	g.set_process(false)
	for i in 3:
		g.start=true
		g.choose(i==1,i==2)
		g.play_now()
		g.reset()
		g.calls.flags=7
		press(KEY_E)
		assert(g.turret==0. and g.emp==0. and g.surge==0.)
		press(KEY_X)
		assert(g.emp>0. and g.calls.freeze==0.)
		press(KEY_C)
		assert(g.surge>0. and g.boost>0. and not g.film.held)
		if i==1:
			g.spawn(g.hero.position+Vector3.FORWARD*3,false)
			g.enemies.back().rise=0.
		press(KEY_Z)
		assert(g.turret>0.)
		press(KEY_Q)
		assert(g.calls.freeze>0.)
		print("ZXC / Q OK ",i)
		if i==0:
			g._process(.05)
			await snap("hud")
			press(KEY_I)
			await snap("inv")
			press(KEY_ESCAPE)
		await process_frame
	print("KEYS52 OK")
	quit()