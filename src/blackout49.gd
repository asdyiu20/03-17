extends "res://ink34.gd"
# One cell, two terminals. All timings advance on the city's simulation clock.
const SOURCE=Vector3(-1.6,0,-6)
const SITES=[Vector3(36,0,-22),Vector3(-36,0,-25)]
const NAMES=["Больница","Диспетчерская"]
const COLORS=[JADE,GOLD]
const HOLD=5.
const CAPACITY=38.
var g
var world=Node3D.new()
var cell=Node3D.new()
var wave=Node3D.new()
var surge=Node3D.new()
const PULSES=[[2.65],[1.8,4.2]]
var passed=0
var result_time=0.
var avoided=false
var rings=[]
var lamps=[]
var active=false
var choice=0
var reward=-1
var charge=0.
var plugged=0.
var retry=0.
var flash_time=0.
var delay=0.
var jammed=false
var rescued=false
var time=0.
var hint=false
var outcome=""
var linger=0.

func setup(game):
	g=game
	size=Vector2(1280,720)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	z_index=3
	g.add_child(world)
	world.add_child(cell)
	world.add_child(wave)
	world.add_child(surge)
	surge.hide()
	var red=StandardMaterial3D.new()
	red.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	red.albedo_color=ORANGE
	for j in 28:
		var a=TAU*j/28.
		var arc=g.block(surge,Vector3(sin(a),.16,cos(a)),Vector3(.20,.15,.035),ORANGE)
		arc.rotation.y=a
		arc.material_override=red
	world.hide()
	hide()
	var dark=Color("202b31")
	for side in [-1,1]:
		g.block(cell,Vector3(.191*side,0,0),Vector3(.045,.32,.25),dark)
		g.block(cell,Vector3(.104*side,.17,0),Vector3(.024,.12,.04),dark)
		g.block(cell,Vector3(0,0,.123*side),Vector3(.29,.17,.014),dark)
		for j in 4:g.block(cell,Vector3(-.105+.07*j,0,.135*side),Vector3(.046,.108,.014),JADE)
	g.block(cell,Vector3(0,.224,0),Vector3(.23,.028,.052),dark)
	g.block(cell,Vector3.ZERO,Vector3(.36,.28,.234),GOLD)
	for i in 2:
		var ring=Node3D.new()
		world.add_child(ring)
		ring.position=SITES[i]
		rings.append(ring)
		var lamp=StandardMaterial3D.new()
		lamp.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		lamps.append(lamp)
		for j in 28:
			var a=TAU*j/28.
			var bit=g.block(ring,Vector3(sin(a)*2.65,.048,cos(a)*2.65),Vector3(.43,.025,.084),COLORS[i])
			bit.rotation.y=a
			bit.material_override=lamp
		for j in [-1,1]:
			var bar=g.block(ring,Vector3(0,.067,0),Vector3(1.02,.024,.17),COLORS[i])
			bar.rotation.y=j*(PI*.25 if i==0 else .44)+PI*.25
			bar.material_override=lamp
		# The two receiving stations have different silhouettes even in the rain.
		var unit=Node3D.new()
		ring.add_child(unit)
		unit.position=Vector3(0,0,-2.62)
		g.block(unit,Vector3(0,.63,0),Vector3(.17,1.26,.19),dark)
		g.block(unit,Vector3(0,.12,0),Vector3(.7,.24,.52),dark)
		g.block(unit,Vector3(0,1.37,0),Vector3(.8,.76,.35),Color("465257"))
		g.block(unit,Vector3(0,1.38,0),Vector3(.72,.67,.39),dark)
		for j in [-1,1]:
			var mark=g.block(unit,Vector3(.136*i*j,1.4,0),Vector3(.47,.1,.414),COLORS[i])
			mark.rotation.z=PI*.25*(j+1) if i==0 else PI*.33
			mark.material_override=lamp
		ring.hide()
	for j in 32:
		var a=TAU*j/32.
		var bit=g.block(wave,Vector3(sin(a),.25,cos(a)),Vector3(.17,.08,.019),JADE)
		bit.rotation.y=a
	wave.hide()

func clear_loop():
	active=false
	reward=-1
	rescued=false
	charge=0.
	plugged=0.
	retry=0.
	flash_time=0.
	delay=0.
	linger=0.
	hint=false
	jammed=false
	world.hide()
	surge.hide()
	hide()

func solo():
	return g and not (g.linked or g.hosting or g.guest or g.start or g.won or g.hp<=0.)

