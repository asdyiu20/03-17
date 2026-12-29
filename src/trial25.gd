extends Node3D
# Solo encounters. Timings and health are fixed; the enemies never level with the player.
const EAST=preload("res://east25.gd")
const DANGER=Color("f34d2c")
const GOLD=Color("ffb64f")
const TIDE=Color("39e4e6")
const UP=Vector3.UP
const TRACK=0
const RAM=1
const SLAM=2
const SURF=3
const BELL=4
const PHASE_BREAKS=[.66,.33]
var g
var drowned=false
var relic=false
var warnings=[]
var active_id=-1
var hint
var meter
var plate
var info
var panel
var sparks=[]
var tracks=[]
var transitions=0
var clock=0.
var told=false
var camera_kick=0.
var shake_dir=1.
var east_seen=false

func setup(game):
	g=game
	panel=g.panel(g.hud,481,49,318,51,Color(.026,.036,.047,.86))
	hint=g.label(g.hud,"",0,54,15,GOLD,1280)
	plate=g.panel(g.hud,500,43,280,4,Color("28282f"))
	meter=g.panel(plate,0,0,0,4,GOLD)
	info=g.label(g.hud,"",0,78,14,Color("f7e7c0"),1280)
	for i in 4:
		var n=MeshInstance3D.new()
		n.mesh=PlaneMesh.new()
		var m=ShaderMaterial.new()
		m.shader=preload("res://warning25.gdshader")
		n.material_override=m
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(n)
		warnings.append(n)
	for i in 24:
		var shard=g.block(self,Vector3.ZERO,Vector3(.034,.32,.034),GOLD)
		sparks.append(shard)
	for i in 3:
		var head=Node3D.new()
		add_child(head)
		tracks.append(head)
		head.add_child(preload("res://train25.gd").new())
		for s in [-1,1]:
			g.block(head,Vector3(s*.82,.78,0),Vector3(.32,.23,.08),Color("fff1b7"))
			g.block(head,Vector3(s*.82,.54,0),Vector3(.44,.043,.12),DANGER)
			g.block(head,Vector3(s*1.17,.54,0),Vector3(.05,1.08,.12),GOLD)
			g.block(head,Vector3(s*.82,.08,.91),Vector3(.08,.063,2.1),GOLD)
		g.block(head,Vector3(0,.27,0),Vector3(2.42,.09,.16),DANGER)
	reset()

func hide_marks():
	for n in warnings:n.hide()
	for t in tracks:t.hide()
	for s in sparks:s.hide()
	active_id=-1

func stop():
	hide_marks()
	if plate:plate.hide();panel.hide();hint.text="";info.text=""

func reset():
	stop()
	transitions=0
	camera_kick=0.
	east_seen=false


func prepare(e):
	e.state="stalk"
	e.action=SLAM
	e.cool=.83
	e.phase=1
	e.timer=0.
	e.total=0.
	e.serial=0
	e.guard=0.
	e.limit=1040. if e.big else (560. if e.flooded else 650.)
	e.last_move=-1
	e.pressure=0
	e.breath=0.
	e.repeat_time=0.
	e.reads=0
	e.retaliate=false
	e.chain=false
	e.followup=false
	e.lockout=0.
	e.missed=0.
	e.protected_time=0.
	e.signal=false
	e.impact=false
	e.lanes=[]
	e.aim=e.home
	e.origin=e.home

func pre(dt):
	if g.linked or g.start:return
	hint.text="";info.text="";plate.hide();panel.hide()
	if g.won or g.hp<=0:
		hide_marks();return
	if g.calls.freeze>0.:return
	clock+=dt
	var p=g.hero.position
	if not g.boss and p.x>47. and not east_seen:
		east_seen=true
		g.notify("Восточный канал    /    На севере слышен колокол")
	if not g.boss and not drowned and p.distance_to(EAST.CENTER)<15.8:
		if not g.enemies.any(func(e):return e.flooded):
			g.spawn(EAST.CENTER,false,1,false,true)
			g.trim_population()
			g.notify("Затопленный рынок    /    Утопленник")
	if not g.boss and p.distance_to(g.GATE)<6. and g.circuit.complete() and not told:
		told=true
		g.notify("Депо   /   Рекомендуется ур. 6   •   L   Развитие")
	if camera_kick>0.:
		camera_kick=maxf(0.,camera_kick-dt*4.8)
		g.cam.position+=Vector3(shake_dir*.031*sin(clock*103.),.056*sin(clock*86.),0.)*camera_kick

