extends "res://ink34.gd"
# Frequencies survive a death like the district's equipment, until hero selection.
const SITES=[Vector3(1.75,0.,.9),Vector3(-1.9,0.,-18.),Vector3(34.,0.,-26.)]
const NAMES=["Перекрёсток","Эстакада","Больница"]
const NEXT=["У эстакады ищи жёлтый приёмник.","У больницы ещё слышно мой голос.","Ты тоже слышишь поезд? Здесь нет рельсов."]
const CASH=[0,40,120,80]
const WIDTH=[.14,.11,.09]
const RATE=[.56,.74,.92]
var g
var units=[]
var lights=[]
var spent=[false,false,false]
var installed=false
var power=0
var station=-1
var playing=false
var stage=0
var phase=0.
var target=0.
var delay=0.
var ended=false
var message=""
var previous_mouse
var rng=RandomNumberGenerator.new()

func setup(game):
	g=game
	rng.randomize()
	size=Vector2(1280,720)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	process_mode=Node.PROCESS_MODE_ALWAYS
	z_index=12
	hide()
	for pos in SITES:
		var n=Node3D.new()
		g.add_child(n)
		n.position=pos
		units.append(n)
		n.hide()
		g.block(n,Vector3(0,.35,0),Vector3(.58,.7,.39),Color("32353a"))
		g.block(n,Vector3(0,.72,0),Vector3(.61,.04,.41),Color("ab7638"))
		g.block(n,Vector3(0,.91,0),Vector3(.55,.35,.29),Color("cd6937"))
		g.block(n,Vector3(-.2,1.34,0),Vector3(.021,.58,.021),MUTED,.21)
		g.block(n,Vector3(0,1.172,0),Vector3(.26,.021,.037),INK)
		for hand in [-.12,.12]:
			g.block(n,Vector3(hand,1.13,0),Vector3(.022,.095,.037),INK)
		g.block(n,Vector3(0,.06,0),Vector3(.63,.12,.43),INK)
		var lamp=StandardMaterial3D.new()
		lamp.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		lights.append(lamp)
		for side in [-1,1]:
			g.block(n,Vector3(0,.375,side*.198),Vector3(.52,.55,.013),Color("474a4a"))
			g.block(n,Vector3(-.127,.519,side*.211),Vector3(.18,.117,.012),Color("ccc398"),-.08)
			for j in 3:
				g.block(n,Vector3(0,.22+.04*j,side*.212),Vector3(.405,.02,.014),INK)
			for j in 5:
				g.block(n,Vector3(-.093,.80+.048*j,side*.15),Vector3(.257,.025,.02),INK)
			g.block(n,Vector3(.14,.865,.153*side),Vector3(.08,.08,.03),INK)
			g.block(n,Vector3(.14,.985,.155*side),Vector3(.163,.035,.02),GOLD).material_override=lamp
		g.block(n,Vector3(-.26,1.64,0),Vector3(.066,.066,.066),GOLD).material_override=lamp

func install():
	if installed or g.hosting or g.guest or g.linked:return
	installed=true
	for p in SITES:g.city.wall(p.x,p.z,.58,.39,1.08)

func available():
	return not (g.start or g.linked or g.hosting or g.guest or g.boss or g.paused or g.won or g.hp<=0 or g.mixer.visible or g.sheet.page or g.map_view.visible or g.stories.opened or g.film.held or g.guidance.visible or g.circuit.locked or get_tree().paused)

func nearby():
	if not available():return -1
	for i in SITES.size():
		if spent[i] or g.hero.position.distance_squared_to(SITES[i])>18.:continue
		var point=SITES[i]+Vector3.UP*1.22
		if g.city.bullet_limit(g.hero.position+Vector3.UP*1.22,point).distance_to(point)<.025:return i
	return -1

func begin():
	station=nearby()
	if station<0:return false
	stage=0
	playing=true
	ended=false
	previous_mouse=Input.mouse_mode
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	get_tree().paused=true
	g.queued_shot=false
	g.held_trigger=true
	tune()
	show()
	queue_redraw()
	return true

func tune():
	target=rng.randf_range(.27,.73)
	phase=0. if target>.5 else 1.
	delay=.32
	g.soundbank.sound("fork",-15,.82+stage*.22)

func needle():
	return pingpong(phase,1.)

func strike():
	if absf(needle()-target)>WIDTH[stage]:
		if stage==0:
			tune()
			return
		finish(0)
		return
	stage+=1
	if stage==3:finish(CASH[3])
	else:tune()

