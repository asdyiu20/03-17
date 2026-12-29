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
var wallet_time=0.
var previous_souls=-1
var gain=0
var warning_phase=0.
const CLASS_COLOR=preload("res://selector44.gd").ACCENTS

func setup(game):
	g=game
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	size=Vector2(1280,720)
	set_process(false)

func restart():
	intro=4.4
	previous_souls=-1
	wallet_time=0.
	gain=0
	warning_phase=0.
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
	quick=""
	pin_state=[]
	focus=false
	reference=false

func prompt(node,signature,dt,important=false,duration=3.3):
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
	if not important and focus:node.modulate.a=0.

func prompts_tick(dt):
	var c=g.courier
	var ev=c.events
	var state=g.interaction
	state.scan(g,dt)
	var target=state.active
	var show_action=not target.is_empty() and target.kind!="relay"
	quick_alpha=1. if reference else 1.-smoothstep(3.35,4.,state.age)
	quick="E   "+target.label if show_action and quick_alpha>0. else ""
	var speech=c.card.visible and c.time>0. and c.previous==c.near()
	prompt(c.card,c.title.text+c.body.text,dt,speech,4.)
	if not speech and (show_action or c.body.text.begins_with("E ")):c.card.modulate.a=0.
	var book=g.stories.tip.text
	var receipt=g.stories.receipt_time>0. or g.stories.loot_time>0.
	prompt(g.stories.badge,book,dt,receipt)
	if book.contains("\nE "):g.stories.badge.modulate.a=0.
	var m=g.paper
	prompt(m.note,m.head.text,dt,m.ttl>0. or m.gauge.visible,3.5)
	if m.head.text.begins_with("E "):m.note.modulate.a=0.
	g.calls.prompt.modulate.a=0.
	g.circuit.prompt.modulate.a=0.
	prompt(g.alarms.hint,g.alarms.hint.text,dt)
	prompt(ev.info,ev.hint_id,dt,ev.urgent,3.5)
	if ev.prompt.text.begins_with("E "):ev.info.modulate.a=0.
	if quick!="":intro=0.
	if reference and not speech:
		g.hint.text=quick if quick!="" else "F1  Помощь     M  Карта     F  Фото     L  Развитие     I  Инвентарь     H  Лечение"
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
	g.reward_label.position=Vector2(48,141) if reference else Vector2(32,100)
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
	warning_phase=fmod(warning_phase+dt*5.,TAU)
	wallet_time=maxf(0.,wallet_time-dt)
	if previous_souls>=0 and g.souls!=previous_souls:
		gain=(gain if wallet_time>0. and g.souls>previous_souls and gain>0 else 0)+g.souls-previous_souls
		wallet_time=2.75
	previous_souls=g.souls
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
	var ac=CLASS_COLOR[g.hud_art.who]
	var life=smoothstep(0.,.48,maxf(engaged,vitals))
	if life>0.:
		var hp=clampf(float(g.hp)/g.maxhp,0.,1.)
		var red=Color("ff785d")
		var urgent=hp<.36
		if urgent:red=Color("f34040").lerp(Color("ffb779"),.32+.25*sin(warning_phase))
		Stock.scrap(self,25,26,275,72,Color(1.,1.,1.,life),-.019)
		Stock.scrap(self,30,27,265,66,Color("172835",life),.004)
		for j in 6:box(208,33+j*10,1,5,Color(LINE,life))
		for y in [28,93]:draw_circle(Vector2(208,y),3.2,Color(INK,life))
		box(30,28,171,2,Color(ac,life))
		box(30,28,3,60,Color(red if urgent else ac,life))
		glyph(0,53,47,Color(red,life))
		draw_string(typeface(true),Vector2(71,56),str(ceili(g.hp)),HORIZONTAL_ALIGNMENT_LEFT,56,24,Color(PAPER,life))
		text_at("/ %d"%g.maxhp,119,55,14,Color(MUTED,life))
		text_at("H",225,53,14,Color(JADE if g.kits>0 else MUTED,life))
		text_at("×%d"%g.kits,244,54,17,Color(PAPER,life))
		box(48,63,226,7,Color(LINE,life))
		box(48,63,226*trail,7,Color(PAPER,life))
		box(48,63,226*hp,7,Color(red,life))
		for j in range(1,4):
			var stop=Vector2(48+56.5*j,66.5)
			draw_circle(stop,5.1,Color(INK,life))
			draw_circle(stop,3.,Color(PAPER if hp>=j*.25 else LINE,life))
		if hp>0.:box(47+226*hp,61,2,11,Color(PAPER,life))
		box(48,76,226,3,Color(LINE,life))
		box(48,76,226*clampf(g.energy/g.endurance(),0.,1.),3,Color(JADE,life))
	if wallet_time>0. and g.reward_time<=0. and g.grace<=0.:
		var fade=smoothstep(0.,.44,wallet_time)
		cut(30,95,220,29,Color(GLASS,.87*fade),7)
		draw_arc(Vector2(50,109),6.,0.,TAU,12,Color(GOLD,fade),2.,true)
		text_at("Души   %d"%g.souls,65,115,16,Color(PAPER,fade))
		if gain!=0:text_at(("%+d"%gain),171,115,16,Color(JADE if gain>0 else GOLD,fade))
	var radio=g.radio
	if not g.linked and radio.chain>=2 and radio.window>0.:
		var fade=smoothstep(0.,.5,radio.window)
		var bonus=radio.chain%3==0
		var pen=Color(JADE if bonus else GOLD,fade)
		cut(303,28,140,51,Color(GLASS,.91*fade),7)
		text_at("×%d"%radio.chain,314,60,24,pen)
		text_at("+18 душ" if bonus else "Серия",363,57,15,pen)
		box(315,68,110*radio.window/12.,2,pen)
	if radio.bonus_left>0. and not g.linked:
		var al=smoothstep(0.,.42,radio.bonus_left)
		cut(30,172,323,39,Color(GLASS,.96*al),9)
		glyph(0,52,191,Color(JADE,al))
		text_at("Чистая серия    /    +1 перевязка",77,197,16,Color(JADE,al))
	elif radio.flash>0. and not g.linked and g.grace<=0.:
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
	if ammo_alpha>0.:
		var amount=clampf(float(g.ammo)/maxf(1.,g.capacity()),0.,1.)
		var segments=g.capacity()
		var tint=ac
		var caption=g.equipment.text
		if g.model.rogue:
			segments=1
			amount=clampf(1.-g.field.delay/2.4,0.,1.)
			if g.blade.counter_left>0.:tint=JADE
		elif g.reload_time>0.:
			tint=GOLD
			segments=1
			amount=clampf(1.-g.reload_time/(1.58 if g.gun.short else .95),0.,1.)
		elif amount<=.25:
			tint=Color("ff765c")
			if g.ammo<=0:caption="R    Перезарядить"
		var w=251 if g.model.rogue else 197
		var x=1250-w
		Stock.scrap(self,x-3,631,w+7,62,Color(1.,1.,1.,ammo_alpha),-.014)
		Stock.scrap(self,x,633,w,56,Color("172835",ammo_alpha),.004)
		box(x,634,37,2,Color(tint,ammo_alpha))
		for j in 4:box(x+40,639+j*7,1,4,Color(LINE,ammo_alpha))
		glyph([6,7,3][g.hud_art.who],x+24,655,Color(tint,ammo_alpha))
		text_at(caption,x+47,661,17,Color(PAPER,ammo_alpha))
		box(x+15,673,w-34,5,Color(LINE,ammo_alpha))
		box(x+15,673,(w-34)*amount,5,Color(tint,ammo_alpha))
		if segments<=8:
			for j in range(1,segments):box(x+15+(w-34)*float(j)/segments,673,3,5,Color(INK,ammo_alpha))
	var col=0
	for i in 3:
		var active=i==2 and g.boost>0.
		var ready=old_cd[i]<=0. and not active
		var alpha=smoothstep(0.,.36,cd_flash[i]) if ready else 1.
		if alpha<=0.:continue
		var x=30+col*99
		Stock.scrap(self,x,643,93,46,Color("172835",alpha),-.024)
		var center=Vector2(x+23,666)
		var charge=clampf(1.-old_cd[i]/maxf(.01,lengths[i]),0.,1.)
		var c=Color(JADE if active or ready else ac,alpha)
		draw_arc(center,14,0,TAU,32,Color(LINE,alpha),2.,true)
		if charge>.001:draw_arc(center,14,-PI*.5,TAU*charge-PI*.5,32,c,2.4,true)
		draw_string(typeface(),Vector2(x+11,672),["Z","X","C"][i],HORIZONTAL_ALIGNMENT_CENTER,24,16,c)
		text_at(g.talents[i].text,x+44,672,15,Color(JADE if active or ready else PAPER,alpha))
		col+=1
	if quick!="" and not g.interaction.active.is_empty():
		draw_focus(ac)
	if intro>0. and not focus and quick=="" and not g.message.visible:
		var alpha=smoothstep(0.,.8,intro)
		cut(423,653,434,34,Color(GLASS,.85*alpha),7)
		text_at("M   Карта      /      O   Ночной эфир      /      F1   Управление",440,676,15,Color(PAPER,alpha))