func dangerous(e):
	return e.big or e.elite or e.flooded

func amount(e,raw,dir,point,sentry=false,continuous=false,move_id=-1):
	if not dangerous(e) or g.linked:return raw
	var weak=e.state=="recover" or e.state=="broken"
	var head=point!=null and (point.y-e.node.position.y)/e.node.scale.y>1.47
	var facing=e.node.global_basis.z.normalized()
	var front=dir==Vector3.ZERO or facing.dot(dir)<-.18
	if move_id>=0:
		if weak or move_id==4:
			e.pressure=0
		else:
			e.pressure=e.pressure+1 if e.breath>0. else 1
			e.breath=1.05
			if e.pressure>=4:
				e.retaliate=true
				e.cool=0.
				raw*=.52
		# Punish repetition, but leave openings after a dodge, break or deflection.
		e.reads=e.reads+1 if move_id==e.last_move and e.repeat_time>0. and move_id!=4 else 0
		e.last_move=move_id
		e.repeat_time=1.48
		if not weak and e.reads>=1:
			raw*=.43 if e.reads==1 else .19
			if e.reads>=2:
				e.retaliate=true
				e.cool=0.
		elif move_id==4:e.retaliate=false
	if sentry:raw*=.42
	if not weak and e.phase>=2:raw*=.86
	if continuous and e.mark_time>0.:raw*=1.24
	if e.missed>1.5:return 0.
	if e.protected_time>0.:return raw*.28
	var scale_hit=1.
	if weak:scale_hit=1.38 if e.state=="recover" else 1.68
	elif e.elite and front and not head:scale_hit=.49
	elif e.big and not head:scale_hit=.81
	if e.big and relic:scale_hit*=1.17
	if not weak and e.lockout<=0. and e.rise<=.01 and e.state!="attack" and not e.retaliate:
		var force=(1.+.065*g.ranks[3])*(1.2 if g.paper.locks==7 else 1.)
		if e.big and g.grid_run.reward==1:force*=1.5
		e.guard+=raw*force*(1.35 if head else 1.)
		if e.guard>=e.limit:
			e.guard=0.;e.lockout=5.4
			e.state="broken";e.timer=1.28 if e.big else 1.48
			e.stun=0.;e.bind_time=0.;e.wind=0.
			if active_id==e.id:hide_marks()
			g.soundbank.sound("break",-6,.72,e.node.position)
	var dealt=raw*scale_hit
	if e.big and e.phase<3:
		var threshold=roundi(e.max*PHASE_BREAKS[e.phase-1])
		if e.hp>threshold and e.hp-dealt<=threshold:
			e.signal=true
			return e.hp-threshold
		if e.signal:return 0.
	return dealt

func finish(e):
	if active_id==e.id:hide_marks()
	if e.flooded:
		drowned=true;relic=true
		g.notify("Реликвия  /  Медный звон    •    +17% урона Машинисту")
		g.soundbank.sound("fork",-9,.65)
	plate.hide();panel.hide();info.text="";hint.text=""

func mark(i,center,extent,ink,lane=false,angle=0.):
	var n=warnings[i]
	n.position=center;n.position.y=.069+i*.006
	n.rotation.y=angle
	n.mesh.size=extent
	var m=n.material_override
	m.set_shader_parameter("ink",ink)
	m.set_shader_parameter("lane",lane)
	m.set_shader_parameter("ratio",extent.y/extent.x)
	m.set_shader_parameter("charge",0.)
	m.set_shader_parameter("released",false)
	n.show()