func can_pick():
	return solo() and not g.boss and not g.intercept.active and not active and reward<0 and retry<=0. and g.hero.position.distance_to(SOURCE)<3.15 and g.city.clear(g.hero.position+Vector3.UP,SOURCE+Vector3.UP)

func key(k):
	if not solo() or g.boss or g.paused or g.get_tree().paused or g.map_view.visible or g.film.held or g.circuit.locked or g.guidance.visible:return false
	if k in [KEY_1,KEY_2] and (can_pick() or active):
		var route=int(k==KEY_2)
		if active and route==choice:return true
		if not active:
			linger=0.
			charge=CAPACITY
			active=true
			g.next_spawn=minf(g.next_spawn,.6)
		choice=route
		passed=0
		result_time=0.
		plugged=0.
		jammed=false
		g.soundbank.sound("fork",-13,1.1)
		return true
	if k!=KEY_P or not active or delay>0.:return false
	if charge<=6.:
		g.notify("Недостаточно заряда для разряда")
		return true
	charge-=6.
	delay=2.5
	flash_time=.42
	wave.position=g.hero.position
	wave.scale=Vector3(.001,1.,.001)
	g.soundbank.sound("fork",-11,.66)
	for e in g.enemies:
		if e.elite or e.flooded or e.big or e.hp<=0.:continue
		if e.node.position.distance_to(g.hero.position)>6.:continue
		if not g.city.clear(g.hero.position+Vector3.UP,e.node.position+Vector3.UP):continue
		e.stun=maxf(e.stun,2.4)
		e.wind=0.
		e.warn.hide()
	return true

func victim(e):
	if active and not e.big and not e.elite and not e.flooded:
		charge=minf(CAPACITY,charge+4.)

func damaged():
	if not solo():return
	if active:charge=maxf(0.,charge-3.)
	if g.boss and reward==0 and not rescued and g.hp<=g.maxhp*.35:
		rescued=true
		g.hp=minf(g.maxhp,g.hp+ceil(g.maxhp*.4))
		g.grace=maxf(g.grace,2.)
		g.notify("Больница на связи   /   +40% ОЗ")
		g.soundbank.sound("fork",-12,1.37)

func finish(success):
	active=false
	linger=5.
	flash_time=0.
	wave.hide()
	if not success:
		retry=9.
		outcome="Заряд иссяк. Через 9 с забери батарею у перехода."
		g.soundbank.sound("fork",-13,.54)
		return
	reward=choice
	g.souls+=90
	if choice==0:
		g.kits+=2
		outcome="«Палата снова дышит».  +90 душ   /   +2 перевязки"
	else:
		outcome="«Стрелки переведены».  +90 душ   /   Пробой в депо ×1,5"
	g.soundbank.sound("fork",-12,1.45)

func update_world():
	var playing=solo() and not g.boss
	world.visible=playing
	if not playing:return
	cell.visible=reward<0 and retry<=0.
	cell.position=(g.hero.position+Vector3(.37,1.13,-.34).rotated(Vector3.UP,g.hero.rotation.y) if active else SOURCE+Vector3.UP*.87)+Vector3.UP*.06*sin(time*3.)
	cell.rotation.y=time*1.3
	wave.visible=flash_time>0.
	if wave.visible:
		var r=6.*(1.-flash_time/.42)
		wave.scale=Vector3(r,1.,r)
	for i in 2:
		rings[i].visible=(active and i==choice) or reward==i
		lamps[i].albedo_color=COLORS[i]*(.6 if reward==i else .91+.35*sin(time*5.))

func gap():
	if passed>=PULSES[choice].size():return INF
	return PULSES[choice][passed]-plugged

func in_circle():
	var v=g.hero.position-SITES[choice]
	return v.y<1.8 and Vector2(v.x,v.z).length()<2.65

func conduction(dt):
	# A surge advances with the feed. A contested circle freezes the countdown too.
	var before=gap()
	plugged+=dt
	if before>1.2 and gap()<=1.2:g.soundbank.sound("seal",-16,1.18)
	if gap()>0.:return
	passed+=1
	avoided=g.hero.position.y>.36
	result_time=.78
	charge=clampf(charge+(2. if avoided else -5.),0.,CAPACITY)
	g.soundbank.sound("fork" if avoided else "spark",-12,1.4 if avoided else .78)

