# From src/ run godot --headless --script ../tests/focus502.gd --quit-after 200
extends SceneTree
var g
func _initialize():
	call_deferred("run")

func press(k):
	var e=InputEventKey.new()
	e.physical_keycode=k
	e.pressed=true
	g._input(e)

func run():
	g=load("res://street.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.play_now()
	g.reset()
	var f=g.interaction
	var c=g.calls
	var book=g.map_view.guide.book
	var wheel=InputEventMouseButton.new()
	wheel.button_index=MOUSE_BUTTON_WHEEL_DOWN
	wheel.pressed=true
	# Hospital phone and Aya share a street corner. Picking one must not use both.
	c.flags=3
	g.hero.position=c.PLACES[2]
	g.courier.people[1].position=g.courier.SITES[1]
	g.courier.pending[1]=false
	var confirmed=false
	for x in range(-8,9):
		for z in range(-8,9):
			g.hero.position=c.PLACES[2]+Vector3(x*.22,0,z*.22)
			if not g.city.space.free_at(g.hero.position,.31):continue
			f.clear()
			g.quiet.prompts_tick(.016)
			if f.options.size()==2 and f.active.kind=="phone" and f.options[1].kind=="person":
				confirmed=true
				break
		if confirmed:break
	print("Hospital position ",g.hero.position," ",f.options)
	assert(confirmed)
	g._input(wheel)
	g.quiet.prompts_tick(.016)
	assert(f.active.kind=="person" and g.quiet.quick.contains("Ая") and g.emp==0.)
	press(KEY_E)
	assert(book.visible and book.offer==1 and c.flags==3)
	book.close()
	g.quiet.prompts_tick(.016)
	assert(f.active.kind=="phone")
	g.quiet.prompts_tick(5.)
	assert(g.quiet.quick=="" and f.active.kind=="phone")
	press(KEY_E)
	assert(c.flags==7 and c.callback_ready() and not book.visible)
	var payout=g.souls
	g.hero.position=c.PLACES[0]+Vector3.BACK*1.35
	f.scan(g)
	assert(f.active.kind=="callback")
	press(KEY_E)
	assert(not c.answered_self and not c.extra)
	press(KEY_4)
	assert(c.shadow_here())
	press(KEY_E)
	assert(c.answered_self and c.extra and not c.callback_ready())
	press(KEY_Q)
	assert(c.freeze==4. and not c.spent and not c.extra)
	press(KEY_Q)
	assert(not c.spent)
	c.freeze=0.
	press(KEY_Q)
	assert(c.spent)
	press(KEY_E)
	assert(c.spent and g.souls==payout)
	g.reset()
	assert(not c.answered_self and not c.extra)
	c.flags=7
	c.spent=true
	g.hero.position=c.PLACES[0]+Vector3.BACK*1.35
	press(KEY_4)
	press(KEY_E)
	assert(c.answered_self and not c.extra and not c.spent)
	press(KEY_Q)
	assert(c.spent)
	g.reset()
	# Moving away between the last HUD tick and keydown never uses a different object.
	g.hero.position=g.paper.P[0]
	f.scan(g)
	assert(f.active.kind=="paper")
	g.hero.position=c.PLACES[0]+Vector3.BACK*1.35
	press(KEY_E)
	assert(c.flags==0 and not g.paper.has(0))
	press(KEY_E)
	assert(c.flags==1)
	print("FOCUS502 OK / hospital overlap, wheel, HUD expiry, single target, callback, both charge paths, reset")
	quit()