func arm(e,action,target):
	hide_marks()
	active_id=e.id
	e.action=action;e.state="aim";e.serial+=1;e.impact=false
	var fast=e.phase>1
	var p=e.node.position
	var dir=target-p;dir.y=0.;dir=dir.normalized()
	if dir.length_squared()<.1:dir=e.node.basis.z.normalized()
	e.node.rotation.y=atan2(dir.x,dir.z)
	e.origin=p
	e.aim=target*Vector3(1.,0.,1.)
	match action:
		RAM:
			var dist=minf((target-p).length()+2.1,14.7)
			e.aim=g.city.limit(p,p+dir*dist,.34)
			if not e.big:
				var bound=12. if e.flooded else 17.
				while e.aim.distance_to(e.home)>bound and p.distance_to(e.aim)>.25:e.aim=e.aim.move_toward(p,.25)
			var span=e.aim.distance_to(p)
			if span<1.6:
				arm(e,SLAM,target)
				return
			e.timer=.84 if fast else 1.08
			mark(0,p.lerp(e.aim,.5),Vector2(2.36,span),TIDE if e.flooded else GOLD,true,e.node.rotation.y)
		SLAM:
			e.timer=.65 if fast else .84
			e.size=3.78 if e.big else 3.26
			e.aim=p
			mark(0,p,Vector2.ONE*e.size*2.,DANGER)
		BELL:
			e.timer=1.05 if fast else 1.24
			e.size=2.36
			e.lanes=[e.aim]
			var v=Vector3(dir.z,0,-dir.x)
			if fast:
				for side in [-1,1]:e.lanes.append(e.aim+v*4.15*side)
			for i in e.lanes.size():mark(i,e.lanes[i],Vector2.ONE*e.size*2.,TIDE)
		SURF:
			e.timer=.81
			e.size=11.4 if e.big else 9.5
			e.aim=p
			mark(0,p,Vector2.ONE*2.35,TIDE if e.flooded else GOLD)
		TRACK:
			e.timer=1.09 if fast else 1.36
			var x=clampf(target.x,73.75,86.25)
			e.lanes=[x]
			if fast:e.lanes.append(x+(-4.05 if x>80 else 4.05))
			if e.phase>=3:
				var extra=x+(-8.1 if x>80 else 8.1)
				if absf(extra-80.)<6.56:e.lanes.append(extra)
			for i in e.lanes.size():mark(i,Vector3(e.lanes[i],0.,0.),Vector2(2.66,26.8),DANGER,true)
			e.forward=1. if target.z>=0. else -1.
	e.total=e.timer
	g.soundbank.sound("mask" if action!=BELL else "fork",-9,.75 if e.big else 1.,p)

func strike(e,value,can_jump=false):
	if g.hp<=0 or g.hit>0 or e.impact:return
	if can_jump and g.hero.position.y>.36:return
	if not g.city.clear(e.node.position,g.hero.position):return
	e.impact=true
	if g.suffer(value,e.node.position,e if e.action==RAM else null):
		e.timer=0.
		camera_kick=.15
		return
	g.hit=.48
	g.soundbank.sound("bash",-7,.7)
	camera_kick=1.

func release(e):
	e.state="attack"
	e.timer=[.69,.75,.32,1.27,.39][e.action]
	if e.action==SLAM and (e.retaliate or e.phase>=2) and not e.followup:e.chain=true
	e.total=e.timer
	camera_kick=.51
	shake_dir=-shake_dir
	var source=e.node.position
	g.soundbank.sound("seal" if e.flooded else "bash",-7,.65,source)
	for n in warnings:
		if n.visible:n.material_override.set_shader_parameter("released",true)
	if e.action==SLAM or e.action==BELL:
		for i in sparks.size():
			var n=sparks[i]
			n.material_override=g.city.mat(TIDE if e.flooded else GOLD)
			n.show()
		var p=g.hero.position*Vector3(1.,0.,1.)
		if e.action==SLAM:
			if p.distance_to(source)<e.size:strike(e,(57 if e.big else 43)+(8 if e.phase>1 else 0))
		else:
			for center in e.lanes:
				if p.distance_to(center)<e.size:strike(e,34)
	if e.action==SURF:
		warnings[0].material_override.set_shader_parameter("released",false)
		warnings[0].material_override.set_shader_parameter("charge",1.)

