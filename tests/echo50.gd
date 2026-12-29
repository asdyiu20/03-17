# From src/ run godot --headless --script ../tests/echo50.gd --quit-after 200
extends SceneTree
var g
func _initialize():
	call_deferred("run")

func press(key):
	var event=InputEventKey.new()
	event.physical_keycode=key
	event.keycode=key
	event.pressed=true
	g._input(event)

func run():
	g=load("res://street.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	var r=g.replay
	for id in 3:
		g.start=true
		g.choose(id==1,id==2)
		g.play_now()
		g.reset()
		press(KEY_I)
		press(KEY_T)
		assert(g.sheet.page==3 and g.paused)
		press(KEY_1+id)
		assert(r.track==id)
		await process_frame
		press(KEY_ESCAPE)
		for j in 71:
			g.hero.position.z=4.-j*.04
			r.tick(.05)
		assert(r.history.size()<=61)
		press(KEY_4)
		assert(r.remaining==4. and r.ghost.visible and r.ghost.mesh==g.model.mesh)
		var origin=r.ghost.position
		press(KEY_L)
		g._process(.05)
		assert(r.remaining==4.)
		press(KEY_ESCAPE)
		r.change((id+1)%3)
		assert(r.track==id)
		for j in 30:r.tick(.05)
		assert(r.ghost.position.distance_to(origin)>.4)
		g.hp=45.
		for dx in [-.45,.45]:
			g.spawn(r.ghost.position+Vector3.RIGHT*dx,false,2)
			g.enemies.back().rise=0.
		var e=g.enemies.front()
		assert(r.lure(e,g.hero.position)==r.ghost.position)
		e.elite=true
		assert(r.lure(e,g.hero.position)==g.hero.position)
		e.elite=false
		var credit=g.souls
		if id==1:
			for j in 51:r.tick(.05)
		else:press(KEY_4)
		assert(r.hits==2 and r.doubles==1 and g.souls==credit+25)
		assert(r.remaining==0. and not r.ghost.visible and r.wait>0.)
		assert(e.hp==[64,108,120][id] and e.stun>0.)
		assert(g.hp==(73. if id==1 else 45.))
		press(KEY_4)
		assert(r.remaining==0.)
		g.reset()
		assert(r.history.is_empty() and not r.field.visible and r.wait==0.)
		await process_frame
	# The start area must not suppress all spawns indefinitely.
	var guide=g.map_view.guide
	guide.quiet_start=true
	for i in 160:
		guide.opening(g)
		g._process(.05)
		if not g.enemies.is_empty():break
	assert(not g.enemies.is_empty() and not guide.quiet_start)
	g.reset()
	g.linked=true
	r.trigger()
	assert(r.remaining==0.)
	print("ECHO50 OK / 3 heroes, paths, lure, immunity, tapes, pulse, heal, stun, rewards, cooldown, pause and reset")
	quit()
