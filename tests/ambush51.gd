# From src/ run godot --headless --script ../tests/ambush51.gd --quit-after 200
extends SceneTree
var g
func _initialize():
	call_deferred("run")

func press(k):
	var e=InputEventKey.new()
	e.physical_keycode=k
	e.keycode=k
	e.pressed=true
	g._input(e)

func run():
	g=load("res://street.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.play_now()
	g.reset()
	var a=g.traps
	var r=g.replay
	for site in a.sites:
		assert(g.city.space.free_at(site.center,a.RADIUS) and g.city.space.free_at(site.box,.45))
		g.hero.position=site.box
		a.tick(.05)
		g.interaction.scan(g)
		assert(g.interaction.active.kind=="breaker")
		var before=g.souls
		press(KEY_E)
		press(KEY_E)
		assert(site.state==a.SPENT and g.souls==before+35 and g.enemies.is_empty())
	print("E / 3 breakers / single reward OK")
	g.reset()
	g.next_spawn=300.
	for i in 3:
		var s=a.sites[i]
		r.wait=0.
		g.hero.position=s.center+Vector3.BACK*3.1
		a.tick(.05)
		assert(a.focus==i and s.state==a.READY)
		await process_frame
		press(KEY_4)
		assert(r.ghost.position==s.center and s.state==a.LIVE)
		assert(g.enemies.size()==1)
		g.calls.freeze=1.
		a.tick(.05)
		r.tick(.05)
		assert(s.left==a.DELAY and r.remaining==4.)
		g.calls.freeze=0.
		press(KEY_I)
		g._process(.05)
		assert(s.left==a.DELAY)
		press(KEY_ESCAPE)
		for j in 86:g._process(.05)
		print("RELAY ",i," wins=",a.wins," kills=",g.kills," hp=",g.hp," cooldown=",r.wait)
		assert(a.wins==i+1 and s.state==a.SPENT and g.hp==g.maxhp)
		assert(g.enemies.is_empty())
		assert(is_equal_approx(r.recharge(0),17. if i==0 else 14.))
		press(KEY_I)
		assert(g.sheet.board.relay_wins==a.wins)
		await process_frame
		press(KEY_T)
		assert(g.sheet.page==3)
		await process_frame
		press(KEY_ESCAPE)
		await process_frame
	g.reset()
	assert(a.wins==0 and r.recharge(0)==17.)
	for i in g.population_limit(g.lv):g.spawn(Vector3(i,0,2),false)
	for i in 2:
		var s=a.sites[i]
		g.hero.position=s.center
		a.tick(.05)
		assert(s.state==a.LIVE and g.enemies.size()==g.population_limit(g.lv))
		if i==0:g.hero.position.y=.6
		a.tick(a.DELAY)
		assert((g.hp==g.maxhp)==(i==0))
		assert(a.wins==0)
	g.boss=true
	a.tick(.05)
	assert(not a.world.visible and a.project()==null)
	print("RED LINE / CAP / JUMP / DAMAGE / RESET OK")
	g.queue_free()
	await process_frame
	quit()