func attack(e,dt):
	var p=g.hero.position*Vector3(1.,0.,1.)
	var u=clampf(1.-e.timer/e.total,0.,1.)
	for n in warnings:
		if n.visible and e.action!=SURF:n.material_override.set_shader_parameter("charge",u)
	match e.action:
		RAM:
			var at=e.node.position
			var next=at.move_toward(e.aim,dt*(22. if e.flooded else 20.))
			var line=next-at
			if line.length_squared()>.0001 and Geometry3D.get_closest_point_to_segment(p,at,next).distance_to(p)<1.18:strike(e,46 if e.big else 39)
			if e.timer>0.:e.node.position=g.city.slide(at,line)
			if next.distance_to(e.aim)<.04 or e.node.position.distance_to(next)>.11:e.timer=0.
		SLAM,BELL:
			for i in sparks.size():
				var n=sparks[i]
				var v=Vector3(sin(i*2.4),0.,cos(i*2.4))
				var anchor=e.aim if e.action==SLAM else e.lanes[i%e.lanes.size()]
				n.position=anchor+v*e.size*(.4+.62*u)+UP*(.08+sin(u*PI)*(.34+.23*(i%4)))
				n.scale.y=maxf(.01,.78*(1.-u))
				n.rotation.z=v.x*.6
		TRACK:
			var z=lerpf(-13.4,13.4,u)*e.forward
			for i in e.lanes.size():
				var t=tracks[i];t.show()
				t.position=Vector3(e.lanes[i],0,z)
				t.rotation.y=0. if e.forward>0. else PI
				if absf(p.x-t.position.x)<1.33 and absf(p.z-z)<1.46:strike(e,48)
		SURF:
			var radius=1.17+u*(e.size-1.17)
			warnings[0].mesh.size=Vector2.ONE*radius*2.
			if absf(p.distance_to(e.aim)-radius)<.47:strike(e,37,true)
	if e.timer<=0.:
		hide_marks()
		if e.action==RAM and e.phase>=2 and not e.followup:
			e.followup=true
			e.lockout=maxf(e.lockout,1.1)
			arm(e,SLAM if e.node.position.distance_to(g.hero.position)<4.1 else SURF,g.hero.position)
			e.timer=.78 if e.phase==2 else .65
			e.total=e.timer
			return
		if e.chain and e.action==SLAM:
			e.chain=false
			e.retaliate=false
			e.followup=true
			e.lockout=maxf(e.lockout,1.35)
			arm(e,SURF,g.hero.position)
			e.timer=.61
			e.total=e.timer
			return
		e.chain=false
		e.followup=false
		e.state="recover"
		e.timer=(1.24 if e.action==RAM else .64)*(.82 if e.phase>1 else 1.)

func label_for(e):
	if e.state=="aim" and e.action==RAM and e.phase>=2:return "Таран → второй удар    /    Уклоняйся дважды"
	if e.state=="aim" and e.action==SLAM and not e.followup and (e.retaliate or e.phase>=2):return "Удар → волна    /    Отойди, затем прыгай"
	if e.pressure>=4 and e.breath>0. and e.state=="stalk":return "Враг закрылся    /    Отступи на шаг"
	if e.reads>=1 and e.state=="stalk":return "Враг читает удар    /    Смени приём"
	match e.state:
		"broken":return "Стойкость сломлена    •    Урон ×1,68"
		"recover":return "Контратака    •    Урон ×1,38"
		"aim","attack":
			return ["Поезд    /    Сойди с путей","Таран    /    Шаг в сторону","Удар    /    Выйди из круга","Волна    /    Перепрыгни гребень","Водоворот    /    Выйди из круга"][e.action]
	if e.elite:return "Щит    /    Целься в прожектор"
	if e.flooded:return "Реликвия для боя в депо"
	return "Медный звон    /    +17% урона" if relic else "Бей в голову, чтобы сбить стойкость"

