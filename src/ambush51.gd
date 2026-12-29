extends "res://ink34.gd"

# Junction boxes are scenery. Only the painted inner circle trips the relay.
const STOPS=[Vector3(0,0,-12),Vector3(-35,0,-12),Vector3(36,0,-13)]
const RADIUS=1.95
const DELAY=3.25
enum {READY, LIVE, SPENT}
var g
var world=Node3D.new()
var sites=[]
var wins=0
var enabled=false
var focus=-1

func setup(game):
	g=game
	size=Vector2(1280,720)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	z_index=2
	g.add_child(world)
	for center in STOPS:
		var root=Node3D.new()
		world.add_child(root)
		root.position=center
		var lamp=StandardMaterial3D.new()
		lamp.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		var offset=Vector3.LEFT*2.35
		g.block(root,offset+Vector3.UP*.4,Vector3(.51,.8,.33),Color("31383c"))
		g.block(root,offset+Vector3.UP*.81,Vector3(.58,.07,.39),Color("ce953b"))
		for side in [-1,1]:
			var face=offset+Vector3.BACK*.17*side
			g.block(root,face+Vector3.UP*.54,Vector3(.37,.13,.025),INK).material_override=lamp
			for i in 3:
				g.block(root,face+Vector3.UP*(.16+.07*i),Vector3(.3,.03,.025),INK)
		g.block(root,offset*.5+Vector3.UP*.035,Vector3(2.35,.04,.055),Color("da903e"))
		var ring=MultiMeshInstance3D.new()
		root.add_child(ring)
		var mesh=MultiMesh.new()
		mesh.transform_format=MultiMesh.TRANSFORM_3D
		mesh.mesh=g.city.cube
		mesh.instance_count=32+8*3
		for i in 32:
			var rot=Basis(Vector3.UP,i*TAU/32.)
			var part=rot*Basis.from_scale(Vector3(.28,.023,.09 if i%4 else .23))
			mesh.set_instance_transform(i,Transform3D(part,rot*Vector3(0,.063,RADIUS)))
		# Non-solid light posts share the ring's draw call and disappear with it.
		for i in 8:
			var rot=Basis(Vector3.UP,i*TAU/8.)
			for k in 3:
				var dims=[Vector3(.17,.05,.17),Vector3(.04,.44,.04),Vector3(.14,.11,.14)][k]
				mesh.set_instance_transform(32+3*i+k,Transform3D(rot*Basis.from_scale(dims),rot*Vector3(0,[.08,.29,.55][k],RADIUS)))
		ring.multimesh=mesh
		ring.material_override=lamp
		ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sites.append({"center":center,"box":center+offset,"lamp":lamp,"ring":ring})
	reset_loop()

func reset_loop():
	wins=0
	focus=-1
	hide()
	world.hide()
	for s in sites:
		s.state=READY
		s.left=DELAY
		s.flash=0.
		s.ring.scale=Vector3.ONE
		s.lamp.albedo_color=Color("f44531")
		s.ring.position.y=0.
		s.ring.show()

func remaining_sites():
	var count=0
	for s in sites:
		if s.state!=SPENT:count+=1
	return count

func available():
	return enabled and g.replay.available()

func near_box(p):
	if not available():return -1
	for i in sites.size():
		var s=sites[i]
		if s.state==READY and p.distance_to(s.box)<1.65 and g.city.clear(p,s.box):return i
	return -1

func finish(s):
	s.state=SPENT
	s.ring.hide()
	s.lamp.albedo_color=JADE

func disarm(i):
	if i<0 or near_box(g.hero.position)!=i:return
	finish(sites[i])
	g.souls+=35
	g.soundbank.sound("click",-12,.72)
	g.notify("Цепь разомкнута    /    +35 душ")
	hide()

func project():
	if not available():return null
	for s in sites:
		var p=g.hero.position
		if s.state==SPENT or p.distance_to(s.center)>4.5 or not g.city.clear(p,s.center):continue
		if s.state==READY:arm(s)
		return s.center
	return null