func draw_focus(ac):
	var state=g.interaction
	var target=state.active
	var many=state.options.size()>1
	var text=target.label
	var font=typeface()
	var w=clampf(font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+154.,330.,640.)
	var x=640.-w*.5
	var y=536 if many else 559
	var alpha=quick_alpha
	var ink=Color(ac,alpha)
	draw_set_transform(Vector2(0,6.*(1.-smoothstep(0.,.14,state.age))))
	cut(x,y,w,47 if not many else 70,Color(GLASS,.95*alpha),12)
	box(x+1,y,51,2,ink)
	cut(x+11,y+9,33,30,ink,6)
	text_at("E",x+22,y+31,17,Color(INK,alpha))
	draw_string(font,Vector2(x+56,y+31),text,HORIZONTAL_ALIGNMENT_LEFT,w-139,17,Color(PAPER,alpha))
	draw_string(font,Vector2(x+w-80,y+31),"%.1f м"%target.distance,HORIZONTAL_ALIGNMENT_RIGHT,62,15,ink)
	if many:
		text_at("Колесо   /   Выбрать рядом",x+55,y+55,14,Color(MUTED,alpha))
		for j in state.options.size():
			draw_circle(Vector2(x+w-25-13*(state.options.size()-j-1),y+51),3.,ink if state.options[j].key==target.key else Color(LINE,alpha))
	draw_set_transform(Vector2.ZERO)
	if g.cam.is_position_behind(target.point):return
	var pos=g.cam.unproject_position(target.point)*Vector2(1280,720)/g.cam.get_viewport().get_visible_rect().size
	if not Rect2(22,28,1236,494).has_point(pos) or pos.distance_to(Vector2(640,360))<28:return
	var poly=PackedVector2Array([pos+Vector2(-7,-8),pos,pos+Vector2(7,-8)])
	draw_polyline(poly,Color(INK,alpha),6,true)
	draw_polyline(poly,ink,2.4,true)
