extends Node
const PLACES=[Vector3(2.36,0,-4.23),Vector3(-33.34,0,-22.1),Vector3(36.86,0,-25.5)]
const NAMES=["Перекрёсток","Крытый рынок","Больничный двор"]
const TEAL=Color("78e8cd")
const AMBER=Color("ffb365")
const STORY=[
	"«Ты тоже слышишь поезд? Дозвонись до рынка и больницы. Только не называй своё имя».",
	"«Ставни закрыты. Снаружи стучит мой сын. Он уже час как дома со мной».",
	"«У нас в приёмном покое сорок три человека. У всех на браслетах написано твоё имя»."]
var g
var flags=0
var spent=false
var answered_self=false
var extra=false
const VOICES=[
	"«Я проверила часы на каждой платформе. Все встали в 03:17. Одни идут дальше. Они у тебя на руке».",
	"«Я слышу, как ты дышишь. Скажи, почему в трубке стало тихо за секунду до того, как ты замолчала?»",
	"«В вагоне никого. На стекле след от клинка. Изнутри. Когда двери откроются, не убирай меч»."
]
var freeze=0.
var ring=0.
var ttl=0.
var ping_left=0.
var ping_point=Vector3.ZERO
var last_ping=-10.
var ping_node
var beacons=[]
var bulbs=[]
var status
var prompt
var card
var story
var header
var screen
var ding
var meter
var labels=[]
static func build(city):
	var black=Color("151d21")
	var mint=Color("417469")
	var trim=Color("9baba0")
	var brass=Color("b38a49")
	for i in 3:
		var p=PLACES[i]
		city.wall(p.x,p.z,.97,.86,2.38)
		city.box(p+Vector3.UP*.075,Vector3(1.09,.15,.98),city.stone)
		city.box(p+Vector3(0,1.16,-.37),Vector3(.92,2.08,.068),black)
		for s in [-1,1]:
			for z in [-.4,.4]:
				city.box(p+Vector3(.463*s,1.16,z),Vector3(.066,2.16,.065),mint)
			for y in [.24,.8,1.98]:
				city.box(p+Vector3(.46*s,y,0),Vector3(.054,.064,.82),trim)
			city.box(p+Vector3(.46*s,.5,0),Vector3(.048,.48,.8),mint)
			city.box(p+Vector3(.46*s,1.41,-.24),Vector3(.051,1.16,.28),Color("283d43"))
			city.box(p+Vector3(0,2.2,s*.475),Vector3(1.08,.31,.05),Color("bde1c7"))
			city.sign3("公 衆 電 話",p+Vector3(0,2.2,s*.508),black,.161,0. if s>0 else PI)
		city.box(p+Vector3.UP*2.36,Vector3(1.16,.09,1.06),mint)
		city.box(p+Vector3.UP*2.14,Vector3(.97,.14,.87),mint)
		city.box(p+Vector3.UP*.98,Vector3(.93,.086,.76),trim)
		var unit=p+Vector3(.01,1.34,-.112)
		city.box(unit,Vector3(.48,.65,.36),Color("3b955e"))
		city.box(unit+Vector3(.053,.184,.198),Vector3(.254,.103,.04),black)
		city.box(unit+Vector3(.056,.178,.224),Vector3(.19,.047,.013),Color("89c48a"))
		for j in 12:
			city.box(unit+Vector3(.018+(j%3)*.052,.067-floorf(j/3.)*.051,.199),Vector3(.04,.035,.038),brass if j==11 else trim)
		city.box(unit+Vector3(-.155,.02,.218),Vector3(.069,.33,.079),black)
		for s in [-1,1]:city.box(unit+Vector3(-.155,.02+.167*s,.235),Vector3(.119,.09,.12),black)
		for j in 8:
			var a=Vector3(-.155-.17*j/8.,-.15-.38*sin(PI*j/8.),.243)
			var b=Vector3(-.155-.17*(j+1)/8.,-.15-.38*sin(PI*(j+1)/8.),.243)
			city.line(unit+a,unit+b,.017,black)

