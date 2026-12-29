extends Node3D
const P=[Vector3(-2.66,.04,1.87),Vector3(-11,.06,-42.6),Vector3(11,.06,-42.6),Vector3(4.5,.04,22.95),Vector3(-11,.06,-24.6),Vector3(11,.06,-24.6)]
const INK=Color("181922")
const GOLD=Color("d4a967")
const RED=Color("f45743")
const MILK=Color("fff0cb")
const JADE=Color("73eed2")
const WORDS=["Поднять письмо","Взять красного журавля","Взять синего журавля","Открыть сундук Мио","Открыть медицинский кейс","Открыть ящик механика"]
var g
var flags=0
const CROSSING=Vector3(-4.82,.05,-.38)
var farewell=false
var last_bird
func near_flowers():
	return g.hero.position.distance_to(CROSSING)<1.86 and g.city.clear(g.hero.position+Vector3.UP*.94,CROSSING+Vector3.UP*.64)
var cases=[]
var birds=[]
var lids=[]
var note
var head
var body
var ttl=0.
var clock=0.
var st
func tri(a,b,c,col):
	st.set_color(col)
	for v in [a,b,c]:st.add_vertex(v)
func box(p,d,col,ang=0.):
	var r=Basis(Vector3.UP,ang)
	var vs=[]
	for i in 8:vs.append(p+r*(Vector3(i&1,(i>>1)&1,(i>>2)&1)-Vector3.ONE*.5)*d)
	for f in [[4,5,7,6,1.],[0,2,3,1,.75],[0,4,6,2,.61],[1,3,7,5,.82],[2,6,7,3,1.19],[0,1,5,4,.38]]:
		var c=Color(col.r*f[4],col.g*f[4],col.b*f[4])
		tri(vs[f[0]],vs[f[1]],vs[f[2]],c)
		tri(vs[f[0]],vs[f[2]],vs[f[3]],c)
func begin():
	st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
func bake(parent):
	var m=MeshInstance3D.new()
	m.mesh=st.commit()
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	m.material_override=mat
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(m)
	return m
func fold(parent,col):
	begin()
	var a=Vector3(0,.1,-.12)
	var b=Vector3(0,.08,.105)
	var k=Vector3(0,.19,.01)
	for s in [-1,1]:
		var shoulder=Vector3(s*.056,.056,0)
		var tip=Vector3(s*.291,.176,-.068)
		tri(a,b,shoulder,col.darkened(.38))
		tri(a,shoulder,tip,col.darkened(.22))
		tri(b,shoulder,tip,col)
		tri(a,b,k,col.lightened(.18))
		tri(shoulder,b,Vector3(0,.32,.151),col.lightened(.14))
		tri(shoulder,a,Vector3(0,.227,-.25),col)
	tri(Vector3(0,.32,.151),Vector3(0,.265,.121),Vector3(0,.249,.238),col.darkened(.21))
	return bake(parent)
func build(i):
	var n=Node3D.new()
	add_child(n)
	n.position=P[i]
	n.rotation.y=[.45,1.25,-1.25,PI,1.35,-1.35][i]
	cases.append(n)
	var leather=[Color("884633"),Color("753639"),Color("284658"),Color("833026"),Color("40726a"),Color("895536")][i]
	begin()
	box(Vector3(0,.028,0),Vector3(.88,.04,.5),INK)
	box(Vector3(0,.175,0),Vector3(.84,.29,.46),leather)
	box(Vector3(0,.32,0),Vector3(.856,.032,.48),INK)
	box(Vector3(0,.338,0),Vector3(.765,.01,.39),Color("39242a"))
	for s in [-1,1]:
		box(Vector3(s*.283,.188,0),Vector3(.061,.296,.481),INK)
		box(Vector3(s*.283,.29,.25),Vector3(.079,.081,.029),GOLD)
		box(Vector3(s*.283,.29,.268),Vector3(.037,.038,.012),INK)
		box(Vector3(s*.39,.068,0),Vector3(.081,.083,.486),GOLD.darkened(.28))
		box(Vector3(s*.087,.207,.257),Vector3(.025,.034,.059),GOLD)
	box(Vector3(0,.207,.293),Vector3(.19,.035,.038),INK)
	box(Vector3(0,.12,.233),Vector3(.128,.067,.01),MILK)
	for j in 5:box(Vector3(-.044+j*.017,.12,.242),Vector3(.006,.041,.01),INK)
	bake(n)
	begin()
	box(Vector3(0,.055,.23),Vector3(.854,.102,.473),leather)
	box(Vector3(0,.008,.23),Vector3(.863,.017,.478),GOLD)
	for s in [-1,1]:
		box(Vector3(s*.283,.059,.23),Vector3(.06,.117,.48),INK)
		box(Vector3(s*.283,.066,.476),Vector3(.075,.067,.023),GOLD)
		box(Vector3(s*.397,.082,.424),Vector3(.068,.063,.104),GOLD.darkened(.2))
	box(Vector3(.04,.115,.239),Vector3(.33,.012,.207),MILK,-.21)
	box(Vector3(.146,.124,.284),Vector3(.058,.008,.06),RED,-.21)
	var lid=bake(n)
	lid.position=Vector3(0,.334,-.23)
	lids.append(lid)
	var bird=fold(n,[MILK,RED,JADE,GOLD,JADE,GOLD][i])
	bird.position.y=.46
	bird.rotation.y=-.67
	birds.append(bird)
