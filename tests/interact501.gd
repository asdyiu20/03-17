# Run from src/ with godot --headless --script ../tests/interact501.gd --quit-after 200
extends SceneTree
var g

func _initialize():
	call_deferred("run")

func key(k,held=false):
	var e=InputEventKey.new()
	e.physical_keycode=k
	e.pressed=true
	e.echo=held
	g._input(e)
	return e

func run():
	g=load("res://street.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	var mouse=InputEventMouseButton.new()
	mouse.button_index=MOUSE_BUTTON_MIDDLE
	mouse.pressed=true
	for i in [1,2,0]:
		g.start=true
		g.choose(i==1,i==2)
		g.play_now()
		g.reset()
		g.hero.position=Vector3(0,0,4)
		key(KEY_E)
		key(KEY_E,true)
		g._process(.05)
		assert(g.stab==0. and g.emp==0. and not g.tuner.playing)
		g._input(mouse)
		assert(g.emp==0.)
		key(KEY_X)
		assert(g.emp>0.)
		await process_frame
	g.reset()
	g.hero.position=g.calls.PLACES[0]
	key(KEY_B)
	assert(g.calls.flags==0)
	key(KEY_E)
	assert(g.calls.flags==1 and g.emp==0.)
	g.hero.position=g.paper.P[0]
	key(KEY_J)
	assert(not g.paper.has(0))
	key(KEY_E)
	assert(g.paper.has(0) and g.emp==0.)
	g.hero.position=g.circuit.STOPS[0]
	key(KEY_E)
	assert(g.circuit.flags&1)
	g.hero.position=g.tuner.SITES[0]
	key(KEY_E)
	assert(g.tuner.playing)
	g.tuner.close_panel()
	g.hero.position=g.courier.people[0].position
	g.courier.pending[0]=false
	key(KEY_E)
	var book=g.map_view.guide.book
	assert(book.visible and book.offer==0 and g.courier.step==0)
	var accept=InputEventKey.new()
	accept.physical_keycode=KEY_E
	accept.pressed=true
	book._input(accept)
	assert(g.courier.step==1 and not book.visible)
	g.reset()
	g.hero.position=g.GATE
	g.kills=6
	g.circuit.flags=7
	key(KEY_E)
	assert(g.boss)
	key(KEY_E)
	assert(g.emp==0. and g.stab==0.)
	print("INTERACT OK / 3 heroes, idle, booth, letter, panel, tuner, NPC, depot, boss")
	quit()