func setup(game,shader):
	g=game
	screen=shader
	var clockwork=PackedByteArray()
	clockwork.resize(26400*2)
	for j in 26400:
		var t=j/24000.
		var v=0.
		for k in 8:
			var a=t-k*.064-(.23 if k>=4 else 0.)
			if a<0:continue
			var freq=1040. if k%2 else 1266.
			v+=exp(-a*22.)*(sin(TAU*freq*a)+.46*sin(TAU*freq*2.18*a)+.24*sin(TAU*freq*3.23*a))
		clockwork.encode_s16(j*2,clampi(roundi(v*9600),-31000,31000))
	ding=AudioStreamWAV.new()
	ding.mix_rate=24000;ding.format=AudioStreamWAV.FORMAT_16_BITS;ding.data=clockwork
	g.soundbank.clips["phone"]=ding
	for i in 3:
		var p=PLACES[i]
		var bulb=g.block(g,p+Vector3.UP*2.47,Vector3(.28,.164,.25),TEAL)
		bulb.material_override=bulb.material_override.duplicate()
		bulbs.append(bulb)
		var l=Label3D.new()
		g.add_child(l)
		l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		l.position=p+Vector3.UP*2.89
		l.font_size=42;l.outline_size=9;l.modulate=TEAL
		labels.append(l)
		var b=Node3D.new()
		g.add_child(b)
		b.position=p
		for j in 20:
			var a=j*TAU/20.
			var bit=g.block(b,Vector3(sin(a),.04,cos(a)),Vector3(.193,.016,.026),TEAL)
			bit.rotation.y=a
		beacons.append(b)
	status=g.label(g.hud,"",818,99,15,TEAL,420)
	prompt=g.label(g.hud,"",0,510,20,TEAL,1280)
	card=Control.new()
	card.mouse_filter=Control.MOUSE_FILTER_IGNORE
	card.position=Vector2(35,335)
	card.size=Vector2(416,184)
	card.draw.connect(draw_call)
	g.hud.add_child(card)
	header=g.label(card,"",21,15,15,TEAL)
	story=g.label(card,"",21,48,17)
	story.size=Vector2(374,118)
	story.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	card.hide()
	meter=g.panel(g.hud,470,68,340,4,TEAL)
	meter.hide()
	ping_node=Label3D.new()
	g.add_child(ping_node)
	ping_node.no_depth_test=true
	ping_node.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	ping_node.modulate=AMBER;ping_node.font_size=34;ping_node.outline_size=9
	ping_node.fixed_size=true;ping_node.pixel_size=.00069
	ping_node.hide()
	reset()

func draw_call():
	var tint=AMBER if header.text.begins_with("ЛИНИЯ 00") else TEAL
	g.Ink.ticket(card,0,0,416,184,Color("09151ef5"),tint,19)
	card.draw_line(Vector2(21,41),Vector2(395,41),Color(tint,.31))
	card.draw_rect(Rect2(21,166,374*clampf(ttl/7.5,0.,1.),2),tint)
	for i in 16:
		var amp=2.+absf(sin(i*.66+ttl*5.)*sin(i*2.08-ttl*3.))*8.
		card.draw_rect(Rect2(316+i*4,25-amp,2,2*amp),tint)

func reset():
	answered_self=false
	extra=false
	flags=0;spent=false;freeze=0.;ring=0.;ttl=0.;ping_left=0.
	if screen:
		screen.set_shader_parameter("delay_mix",0.)
		card.hide();meter.hide();ping_node.hide()
		status.text="";prompt.text=""
func callback_ready():
	return flags==7 and not answered_self and g.replay.available()

func shadow_here():
	return g.replay.remaining>0. and g.replay.ghost.position.distance_to(PLACES[0])<2.34

func answer_self():
	if not callback_ready() or g.hero.position.distance_to(PLACES[0])>=2.34:return
	ttl=7.5
	ring=8.
	header.text="ЛИНИЯ 00   /   ВХОДЯЩИЙ ОТ СЕБЯ"
	if not shadow_here():
		story.text="«Мне нужны оба голоса. Останься у будки на три секунды. Включи эхо на 4 и сними трубку, пока вы обе здесь»."
		g.soundbank.sound("phone",-15,.7,PLACES[0])
		return
	answered_self=true
	extra=not spent
	spent=false
	header.text="ЛИНИЯ 00   /   "+g.selector.NAMES[g.hud_art.who]
	story.text=VOICES[g.hud_art.who]
	g.notify("Собственный голос   /   +1 заряд стоп-кадра")
	g.soundbank.sound("fork",-14,.72)

func ready_at(i):
	return not g.boss and (flags==0 if i==0 else (flags&1)!=0 and (flags&(1<<i))==0)
func nearest(pos):
	for i in 3:
		if ready_at(i) and pos.distance_to(PLACES[i])<2.34:return i
	return -1
func press(n):
	if g.hp<=0 or g.won or g.paused:return
	if n==-1 and (flags!=7 or spent or freeze>0.):return
	if n<0 and n!=-1:return
	if g.guest:request.rpc_id(1,g.epoch,n)
	else:activate(n,g.hero.position)

