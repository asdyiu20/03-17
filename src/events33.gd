extends Node3D
const SPOTS=[Vector3(0,0,-16),Vector3(17,0,-37),Vector3(-17,0,-16),Vector3(36,0,-39),Vector3(-34,0,-34),Vector3(53,0,-43),Vector3(0,0,19)]
const NAMES=["Последняя частота","Холодовая цепь","Человек на дороге","Резервная линия","Эстафета"]
const GREEN=Color("89edd1")
const GOLD=Color("f7bb71")
const DARK=Color("232e36")
var g
var list=[]
var selected=-1
var compass
var needle
var reading
func mark(i):
	if i<0 or i>=list.size() or list[i].done:return
	selected=-1 if selected==i else i
	g.map_view.jobs.tracked=-1
	g.soundbank.sound("click",-16,1.15)
	g.map_view.queue_redraw()
func guide():
	compass.hide()
	if not active():return
	if selected<0:
		var jobs=g.map_view.jobs
		var waypoint=jobs.target(g)
		if waypoint!=null:
			var offset=(waypoint-g.hero.position).rotated(Vector3.UP,-g.yaw)
			if offset.length()>2.35:
				needle.rotation=atan2(offset.x,-offset.z)
				reading.text=jobs.NAMES[jobs.tracked]+"    /    %d м"%ceili(offset.length())
				compass.show()
		return
	var item=list[selected]
	if item.done:
		selected=-1
		return
	var diff=(point(item)-g.hero.position).rotated(Vector3.UP,-g.yaw)
	if diff.length()<3.:return
	needle.rotation=atan2(diff.x,-diff.z)
	reading.text=("%02d    "%(selected+1))+(NAMES[item.kind] if item.seen else "Сигнал")+"    /    %d м"%ceili(diff.length())
	compass.show()
var info
var urgent=false
var hint_id=""
var heading
var prompt
var progress
var rng=RandomNumberGenerator.new()
var clock=0.
func setup(game):
	g=game
	compass=g.panel(g.hud,1000,30,248,41,Color("0c151dee"))
	g.panel(compass,0,0,3,41,GOLD)
	reading=g.label(compass,"",49,10,15,GOLD)
	needle=Polygon2D.new()
	needle.polygon=PackedVector2Array([Vector2(0,-12),Vector2(8,9),Vector2(0,5),Vector2(-8,9)])
	needle.color=GOLD
	compass.add_child(needle)
	needle.position=Vector2(24,21)
	compass.hide()
	rng.randomize()
	info=g.panel(g.hud,924,85,320,85,Color(.028,.052,.065,.91))
	heading=g.label(info,"",15,10,17,GOLD)
	prompt=g.label(info,"",15,40,15)
	progress=g.panel(info,0,82,320,3,GREEN)
	info.hide()
func active():
	return not (g.start or g.paused or g.linked or g.won or g.boss or g.hp<=0 or g.map_view.visible or g.film.held or g.stories.opened or g.sheet.page or g.mixer.visible)
func roll():
	selected=-1
	compass.hide()
	for item in list:item.root.queue_free()
	list.clear()
	info.hide()
	var spots=SPOTS.duplicate()
	var types=[0,1,2,3]
	spots.erase(SPOTS[0])
	for i in 3:
		var p=SPOTS[0] if i==0 else spots.pop_at(rng.randi_range(0,spots.size()-1))
		var k=4 if i==0 else types.pop_at(rng.randi_range(0,types.size()-1))
		var obj=Node3D.new()
		add_child(obj)
		obj.position=p
		var item={"root":obj,"kind":k,"done":false,"seen":false,"started":false,"left":35.,"value":0.,"actor":null,"escape":-1.}
		list.append(item)
		if k==2:
			var a=preload("res://survivor.gd").new()
			obj.add_child(a)
			a.build(false,1,false,false,true)
			item.actor=a
			a.visibility_range_end=32.
			g.block(obj,Vector3(.65,.39,-2.14),Vector3(.7,.78,.72),DARK)
			g.block(obj,Vector3(.65,.69,-2.14),Vector3(.72,.12,.74),GOLD)
		else:
			var tint=[Color("506954"),Color("aa4031"),DARK,Color("c68a3a"),Color("257b70")][k]
			g.block(obj,Vector3(0,.27,0),Vector3(.77,.51,.51),tint)
			for s in [-1,1]:
				g.block(obj,Vector3(s*.31,.28,0),Vector3(.061,.55,.54),DARK)
				g.block(obj,Vector3(0,.28,s*.261),Vector3(.45,.22,.02),DARK)
				for j in 4:g.block(obj,Vector3(-.14+j*.09,.3,s*.28),Vector3(.045,.091,.02),GREEN if k==0 else GOLD)
			if k==1:
				for size in [Vector3(.33,.04,.087),Vector3(.087,.04,.34)]:g.block(obj,Vector3(0,.543,0),size,Color.WHITE)
			else:
				g.block(obj,Vector3(-.23,.99,0),Vector3(.025,.96,.025),DARK)
				g.block(obj,Vector3(-.23,1.48,0),Vector3(.07,.08,.07),GOLD)
		var pin=Label3D.new()
		obj.add_child(pin)
		item.pin=pin
		pin.text="▶   ЭСТАФЕТА" if k==4 else "◇"
		pin.position.y=1.89
		pin.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		pin.font_size=42
		pin.pixel_size=.005
		pin.outline_size=9
		pin.visibility_range_end=24. if k==4 else 16.
		if k==4:
			item.gate=Node3D.new()
			obj.add_child(item.gate)
			item.gate.hide()
			item.route=[]
			item.index=0
			for side in [-1,1]:
				for j in 4:
					g.block(item.gate,Vector3(side*1.35,.24+j*.45,0),Vector3(.095,.36,.1),Color(1.05,2.,1.62))
				g.block(item.gate,Vector3(side*1.11,1.92,0),Vector3(.61,.12,.1),GREEN)
			for j in 9:g.block(item.gate,Vector3(-1.16+j*.29,.05,0),Vector3(.18,.05,.22),GREEN)
			var signpost=Label3D.new()
			item.gate.add_child(signpost)
			item.signpost=signpost
			signpost.position.y=2.2
			signpost.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			signpost.font_size=42
			signpost.pixel_size=.01
			signpost.modulate=GREEN
			signpost.outline_size=10