func finish(amount):
	ended=true
	delay=.33
	spent[station]=true
	lights[station].albedo_color=LINE
	g.souls+=amount
	if stage==3:
		power+=1
		message="+80 душ    /    За убийство −%.1f с отката умений"%(power*.5)
	elif amount>0:message="+%d душ    /    Запись продана"%amount
	else:message="Сигнал потерян. Награда сгорела."
	g.soundbank.sound("fork",-12,1.47 if amount else .6)

func close_panel():
	playing=false
	hide()
	get_tree().paused=false
	Input.mouse_mode=previous_mouse

func on_kill():
	if not power or g.linked:return
	g.turret=maxf(0.,g.turret-power*.5)
	g.emp=maxf(0.,g.emp-power*.5)
	g.surge=maxf(0.,g.surge-power*.5)

func _input(e):
	if not playing:return
	var key=e is InputEventKey and e.pressed and not e.echo
	var click=e is InputEventMouseButton and e.pressed
	if not key and not click:return
	if key and e.keycode==KEY_F8:return
	get_viewport().set_input_as_handled()
	var cash=(key and e.keycode==KEY_ESCAPE) or (click and e.button_index==MOUSE_BUTTON_RIGHT)
	var press=(key and e.keycode in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]) or (click and e.button_index==MOUSE_BUTTON_LEFT)
	if ended:
		if cash or (press and delay<=0.):close_panel()
	elif cash:
		if stage:finish(CASH[stage])
		else:close_panel()
	elif press and delay<=0.:strike()
	queue_redraw()

func _process(dt):
	if playing:
		delay=maxf(0.,delay-dt)
		if not ended and delay<=0.:phase+=dt*RATE[stage]
		queue_redraw()
		return
	var world=installed and not (g.start or g.linked or g.hosting or g.guest or g.boss)
	for i in units.size():
		units[i].visible=world
		if world and not spent[i]:lights[i].albedo_color=GOLD*(1.+.45*sin(g.clock*5.))
	station=nearby()
	visible=station>=0
	if visible:queue_redraw()

func _draw():
	if not visible or station<0:return
	if not playing:
		cut(456,535,368,39,GLASS)
		box(456,535,3,39,GOLD)
		text_at("ENTER    /    Настроить приёмник",477,561,18,GOLD)
		return
	box(0,0,1280,720,Color("03080dda"))
	cut(231,140,818,443,Color("101c23"),28)
	box(231,140,818,3,GOLD)
	stamp(281,191,.92,GOLD,INK)
	text_at("03:17   /   ПИРАТСКИЙ ЭФИР     •     "+NAMES[station].to_upper(),318,196,16,GOLD)
	stripe(927,183,12,GOLD)
	text_at("Мёртвая частота" if not ended else ("Связь установлена" if stage==3 else "Конец передачи"),273,252,38,PAPER,true)
	for j in 3:
		box(832+58*j,230,49,13,JADE if stage>j else LINE)
	box(273,278,732,151,Color("071218"))
	if not ended:
		var edge=302+676*target
		var radius=676*WIDTH[stage]
		box(edge-radius,285,2*radius,137,Color("17413e"))
		for k in [-1,1]:box(edge+k*radius,285,2,137,JADE)
	for j in 61:
		var x=302+676.*j/60.
		var h=15 if j%5==0 else 6
		box(x,292,1,h,MUTED)
		if j%10==0:text_at(str(86+j/5),x-8,414,13,MUTED)
	var wave=PackedVector2Array()
	for i in 339:
		var u=i/338.
		var amp=5.+29.*exp(-pow((u-target)*11.,2.))
		wave.append(Vector2(302+i*2,353+amp*(sin(i*.67+phase*12.)+.32*sin(i*1.77))))
	path(wave,JADE if not ended or stage==3 else LINE,1.7)
	if not ended:
		var x=302+needle()*676
		box(x-5,282,10,143,Color("ffc06532"))
		box(x-1,282,3,143,GOLD)
		box(x-7,282,15,7,GOLD)
		text_at("Поймай стрелку в зелёной зоне" if not stage else "Промах сожжёт выигрыш. Рискнёшь ещё раз?",273,467,21,PAPER)
		text_at("Три попадания   /   +80 душ и −0,5 с отката умений за убийство.",273,496,17,MUTED)
		text_at("Пробел  /  ЛКМ     Поймать",273,548,18,JADE)
		text_at("Esc    "+("Забрать %d душ"%CASH[stage] if stage else "Отойти"),748,548,18,GOLD)
	else:
		text_at(message,273,469,22,JADE if stage==3 else GOLD)
		text_at("«"+NEXT[station]+"»",273,502,19,MUTED)
		text_at("Enter     Вернуться на улицу",273,548,18,PAPER)