@rpc("any_peer","call_remote","reliable")
func request(round_id,n):
	if not g.hosting or not g.linked or round_id!=g.epoch or g.mate_hp<=0 or not n is int:return
	activate(n,g.mate_target)

func activate(n,pos):
	if g.won:return
	if n==-1:
		if flags!=7 or spent:return
	elif n<0 or n>2 or not ready_at(n) or pos.distance_to(PLACES[n])>2.65:return
	apply_call(g.epoch,n)
	if g.hosting and g.linked:apply_call.rpc(g.epoch,n)

@rpc("authority","call_remote","reliable")
func apply_call(round_id,n):
	if round_id!=g.epoch:return
	if n==-1:
		if spent or freeze>0.:return
		spent=not extra
		extra=false
		freeze=4.;ttl=0.
		g.soundbank.sound("break",-9,.65)
		return
	if flags&(1<<n):return
	flags|=1<<n
	g.soundbank.sound("click",-8)
	ttl=7.5
	header.text="ЛИНИЯ 03   /   "+NAMES[n].to_upper()
	story.text=STORY[n]
	if flags==7:
		g.souls+=100
		header.text="ЛИНИЯ 03   /   +100 ДУШ"
		g.notify("X    /    Остановить врагов на 4 с")
		if callback_ready():story.text+="\nСнова звонит телефон у перехода."
	ring=1.2

func mark():
	if g.clock-last_ping<.65:return
	last_ping=g.clock
	var eye=g.cam.position
	var ray=-g.cam.global_basis.z
	var point=g.trace_round(eye,eye+ray*32.)[0]
	put_mark(point)
	if g.linked:relay.rpc(g.epoch,point)

@rpc("any_peer","call_remote","unreliable",2)
func relay(round_id,p):
	if not g.linked or round_id!=g.epoch or not p is Vector3 or not p.is_finite():return
	if p.distance_to(g.partner.position)<42.:put_mark(p)
func put_mark(p):
	ping_point=p;ping_left=9.
	g.soundbank.sound("click",-12,1.48)

func tick(dt):
	if g.start:return
	if not g.paused or g.linked:
		ttl=maxf(0,ttl-dt)
		freeze=maxf(0,freeze-dt)
		ring-=dt
		ping_left=maxf(0,ping_left-dt)
	if g.won:freeze=0.
	screen.set_shader_parameter("delay_mix",smoothstep(0.,.42,freeze))
	meter.visible=freeze>0.
	meter.size.x=340.*freeze/4.
	var nearby=nearest(g.hero.position)
	prompt.text="E    /    Снять трубку" if nearby>=0 and not g.paused and g.hp>0 else ""
	card.visible=ttl>0 and not g.paused and not g.won and not g.map_view.visible and g.hp>0
	if card.visible:
		header.add_theme_color_override("font_color",AMBER if header.text.begins_with("ЛИНИЯ 00") else TEAL)
		card.queue_redraw()
	var line="Линия 03    /    Звонок у перехода    •    E"
	if flags>0:line="Линия 03    /    "+("Рынок + больница" if flags==1 else ("Больница" if flags==3 else "Рынок"))+"    •    M"
	if flags==7:line="X    /    Стоп-кадр    •    1 заряд на двоих" if g.linked else ("X    /    Стоп-кадр    •    2 заряда" if extra else "X    /    Стоп-кадр    •    1 заряд")
	if spent or (g.boss and flags!=7):line=""
	if freeze>0:line="СТОП-КАДР     %.1f с"%freeze
	status.text=line
	for i in 3:
		var hidden=i==0 and callback_ready()
		var on=ready_at(i) or hidden
		var dist=g.hero.position.distance_to(PLACES[i])
		var glow=.5+.5*sin(g.clock*4.8)
		labels[i].visible=on and dist<16.
		labels[i].text=("ЛИНИЯ  00" if hidden else "ЛИНИЯ  03")+"   /   %d м"%ceili(dist)
		bulbs[i].material_override.albedo_color=(AMBER if hidden else TEAL)*(.54+.46*glow) if on else Color("313838")
		beacons[i].visible=on and dist<14.
		beacons[i].scale=Vector3.ONE*(1.15+.22*glow)
		if on and dist<13. and ring<=0 and not g.paused:
			g.soundbank.sound("phone",-12,1.,PLACES[i])
			ring=4.7
	ping_node.visible=ping_left>0 and not g.won
	if ping_left>0:
		ping_node.position=ping_point+Vector3.UP*.42
		ping_node.text="◆  %d м"%ceili(g.hero.position.distance_to(ping_point))
