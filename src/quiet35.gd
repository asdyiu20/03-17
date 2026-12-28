extends "res://ink34.gd"
# Short-lived field indicators. The expanded reference stays on F1.
var g
var intro=0.
var vitals=0.
var weapon=0.
var engaged=0.
var pin_time=0.
var pin_state=[]
var old_hp=-1.
var trail=1.
var delay=0.
var lengths=[1.,1.,1.]
var old_kits=-1
var old_ammo=-1.
var old_gun=false
var old_cd=[0.,0.,0.]
var cd_flash=[0.,0.,0.]
var prompts={}
var quick=""
var quick_alpha=0.
var reference=false
var focus=false

func setup(game):
	g=game
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	size=Vector2(1280,720)
	set_process(false)

func restart():
	intro=4.4
	vitals=0.
	weapon=0.
	engaged=0.
	pin_time=0.
	old_hp=-1.
	trail=1.
	delay=0.
	old_kits=-1
	old_ammo=-1.
	old_cd=[0.,0.,0.]
	cd_flash=[0.,0.,0.]
	prompts.clear()
	pin_state=[]
	focus=false
	reference=false

func prompt(node,signature,dt,important=false,duration=3.3,action=""):
	# A held prompt expires once. A changed action or returning to the
	# object creates a new prompt. Gameplay nodes retain their own visibility.
	if not node.visible or signature=="":
		prompts.erase(node)
		node.modulate.a=1.
		return
	if not prompts.has(node) or prompts[node][0]!=signature:
		prompts[node]=[signature,duration]
	var state=prompts[node]
	state[1]=maxf(0.,state[1]-dt)
	var fade=smoothstep(0.,.55,state[1])
	node.modulate.a=1. if important else (0. if reference else fade)
	if important:return
	if action!="":
		node.modulate.a=0.
		if quick=="" and (fade>0. or reference):
			quick=action.strip_edges()
			quick_alpha=1. if reference else fade
	elif focus:node.modulate.a=0.

func prompts_tick(dt):
	var c=g.courier
	var ev=c.events
	quick=""
	quick_alpha=0.
	var speech=c.card.visible and c.time>0. and c.previous==c.near()
	var say=c.body.text if c.body.text.begins_with("J ") else ""
	prompt(c.card,c.title.text+c.body.text,dt,speech,4.,say)
	var book=g.stories.tip.text
	var receipt=g.stories.receipt_time>0. or g.stories.loot_time>0.
	prompt(g.stories.badge,book,dt,receipt,3.3,book.get_slice("\n",1) if book.contains("\nJ ") else "")
	var m=g.paper
	var clue=m.head.text
	prompt(m.note,clue,dt,m.ttl>0. or m.gauge.visible,3.5,clue if clue.begins_with("J ") else "")
	prompt(g.calls.prompt,g.calls.prompt.text,dt,false,3.3,g.calls.prompt.text)
	prompt(g.circuit.prompt,g.circuit.prompt.text,dt,g.circuit.stripe.visible,3.3,g.circuit.prompt.text)
	prompt(g.alarms.hint,g.alarms.hint.text,dt)
	prompt(ev.info,ev.hint_id,dt,ev.urgent,3.5,ev.prompt.text if ev.prompt.text.begins_with("J ") else "")
	if quick!="":intro=0.
	if reference and not speech:
		g.hint.text=quick if quick!="" else "F1  Помощь     M  Карта     C  Фото     L  Развитие     I  Инвентарь     H  Лечение"
	if reference:
		m.note.modulate.a=0.
		g.stories.badge.modulate.a=0.
	g.calls.status.visible=reference or g.calls.freeze>0.
	for i in g.calls.labels.size():
		if not reference:g.calls.labels[i].hide()
	for i in g.circuit.signs.size():
		if not reference and g.hero.position.distance_to(g.circuit.STOPS[i])>7.:g.circuit.signs[i].hide()
	ev.compass.modulate.a=0. if reference or g.calls.freeze>0. else (.48 if focus else .93)
	g.calls.status.position=Vector2(818,99 if reference else 30)
	g.charm_label.visible=reference or g.grace>0.
	g.reward_label.position=Vector2(48,141) if reference else Vector2(32,98)
	g.reward_label.modulate.a=smoothstep(0.,.35,g.reward_time)
	g.message.modulate.a=1. if g.linked and (g.paused or g.hp<=0 or g.won) else smoothstep(0.,.42,g.msg_timer)
	if c.visible:
		for i in c.people.size():
			var pin=c.pins[i]
			var d=c.people[i].position.distance_to(g.hero.position)
			pin.modulate.a=1. if reference or c.pending[i] else 1.-smoothstep(3.,7.,d)

