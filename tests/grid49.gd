# From src/ run godot --headless --script ../tests/grid49.gd --quit-after 600
extends SceneTree
var g

func _initialize():
	call_deferred("run")

func press(k):
	var event=InputEventKey.new()
	event.physical_keycode=k
	event.keycode=k
	event.pressed=true
	g._input(event)

func run():
	g=load("res://street.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	var job=g.grid_run
	assert(not job.key(KEY_1))
	for i in [1,2,0]:
		g.choose(i==1,i==2)
		g.sheet.display(1)
		assert(g.sheet.board.sheet_art!=null)
		for j in 6:g.sheet.select(j)
		await process_frame
		g.sheet.display(2)
		assert(g.sheet.readouts.size()==9)
		await process_frame
		g.sheet.display(0)
	g.play_now()
	g.next_spawn=300.
	g.map_view.visible=true
	press(KEY_TAB)
	press(KEY_9)
	assert(g.map_view.jobs.tracked==8 and g.map_view.destination()[0]==job.SOURCE)
	await process_frame
	g.map_view.visible=false
	g.hero.position=job.SOURCE
	job.tick(.05)
	assert(job.hint)
	press(KEY_1)
	assert(job.active and job.charge==job.CAPACITY)
	press(KEY_I)
	g._process(.05)
	assert(g.paused and job.charge==job.CAPACITY)
	press(KEY_L)
	g.souls=100
	press(KEY_DOWN)
	press(KEY_G)
	press(KEY_ENTER)
	assert(g.ranks[1]==1 and g.sheet.pinned==1)
	press(KEY_ESCAPE)
	assert(not g.paused)
	press(KEY_2)
	assert(job.choice==1 and g.map_view.destination()[0]==job.SITES[1])
	job.tick(job.CAPACITY)
	assert(not job.active and job.reward<0 and not job.key(KEY_1))
	job.tick(9.)
	assert(job.key(KEY_1))
	g.hero.position=job.SITES[0]
	g.spawn(g.hero.position+Vector3.RIGHT,false)
	var e=g.enemies.back()
	e.rise=0.
	job.tick(.05)
	assert(job.jammed and job.plugged==0.)
	g.suffer(2)
	assert(is_equal_approx(job.charge,job.CAPACITY-3.05))
	press(KEY_P)
	assert(e.stun>0. and not job.key(KEY_P))
	job.tick(.05)
	assert(not job.jammed and job.plugged>0.)
	var before=job.charge
	g.hurt(e,5000.)
	assert(is_equal_approx(job.charge,before+4.))
	var money=g.souls
	var kits=g.kits
	for j in 110:job.tick(.05)
	assert(job.passed==1 and not job.avoided)
	assert(job.reward==0 and g.kits==kits+2 and g.souls==money+90)
	assert(g.map_view.jobs.entry(g,8)[2] and not job.key(KEY_2))
	depot()
	g.hp=38
	g.suffer(5)
	assert(g.hp==73 and job.rescued and g.grace>0.)
	g.grace=0.
	g.suffer(50)
	assert(g.hp==23)
	g.reset()
	assert(not job.rescued and job.reward<0)
	g.hero.position=job.SOURCE
	assert(job.key(KEY_2))
	g.hero.position=job.SITES[1]
	for j in 110:
		g.hero.position.y=.6 if job.gap()<.25 else 0.
		job.tick(.05)
	assert(job.passed==2 and job.avoided and job.charge>35.)
	assert(job.reward==1 and g.kits==2)
	depot()
	var boss=g.enemies.front()
	boss.lockout=0.
	boss.guard=0.
	g.trials.amount(boss,10.,Vector3.ZERO,null)
	assert(is_equal_approx(boss.guard,15.))
	g.reset()
	g.hero.position=job.SOURCE
	g.intercept.begin()
	assert(not job.can_pick())
	g.intercept.finish()
	g.linked=true
	assert(not job.key(KEY_1))
	print("GRID49 OK / portraits, map, pause, failure, pulse, both routes, boss, reset, exclusions")
	quit()

func depot():
	g.kills=6
	g.circuit.flags=7
	g.hero.position=g.GATE
	g.enter_depot()
	assert(g.boss and not g.grid_run.world.visible)