func start_race(item):
	item.route.clear()
	var last=item.root.position
	var side=1 if rng.randi_range(0,1) else -1
	for z in [-23.,-31.,-39.,-47.,-55.]:
		var best=Vector3(0,0,z)
		for x in [side*2.,side*1.25,0.,-side*1.25,-side*2.]:
			var q=Vector3(x,0,z)
			if not g.city.space.free_at(q,.45):continue
			if g.city.limit(last,q,.29).distance_to(q)>.04:continue
			best=q
			break
		item.route.append(best)
		last=best
		side=-side
	item.index=0
	item.started=true
	item.left=15.
	for part in item.root.get_children():
		if part!=item.gate:part.hide()
	item.gate.show()
	selected=list.find(item)
	g.energy=g.endurance()
	move_gate(item)

func move_gate(item):
	item.gate.global_position=item.route[item.index]
	item.signpost.text="%02d / 05"%(item.index+1)
	g.soundbank.sound("fork",-9,.83+.14*item.index)

func race(item,dt):
	item.left-=dt
	if item.left<=0.:
		item.started=false
		item.gate.hide()
		for part in item.root.get_children():
			if part!=item.gate:part.show()
		g.notify("Время вышло   /   Вернись к старту для повторной попытки")
		return
	var diff=g.hero.position-item.gate.global_position
	if absf(diff.z)>.94 or absf(diff.x)>1.42 or absf(diff.y)>1.85:return
	item.index+=1
	g.energy=minf(g.endurance(),g.energy+12.)
	if item.index==5:
		item.gate.hide()
		item.started=false
		var prize=110 if item.left>=3.9999 else 80
		finish(item,prize,0)
		g.notify("Финиш   /   %.1f с     •     +%d душ"%[15.-item.left,prize])
		return
	move_gate(item)
func danger(p):
	for e in g.enemies:
		if e.hp>0 and e.node.position.distance_to(p)<7. and g.city.clear(p,e.node.position):return true
	return false
func alert(item):
	if g.enemies.size()>=g.population_limit(g.lv):return
	var p=item.root.position
	var dir=1 if g.hero.position.z<p.z else -1
	var q=p+Vector3.BACK*dir*5.
	if p.x==53. and dir==1:q=p+Vector3.RIGHT*5.
	item.escape=-float(dir) if p.x!=53. else -1.
	if q.distance_to(g.hero.position)>4. and g.city.clear(p,q):g.spawn(q,false,0)
func point(item):
	if item.kind==4 and item.started:return item.gate.global_position
	return item.root.position+(item.actor.position if item.actor else Vector3.ZERO)
func action_for(item):
	match item.kind:
		0:return "" if item.started else "Передать координаты"
		1:return "Забрать аптечку"
		2:return "" if danger(point(item)) else "Помочь уйти с улицы"
		3:
			if not item.started:return "Снять блокировку   /   Шум"
			if item.value>=3. and not danger(point(item)):return "Запустить генератор   /   +35 ОЗ"
		4:return "" if item.started else "Старт   /   5 ворот за 15 с"
	return ""

func interact(i):
	if not active():return
	var item=list[i]
	match item.kind:
		4:start_race(item)
		0,3:
			if not item.started:
				item.started=true
				alert(item)
			elif item.kind==3:finish(item,60,0)
		1:finish(item,25,1)
		2:finish(item,55,1)