func setup(game):
	g=game
	for i in P.size():build(i)
	note=g.panel(g.hud,30,218,352,118,Color("0a141cea"))
	preload("res://ink34.gd").mount(note,9)
	head=g.label(note,"",16,6,16,GOLD)
	body=g.label(note,"",16,39,16,MILK)
	stations()
	last_bird=fold(self,GOLD)
	last_bird.position=CROSSING+Vector3.UP*.97
	last_bird.hide()
	for i in 9:
		var b=fold(self,[MILK,RED,JADE][i%3])
		b.hide()
		flock.append(b)
	note.hide()
func has(i):return (flags&(1<<i))!=0
func available(i):
	return not has(i) and (i==0 or i>=4 or has(0)) and (i!=3 or flags&6==6)
func nearby():
	for i in P.size():
		if has(i) or g.hero.position.distance_to(P[i])>2.12:continue
		if g.city.clear(g.hero.position+Vector3.UP*.85,P[i]+Vector3.UP*.68):return i
	return -1
func show_note(title,lines):
	head.text=title
	body.text=lines
	note.show()
func use(kind):
	if g.map_view.visible or g.film.held or g.linked or g.boss or g.paused or g.hp<=0 or g.won or g.start:return
	var relay=station_near()
	if kind=="relay" and relay>=0:
		connect_relay(relay)
		return
	if kind=="flowers" and near_flowers() and not farewell:
		ttl=6.
		if has(3):
			farewell=true
			last_bird.show()
			g.souls+=77
			g.energy=g.endurance()
			g.soundbank.sound("fork",-9,.83,CROSSING)
			show_note("ПОСЛЕДНИЙ ЖУРАВЛЬ    /    +77 душ","Под лентой проступают две строчки.\n«Мио, я видел огни твоей лодки».\nУзелок на память   •   +8 выносливости")
		else:
			show_note("ЗАПИСКА У СВЕТОФОРА","«Мио, привяжи золотую птицу здесь.\nТогда я пойму, что ты добралась».\nИщи письма в чемоданах с журавлями.")
		return
	var i=nearby()
	if i<0:return
	if not available(i) or (i>=4 and not g.flashlight):return
	flags|=1<<i
	ttl=7.
	g.soundbank.sound("fork",-8,1.05,P[i])
	match i:
		0:show_note("ПИСЬМО  /  Для старшего брата","«Я оставила двух журавлей. Одного там,\nгде мы пили кофе, второго в бюро.\nВстретимся у табличек в храме».   Мио")
		1,2:
			g.souls+=35
			show_note("ЖУРАВЛЬ    •    +35 душ",("«В аптеке выключили свет. Посвети\nфонарём между стеллажами».\n" if i==1 else "«В мастерской есть такой же ящик.\nИщи с фонарём у верстака».\n")+("Оба найдены. Иди к южному храму." if flags&6==6 else ("Осталось бюро станции." if i==1 else "Осталась кофейня.")))
		3:
			flight=5.
			g.souls+=120
			show_note("КРЫЛЬЯ МИО    •    +120 душ","«Я успела на лодку. Не жди меня здесь.\nЖиви за нас обоих».\n+6 ОЗ за врага. Вернись к светофору.")
		4:
			g.kits+=1
			show_note("ТАЙНИК  /  Дежурная смена","+1 аптечка\nНа дне записка. «Второй ящик\nотнесли через дорогу, в СТО».")
		5:
			g.souls+=80
			show_note("ТАЙНИК  /  Касса механика","+80 душ\nВ крышку вложен рецепт из аптеки.\nНа обороте нарисован фонарь.")