func tick(dt):
	if not solo() or g.boss:
		world.hide()
		hide()
		return
	time+=dt
	linger=maxf(0.,linger-dt)
	delay=maxf(0.,delay-dt)
	retry=maxf(0.,retry-dt)
	flash_time=maxf(0.,flash_time-dt)
	if active:
		charge=maxf(0.,charge-dt)
		var pos=SITES[choice]
		var inside=in_circle()
		result_time=maxf(0.,result_time-dt)
		jammed=false
		if inside:
			for e in g.enemies:
				if e.hp>0 and e.stun<=0. and e.rise<=0. and e.node.position.distance_to(pos)<3.:
					jammed=true
					break
		if inside and not jammed and charge>0.:conduction(dt)
		elif not inside:plugged=maxf(0.,plugged-dt*.8)
		if charge<=0.:finish(false)
		elif plugged>=HOLD:finish(true)
	surge.visible=active and gap()<=1.2
	if surge.visible:
		surge.position=SITES[choice]
		var radius=.12+2.52*gap()/1.2
		surge.scale=Vector3(radius,1.,radius)
	update_world()
	hint=can_pick()
	visible=active or hint or linger>0.
	if visible:queue_redraw()

func entry():
	if reward>=0:return [bonus(),null,true]
	if active:return ["Удержи круг 5 с. Пробел — прыжок. P — разряд.",SITES[choice],false]
	if g.intercept.active:return ["Сначала заверши «Перехват».",null,false]
	if retry>0.:return ["Идёт зарядка. Осталось %d с."%ceili(retry),SOURCE,false]
	return ["У батареи выбери 1 — больница или 2 — пути.",SOURCE,false]

func bonus():
	if reward==0:return "Больница   /   "+("Сигнал использован" if rescued else "Экстренное лечение в депо")
	if reward==1:return "Диспетчерская   /   Пробой защиты в депо ×1,5"
	return ""

func _draw():
	if not solo() or g.boss or g.map_view.visible or g.paused or g.film.held or g.guidance.visible:return
	if linger>0.:
		cut(365,24,550,48,GLASS,15)
		text_at(outcome,383,54,16,GOLD if reward<0 else JADE)
	elif hint:
		cut(353,24,574,85,GLASS,18)
		glyph(1,380,51,GOLD)
		text_at("ОДИН АККУМУЛЯТОР    /    Куда подать ток?",405,57,18)
		text_at("1   Больница   •   1 волна   /   ОЗ",377,88,16,JADE)
		text_at("2   Пути   •   2 волны   /   Пробой",642,88,16,GOLD)
	elif active:
		var to=SITES[choice]-g.hero.position
		var col=ORANGE if charge<10. or jammed else COLORS[choice]
		var caption=NAMES[choice]+"    /    %d м"%ceili(to.length())
		if in_circle():caption="Враг в круге!" if jammed else "Питание   %d%%"%int(20.*plugged)
		cut(420,21,440,79,GLASS,16)
		text_at(caption,440,48,18,col)
		draw_string(typeface(true),Vector2(725,49),"%d с"%ceili(charge),HORIZONTAL_ALIGNMENT_RIGHT,108,22,col)
		box(440,59,393,3,LINE)
		box(440,59,393*(plugged/HOLD if in_circle() else charge/CAPACITY),3,col)
		var tip="P   Разряд −6 с    /    Победа +4 с    /    Ранение −3 с" if delay<=0. else "Разряд через %.1f с"%delay
		if in_circle():
			if jammed:tip="Вытесни врага или оглуши разрядом   /   P" if delay<=0. else "Освободи круг   /   Разряд через %.1f с"%delay
			elif gap()<=1.2:tip="ПРОБЕЛ    /    Перепрыгни волну через %.1f с"%gap()
			elif result_time>0.:tip="Чистый прыжок   +2 с" if avoided else "Замыкание   −5 с"
			elif gap()<INF:tip="Перепрыгни красное кольцо у центра"
			else:tip="Оставайся в круге до конца подключения"
		text_at(tip,440,85,14,ORANGE if in_circle() and gap()<=1.2 and not jammed else MUTED)
		if not in_circle():
			var local=to.rotated(Vector3.UP,-g.yaw)
			var dir=Vector2(local.x,local.z).normalized()
			var pt=Vector2(640,360)+dir*165.
			var side=dir.orthogonal()
			path([pt-dir*12.+side*9.,pt,pt-dir*12.-side*9.],INK,7)
			path([pt-dir*12.+side*9.,pt,pt-dir*12.-side*9.],col,3)