func tick(dt):
	reference=g.guidance.visible
	g.detail_hud.visible=reference
	visible=not (reference or g.start or g.paused or g.film.held or g.won or g.hp<=0 or g.map_view.visible)
	if not visible and not reference:return
	intro=maxf(0.,intro-dt)
	var aiming=g.zoom>.04 or g.raised>.01 or g.reload_time>0. or g.stab>0. or g.hit_time>0.
	if g.model.rogue:aiming=aiming or g.field.delay>0. or g.blade.blocking or g.blade.counter_left>0.
	var danger=g.boss or g.title.visible or g.hit>.0
	for e in g.enemies:
		if e.node.position.distance_squared_to(g.hero.position)<81. and g.city.clear(g.hero.position,e.node.position):
			danger=true
			break
	engaged=2.2 if danger or aiming else maxf(0.,engaged-dt)
	focus=engaged>.8
	var changed=old_hp>=0. and (old_hp!=g.hp or old_kits!=g.kits)
	vitals=2.7 if changed or g.energy<g.endurance()-.2 or g.hp<=g.maxhp*.35 else maxf(0.,vitals-dt)
	weapon=2.3 if old_ammo>=0 and (old_ammo!=g.ammo or old_gun!=g.gun.short) else maxf(0.,weapon-dt)
	var fraction=clampf(float(g.hp)/g.maxhp,0.,1.)
	if old_hp<0. or old_hp<g.hp:trail=fraction
	if old_hp>g.hp:delay=.32
	delay=maxf(0.,delay-dt)
	if delay<=0.:trail=move_toward(trail,fraction,dt*.63)
	old_hp=g.hp
	old_kits=g.kits
	old_ammo=g.ammo
	old_gun=g.gun.short
	var state=[g.sheet.pinned,g.souls,g.lv]
	if pin_state!=state:
		pin_time=3.6 if g.sheet.pinned>=0 else 0.
		pin_state=state
	pin_time=maxf(0.,pin_time-dt)
	var cd=[g.turret,g.emp,g.surge]
	for i in 3:
		if cd[i]>old_cd[i]:lengths[i]=cd[i]
		cd_flash[i]=1.25 if old_cd[i]>0. and cd[i]<=0. else maxf(0.,cd_flash[i]-dt)
	old_cd=cd
	prompts_tick(dt)
	queue_redraw()