func tick(dt):
	if not note:return
	visible=not g.boss and not g.linked
	note.hide()
	gauge.hide()
	if not visible or g.start or g.paused or g.hp<=0 or g.map_view.visible or g.film.held:return
	clock+=dt
	if farewell:
		last_bird.visible=true
		last_bird.rotation.y=.72+.19*sin(clock*1.72)
		last_bird.position.y=1.02+.016*cos(clock*2.)
	if flight>0.:
		flight=maxf(0.,flight-dt)
		for j in flock.size():
			var b=flock[j]
			var u=5.-flight-.14*j
			b.visible=u>0. and u<3.6
			if not b.visible:continue
			var s=1. if j%2==0 else -1.
			b.position=P[3]+Vector3(s*u*(.52+.09*j)+.32*sin(u*3.),.55+u*1.23+.14*sin(6.*u),-.28*u+.27*sin(u*3.+j))
			b.rotation=Vector3(-.26,s*1.3+.38*sin(u*3.),.26*sin(9.*u+j))
			b.scale=Vector3.ONE*clampf(3.6-u,0.,1.)
	if Input.is_physical_key_pressed(KEY_F1) and ttl>0.:return
	ttl=maxf(0.,ttl-dt)
	for i in cases.size():
		cases[i].visible=i<4 or has(i) or (g.flashlight and g.hero.position.distance_to(P[i])<6.)
		if has(i):
			lids[i].rotation.x=move_toward(lids[i].rotation.x,-1.92,dt*4.)
			birds[i].position.y=minf(1.5,birds[i].position.y+dt*.94)
			birds[i].visible=birds[i].position.y<1.46
		else:
			birds[i].position.y=.48+.025*sin(clock*2.+i)
			birds[i].rotation.y=-.67+.12*sin(clock*1.6+i)
			birds[i].visible=available(i)
	if network(dt):
		ttl=0.
		return
	if ttl>0.:
		note.show()
		return
	if near_flowers() and not farewell:
		show_note("E    /    "+("Привязать золотого журавля" if has(3) else "Прочесть записку"),"Цветы у перехода    •    Письма Мио")
		return
	var i=nearby()
	if i<0:return
	if i>=4 and not g.flashlight:show_note("БЛИК В ТЕМНОТЕ","Что-то отражает свет у пола.\nT    Включить фонарик")
	elif not available(i):show_note("БУМАЖНЫЙ ЗАМОК","На крышке два углубления для птиц." if has(0) else "На бирке адрес перекрёстка.\nИщи белую птицу у старта.")
	else:show_note("E    /    "+WORDS[i],"Письма Мио    •    M  Карта" if i<4 else "Скрытый тайник")

const RELAYS=[Vector3(63.3,0,-45.42),Vector3(66.7,0,-36.87),Vector3(64.4,0,-24.92)]
var strings=[]
var flock=[]
var flight=0.
var lamps=[]
var gauge
var needle
var band
var locks=0
var cooldown=0.
var active=-1
var phase=0.
func stations():
	for i in 3:
		var n=Node3D.new()
		add_child(n)
		n.position=RELAYS[i]
		begin()
		box(Vector3(0,.84,0),Vector3(.68,1.58,.29),Color("38504e"))
		box(Vector3(0,1.68,0),Vector3(.81,.1,.49),INK)
		box(Vector3(0,1.65,.24),Vector3(.8,.046,.026),GOLD)
		box(Vector3(0,1.3,.16),Vector3(.55,.38,.07),INK)
		box(Vector3(0,1.33,.2),Vector3(.48,.22,.02),MILK)
		for j in 13:box(Vector3((j-6)*.035,1.39,.214),Vector3(.01,.052 if j%3 else .09,.012),INK)
		for s in [-1,1]:
			box(Vector3(.29*s,.86,.156),Vector3(.027,1.5,.034),Color("79837b"))
			box(Vector3(.18*s,.77,.186),Vector3(.108,.105,.061),INK)
			box(Vector3(.18*s,.77,.231),Vector3(.084,.083,.045),RED if s<0 else MILK)
		for j in 5:box(Vector3(0,.29+.053*j,.151),Vector3(.4,.026,.032),INK)
		for j in i+1:box(Vector3(.085*(j-.5*i),.974,.165),Vector3(.046,.124,.026),MILK)
		box(Vector3(0,1.16,.192),Vector3(.42,.055,.052),Color("9d5940"))
		bake(n)
		var bulbs=[]
		for j in 6:
			begin()
			var x=62.45+j*1.02
			for z in [RELAYS[i].z-.08,[-40.5,-32.,-21.][i]]:
				box(Vector3(x,1.08,z),Vector3(.68,.048,.095),JADE.darkened(.24))
				box(Vector3(x,1.13,z),Vector3(.112,.103,.119),MILK)
				box(Vector3(x,.049,z+.21*signf(RELAYS[i].z+1.-z)),Vector3(.29,.012,.059),JADE.darkened(.43))
			var light=bake(self)
			light.hide()
			bulbs.append(light)
		strings.append(bulbs)
		lamps.append(g.block(n,Vector3(0,1.755,0),Vector3(.28,.11,.21),GOLD))
	gauge=g.panel(note,18,87,322,13,Color("343645"))
	band=g.panel(gauge,0,0,67,13,JADE)
	needle=g.panel(gauge,0,-4,4,21,MILK)
	gauge.hide()