func finish(item,amount,kits):
	if item.done:return
	item.done=true
	g.radio.signals+=1
	item.pin.hide()
	if item.kind==1 or item.kind==4:item.root.hide()
	if item.kind in [0,3]:
		g.block(item.root,Vector3(-.23,1.48,0),Vector3(.1,.14,.1),GREEN)
	if item.kind==3:
		g.hp=minf(g.maxhp,g.hp+35.)
		var light=OmniLight3D.new()
		item.root.add_child(light)
		light.position.y=1.5
		light.light_color=GREEN
		light.light_energy=1.6
		light.omni_range=5.
	g.souls+=amount
	g.kits+=kits
	g.soundbank.sound("click",-12,1.12)
	g.notify(NAMES[item.kind]+"   /   +%d душ"%amount+("   •   аптечка" if kits else ("   •   лечение +35" if item.kind==3 else "")))
func tick(dt):
	urgent=false
	hint_id=""
	clock+=dt
	var closest=16.
	for item in list:
		if item.done:
			if item.actor and item.actor.visible:
				var a=item.actor
				var walk=absf(a.position.z)<6.7
				if walk:
					a.position.z+=dt*1.6*item.escape
					a.rotation.y=rotate_toward(a.rotation.y,PI if item.escape<0 else 0.,dt*6.)
				a.tick(dt,0.,false,walk)
				if point(item).distance_to(g.hero.position)>20.:a.hide()
			continue
		if item.kind==4 and item.started:
			race(item,dt)
			if item.done:continue
		var p=point(item)
		var d=g.hero.position.distance_to(p)
		if not item.seen and d<14. and g.city.clear(g.hero.position,p):
			item.seen=true
			if item.kind==2:alert(item)
			g.soundbank.sound("click",-15,1.4)
		if not item.seen:continue
		var nearby=d<=2.25 and g.city.clear(g.hero.position,p)
		var text="Подойди ближе"
		var fraction=1.
		match item.kind:
			4:
				if item.started:
					fraction=item.left/15.
					text="Ворота %d/5   •   %.1f с   •   %d душ"%[item.index+1,item.left,110 if item.left>=4. else 80]
					d=0.
				else:text="E   Старт    /    5 ворот за 15 с" if nearby else "К старту   •   до 110 душ"
			0:
				if item.started:
					var contact=d<4. and g.city.clear(g.hero.position,p)
					item.value=clampf(item.value+dt*(1. if contact else -.5),0.,6.)
					fraction=item.value/6.
					text="Держись у рации   •   %d%%"%int(fraction*100) if contact else "Вернись к рации   /   радиус 4 м"
					if item.value>=6.:finish(item,70,0)
				elif nearby:text="E    Передать координаты"
			1:
				item.left-=dt
				fraction=item.left/35.
				text=("E    Забрать аптечку" if nearby else "Забери лекарства")+"   •   %d с"%ceili(item.left)
				if item.left<=0.:
					item.failed=true
					item.done=true
					item.root.hide()
					if d<16.:g.notify("Лекарства испортились")
			2:
				var a=item.actor
				var threat=danger(p)
				var moving=threat and a.position.z> -2.13
				if moving:
					a.position.z=maxf(-2.14,a.position.z-dt*2.7)
					a.rotation.y=PI
				else:
					var v=g.hero.position-p
					a.rotation.y=rotate_toward(a.rotation.y,atan2(v.x,v.z),dt*4.)
				a.tick(dt*1.35,0.,false,moving)
				if not moving:a.mat.set_shader_parameter("pose",Vector4(0.,6.,6.4,.95))
				item.pin.position=a.position+Vector3.UP*1.73
				text="Отгони нападающих" if threat else ("E    Помочь уйти с улицы" if nearby else "Подойди к раненому")
			3:
				if item.started:
					item.value+=dt
					fraction=minf(1.,item.value/3.)
					text="Защити генератор" if danger(p) else ("Прогрев генератора" if fraction<1. else ("E    Запустить   /   +35 ОЗ" if nearby else "Вернись к генератору"))
				elif nearby:text="E    Снять блокировку   •   шум"
		item.pin.modulate=GOLD.lerp(GREEN,.5+.5*sin(clock*4.))
		if d>=closest or item.done:continue
		closest=d
		info.show()
		urgent=(item.kind==4 and item.started) or item.kind==1 or (item.kind==0 and item.started) or (item.kind==3 and item.started and (item.value<3. or danger(p)))
		hint_id=str(item.kind)+str(item.started)+str(nearby)+str(urgent)
		heading.text="Эстафета    /    Shift   Бег" if item.kind==4 and item.started else NAMES[item.kind]+"    /    %d м"%ceili(d)
		prompt.text=text
		progress.size.x=320.*fraction
	guide()
