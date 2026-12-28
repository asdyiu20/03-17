extends Node
const STOPS=[Vector3(-56,0,-45),Vector3(-66,0,23),Vector3(-81,0,11)]
const CENTER=Vector3(-66,0,-12)
const GOLD=Color("ffb64f")
const TEAL=Color("79f6dc")
const RED=Color("ff5948")
var g
var flags=0
var bulbs=[]
var signs=[]
var prompt
var card
var caption
var notes
var clock=0.
var claim=false
var stripe
var strip_start=Vector3.ZERO
var strip_stop=Vector3.ZERO
var dash_timer=0.
var charge_cd=2.
var sprint=0.
var last_power=-1
var locked=false
func setup(game):
	g=game
	prompt=g.label(g.hud,"",0,479,19,GOLD,1280)
	card=g.panel(g.hud,32,237,416,158,Color(.025,.034,.045,.96))
	g.panel(card,0,0,4,158,GOLD)
	caption=g.label(card,"",21,13,16,GOLD)
	notes=g.label(card,"",21,48,17)
	card.hide()
	for i in 3:
		var p=STOPS[i]
		var light=g.block(g.city,p+Vector3.UP*2.65,Vector3(1.41,.2,.39),GOLD)
		light.material_override=light.material_override.duplicate()
		bulbs.append(light)
		var label=Label3D.new()
		label.font_size=42;label.pixel_size=.007;label.outline_size=9
		label.position=p+Vector3.UP*3.23
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		g.city.add_child(label)
		signs.append(label)
	stripe=Node3D.new()
	g.add_child(stripe)
	for side in [-1,1]:
		g.block(stripe,Vector3(.99*side,.052,-.5),Vector3(.06,.029,1.),RED)
		for j in 9:
			g.block(stripe,Vector3(.24*side,.057,-.054-j*.108),Vector3(.39,.021,.022),GOLD).rotation.y=-side*.052
	reset()

func reset():
	flags=0;charge_cd=2.;dash_timer=0.;sprint=0.;last_power=-1
	locked=false;clock=0.;claim=false
	if card:
		card.hide();prompt.text="";stripe.hide()
		for sign in signs:sign.hide()

func complete():
	return flags&4!=0 and g.kills>=6

func direction_to(point):
	var offset=(point-g.hero.position).rotated(Vector3.UP,-g.yaw)
	return ["↑","↗","→","↘","↓","↙","←","↖"][posmod(roundi(atan2(offset.x,-offset.z)*4./PI),8)]
func task():
	var p=g.hero.position
	var count=int(flags&1!=0)+int(flags&2!=0)
	if count<2:
		var first=flags==2 or (flags==0 and p.distance_squared_to(STOPS[0])<p.distance_squared_to(STOPS[1]))
		var node=STOPS[0 if first else 1]
		var arrow=direction_to(node)
		if p.x> -44:
			var entry=Vector3(-46.,0.,20. if p.z>6. else (-43. if p.z< -27. else -11.))
			if p.x> -21. and p.z<=6.:entry=Vector3(-21.,0.,clampf(roundf((p.z+12.)/16.)*16.-12.,-44.,-12.))
			arrow=direction_to(entry)
		var dest="Порт" if p.x> -44 else ("Север" if first else "Юг")
		return "%s %s   •   Узлы %d/2   •   Враги %d/6"%[dest,arrow,count,mini(6,g.kills)]
	if (flags&4)==0:
		var goal=CENTER
		for e in g.enemies:
			if e.elite:goal=e.node.position;break
		return "Смотритель  /  Порт   %s  %d м"%[direction_to(goal),roundi(p.distance_to(goal))]
	if g.kills<6:return "Зачисти путь к станции    %d / 6"%g.kills
	return g.platform.objective(p,g.yaw,g.guest)

func nearest(p):
	for j in 3:
		if p.distance_to(STOPS[j])<2.66:return j
	return -1

func show_text(title,body):
	caption.text=title;notes.text=body;clock=7.

func use():
	if g.boss:return
	var i=nearest(g.hero.position)
	if i<0:return
	if i==2:
		if claim:show_text("КАМЕРА 12","Внутри остался только пустой конверт.")
		elif flags&3!=3:show_text("КАМЕРА 12    /    БЮРО НАХОДОК","«Сначала север, затем юг».\nДве половины кода записаны в журналах\nна щитках по обе стороны порта.")
		else:
			locked=true
			show_text("КАМЕРА 12    /    СЕВЕР → ЮГ","Выбери код цифровой клавишей.\n\n1   0417       2   1704       3   0317")
		return
	if flags&(1<<i):read_note(i);return
	if g.guest:request.rpc_id(1,g.epoch,i)
	else:activate(i,g.hero.position)

func read_note(i):
	if i==0:show_text("01    /    СЕВЕР    •    ПИТАНИЕ ЕСТЬ","«Снял первую часть кода с бирки. 17.\nОстальное знает южная смена. В камере\n12 лежит то, что мы не успели вывезти».")
	else:show_text("02    /    ЮГ    •    ПИТАНИЕ ЕСТЬ","«Хвост кода — 04. Если услышишь сирену,\nуходи с жёлтой полосы. Смотритель\nбольше не узнаёт своих».")
func answer(key):
	if not locked or nearest(g.hero.position)!=2 or claim or clock<=0:return false
	if key not in [KEY_1,KEY_2,KEY_3]:return false
	locked=false
	if key!=KEY_2:show_text("ЗАМОК ЗАКРЫТ","Код не подошёл. Прочти журналы ещё раз.")
	else:
		claim=true;g.souls+=90;g.kits+=2
		show_text("КАМЕРА 12    /    +90 ДУШ    •    +2 АПТЕЧКИ","На обороте снимка написано\n«Мы встретились в порту в 03:17. Поезд\nк тому времени уже час как ушёл».")
		g.soundbank.sound("click",-9,.74)
	return true