func arm(s):
	s.state=LIVE
	g.soundbank.sound("click",-10,1.3)
	if g.enemies.size()>=g.population_limit(g.lv):return
	for i in 12:
		var p=s.center+Vector3.FORWARD.rotated(Vector3.UP,TAU*i/12.)*6.4
		if p.distance_to(g.hero.position)<4.5 or not g.city.space.free_at(p,.48):continue
		if g.city.room_at(p)!="" or not g.city.clear(s.center,p):continue
		if g.enemies.any(func(e):return e.node.position.distance_to(p)<1.5):continue
		g.spawn(p,false,1)
		g.next_spawn=maxf(g.next_spawn,3.8)
		break

func inside(p,s):
	return p.y<.36 and Vector2(p.x-s.center.x,p.z-s.center.z).length()<=RADIUS

func discharge(s):
	finish(s)
	s.flash=.26
	s.ring.show()
	s.lamp.albedo_color=PAPER
	var caught=0
	for e in g.enemies.duplicate():
		if e.elite or e.big or e.flooded or e.hp<=0 or e.rise>.05:continue
		var p=e.node.position
		if not inside(p,s) or not g.city.clear(p,s.center):continue
		e.wind=0.
		e.warn.hide()
		e.stun=maxf(e.stun,2.)
		g.hurt(e,110.,false,s.center.direction_to(p))
		caught+=1
	if g.hero.position.distance_to(s.center)<12.:
		g.soundbank.sound("spark",-9,.65)
		g.signal_fx.pulse=maxf(.24,g.signal_fx.pulse)
	if inside(g.hero.position,s) and g.hit<=0.:g.suffer(18,s.center)
	if caught>0:
		wins+=1
		g.souls+=90
		if wins==2:
			g.replay.wait=maxf(0.,g.replay.wait-3.)
			g.notify("+90 душ    /    Контактор    •    Откат эха −3 с")
		else:
			g.notify("Засада ×%d    /    +90 душ%s"%[caught,"    •    Контактор 1/2" if wins==1 else ""])

func tick(dt):
	world.visible=available()
	focus=-1
	if world.visible:
		var p=g.hero.position
		for i in sites.size():
			var s=sites[i]
			if s.state==SPENT:
				if s.flash>0.:
					s.flash=maxf(0.,s.flash-dt)
					var f=s.flash/.26
					s.ring.scale=Vector3(1.15-.15*f,1.+.25*f,1.15-.15*f)
					s.ring.position.y=.23*f
					s.lamp.albedo_color=JADE.lerp(PAPER,f)
					s.ring.visible=s.flash>0.
				continue
			if s.state==READY and inside(p,s):arm(s)
			if s.state==LIVE and g.calls.freeze<=0.:
				if s.left>1. and s.left-dt<=1. and p.distance_to(s.center)<7.:
					g.soundbank.sound("click",-12,1.6)
				s.left=maxf(0.,s.left-dt)
				var wave=pow(.5+.5*cos(s.left*TAU*2.),3.)
				s.lamp.albedo_color=ORANGE.lerp(PAPER,wave)
				s.ring.position.y=wave*.07
				if s.left<=0.:
					discharge(s)
					continue
			if p.distance_to(s.center)<(7. if s.state==LIVE else 4.5) and g.city.clear(p,s.center):focus=i
	visible=focus>=0
	if visible:queue_redraw()

func _draw():
	if focus<0 or g.paused or g.map_view.visible or g.film.held or g.guidance.visible:return
	var s=sites[focus]
	if s.state==SPENT:return
	var live=s.state==LIVE
	var tint=ORANGE if live else GOLD
	var hint="Выйди за огни.  E у щитка   +35 душ"
	if live:
		hint="Выйди из круга или прыгни   /   %.1f с"%s.left if inside(g.hero.position,s) else "До разряда   /   %.1f с"%s.left
	elif g.replay.wait<=0. and g.replay.remaining<=0.:
		hint="4   Заманить в круг   +90     /     E у щитка   +35"
	ticket(self,415,159,450,58,GLASS,tint)
	text_at("РАЗРЯД    /    УРОН ВРАГАМ 110    •    ТЕБЕ 18",440,180,13,tint)
	draw_string(typeface(),Vector2(440,203),hint,HORIZONTAL_ALIGNMENT_LEFT,405,16,PAPER)
	if live:box(440,210,398*s.left/DELAY,3,tint)