func station_near():
	for i in 3:
		if locks&(1<<i):continue
		if g.hero.position.distance_to(RELAYS[i])<2.22 and g.hero.position.z>RELAYS[i].z:return i
	return -1
func signal_at(i):
	return [.31,.69,.46][i]
func signal_ok(i):
	return absf(phase-signal_at(i))<=.114
func network(dt):
	cooldown=maxf(0.,cooldown-dt)
	var i=station_near()
	if i!=active:
		active=i
		phase=0.
	if i<0:return false
	if cooldown<=0.:phase=pingpong(clock*(.63+i*.13),1.)
	show_note("КАНАЛ   /   Реле %02d    •    %d из 3"%[i+1,locks_count()],"E    Замкни цепь в зелёной зоне" if cooldown<=0. else "Помехи. Дождись нового импульса.")
	gauge.show()
	needle.position.x=phase*318.
	band.position.x=(signal_at(i)-.114)*318.
	band.size.x=.228*318.+4.
	needle.color=RED if cooldown>0. else Color.WHITE
	return true
func locks_count():return (locks&1)+((locks>>1)&1)+((locks>>2)&1)
func connect_relay(i):
	if cooldown>0. or active!=i:return
	if not signal_ok(i):
		cooldown=.78
		g.soundbank.sound("click",-5,.73,RELAYS[i])
		return
	locks|=1<<i
	lamps[i].material_override=g.city.mat(JADE)
	for j in 6:
		var bulb=strings[i][j]
		var tw=create_tween()
		tw.tween_interval(.096*j)
		tw.tween_callback(bulb.show)
	g.souls+=25
	ttl=3.5
	gauge.hide()
	g.soundbank.sound("fork",-5,1.02+i*.16,RELAYS[i])
	if locks==7:
		g.field.flyover()
		show_note("РЕЗОНАНС    /    3 из 3","Над каналом прошёл самолёт!\n+25 душ   •   Удары по боссам снимают\nна 20% больше стойкости.")
	else:show_note("РЕЛЕ В СЕТИ    /    +25 душ","Подключено %d из 3.\nОстальные реле ищи на мостах.\nНаграда за цепь — пробой стойкости."%locks_count())

func draw_plan(m):
	if g.linked:return
	for i in 3:
		var p=m.pt(RELAYS[i])
		m.draw_rect(Rect2(p-Vector2(5,5),Vector2(10,10)),JADE if locks&(1<<i) else GOLD)
	m.draw_rect(Rect2(1022,213,240,126),Color("15222b"))
	m.draw_rect(Rect2(1022,213,240,4),JADE)
	m.label_at(Vector2(1142,242),"МОСТЫ   /   %d из 3"%locks_count(),JADE,16,226)
	m.label_at(Vector2(1142,275),"Реле на восточном канале",MILK,14,226)
	m.label_at(Vector2(1142,304),"Пробой +20% активен" if locks==7 else "E   Поймай импульс",GOLD,14,226)
	var lines=["Письмо у перекрёстка","Белый журавль рядом со стартом."]
	if has(0):lines=["Бумажные крылья   /   %d из 2"% (int(has(1))+int(has(2))),"Кофейня и бюро станции"]
	if flags&6==6:lines=["Верни птиц к храму","Ищи таблички на востоке двора."]
	if has(3):lines=["Крылья Мио   /   Выполнено","+6 ОЗ за каждого врага"]
	m.draw_rect(Rect2(18,213,243,210),Color("15222b"))
	m.draw_rect(Rect2(18,213,243,4),RED)
	for i in 4:
		if available(i):m.badge(m.pt(P[i]),"E",MILK)
	m.label_at(Vector2(140,242),"ПИСЬМА МИО",GOLD,16,232)
	m.label_at(Vector2(140,275),lines[0],MILK,14,230)
	m.label_at(Vector2(140,299),lines[1],MILK,13,232)
	m.label_at(Vector2(140,331),"E   Осмотреть у птицы",GOLD,14,230)
	m.label_at(Vector2(140,368),"Тайники   %d / 2   •   T  Фонарь"%(int(has(4))+int(has(5))),JADE,14,230)
	m.label_at(Vector2(140,393),("Аптека   " if has(1) and not has(4) else "")+("СТО" if has(2) and not has(5) else ""),MILK,13,230)