@rpc("any_peer","call_remote","reliable")
func request(round_id,i):
	if not g.hosting or not g.linked or round_id!=g.epoch or g.mate_hp<=0 or not i is int:return
	activate(i,g.mate_target)
func activate(i,p):
	if g.boss or i<0 or i>1 or flags&(1<<i) or p.distance_to(STOPS[i])>2.9:return
	flags|=1<<i
	read_note(i)
	g.soundbank.sound("click",-10,.8)
	if g.linked and g.hosting:accepted.rpc(g.epoch,i)
	if flags&3==3:
		g.spawn(CENTER,false,2,true)
		g.trim_population()
		g.notify("На площади проснулся Смотритель")
@rpc("authority","call_remote","reliable")
func accepted(round_id,i):
	if g.guest and round_id==g.epoch:
		flags|=1<<i
		read_note(i)
		g.soundbank.sound("click",-10,.8)
		if flags&3==3:g.notify("На площади проснулся Смотритель")

func defeated():
	flags|=4
	sprint=0.;dash_timer=0.;stripe.hide()
	g.notify("Смотритель повержен    /    +180 душ")

func lane(a,b):
	if a.distance_to(b)<.12:stripe.hide();return
	stripe.position=a
	stripe.look_at(b)
	stripe.scale=Vector3(1.,1.,a.distance_to(b))
	stripe.show()

func combat(e,dt,target):
	var p=e.node.position
	var dist=p.distance_to(target)
	if e.stun>0:
		dash_timer=0.;sprint=0.;charge_cd=maxf(.85,charge_cd);stripe.hide()
		return false
	if sprint>0:
		var q=p.move_toward(strip_stop,dt*19.)
		var next=g.city.slide(p,q-p)
		e.node.position=next
		e.mob.tick(dt,0.,false,true)
		g.strike_team(next,1.21,32,.48)
		if g.hp>0 and g.hit<=0 and g.hero.position.y<.48 and next.distance_to(g.hero.position)<1.21 and g.city.clear(next,g.hero.position):
			g.suffer(32,next);g.hit=.65
		sprint-=dt
		if next.distance_to(strip_stop)<.14 or next.distance_to(q)>.05 or sprint<=0:
			sprint=0.;e.stun=.82;e.cd=.78;stripe.hide()
		return true
	if dash_timer>0.:
		e.mob.tick(dt,dash_timer,false,false)
		dash_timer-=dt
		if dash_timer<=0.:
			sprint=.76
			charge_cd=3.35 if e.hp<e.max*.5 else 5.2
		return true
	if p.distance_to(CENTER)>11. and (dist>16. or not g.city.clear(p,target)) and g.city.clear(p,CENTER):
		e.wind=0.;e.warn.hide()
		e.node.position=g.city.slide(p,p.direction_to(CENTER)*dt*2.7)
		e.node.rotation.y=rotate_toward(e.node.rotation.y,atan2(CENTER.x-p.x,CENTER.z-p.z),dt*6.8)
		e.mob.tick(dt,0.,false,true)
		return true
	if e.wind>0 or dist>18. or not g.city.clear(p,target):return false
	charge_cd-=dt
	if charge_cd>0 or dist<3.:return false
	var d=target-p;d.y=0.;d=d.normalized()
	strip_start=p;strip_stop=g.city.limit(p,p+d*minf(13.,dist+2.25),.42)
	while strip_stop.distance_to(CENTER)>18.8 and p.distance_to(strip_stop)>.24:strip_stop=strip_stop.move_toward(p,.24)
	if strip_stop.distance_to(p)<2.:return false
	e.node.rotation.y=atan2(d.x,d.z)
	dash_timer=.83 if e.hp<e.max*.5 else 1.15
	lane(p,strip_stop)
	g.soundbank.sound("mask",-10,.83,p)
	return true

func tell_dash():
	card.hide()
	prompt.text="С линии!    /    Шаг в сторону или прыжок" if not g.map_view.visible else ""

func tick(dt):
	if last_power!=flags:
		last_power=flags
		for mat in g.city.street_materials:mat.set_shader_parameter("grid_power",Vector2(float(flags&1),float((flags>>1)&1)))
	if g.start or g.boss:
		prompt.text="";card.hide();stripe.hide()
		for label in signs:label.hide()
		return
	if not g.paused:clock=maxf(0.,clock-dt)
	var p=g.hero.position
	var i=nearest(p)
	if i!=2 or clock<=0:locked=false
	if stripe.visible and p.distance_to(CENTER)<20. and not g.paused:
		tell_dash()
		return
	card.visible=clock>0 and not g.paused and not g.map_view.visible and not g.sheet.page and g.hp>0
	prompt.text=""
	if i>=0 and not g.paused and not g.map_view.visible and g.hp>0:
		prompt.text="B    /    "+(("Осмотреть камеру" if not claim else "Проверить камеру") if i==2 else ("Прочесть журнал" if flags&(1<<i) else "Подать питание"))
	for j in 3:
		var active=claim if j==2 else flags&(1<<j)!=0
		var color=TEAL if active else GOLD
		bulbs[j].material_override.albedo_color=color*(.89+.11*sin(g.clock*4.))
		signs[j].visible=p.distance_to(STOPS[j])<19.
		signs[j].modulate=color
		signs[j].text=["01   /   СЕВЕР","02   /   ЮГ","КАМЕРА 12"][j]+("    ✓" if active else "")