func _draw():
	if not g:return
	var life=smoothstep(0.,.48,maxf(engaged,vitals))
	if life>0.:
		cut(30,28,266,52,Color(GLASS,.92*life),8)
		var hp=clampf(float(g.hp)/g.maxhp,0.,1.)
		var red=Color("ff6846") if hp<.36 else Color("f37b64")
		glyph(0,48,45,Color(red,life))
		box(67,40,164,9,Color(LINE,life))
		box(67,40,164*trail,9,Color(PAPER,life))
		box(67,40,164*hp,9,Color(red,life))
		for j in range(1,4):box(67+41*j,40,2,9,Color(INK,life))
		draw_string(typeface(),Vector2(238,51),str(ceili(g.hp)),HORIZONTAL_ALIGNMENT_RIGHT,41,18,Color(PAPER,life))
		box(67,60,213,4,Color(LINE,life))
		box(67,60,213*clampf(g.energy/g.endurance(),0.,1.),4,Color(JADE,life))
		text_at(str(g.kits),43,70,14,Color(PAPER,life))
		draw_set_transform(Vector2.ZERO)
	var radio=g.radio
	if not g.linked and radio.chain>=2 and radio.window>0.:
		var fade=smoothstep(0.,.5,radio.window)
		var bonus=radio.chain%3==0
		var pen=Color(JADE if bonus else GOLD,fade)
		cut(303,28,140,51,Color(GLASS,.91*fade),7)
		text_at("×%d"%radio.chain,314,60,24,pen)
		text_at("+18 душ" if bonus else "Серия",363,57,15,pen)
		box(315,68,110*radio.window/12.,2,pen)
	if radio.flash>0. and not g.linked and g.grace<=0.:
		var al=smoothstep(0.,.5,radio.flash)
		cut(30,172,297,38,Color(GLASS,.95*al),9)
		for j in 9:
			var h=3.+6.*absf(sin(radio.flash*5.+j*1.7))
			box(42+j*3,191-h,2,h*2,Color(JADE,al))
		text_at(radio.caption,82,197,16,Color(PAPER,al))
	if pin_time>0.:
		var alpha=smoothstep(0.,.5,pin_time)
		cut(30,128,265,30,Color(GLASS,.84*alpha),6)
		text_at(g.goal_text.text,41,149,15,Color(GOLD,alpha))
		box(30,156,256*clampf(g.goal_fill.size.x/g.goal_track.size.x,0.,1.),2,Color(JADE,alpha))
	var ammo_alpha=smoothstep(0.,.45,maxf(weapon,engaged))
	if ammo_alpha>0. and (not g.model.rogue or g.field.delay>0. or g.blade.blocking or g.blade.counter_left>0.):
		var wide=245 if g.model.rogue else 172
		var x=1250-wide
		cut(x,645,wide,42,Color(GLASS,.84*ammo_alpha),9)
		glyph([6,7,3][g.hud_art.who],x+20,666,Color(GOLD,ammo_alpha))
		text_at(g.equipment.text,x+43,672,17,Color(PAPER,ammo_alpha))
	var col=0
	for i in 3:
		var active=i==2 and g.boost>0.
		var alpha=smoothstep(0.,.36,cd_flash[i]) if old_cd[i]<=0. and not active else 1.
		if alpha<=0.:continue
		var x=30+col*87
		cut(x,655,81,32,Color(GLASS,.81*alpha),6)
		text_at(["Q","E","F"][i],x+10,677,16,Color(GOLD,alpha))
		text_at(g.talents[i].text,x+32,677,15,Color(JADE if active or old_cd[i]<=0. else PAPER,alpha))
		if old_cd[i]>0.:
			box(x,686,74.*clampf(1.-old_cd[i]/maxf(.01,lengths[i]),0.,1.),2,Color(JADE,alpha))
		col+=1
	if quick!="" and not (g.courier.card.visible and g.courier.card.modulate.a>.1):
		var w=minf(620.,typeface().get_string_size(quick,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+42.)
		cut(640-w*.5,593,w,36,Color(GLASS,.92*quick_alpha),7)
		box(640-w*.5,593,3,36,Color(GOLD,quick_alpha))
		text_at(quick,660-w*.5,617,17,Color(PAPER,quick_alpha))
	if intro>0. and not focus and quick=="" and not g.message.visible:
		var alpha=smoothstep(0.,.8,intro)
		cut(423,653,434,34,Color(GLASS,.85*alpha),7)
		text_at("M   Карта      /      O   Ночной эфир      /      F1   Управление",440,676,15,Color(PAPER,alpha))