func update_hud(e):
	if g.map_view.visible or g.won or g.hp<=0:return
	plate.show();panel.show()
	meter.size.x=280.*clampf(e.guard/e.limit,0.,1.)
	hint.text=label_for(e)
	hint.modulate=Color.WHITE if e.state!="broken" else TIDE
	info.text="Фаза %d     •     %d / %d ОЗ"%[e.phase,e.hp,e.max]

func combat(e,dt,target):
	var p=e.node.position
	var dist=p.distance_to(target)
	e.life.hide();e.warn.hide()
	e.lockout=maxf(0.,e.lockout-dt)
	e.breath=maxf(0.,e.breath-dt)
	e.repeat_time=maxf(0.,e.repeat_time-dt)
	if e.repeat_time<=0.:
		e.reads=0
		if e.state=="stalk":e.retaliate=false
	e.protected_time=maxf(0.,e.protected_time-dt)
	if not e.big and (target.distance_to(e.home)>(17. if e.flooded else 20.) or not g.city.clear(p,target)):
		if active_id==e.id:hide_marks()
		e.missed+=dt
		e.state="stalk";e.cool=.75
		if e.missed>2.:
			e.hp=minf(e.max,e.hp+e.max*.055*dt)
			e.guard=0.
		var back=e.home-p
		if back.length()>.12:
			e.node.rotation.y=atan2(back.x,back.z)
			e.node.position=g.city.slide(p,back.normalized()*dt*3.3)
		e.mob.tick(dt,0.,false,back.length()>.12)
		return
	e.missed=0.
	var ratio=float(e.hp)/e.max
	var stage=e.phase+1 if e.signal else (e.phase if e.big else (2 if ratio<.52 else 1))
	if stage>e.phase:
		e.phase=stage
		if e.signal:
			e.signal=false
			e.chain=false;e.followup=false;e.retaliate=false
			transitions+=1
			e.stun=0.;e.bind_time=0.;e.guard=0.;e.lockout=1.69;e.protected_time=1.68
			arm(e,TRACK,target)
		g.soundbank.sound("cry",-7,.65,p)
		g.notify(["","",("Последний рейс    /    Два пути" if e.big else "Вторая фаза    /    Атаки ускорились"),"Третий звонок    /    Последний рейс"][stage])
	if e.stun>0. and e.protected_time<=0.:
		e.mob.tick(dt,0.,true,false)
		return
	e.timer-=dt
	match e.state:
		"stalk":
			e.cool-=dt
			var dir=target-p;dir.y=0.
			e.node.rotation.y=rotate_toward(e.node.rotation.y,atan2(dir.x,dir.z),dt*6.8)
			if e.cool<=0.:
				var pick=RAM
				if e.big:
					pick=[TRACK,RAM,SURF,SLAM,TRACK,SURF][e.serial%6]
					if pick==TRACK and dist<3.:pick=SLAM
				elif e.flooded:pick=[BELL,SURF,RAM,BELL,RAM][e.serial%5]
				else:pick=[RAM,SLAM,RAM,SURF][e.serial%4]
				if e.retaliate:pick=SLAM if dist<3.6 else RAM
				if pick==SLAM and dist>4.:pick=RAM
				if pick==RAM and dist<2.8:pick=SLAM
				arm(e,pick,target)
			elif dist>1.95:
				var speed=(3.47 if e.big else (4.38 if e.flooded else 2.81))+.29*(e.phase-1)
				e.node.position=g.city.slide(p,dir.normalized()*dt*speed)
			e.mob.tick(dt,0.,false,dist>1.95)
		"aim":
			var u=clampf(1.-e.timer/e.total,0.,1.)
			for n in warnings:
				if n.visible:n.material_override.set_shader_parameter("charge",u)
			e.mob.tick(dt,lerpf([.55,.37,.87,.69][e.kind],.04,u),false,false)
			if e.timer<=0.:release(e)
		"attack":
			attack(e,dt)
			e.mob.tick(dt,0.,false,e.action==RAM)
		"recover","broken":
			e.mob.tick(dt,0.,true,false)
			if e.timer<=0.:
				e.state="stalk"
				e.cool=.42 if e.phase==1 else (.24 if e.phase==2 else .16)
