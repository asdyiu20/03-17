extends Node3D
const Actor=preload("res://actor.gd")
const District=preload("res://district.gd")
var calls=preload("res://line03.gd").new()
var city=District.new()
var courier=preload("res://courier32.gd").new()
var stories=preload("res://stories27.gd").new()
var paper=preload("res://paper26.gd").new()
var trials=preload("res://trial25.gd").new()
const EAST=preload("res://east25.gd")
var film=preload("res://film22.gd").new()
var circuit=preload("res://circuit22.gd").new()
var platform=preload("res://platform21.gd").new()
var hero=Node3D.new()
var model=Actor.new()
var cam=Camera3D.new()
var ui=CanvasLayer.new()
var enemies=[]
var fallen=[]
func clear_fallen():
	for e in fallen:e.node.queue_free()
	fallen.clear()

const Ragdoll=preload("res://rag24.gd")
var hit_vector=Vector3.ZERO
var my_fall
var mate_fall
func fall_enemy(e,front):
	e.mob.fall(front)
	var impulse=e.node.global_basis.orthonormalized()*Vector3(e.mob.impact.x,0.,.94 if front else -.94)
	e.rag=Ragdoll.new()
	e.rag.begin(e.mob,self,false,impulse,e.mob.impact.y)
	e.node.get_child(0).hide()

func rise_team():
	if my_fall:
		my_fall.restore();my_fall=null
		gun.visible=not model.rogue;hero_shadow.show();hero.show()
	if mate_fall:
		mate_fall.restore();mate_fall=null
		mate_gun.show();partner_shadow.show()

func fall_team(dt):
	if hp<=0:
		if not my_fall:
			my_fall=Ragdoll.new()
			var impulse=hit_vector if hit_vector.length_squared()>.01 else -hero.global_basis.z
			my_fall.begin(model,self,true,impulse+walk_velocity*.19)
			planar=Vector3.ZERO
			hero.show();gun.hide();hero_shadow.hide()
		my_fall.step(dt)
		if not linked or mate_hp<=0 or my_fall.age<1.38:
			var center=my_fall.points[0].lerp(my_fall.points[1],.38)
			var goal=city.limit(center,center+Vector3(.32,1.77,3.15).rotated(UP,yaw),.08)
			cam.position=city.safe_camera(center,cam.position.lerp(goal,1.-exp(-dt*5.)),boss)
			if cam.position.distance_squared_to(center)>.02:cam.look_at(center)
	elif my_fall:
		my_fall.restore();my_fall=null;hero.show();gun.visible=not model.rogue;hero_shadow.show()
	if linked and mate_hp<=0:
		if not mate_fall:
			mate_fall=Ragdoll.new()
			mate_fall.begin(mate_model,self,true,-partner.global_basis.z+mate_walk_velocity*.19)
			mate_gun.hide();partner_shadow.hide()
		mate_fall.step(dt)
	elif mate_fall:
		mate_fall.restore();mate_fall=null;mate_gun.show();partner_shadow.show()

func tick_fallen(dt):
	for e in fallen.duplicate():
		e.mob.age+=dt
		e.rag.step(dt)
		if e.mob.age>17. and not e.big:
			var fade=smoothstep(17.,19.,e.mob.age)
			e.rag.mat.set_shader_parameter("fade",fade)
			for d in e.rag.decals:d.material_override.set_shader_parameter("strength",.68*(1.-fade))
		if e.mob.age>=19. and not e.big:
			fallen.erase(e)
			e.node.queue_free()

var fx=[]
var gadgets=[]
var hp=100.0
var energy=100.0
var souls=0
var lv=1
var kills=0
var next_spawn=.4
var pool=[]
var points_rng=RandomNumberGenerator.new()
var reward_label
var reward_time=0.
const GATE=Vector3(0,0,-60)
const TRIBUTES=[18,25,42,320]
const TYPES=["Служащий","Повар","Путеец","Машинист"]
var mixer=preload("res://volume.gd").new()
var result_art
var result_info
var pause_art
var radio=preload("res://air43.gd").new()
var radio_button
var loop_seconds=0.
var shortcuts=[]
var sheet=preload("res://sheet.gd").new()
var ranks=[0,0,0,0,0,0]
var mate_force=0
var mate_tech=0
var kits=2
func endurance():
	return 100+15*ranks[1]+(8 if paper.farewell else 0)+(12 if stories.g and stories.owns(3) else 0)
func heal():
	if hp<=0 or hp>=maxhp or kits<=0 or won:return
	kits-=1
	soundbank.sound("mag",-14,.91)
	hp=minf(maxhp,hp+alarms.healing()+(5 if courier.step==4 else 0)+(10 if stories.owns(1) else 0))
	notify("Аптечка   /   Осталось %d"%kits)
const MAX_RANK=10
func upgrade(i):
	if i<0 or i>=ranks.size() or hp<=0 or won or ranks[i]>=MAX_RANK or souls<price(i):return
	souls-=price(i)
	ranks[i]+=1
	soundbank.sound("click",-12,1.35)
	lv+=1
	if i==0:maxhp+=25
	if i==2:damage+=5
	hp=maxhp
	energy=endurance()
	notify("Уровень %d    /    %s +1"%[lv,sheet.list_titles[i]])
func wounds(value):
	return roundi(value*(1.-ranks[5]*.03))
func price(i:int,offset:int=0)->int:
	return 55+35*(ranks[i]+offset)
func cheapest_stat()->int:
	var best=-1
	for i in ranks.size():
		if ranks[i]<MAX_RANK and (best<0 or ranks[i]<ranks[best]):best=i
	return best
var mate_level=1
func population_limit(level,other=0):
	var team_level=level if other==0 else floori((level+other)*.5)
	return 3+clampi(floori((team_level-1)*.5),0,3)+int(other>0)

func trim_population():
	if boss:return
	var cap=population_limit(lv,mate_level if linked else 0)
	while enemies.size()>cap:
		var far=null
		for e in enemies:
			if e.elite or e.flooded or e.id==intercept.target_id:continue
			if far==null or e.node.position.distance_squared_to(hero.position)>far.node.position.distance_squared_to(hero.position):far=e
		if far==null:break
		enemies.erase(far)
		far.node.queue_free()

func director(dt):
	if boss or won:return
	next_spawn-=dt
	if next_spawn>0:return
	for e in enemies.duplicate():
		if e.elite or e.flooded or e.id==intercept.target_id:continue
		var near=target_for(e.node.position)
		if e.node.position.distance_to(near)>26 or (e.node.position.distance_to(near)>9. and not city.clear(e.node.position,near)):
			enemies.erase(e)
			e.node.queue_free()
	var cap=population_limit(lv,mate_level if linked else 0)
	if not linked:
		for e in enemies:
			if (e.elite or e.flooded) and hero.position.distance_to(e.home)<18.:
				next_spawn=1.8
				return
	var hunting=intercept.active and intercept.target_id<0
	if enemies.size()>=cap:
		if hunting:
			for e in enemies:
				if not e.elite and not e.flooded and not e.big and e.hp>0:
					intercept.mark(e)
					break
		next_spawn=1.5
		return
	var sites=[]
	var center=partner.position if linked and mate_hp>0 and (hp<=0 or points_rng.randf()<.5) else hero.position
	for z in range(-85 if center.x>33. else -57,32,4):
		for x in [-82.,-76.,-67.,-63.,-53.,-48.,-41.,-36.,-30.,-17.,-2.,1.7,17.,30.,36.,41.,51.,57.,60.,70.,77.,84.,88.]:
			if absf(center.x-x)>20.:continue
			var p=Vector3(x+points_rng.randf_range(-.92,.92),0,z+points_rng.randf_range(-1.,1.))
			var dist=p.distance_to(center)
			if linked and minf(p.distance_to(hero.position),p.distance_to(partner.position))<10.5:continue
			if dist<10.5 or dist>19.5:continue
			if p.x< -45.:
				if p.z< -52. or p.z>32.:continue
				if circuit.flags&3==3 and circuit.flags&4==0 and p.distance_to(circuit.CENTER)<17.:continue
			elif p.x>47.:
				if p.z< -84. or p.z> -17.5 or p.distance_to(EAST.CENTER)<14. and not trials.drowned:continue
			elif absf(p.x)>21. and (absf(p.z+.5)<.55 or p.z< -54.):continue
			elif p.z< -60.:continue
			if city.walls.any(func(w):return w.grow(.4).has_point(p)):continue
			if not city.clear(p,p+Vector3(.1,0,.1)):continue
			if enemies.any(func(e):return e.node.position.distance_to(p)<4.8):continue
			if city.clear(center,p):
				sites.append(p)
				if dist>13.:sites.append(p)
	if sites.is_empty():
		next_spawn=.8
		return
	if pool.is_empty():
		pool=[0,0,1,1,2]
		pool.shuffle()
	var p=sites[points_rng.randi_range(0,sites.size()-1)]
	if hunting:
		spawn(p,false,intercept.ORDER[intercept.stage])
		intercept.mark(enemies.back())
	else:
		spawn(p,false,pool.pop_back())
	var interval=4.8-.38*(cap-3)+.36*maxi(0,enemies.size()-2)
	if grid_run.active:interval*=.69
	next_spawn=points_rng.randf_range(interval-.55,interval+.55)

func enter_depot():
	if boss or guest or hero.position.distance_to(GATE)>3.4:return
	if not circuit.complete():
		notify("Депо закрыто    /    "+circuit.task());return
	clear_fallen()
	for e in enemies:e.node.queue_free()
	for g in gadgets:g.node.queue_free()
	gadgets.clear();enemies.clear()
	intercept.cash()
	intercept.finish()
	grid_run.active=false
	grid_run.world.hide()
	traps.world.hide()
	traps.hide()
	replay.reset_loop()
	grid_run.hide()
	boss=true
	field.reset()
	trials.reset()
	ray_local.stop();ray_mate.stop();mate_end=null
	wired_fx.reset()
	calls.freeze=0.;calls.ttl=0.;calls.ping_left=0.
	turret=0;land();raised=0;boost=0
	yaw=0;pitch=.035
	hero.position=Vector3(80,0,9.3)
	hero.rotation.y=PI
	spawn(Vector3(80,0,-5),true,3)
	if hosting and linked:
		enemies[0].hp=1400;enemies[0].max=1400
		change_area()
	notify("ДЕПО 03   /   Обратного пути нет")

var damage=32
var ray_local=preload("res://channel22.gd").new()
var ray_mate=preload("res://channel22.gd").new()
var mate_end=null
var ray_delay=0.
var ammo=8
var magazines=[8,2]
var queued_shot=false
var held_trigger=false
var facing_lean=0.
func capacity():
	return 2 if gun.short else (100 if model.mage else 8)

func swap_weapon():
	if model.rogue:return
	if cooldown>.03 or reload_time>0 or stab>.01 or jump_left>0:return
	magazines[int(gun.short)]=ammo
	gun.short=not gun.short
	soundbank.sound("click",-10)
	ammo=magazines[int(gun.short)]
	gun.swap=1.
	cooldown=.32
	raised=.0
	if model.mage:notify("ВЕЕР    /    9 м" if gun.short else "ЛУЧ    /    15 м")
	else:notify("ОБРЕЗ    /    12 калибр" if gun.short else "ПИСТОЛЕТ    /    .45")

func animate_upper(body,weapon,dt,loading,melee,aiming):
	if body.rogue:
		blade.pose(dt)
		return
	var phase=1.-loading/(1.58 if weapon.short else .95)
	var swing=1.-melee/.74
	weapon.reload_phase=sin(PI*clampf(phase,0.,1.)) if loading>0 else 0.
	weapon.strike=sin(PI*clampf(swing,0.,1.)) if melee>0 else 0.
	if loading>0:body.combat_pose(dt,272,phase,smoothstep(0.,.16,phase)*(1.-smoothstep(.85,1.,phase)))
	elif melee>0:body.combat_pose(dt,304,swing,smoothstep(0.,.16,swing)*(1.-smoothstep(.68,1.,swing)))
	elif aiming and weapon.short:body.combat_pose(dt,336,body.clock/32.,1.)
	else:body.combat_pose(dt,body.action_start,body.action_time/31.,0.)
	var elev=(mate_pitch if body==mate_model else pitch) if aiming and melee<=0. and loading<=0. else 0.
	body.elevation=lerpf(body.elevation,clampf(elev,-.87,1.)-weapon.kick*(.26 if weapon.short else .14),1.-exp(-dt*23.))
	weapon.tick(dt,aiming or loading>0,body)

var reload_time=0.
var zoom=0.
var maxhp=100
var yaw=0.0
var pitch=.043
var jump_left=0.
var jump_base=0.
var jump_peak=.78
var drop_speed=0.

func begin_jump():
	jump_base=hero.position.y
	jump_peak=1.64 if jump_base<.1 and city.deck(hero.position,2.15)>0 else .78
	jump_left=JUMP_TIME

func travel(delta,dt):
	var p=hero.position
	var air=clampf((1.-jump_left/JUMP_TIME-.11)/.69,0.,1.)
	if jump_left>0:
		p.y=jump_base+4.*jump_peak*air*(1.-air)
		if air>.5:p.y=maxf(p.y,city.deck(p,.235))
	p=city.foot_slide(p,delta)
	var floor_y=city.deck(p,.235)
	if city.STORES.tier(p)>=0 and floor_y>0. and jump_left<=0 and absf(floor_y-p.y)<.42:p.y=floor_y
	if jump_left>0 and air>.5 and p.y<=floor_y+.001:
		jump_left=0.
		p.y=floor_y
	if jump_left<=0:
		drop_speed+=dt*22.
		p.y=maxf(floor_y,p.y-drop_speed*dt)
		if p.y<=floor_y:drop_speed=0.
	else:drop_speed=0.
	hero.position=p

var planar=Vector3.ZERO
const JUMP_TIME=.79
func land():
	jump_base=0.;jump_peak=.78;drop_speed=0.
	jump_left=0.
	planar=Vector3.ZERO
	walk_velocity=Vector3.ZERO
	model.position=Vector3.ZERO
	model.rotation.x=0.
var cooldown=0.0
var hit=0.0
var turret=0.0
var boss=false
var won=false
var secret=false
var prize
var start=true
var paused=false
var clock=0.0
var msg_timer=0.0
var menu
var hud
var health
var stamina
var stats
var equipment
var medicine
var skill_lines=[]
var goal_text
var goal_fill
var goal_track
var talents=[]
var hint
var guidance
var controls
var task
var message
var bar
var pulse=3.0
var hazard
var title
var damage_layer
var gun
var rain
var soundbank=preload("res://foley.gd").new()
var emp=0.0
var surge=0.0
var boost=0.0
var stab=0.0
var raised=0.0
var staged
const Sentry=preload("res://turret.gd")
const Pistol=preload("res://pistol.gd")
const Survivor=preload("res://survivor.gd")
var intro_cam=0.0
const IVORY=Color("f6ead8")
const RED=Color("dc795b")
const MINT=Color("ddc595")
const BLACK=Color("0c101c")
const UP=Vector3.UP

func block(parent,pos,size,col,tilt=0.0):
	var m=MeshInstance3D.new()
	m.mesh=city.cube
	m.material_override=city.mat(col)
	parent.add_child(m)
	m.position=pos
	m.scale=size
	m.rotation.z=tilt
	return m

func panel(parent,x,y,w,h,col):
	var a=ColorRect.new()
	parent.add_child(a)
	a.position=Vector2(x,y)
	a.size=Vector2(w,h)
	a.color=col
	a.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return a

func label(parent,t,x,y,size,c=IVORY,width=0):
	var a=Label.new()
	parent.add_child(a)
	a.position=Vector2(x,y)
	a.text=t
	a.add_theme_font_override("font",Ink.typeface())
	a.add_theme_font_size_override("font_size",size)
	a.add_theme_color_override("font_color",c)
	if c!=BLACK:a.add_theme_color_override("font_shadow_color",Color(0,0,0,.7))
	a.add_theme_constant_override("shadow_offset_y",2)
	if width:
		a.size.x=width
		a.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	return a

var zone
var map_view
var cases=[]
var aid_bags=[]
func add_aid(p):
	var bag=Node3D.new()
	add_child(bag)
	aid_bags.append(bag)
	bag.position=p
	block(bag,Vector3.ZERO,Vector3(.53,.37,.31),Color("ae392d"))
	block(bag,UP*.206,Vector3(.22,.067,.046),Color("313235"))
	for s in [-1,1]:
		for wh in [Vector3(.237,.066,.016),Vector3(.066,.24,.016)]:
			block(bag,Vector3(0,0,.159*s),wh,Color("fff7de"))

var collected=0
var charm=false
var grace=0.0
var charm_label

func suffer(amount,origin=null,attacker=null):
	if grace>0 or hp<=0:return false
	hit_vector=Vector3.ZERO if origin==null else (hero.position-origin)*Vector3(1,0,1)
	hit_vector=hit_vector.normalized()
	if model.rogue and blade.blocking and energy>=12 and -hit_vector.dot(hero.basis.z)>.15:
		if blade.deflect(attacker):return true
		energy-=12
		amount*=.24
		soundbank.sound("click",-6,.85)
	var lost=wounds(amount*radio.incoming())
	hp=maxf(0,hp-lost)
	if lost>0:grid_run.damaged()
	if hp==0 and not linked and radio.picked[2]==6 and not radio.spent:
		radio.spent=true
		hp=ceil(maxhp*.45)
		energy=endurance()
		grace=2.
		notify("103.1 FM   /   Вторая жизнь")
	if hp==0 and charm:
		charm=false
		hp=ceil(maxhp*.30)
		grace=2.0
		energy=endurance()
		notify("ОМАМОРИ   /   Оберег разорван. Отходи!")
	return false
var rewards=["Аптечный набор   +25 к максимуму ОЗ","Усиленная пружина   +8 урона","Термос   +55 душ","Ключ дежурного   +36 душ","Бирка техника   +36 душ","Старый бронежилет   +15 к максимуму ОЗ","Касса рынка   +75 душ","Затвор   +4 урона","Полевая сумка   +20 к максимуму ОЗ","Список пропавших   +85 душ","Талисман у храма   +90 душ","Плёнка из фотоателье   +50 душ","Билет на ночной рейс   +50 душ","Запас повара   +70 душ","Жетон грузчика   +20 к максимуму ОЗ","Обмотка маяка   +6 урона","Касса аукциона   +95 душ"]
func add_case(pos):
	var n=Node3D.new()
	add_child(n)
	n.position=pos
	block(n,Vector3.ZERO,Vector3(.58,.34,.39),Color("654f36"))
	block(n,UP*.13,Vector3(.61,.052,.42),MINT)
	for x in [-.19,.19]:block(n,Vector3(x,0,0),Vector3(.055,.36,.405),Color("27261e"))
	for k in [-1,1]:
		block(n,Vector3(0,0,.203*k),Vector3(.1,.125,.02),MINT)
		block(n,Vector3(.3*k,0,0),Vector3(.021,.125,.1),MINT)
	cases.append(n)

func collect():
	for bag in aid_bags:
		if not bag.visible or hero.position.distance_to(bag.position)>1.64:continue
		if not city.clear(hero.position+UP*.95,bag.position+UP*.41+Vector3.FORWARD*.42):continue
		bag.hide()
		kits+=1
		notify("Полевая аптечка   +1     /     H")
	for i in cases.size():
		var n=cases[i]
		if not n.visible:continue
		n.position.y=.38+.055*sin(clock*2.7+i)
		if hero.position.distance_to(n.position)>1.24 or not city.clear(hero.position,n.position):continue
		n.hide()
		collected+=1
		match i:
			0:maxhp+=25;hp=maxhp
			1:damage+=8
			2:souls+=55
			3,4:souls+=36
			5:maxhp+=15;hp+=15
			6:souls+=75
			7:damage+=4
			8:maxhp+=20;hp+=20
			9:souls+=85
			10:souls+=90
			11,12:souls+=50
			13:souls+=70
			14:maxhp+=20;hp+=20
			15:damage+=6
			16:souls+=95
		notify(rewards[i])
		if collected==3:
			charm=true
			notify(rewards[i]+"   +   ОМАМОРИ  /  защита от смерти")

const ARC=Color("82f3ff")
const Ink=preload("res://ink34.gd")
var hud_art
var detail_hud=Control.new()
var quiet=preload("res://quiet35.gd").new()
var net_panel
var selector=preload("res://selector44.gd").new()
var skill_names=[]
var blade
func switch_body(old,as_mage,sword=false):
	if old.mage==as_mage and old.rogue==sword:return old
	var body=Actor.new(as_mage,sword)
	old.get_parent().add_child(body)
	old.hide()
	old.queue_free()
	return body

func choose(wired,sword=false):
	if not start or joining:return
	wired_fx.reset()
	model=switch_body(model,wired,sword)
	gun.visible=not sword
	if sword:
		if not model.has_node("Katana"):
			blade=preload("res://blade29.gd").new()
			blade.name="Katana"
			blade.g=self
			model.add_child(blade)
		blade.reset()
		blade.pose(0.)
	magazines=[100 if wired else 8,2];ammo=capacity()
	if staged:staged.visible=not wired and not sword
	hud_art.who=2 if sword else int(wired)
	hud_art.queue_redraw()
	selector.pick(hud_art.who)
	for i in 3:skill_names[i].text=(["Цепь","Стазис","Резонанс"] if wired else ["Турель","Импульс","Форсаж"])[i]
	if sword:
		for i in 3:skill_names[i].text=["Вихрь","Тень","Азарт"][i]
	else:gun.tick(.0,false,model)

var wired_fx=preload("res://wired_fx.gd").new()

@rpc("authority","call_remote","reliable")
func spell_fx(round_id,points,mode):
	if round_id!=epoch:return
	wired_fx.emit_spell(mode,points)
	soundbank.sound(["spark","fork","seal","wake","fan"][mode],-8,1.,points[0]-UP)

func send_spell(points,mode):
	spell_fx(epoch,points,mode)
	if hosting and linked:spell_fx.rpc(epoch,points,mode)

@rpc("authority","call_remote","reliable")
func no_signal(round_id):
	if round_id==epoch:
		turret=0.
		notify("ЦЕПЬ   /   Нет цели в пределах 14 м")

func cast_spell(mode):
	var p=hero.position+UP*1.14
	var points=[]
	var power=damage*(1.+.12*(mate_tech if firing_remote else ranks[4]))
	var pool_left=enemies.duplicate()
	for j in (4 if mode==1 else pool_left.size()):
		var best=null
		var reach=(14. if j==0 else 7.) if mode==1 else 6.
		var score=INF
		for e in pool_left:
			if e.rise>.26:continue
			var q=e.node.position+UP
			var length=p.distance_to(q)
			var rank=length-(16. if mode==1 and e.mark_time>0 else 0.)
			if length<=reach and rank<score and city.bullet_limit(p,q).distance_to(q)<.02:
				best=e;score=rank
		if best==null:break
		pool_left.erase(best)
		var dest=best.node.position+UP
		points.append(p);points.append(dest)
		if mode==1:
			p=dest
			var overload=best.mark_time>0
			best.mark_time=0.
			hurt(best,power*2.15*pow(.8,j)*(1.5 if overload else 1.))
		else:
			best.bind_time=1.1 if trials.dangerous(best) else 3.8
			best.stun=maxf(best.bind_time,best.stun)
			best.wind=0.;best.warn.hide()
			hurt(best,power*.94)
	if mode==1:
		if points.is_empty():
			if firing_remote:
				action_cd[2]=0.
				no_signal.rpc(epoch)
			else:no_signal(epoch)
			return
		points[0]=gun.muzzle()
	else:points=[hero.position+UP*.07]
	send_spell(points,mode)

# A single cone test per enemy. World geometry clips both hits and their ribbons.
func cast_fan(muzzle,dir,blocked):
	var points=[]
	var center=hero.position+UP*1.18
	var half_angle=deg_to_rad(34.-zoom*12.)
	var facing=Vector3(dir.x,0,dir.z).normalized()
	var count=0
	if not blocked:
		for e in enemies.duplicate():
			if e.rise>.26:continue
			var target=e.node.position+UP*1.06
			var delta=target-center
			var dist=delta.length()
			if dist>9. or Vector3(delta.x,0,delta.z).normalized().dot(facing)<cos(half_angle):continue
			if city.bullet_limit(muzzle,target).distance_to(target)>.03:continue
			count+=1
			points.append(muzzle);points.append(target)
			e.mark_time=6.
			if not e.big and not e.elite and not e.flooded:
				e.stun=maxf(e.stun,.46);e.wind=0.;e.warn.hide()
				e.node.position=city.slide(e.node.position,Vector3(delta.x,0,delta.z).normalized()*.44)
			hurt(e,damage*lerpf(2.45,1.12,smoothstep(1.7,9.,dist)))
	for i in 5:
		var ray=dir.rotated(UP,(i-2)*half_angle*.5)
		points.append(muzzle)
		points.append(city.bullet_limit(muzzle,muzzle+ray*(.14 if blocked else 9.)))
	if count>0:
		if firing_remote:confirm_hit.rpc(epoch,false)
		else:confirm_hit(epoch,false)
	send_spell(points,4)
	gun.kick=.8;raised=.58

func layout():
	add_child(ui)
	hud=Control.new()
	ui.add_child(hud)
	hud.add_child(quiet)
	quiet.setup(self)
	hud.add_child(detail_hud)
	detail_hud.hide()
	hud_art=Ink.mount(detail_hud,1)
	charm_label=label(hud,"",48,170,15,Ink.JADE)
	reward_label=label(hud,"",48,141,18,Ink.GOLD)
	stats=label(detail_hud,"",91,31,17)
	goal_text=label(detail_hud,"",92,54,13,Ink.JADE)
	goal_track=panel(detail_hud,34,131,341,3,Ink.LINE)
	goal_fill=panel(goal_track,0,0,0,3,Ink.JADE)
	panel(detail_hud,83,81,284,10,Color("4a3032"))
	health=panel(detail_hud,83,81,284,10,Color("fb7258"))
	panel(detail_hud,83,105,284,6,Color("313f45"))
	stamina=panel(detail_hud,83,105,284,6,Ink.JADE)
	for j in range(1,5):
		panel(detail_hud,83+j*56.8,104,2,8,Ink.INK)
		panel(detail_hud,83+j*56.8,81,1,10,Color(.02,.05,.07,.45))
	equipment=label(detail_hud,"",1033,618,21,IVORY,191)
	medicine=label(detail_hud,"",1033,658,16,Ink.JADE,191)
	task=label(detail_hud,"",857,31,17,IVORY,371)
	zone=label(detail_hud,"",825,60,14,Ink.GOLD,412)
	hint=label(detail_hud,"",30,668,13,IVORY,525)
	guidance=Ink.panel_at(hud,38,216,316,348,Color("09151ef5"),Ink.GOLD)
	panel(guidance,0,0,3,348,MINT)
	label(guidance,"УПРАВЛЕНИЕ",22,13,16,MINT)
	controls=label(guidance,"",22,46,16)
	guidance.hide()
	for i in 3:
		var x=30+i*177
		var keycap=label(detail_hud,["Z","X","C"][i],x+9,619,18,Ink.INK,28)
		keycap.add_theme_constant_override("shadow_offset_y",0)
		skill_names.append(label(detail_hud,["Турель","Импульс","Форсаж"][i],x+46,621,16))
		talents.append(label(detail_hud,"",x+119,621,15,Ink.JADE,43))
		skill_lines.append(panel(detail_hud,x,654,161,2,Ink.JADE))
	message=label(hud,"",0,552,18,Ink.PAPER,1280)
	var boss_back=panel(hud,481,4,318,39,Color(.026,.036,.047,.92))
	boss_back.name="BossBack"
	title=label(hud,"МАШИНИСТ   /   СТАНЦИЯ 03",0,9,16,RED,1280)
	bar=panel(hud,500,33,280,6,RED)
	damage_layer=panel(hud,0,0,1280,720,Color(1,.1,.1,0))
	map_view=preload("res://plan.gd").new()
	map_view.scene=self
	map_view.z_index=8
	reticle=Control.new()
	reticle.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hud.add_child(reticle)
	reticle.draw.connect(draw_sight)
	hud.add_child(map_view)
	map_view.hide()
	menu=Control.new()
	ui.add_child(menu)
	selector.setup(menu)
	choose(false)
	hud.hide()

var brass_fx=preload("res://ballistics23.gd").new()
var alarms=preload("res://alarm23.gd").new()
var debris=preload("res://debris23.gd").new()
var field=preload("res://field42.gd").new()
var confirm_menu=false
var replay=preload("res://echo50.gd").new()
var traps=preload("res://ambush51.gd").new()
var grid_run=preload("res://blackout49.gd").new()
var tuner=preload("res://tuner48.gd").new()
var signal_fx=preload("res://signal47.gd").new()
var intercept=preload("res://intercept47.gd").new()
var exit_result=Button.new()
const MENU_TEXT="Меню   /   Сменить героиню"

func start_route():
	if selector.timed:launch_intercept()
	else:play_now()

func launch_intercept():
	if not start or joining or net_panel.visible or mixer.visible:return
	play_now()
	intercept.begin()

func menu_caption():
	var caption="Ещё раз  /  Сбросить прогресс" if confirm_menu else MENU_TEXT
	shortcuts[3].text=caption
	exit_result.text=caption

func resume_loop():
	if not paused or linked or not pause_art.visible:return
	paused=false
	held_trigger=true
	queued_shot=false
	msg_timer=0
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func return_menu():
	if linked or start or not (pause_art.visible or result_art.visible):return
	if not confirm_menu:
		confirm_menu=true
		menu_caption()
		return
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	get_tree().reload_current_scene.call_deferred()

func _ready():
	points_rng.randomize()
	for k in 4:Survivor.load_type(k)
	add_child(city)
	var memorial=preload("res://memorial30.gd").new()
	add_child(memorial)
	memorial.setup(self)
	add_child(preload("res://shopcloth30.gd").new())
	add_child(platform)
	add_child(ray_local);add_child(ray_mate)
	add_child(wired_fx);wired_fx.setup(self)
	for i in [0,2,1,3]:add_case(city.caches[i])
	add_case(Vector3(-18,.4,-12))
	add_case(Vector3(18,.4,-47))
	for pos in [Vector3(-36.6,.4,-20),Vector3(-42.3,.4,-40),Vector3(42.4,.4,-26),Vector3(29.8,.4,-48),Vector3(0,.4,29),Vector3(-26,.4,16.3),Vector3(41,.4,5)]:add_case(pos)
	for pos in EAST.LOOT:add_case(pos)
	for pos in [Vector3(12.29,.806,25.25),Vector3(-13,.226,24.3),Vector3(42,.226,-18.45)]:add_aid(pos)
	add_child(hero)
	hero.add_child(model)
	hero_shadow=shadow(hero,.46)
	hazard=Node3D.new()
	add_child(hazard)
	for k in 36:
		var t=k*TAU/36
		block(hazard,Vector3(2.24*sin(t),.047,2.24*cos(t)),Vector3(.39,.028,.12),Color("ffb44d")).rotation.y=t
	hazard.hide()
	gun=Pistol.new()
	hero.add_child(gun)
	staged=Sentry.new()
	add_child(staged)
	shadow(staged,.72)
	staged.position=Vector3(-.72,0,2.77)
	staged.rotation.y=-.35
	staged.tick(.58)
	add_child(cam)
	cam.fov=52
	cam.near=.04
	selector.mount_lens(cam)
	cam.current=true
	layout()
	prize=Node3D.new()
	add_child(prize)
	prize.position=Vector3(4,.67,-25)
	block(prize,Vector3.ZERO,Vector3(.38,.38,.38),Color("ffba56"),PI/4)
	block(prize,UP*.36,Vector3(.025,1.7,.025),IVORY)
	rain=CPUParticles3D.new()
	add_child(rain)
	rain.amount=680
	rain.lifetime=1.1
	rain.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents=Vector3(8,1,11)
	rain.direction=Vector3(-.13,-1,0)
	rain.spread=2
	rain.initial_velocity_min=10
	rain.initial_velocity_max=13
	rain.mesh=BoxMesh.new()
	rain.mesh.size=Vector3(.009,.17,.009)
	rain.mesh.material=city.mat(Color("7f92a4"))
	soundbank.g=self
	add_child(soundbank)
	add_child(field)
	field.setup(self)
	reset()
	var grade=ColorRect.new()
	add_child(grade)
	grade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	grade.size=Vector2(1280,720)
	var cm=ShaderMaterial.new()
	var screen_pass=Shader.new()
	screen_pass.code="""shader_type canvas_item;
uniform float delay_mix=0.;
uniform sampler2D previous_pass : hint_screen_texture,filter_nearest;
void fragment(){
 vec2 uv=SCREEN_UV;
 vec2 pixel=(floor(uv*vec2(768.,432.))+.5)/vec2(768.,432.);
 vec3 col=texture(previous_pass,pixel).rgb;
 // Keep the character out of the falloff at normal camera distances.
 float vignette=1.-.435*smoothstep(.375,.735,length(uv-.5));
 float grain=fract(sin(dot(floor(pixel*vec2(768.,432.)),vec2(12.9898,78.233)))*43758.5453);
 vec3 halo=vec3(0.);
 for(int i=0;i<8;i++){
  float a=float(i)*2.39996;
  vec2 offset=vec2(cos(a),sin(a))*(2.+float(i)*1.28)/vec2(768.,432.);
  vec3 b=texture(previous_pass,pixel+offset).rgb;
  // Only highlights should bloom. Diffuse skin used to illuminate itself.
  halo+=b*smoothstep(.785,.962,max(b.r,max(b.g,b.b)));
 }
 col+=halo*.052;
 col=col*(.99+grain*.042)*vignette;
 float lum=dot(col,vec3(.299,.587,.114));
 vec3 ghost=vec3(.43,.88,.95)*lum+vec3(.025,.073,.105)*pow(length(uv-.5)*1.6,2.);
 ghost+=.027*sin(uv.y*1260.+TIME*16.);
 col=mix(col,ghost,.82*delay_mix);
 COLOR=vec4(floor(col*62.+grain)/62.,1.);
}"""
	cm.shader=screen_pass
	grade.material=cm
	calls.name="Line03";add_child(calls);calls.setup(self,cm)
	
	circuit.name="WestCircuit";add_child(circuit);circuit.setup(self)
	add_child(trials);trials.setup(self)
	add_child(paper);paper.setup(self)
	alarms.name="StreetAlarms";add_child(alarms);alarms.setup(self)
	add_child(debris);debris.setup(self)
	add_child(brass_fx);brass_fx.setup(self)
	ui.add_child(film);film.setup(self)
	network_ui()
	add_child(stories);stories.setup(self)
	add_child(courier);courier.setup(self)
	sheet.g=self;sheet.layer=8;add_child(sheet)
	add_child(mixer)
	mixer.setup(self)
	var volume_button=Button.new()
	menu.add_child(volume_button)
	Ink.style(volume_button)
	volume_button.position=Vector2(80,607)
	volume_button.size=Vector2(163,37)
	volume_button.text="F2   /   Настройки"
	volume_button.pressed.connect(mixer.toggle)
	setup_studio()
	ui.add_child(radio)
	radio.setup(self)
	pause_art=preload("res://pause45.gd").new()
	hud.add_child(pause_art)
	pause_art.setup(self)
	var resume_button=Button.new()
	pause_art.add_child(resume_button)
	resume_button.position=Vector2(475,463)
	resume_button.size=Vector2(300,47)
	resume_button.text="Esc     Продолжить"
	Ink.style(resume_button,true)
	resume_button.pressed.connect(resume_loop)
	radio_button=Button.new()
	pause_art.add_child(radio_button)
	radio_button.position=Vector2(787,463)
	radio_button.size=Vector2(300,47)
	Ink.style(radio_button)
	radio_button.pressed.connect(radio.open_panel)
	pause_art.hide()
	result_art=Ink.mount(hud,7)
	result_art.z_index=9
	result_info=label(result_art,"",441,361,18,Ink.PAPER)
	result_art.hide()
	for i in 4:
		var b=Button.new()
		pause_art.add_child(b)
		b.position=Vector2(475+312*(i%2),521+48*floori(i/2.))
		b.size=Vector2(300,39)
		b.text=["L    Развитие","I    Инвентарь","F2    Настройки",MENU_TEXT][i]
		b.add_theme_font_size_override("font_size",15)
		b.focus_mode=Control.FOCUS_NONE
		Ink.style(b)
		b.pressed.connect(return_menu if i==3 else (mixer.toggle if i==2 else sheet.display.bind(i+1)))
		b.hide()
		shortcuts.append(b)
	hud.add_child(grid_run)
	grid_run.setup(self)
	hud.add_child(replay)
	replay.setup(self)
	hud.add_child(traps)
	traps.setup(self)
	hud.add_child(intercept)
	intercept.setup(self)
	ui.add_child(tuner)
	tuner.setup(self)
	add_child(signal_fx)
	signal_fx.setup(self)
	result_art.add_child(exit_result)
	exit_result.position=Vector2(724,445)
	exit_result.size=Vector2(295,43)
	Ink.style(exit_result)
	exit_result.pressed.connect(return_menu)
	menu_caption()
	if "--test-host" in OS.get_cmdline_user_args() or "--test-guest" in OS.get_cmdline_user_args():pair_test()
	if "--convert52" in OS.get_cmdline_user_args() and DisplayServer.get_name()=="headless":
		add_child(load("res://export52.gd").new())
	elif "--check" in OS.get_cmdline_user_args():self_test()
	
	

func reset():
	interaction.clear()
	grid_run.clear_loop()
	traps.reset_loop()
	replay.reset_loop()
	if intercept.g:intercept.finish()
	loop_seconds=0.
	radio.reset()
	field.reset()
	map_view.jobs.tracked=-1
	quiet.restart()
	if courier.g:courier.reset_loop()
	if model.rogue:blade.reset()
	trials.reset()
	hit_vector=Vector3.ZERO
	rise_team()
	ray_local.stop();ray_mate.stop();mate_end=null;ray_delay=0.
	wired_fx.reset()
	calls.reset()
	circuit.reset()
	paper.ttl=0.
	if alarms.game!=null:alarms.reset();debris.reset();brass_fx.reset()
	charm=collected>=3
	grace=0.0
	kits=2
	for bag in aid_bags:bag.show()
	if sheet.page:sheet.display(0)
	clear_fallen()
	for e in enemies:e.node.queue_free()
	for g in gadgets:g.node.queue_free()
	enemies.clear()
	gadgets.clear()
	hero.position=Vector3(0,0,4)
	plant_shadow(hero,hero_shadow)
	hero.rotation.y=0 if start else PI
	yaw=0
	pitch=.043
	hp=maxhp
	queued_shot=false;magazines=[100 if model.mage else 8,2];ammo=capacity();reload_time=0;zoom=0;cooldown=0
	energy=endurance()
	turret=0;emp=0;surge=0;boost=0;stab=0;raised=0
	land()
	hit=0
	kills=0
	boss=false
	pulse=3
	hazard.hide()
	won=false
	revive_in=8.
	pool.clear();next_spawn=3.
	reward_time=0;reward_label.text=""
func spawn(p,big,kind=0,elite=false,flooded=false):
	var n=Node3D.new()
	add_child(n)
	n.position=p
	shadow(n,.49)
	var scale_factor=[1.,.96,1.08,1.23][kind]
	if elite:scale_factor=1.29
	if flooded:scale_factor=1.33
	if big and not linked:scale_factor=1.42
	n.scale=Vector3.ONE*scale_factor
	var mob=Survivor.new()
	n.add_child(mob)
	mob.build(big,kind,elite,flooded)
	if elite:mob.mat.set_shader_parameter("warden",true)
	n.rotation.y=atan2(hero.position.x-p.x,hero.position.z-p.z)
	var life=block(n,UP*2.12,Vector3(.86,.045,.02),RED)
	if big:life.hide()
	var warn=Node3D.new()
	n.add_child(warn)
	var radius=1.95 if big else 1.57
	for j in 28:
		var t=j*TAU/28
		var m=block(warn,Vector3(sin(t)*radius,.04,cos(t)*radius),Vector3(.3,.02,.067),RED)
		m.rotation.y=t
	warn.hide()
	var points=[62,46,136,870][kind]
	if elite:points=820 if linked else 1690
	if flooded:points=1460
	if big and not linked:points=3800
	serial+=1
	enemies.append({"id":serial,"kind":kind,"elite":elite,"flooded":flooded,"rise":.67 if not big else 0.,"mob":mob,"node":n,"hp":points,"max":points,"big":big,"cd":.3,"wind":0.0,"warn":warn,"life":life,"range":radius*scale_factor,"home":p,"stun":0.0,"mark_time":0.,"bind_time":0.})
	if big or elite or flooded:trials.prepare(enemies.back())

var studio=Control.new()
var motion_label
var actor_label
var rate_label
var pose_index=1
var slow_view=false
var held_frame=false
var turn_angle=1.30
var view_distance=3.02
var sprint_tired=false

func setup_studio():
	var btn=Button.new()
	menu.add_child(btn)
	Ink.style(btn)
	btn.position=Vector2(253,607)
	btn.size=Vector2(180,37)
	btn.text="F3   /   Движения"
	btn.focus_mode=Control.FOCUS_NONE
	btn.pressed.connect(show_studio)
	ui.add_child(studio)
	studio.hide()
	Ink.panel_at(studio,46,43,331,148,Color("0c151df3"),Ink.JADE)
	panel(studio,46,43,4,148,MINT)
	label(studio,"03:17     /     ПРОСМОТР ДВИЖЕНИЙ",69,62,14,MINT)
	actor_label=label(studio,"",68,87,28)
	motion_label=label(studio,"",69,139,17)
	rate_label=label(studio,"",1007,51,17,MINT,217)
	panel(studio,46,618,1188,86,Color(.02,.026,.037,.92))
	label(studio,"1  Курису     2  Лейн     3  Акаме      Пробел  Поза / Шаг / Бег          Shift  Замедление          P  Пауза          →  Кадр на паузе",50,631,17,IVORY,1180)
	label(studio,"R  Падение / Встать      •      F  Выстрел / Удары Акаме      •      ЛКМ  Поворот      •      Колесо  Зум      •      Esc  Меню",50,666,15,MINT,1180)

var studio_rag
var studio_shot=0.
func clear_demo():
	if model.rogue:blade.reset()
	if studio_rag:
		studio_rag.restore();studio_rag=null
		gun.visible=not model.rogue;hero_shadow.show()
	studio_shot=0.
	model.elevation=0.
	gun.kick=0.;gun.aim=0.
	brass_fx.reset()

func show_studio():
	selector.dragging=false
	if not start or joining or mixer.visible:return
	address.release_focus()
	menu.hide()
	selector.clear_lens(self)
	studio.show()
	staged.hide()
	pose_index=1;slow_view=false;held_frame=false
	turn_angle=1.30;view_distance=3.02
	model.clock=0.
	model.blend=1.;model.sprint=0.;model.cadence=0.

func studio_input(e):
	if e is InputEventMouseMotion and e.button_mask&MOUSE_BUTTON_MASK_LEFT:
		turn_angle+=e.relative.x*.012
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_WHEEL_UP:view_distance=maxf(.82,view_distance-.16)
		if e.button_index==MOUSE_BUTTON_WHEEL_DOWN:view_distance=minf(3.2,view_distance+.16)
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode in [KEY_ESCAPE,KEY_F3,KEY_1,KEY_2,KEY_3,KEY_SPACE]:clear_demo()
		match e.keycode:
			KEY_R:
				if studio_rag:clear_demo()
				else:
					clear_demo()
					studio_rag=Ragdoll.new()
					studio_rag.begin(model,self,true,-hero.global_basis.z+hero.global_basis.x*.32)
					gun.hide();hero_shadow.hide()
					held_frame=false
			KEY_F:
				if model.rogue and not studio_rag:
					held_frame=false
					blade.demo()
				elif not model.mage and studio_shot<=0.:
					clear_demo()
					held_frame=false
					studio_shot=.74
			KEY_ESCAPE,KEY_F3:
				studio.hide();menu.show();staged.visible=not model.mage and not model.rogue
				model.blend=0.;model.sprint=0.;model.cadence=0.;model.clock=0.
				cam.fov=52
			KEY_1,KEY_2,KEY_3:
				choose(e.keycode==KEY_2,e.keycode==KEY_3)
				staged.hide()
				model.sprint=float(pose_index==2);model.blend=float(pose_index!=0)
			KEY_SPACE:
				pose_index=(pose_index+1)%3
				if held_frame:
					model.sprint=float(pose_index==2);model.blend=float(pose_index!=0)
			KEY_SHIFT:slow_view=not slow_view
			KEY_P:held_frame=not held_frame
			KEY_LEFT,KEY_RIGHT:
				var step=1 if e.keycode==KEY_RIGHT else -1
				if held_frame and studio_rag:
					if step>0:studio_rag.step(.033)
				elif held_frame:
					model.clock=fposmod(floor(model.clock)+step,32.)
					model.idle=fposmod(floor(model.idle)+step,32.)
				else:turn_angle+=step*PI*.25

func studio_frame(dt):
	var speed=0. if pose_index==0 else model.move_speed(pose_index==2,false)
	var delta=0. if held_frame else dt*(.35 if slow_view else 1.)
	if studio_rag:
		actor_label.text="АКАМЕ" if model.rogue else "ЛЕЙН" if model.mage else "КУРИСУ"
		studio_rag.step(delta)
		var middle=studio_rag.points[0].lerp(studio_rag.points[1],.35)
		var orbit=Vector3(0,view_distance*.46,view_distance*.93).rotated(UP,studio_rag.initial.basis.get_euler().y-turn_angle)
		cam.position=middle+orbit
		cam.look_at(middle)
		motion_label.text="Падение     /     R   Встать"
		rate_label.text="Пауза" if held_frame else ("× 0.35" if slow_view else "× 1.00")
		return
	hero.rotation.y=turn_angle
	if model.rogue and blade.preview:blade.tick(delta,false,false,false)
	model.animate(delta,speed,0,0)
	animate_upper(model,gun,delta,0.,0.,studio_shot>.17)
	brass_fx.tick(delta)
	if studio_shot>.54 and studio_shot-delta<=.54:
		var p=gun.muzzle()
		var end=p+hero.global_basis.z*6.
		brass_fx.discharge(p,end,false,false)
		brass_fx.eject(p,end)
		soundbank.sound("gun",-6)
		gun.kick=1.
	studio_shot=maxf(0.,studio_shot-delta)
	cam.fov=46
	var center=hero.position+UP*(.866+.636*(1.-smoothstep(.82,3.02,view_distance)))
	cam.position=center+Vector3(0,.09,view_distance)
	cam.look_at(center)
	if model.mage:wired_fx.tick(delta)
	actor_label.text="АКАМЕ" if model.rogue else "ЛЕЙН" if model.mage else "КУРИСУ"
	motion_label.text="%s     /     %.2f м/с"%[["Покой","Шаг","Бег"][pose_index],speed]
	if model.rogue and blade.preview:motion_label.text=["Косой срез","Обратный удар","Раскол"][blade.cut]
	if studio_shot>0.:motion_label.text="Пистолет   /   .45"
	rate_label.text=("Кадр %02d / 32"%(1+int(model.idle if pose_index==0 else model.clock))) if held_frame else ("× 0.35" if slow_view else "× 1.00")

var interaction=preload("res://focus502.gd").new()

func use_skill():
	if model.rogue:
		blade.shadow_step()
	elif emp<=0:
		if model.mage:raised=.56;gun.kick=.67;hero.rotation.y=PI+yaw
		if guest:send_action(3);emp=8
		else:shock()

func _input(e):
	if (hp<=0 or won) and not linked and not start and e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_ESCAPE:
		return_menu()
		return
	if map_view and not linked and not start and not boss and not paused and (map_view.visible or Input.is_physical_key_pressed(KEY_M)) and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode==KEY_TAB:
		map_view.journal=not map_view.journal
		map_view.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if map_view and map_view.visible and not linked and not start and not paused:
		if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			var tab=Rect2(969,70,240,48) if map_view.journal else Rect2(1072,12,190,49)
			if not tab.has_point(e.position):
				if map_view.journal:map_view.jobs.click(self,e.position)
				return
			map_view.journal=not map_view.journal
			map_view.queue_redraw()
			get_viewport().set_input_as_handled()
			return
		if map_view.journal and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode>=KEY_1 and e.physical_keycode<=KEY_9:
			map_view.jobs.select(self,e.physical_keycode-KEY_1)
			map_view.queue_redraw()
		elif e is InputEventKey and e.pressed and not e.echo and e.physical_keycode in [KEY_1,KEY_2,KEY_3]:
			courier.events.mark(e.physical_keycode-KEY_1)
		if not (e is InputEventKey and e.physical_keycode in [KEY_M,KEY_ESCAPE]):return
	if stories.g and (stories.opened or (e is InputEventKey and e.physical_keycode==KEY_N)) and stories.handle(e):
		get_viewport().set_input_as_handled()
		return
	if start and studio.visible:
		studio_input(e)
		get_viewport().set_input_as_handled()
		return
	if start and e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_F3:
		show_studio()
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_F2 or (mixer.visible and e.keycode==KEY_ESCAPE):
			mixer.toggle()
			get_viewport().set_input_as_handled()
			return
	if mixer.visible:return
	if start:
		if not net_panel.visible and not joining:
			if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_SPACE and not address.has_focus():
				selector.timed=not selector.timed
				return
			if e is InputEventMouseButton and e.pressed and e.button_index==1 and Rect2(349,540,247,56).has_point(e.position):
				selector.timed=not selector.timed
				return
		if not net_panel.visible and not joining:selector.inspect(e)
		if e is InputEventMouseButton and e.pressed and e.button_index==1:
			var ix=selector.button_at(e.position)
			if ix>=0 and ix!=hud_art.who:choose(ix==1,ix==2)
		if e is InputEventKey and e.pressed and not e.echo and not address.has_focus() and e.keycode in [KEY_LEFT,KEY_RIGHT]:
			var choice=posmod(hud_art.who+(1 if e.keycode==KEY_RIGHT else -1),3)
			choose(choice==1,choice==2)
			return
		if e is InputEventKey and e.pressed and not e.echo:
			if e.keycode==KEY_ESCAPE:
				if joining:net_fail()
				else:get_tree().quit()
			elif e.keycode in [KEY_1,KEY_2,KEY_3] and not address.has_focus():choose(e.keycode==KEY_2,e.keycode==KEY_3)
			elif e.keycode==KEY_ENTER and not address.has_focus() and not joining:start_route()
		if e is InputEventMouseButton and e.pressed and e.button_index==1 and not joining and Rect2(80,540,257,56).has_point(e.position):start_route()
		return
	if e is InputEventKey and e.pressed and not e.echo and hp>0 and not won:
		var key=e.physical_keycode
		if key==KEY_O and not linked and not sheet.page and not film.held and not stories.opened:
			radio.open_panel()
			get_viewport().set_input_as_handled()
			return
		if key==KEY_L or key==KEY_I or (key==KEY_T and sheet.page):
			var page=1 if key==KEY_L else (2 if key==KEY_I else 3)
			sheet.display(page if sheet.page!=page else 0)
			get_viewport().set_input_as_handled()
			return
		if sheet.page:
			if sheet.page==3 and key in [KEY_1,KEY_2,KEY_3]:
				replay.change(key-KEY_1)
			elif sheet.page==2 and key in [KEY_1,KEY_2] and not sheet.active[key-KEY_1].disabled:
				sheet.equip(key-KEY_1)
			match key:
				KEY_ESCAPE:sheet.display(0)
				KEY_UP:sheet.select(sheet.cursor-1)
				KEY_DOWN:sheet.select(sheet.cursor+1)
				KEY_G:
					if sheet.page==1:sheet.track()
				KEY_ENTER,KEY_KP_ENTER:
					if sheet.page==1:sheet.purchase()
				KEY_H:
					if sheet.page!=3:sheet.heal()
			get_viewport().set_input_as_handled()
			return
	if sheet.page:return
	if hosting or guest:
		if e is InputEventKey and e.pressed and not e.echo:
			if e.physical_keycode==KEY_F10:
				leave_session()
				return
			if e.physical_keycode==KEY_R and (hp<=0 or won):
				if hosting and (won or not linked or mate_hp<=0):
					reset();paused=false;msg_timer=0;Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
					if linked:change_area()
				return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_ESCAPE and not start and hp>0 and not won:
			paused=not paused
			Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED
			msg_timer=0
		if e.physical_keycode==KEY_R and (hp<=0 or won):reset();paused=false;msg_timer=0;Input.mouse_mode=Input.MOUSE_MODE_CAPTURED;return
	if start or paused or won or hp<=0:return
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		if not guidance.visible:interaction.scan(self,0.,1 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1)
		return
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_MIDDLE and e.pressed:
		if linked and not film.held and not guidance.visible:calls.mark()
		return
	if model.rogue and e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_RIGHT and e.pressed and jump_left<=0 and not film.held:
		blade.tap=true
	if e is InputEventMouseMotion:
		yaw-=e.relative.x*.003*mixer.sensitivity
		pitch=clamp(pitch+e.relative.y*.002*mixer.sensitivity,-.95,1.18)
	if e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode==KEY_4:
			replay.trigger()
			return
		if grid_run.key(e.physical_keycode):
			get_viewport().set_input_as_handled()
			return
		if e.physical_keycode==KEY_E:
			if not film.held and not guidance.visible:interaction.use(self,e)
			get_viewport().set_input_as_handled()
			return
		if e.physical_keycode==KEY_P and intercept.active:
			intercept.cash()
			return
		if circuit.answer(e.physical_keycode):return
		if e.physical_keycode in [KEY_Z,KEY_X,KEY_C] and (film.held or guidance.visible):return
		if model.rogue and blade.skill(e.physical_keycode):return
		match e.physical_keycode:
			KEY_Q:calls.press(-1)
			KEY_X:use_skill()
			KEY_R:
				if model.rogue:field.throw_stars()
			KEY_T:
				flashlight=not flashlight
				city.torch(flashlight)
			KEY_TAB:swap_weapon()
			KEY_SPACE:
				if (not model.rogue or blade.duration<=0) and drop_speed==0 and energy>=18 and reload_time<=0 and jump_left<=0 and stab<=0:
					begin_jump()
					energy-=18
					raised=0
			KEY_Z:
				if turret<=0:
					if model.mage:raised=.56;gun.kick=.67;hero.rotation.y=PI+yaw
					if guest:send_action(2);turret=12
					else:deploy()
			KEY_C:
				if surge<=0:
					surge=18;boost=6.0 if stories.owns(2) else 5.0
					if guest:send_action(4)
					if model.mage:
						hp=minf(maxhp,hp+30)
						reload_time=0.
						if not guest:send_spell([hero.position+UP*.065],3)
						ammo=capacity()
						notify("РЕЗОНАНС    /    +30 ОЗ   •   Ускорение на 5 с")
					else:notify("ФОРСАЖ    /    Повышена скорострельность")
					soundbank.sound("click",-12,1.22)
			KEY_H:heal()

func direction():
	return Vector3(int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A)),0,int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W))).normalized().rotated(UP,yaw)

func notify(t):
	message.text=t
	msg_timer=2.5
	message.modulate.a=1.

func deploy():
	if model.mage:
		turret=10 if stories.owns(0) else 12;cast_spell(1);return
	turret=10 if stories.owns(0) else 12
	var n=Sentry.new()
	add_child(n)
	n.position=city.limit(hero.position,hero.position+Vector3(1.44,0,-1.62).rotated(UP,yaw),.36)
	shadow(n,.68)
	serial+=1
	gadgets.append({"id":serial,"remote":firing_remote,"node":n,"cd":.56,"ttl":9.0})

func shock():
	if model.mage:
		emp=7 if stories.owns(4) else 8;cast_spell(2);return
	emp=7 if stories.owns(4) else 8
	soundbank.sound("blast",-11,.65)
	for src in [hero]+gadgets.map(func(g):return g.node):
		var burst=MeshInstance3D.new()
		burst.mesh=TorusMesh.new()
		burst.mesh.inner_radius=.966
		burst.mesh.outer_radius=1.0
		burst.material_override=city.mat(MINT)
		add_child(burst)
		burst.position=src.position+UP*.26
		fx.append({"node":burst,"ttl":.39,"ring":true})
		for e in enemies.duplicate():
			if e.node.position.distance_to(src.position)<6 and city.clear(src.position,e.node.position):
				e.stun=1.05 if trials.dangerous(e) else 2.6
				e.wind=0;e.warn.hide()
				hurt(e,damage*1.6*(1.+.12*(mate_tech if firing_remote else ranks[4])))

func bash():
	stab=.74;energy-=16
	var dir=Vector3.FORWARD.rotated(UP,yaw)
	hero.rotation.y=PI+yaw
	soundbank.sound("bash",-7,1.18)
	for e in enemies.duplicate():
		var v=e.node.position-hero.position
		if city.clear(hero.position,e.node.position) and v.length()<2.65 and v.normalized().dot(dir)>.05:
			if not e.big and not e.elite and not e.flooded:
				e.node.position=city.slide(e.node.position,dir*1.1);e.stun=.48;e.wind=0;e.warn.hide()
			hurt(e,damage*(2.35+.32*(mate_force if firing_remote else ranks[3])),false,dir,null,false,2)

var flashlight=false
var reticle
var hit_time=0.
var critical=false
var remote_eye=Vector3.ZERO
var remote_pitch=0.
func draw_sight():
	if start or paused or won or hp<=0 or map_view.visible or film.held:return
	var center=Vector2(640,360)
	if not quiet.focus and zoom<.02 and raised<=0. and reload_time<=0. and hit_time<=0. and not model.rogue:
		reticle.draw_circle(center,2.4,Color(.02,.02,.02,.58))
		reticle.draw_circle(center,1.35,Color(IVORY,.83))
		return
	if model.rogue:
		if blade.counter_left>0.:
			reticle.draw_arc(center,17.,-PI*.5,TAU*blade.counter_left/blade.RIPOSTE_TIME-PI*.5,36,Color("ffcc67"),2.)
		if blade.parry_left>0.:
			reticle.draw_arc(center,13.,0.,TAU*blade.parry_left/blade.PARRY_TIME,24,Color("a7fffb"),2.)
		elif blade.blocking or hit_time>0:reticle.draw_arc(center,10.,.15,PI-.15,18,Color("ff7768") if hit_time>0 else IVORY,2.)
		return
	var c=(Color("fa9977") if boost>0 else ARC) if model.mage else Color("f7ead1")
	if model.mage:
		var radius=20.-zoom*4.+gun.kick*3.
		if not gun.short:
			var charge=clampf(1.-reload_time/.95 if reload_time>0 else ammo*.01,0.,1.)
			var p=center+Vector2(-30.,24.)
			var tint=Color("f6bf66") if reload_time>0 else (RED if charge<.19 else c)
			reticle.draw_rect(Rect2(p-Vector2(2,2),Vector2(64,8)),Color(.015,.02,.04,.89))
			reticle.draw_rect(Rect2(p,Vector2(60.,4.)),Color("343f52"))
			reticle.draw_rect(Rect2(p,Vector2(60.*charge,4.)),tint)
			reticle.draw_line(p+Vector2(60.*charge,-1),p+Vector2(60.*charge,5),Color.WHITE,1.5)
		var step_angle=1.44/capacity()
		var fraction=1.-reload_time/(1.58 if gun.short else .95)
		for j in (capacity() if gun.short else 0):
			var base=PI*.5-.72+j*step_angle
			var lit=j<ammo if reload_time<=0 else (j+.5)/capacity()<=fraction
			reticle.draw_arc(center,radius,base,base+step_angle*.76,5,Color(.02,.015,.025,.75),4.,true)
			reticle.draw_arc(center,radius,base,base+step_angle*.76,5,c if lit else Color(.58,.54,.6,.54),2.1,true)
		if gun.short:
			for side in [-1,1]:
				var p=center+Vector2(side*(38.-zoom*11.),0)
				reticle.draw_polyline(PackedVector2Array([p+Vector2(-side*6.,-6.),p,p+Vector2(-side*6.,6.)]),c,2.,true)
	var gap=(11.-6.*zoom if not gun.short else 32.-10.*zoom)+gun.kick*14.+planar.length()*.75
	for i in 4:
		var dir=Vector2.RIGHT.rotated(i*PI*.5)
		if model.mage and i==1:continue
		var a=center+dir*gap
		var b=a+dir*8.
		reticle.draw_line(a,b,Color(.02,.015,.01,.8),4.,true)
		reticle.draw_line(a,b,c,1.8,true)
		if hit_time>0:
			var diag=dir.rotated(PI*.25)
			reticle.draw_line(center+diag*6.,center+diag*15.,RED if critical else Color.WHITE,2.7,true)
	reticle.draw_circle(center,3.,Color(.02,.02,.02,.8))
	reticle.draw_circle(center,1.7,c)

func aim_from_player(eye,dir,reach,muzzle):
	# A target between the shoulder camera and the shooter is behind the gun.
	var start=eye+dir*maxf(0.,(hero.position-eye).dot(dir))
	var mark=trace_round(start,eye+dir*reach,true)[0]
	if (mark-muzzle).dot(dir)<.03:return muzzle+dir*reach
	return mark

func trace_round(a,b,from_player=false):
	var stop=city.bullet_limit(a,b)
	if stop.y<0 and a.y>0:stop=a.lerp(stop,a.y/(a.y-stop.y))
	var who=null
	var head=false
	for e in enemies:
		if e.rise>.26:continue
		var k=e.node.scale.x
		var base=e.node.position
		if from_player and (base-hero.position).dot(Vector3.FORWARD.rotated(UP,yaw))<=0.:continue
		var wide=.305 if e.big or e.kind==2 else .26
		for h in [false,true]:
			var r=.168 if h else wide
			var box=AABB(base+Vector3(-r,1.49 if h else .04,-r)*k,Vector3(2*r,.36 if h else 1.45,2*r)*k)
			if h and trials.dangerous(e):
				box.position+=e.node.global_basis*(e.mob.head_center()-Vector3(0,1.67,0))
			var at=box.intersects_segment(a,stop)
			if at!=null:
				stop=at;who=e;head=h
	return [stop,who,head]

@rpc("authority","call_remote","unreliable",2)
func confirm_hit(round_id,skull):
	if epoch==round_id:
		hit_time=.17
		critical=skull

func beam_hit(deal):
	var eye=remote_eye if firing_remote else cam.position
	var tilt=remote_pitch if firing_remote else pitch
	var dir=Vector3(0,-sin(tilt),-cos(tilt)).rotated(UP,yaw)
	var muzzle=gun.muzzle()
	var mark=aim_from_player(eye,dir,21.,muzzle)
	var stop=city.bullet_limit(hero.position+UP*1.22,muzzle)
	var result=trace_round(muzzle,muzzle+muzzle.direction_to(mark)*15.,true) if stop.distance_to(muzzle)<.015 else [stop,null,false]
	if not firing_remote:ray_local.render(muzzle,result[0],eye,boost>0)
	if not deal:return
	debris.shot(muzzle,result[0])
	if result[1]==null:
		if stop.distance_to(muzzle)<.015 and muzzle.distance_to(result[0])<14.999:alarms.strike(result[0])
		return
	var target=result[1]
	var powered=(mate_boost if firing_remote else boost)>0
	target.mark_time=6.
	if firing_remote:confirm_hit.rpc(epoch,result[2])
	else:confirm_hit(epoch,result[2])
	hurt(target,damage*.271*(2. if powered else 1.)*(1.65 if result[2] else 1.),true,dir,result[0])

func manual_shot():
	hero.rotation.y=PI+yaw
	gun.attach(model)
	if model.mage and not gun.short:
		beam_hit(true)
		return
	var muzzle=gun.muzzle()
	var eye=remote_eye if firing_remote else cam.position
	var tilt=remote_pitch if firing_remote else pitch
	var dir=Vector3(0,-sin(tilt),-cos(tilt)).rotated(UP,yaw)
	var dist=9. if gun.short else 15.
	var mark=aim_from_player(eye,dir,dist+6.,muzzle)
	var aim=muzzle.direction_to(mark)
	var start_point=hero.position+UP*1.22
	var block_point=city.bullet_limit(start_point,muzzle)
	var blocked=block_point.distance_to(muzzle)>.015
	if model.mage and gun.short:
		cast_fan(muzzle,dir,blocked);return
	var side=Vector3.RIGHT.rotated(UP,yaw)
	var vertical=side.cross(dir)
	var impacts={}
	var skull=false
	for i in (15 if gun.short else 1):
		var ray=aim
		if i>0:
			var t=TAU*(i-1)/14.
			var spread=(.25-.082*zoom)*(1. if i%2 else .56)
			ray=(aim+spread*(side*cos(t)+vertical*sin(t)*.67)).normalized()
		var result=trace_round(muzzle,muzzle+ray*dist,true) if not blocked else [block_point,null,false]
		var point=result[0]
		var victim=result[1]
		if victim!=null:
			var amount=1.
			if gun.short:amount=lerpf(1.,.29,smoothstep(2.,9.,muzzle.distance_to(point)))
			if result[2]:amount*=2.;skull=true
			if not impacts.has(victim.id):impacts[victim.id]=[victim,0.,ray,point]
			impacts[victim.id][1]+=amount
		elif not blocked and muzzle.distance_to(point)<dist-.001:alarms.strike(point)
		if i%3==0:
			var surface=victim==null and not blocked and muzzle.distance_to(point)<dist-.001
			if hosting and linked:tracer.rpc(epoch,muzzle,point,false,i==0,gun.short,model.mage,surface)
			draw_beam(muzzle,point,false,i==0,gun.short,model.mage,surface)
	if not impacts.is_empty():
		if firing_remote:confirm_hit.rpc(epoch,skull)
		else:confirm_hit(epoch,skull)
	for pack in impacts.values():
		var victim=pack[0]
		if model.mage:victim.mark_time=6.
		if gun.short and not trials.dangerous(victim):
			victim.stun=.48;victim.wind=0.;victim.warn.hide()
			victim.node.position=city.slide(victim.node.position,Vector3(dir.x,0,dir.z)*.44)
		hurt(victim,damage*minf(pack[1],3.7),false,pack[2],pack[3])
	gun.kick=1.;raised=.58 if gun.short else .45

func shot(origin,auto):
	if not auto:
		manual_shot()
		return
	var who=null
	var best=15.
	for e in enemies:
		var dist=e.node.position.distance_to(origin.position)
		if e.rise<=.26 and dist<best and city.clear(origin.position,e.node.position):
			best=dist;who=e
	if who==null:return
	var goal=who.node.position+UP*(1.71 if who.big else 1.06)
	if not origin.aligned(goal):return
	hurt(who,damage*.61,false,origin.position.direction_to(goal),goal,true)
	origin.fire()
	var p=origin.muzzle_world()
	if hosting and linked:tracer.rpc(epoch,p,goal,true,true,false,false,false)
	draw_beam(p,goal,true)

func draw_beam(p,goal,auto,sound=true,heavy=false,wired=false,surface=false):
	if wired:
		wired_fx.emit_spell(0,[p,goal])
		if sound:soundbank.sound("spark",-8,1.,p-UP)
		return
	if p.distance_to(goal)<.01:return
	debris.shot(p,goal)
	if sound and not auto and not heavy:brass_fx.eject(p,goal)
	if surface:brass_fx.contact(p,goal)
	if sound:
		brass_fx.discharge(p,goal,heavy,auto)
		if auto:soundbank.sound("sentry",-10,1.,p-UP)
		else:soundbank.sound("blast" if heavy else "gun",-3,1.,p-UP if p.distance_to(hero.position+UP*1.1)>2. or firing_remote else null)

func hurt(who,amount,continuous=false,dir=Vector3.ZERO,point=null,sentry=false,move_id=-1):
	if who.hp<=0:return
	if not continuous or who.mob.pain<=0. or roundi(amount)>=who.hp:
		var height=1.15 if point==null else (point.y-who.node.position.y)/who.node.scale.y
		if dir==Vector3.ZERO:dir=hero.position.direction_to(who.node.position)
		who.mob.recoil(dir,height)
		if height<.68 and not continuous and not trials.dangerous(who):
			who.stun=maxf(who.stun,.54)
			who.wind=0.;who.warn.hide()
	amount=trials.amount(who,amount*radio.outgoing(who),dir,point,sentry,continuous,move_id)
	who.hp-=roundi(amount)
	if not continuous or who.hp<=0 or who.mob.pain==.4:soundbank.mob(who,2 if who.hp<=0 else 1)
	who.life.scale.x=.86*maxf(0,float(who.hp)/who.max)
	if who.hp<=0:
		if not who.big:
			kills+=1
			next_spawn=maxf(next_spawn,2.4)
		if who.elite:circuit.defeated()
		if trials.dangerous(who):trials.finish(who)
		var tribute=225 if who.flooded else (180 if who.elite else TRIBUTES[who.kind])
		if stories.owns(5) and not trials.dangerous(who):tribute+=3
		tribute+=radio.defeat(who)
		intercept.defeated(who)
		tuner.on_kill()
		grid_run.victim(who)
		souls+=tribute
		if paper.has(3) and hp>0 and not linked:hp=minf(hp+6,maxhp)
		reward_time=1.65
		reward_label.text="%s   /   +%d"%["Утопленник" if who.flooded else ("Смотритель" if who.elite else TYPES[who.kind]),tribute]
		if who.big:won=true;hazard.hide()
		enemies.erase(who)
		who.life.hide()
		who.warn.hide()
		var p=who.node.position
		var forward=who.node.global_basis.z.normalized()
		var behind=city.limit(p,p-forward*2.15,.08).distance_to(p)
		var ahead=city.limit(p,p+forward*2.15,.08).distance_to(p)
		fall_enemy(who,who.mob.forward_fall() if minf(ahead,behind)>1.83 else ahead>behind)
		if hosting and linked:bounty.rpc(epoch,who.kind,who.id,who.mob.death==6,who.elite,who.mob.impact)
		fallen.append(who)
		if fallen.size()>10:fallen.pop_front().node.queue_free()
		if who.elite or who.flooded:return
		if not boss and kills==6:notify("Депо открыто" if circuit.complete() else circuit.task())
		elif not boss:
			var target_stat=sheet.goal()
			if target_stat>=0 and souls-tribute<price(target_stat) and souls>=price(target_stat):
				notify(("Доступно   •   "+sheet.list_titles[target_stat] if sheet.pinned>=0 else "Доступно улучшение")+"   /   L")

var test_fire=false
func _process(dt):
	dt=minf(dt,.05)
	team_frame(dt)
	var had_map=map_view.visible
	map_view.visible=not (linked or start or boss or won or hp<=0 or paused or sheet.page or stories.opened or film.held or mixer.visible) and Input.is_physical_key_pressed(KEY_M)
	if map_view.visible!=had_map:
		if map_view.visible:
			Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
			get_viewport().warp_mouse(Vector2(640,360))
		elif not (start or paused or won or hp<=0 or sheet.page or stories.opened or mixer.visible):
			Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if map_view.visible or paused or won or hp<=0 or start or film.held:
		grid_run.hide()
		replay.hide()
		traps.hide()
		if (won or hp<=0 or start) and replay.remaining>0.:replay.reset_loop()
	if not map_view.visible:map_view.journal=false
	if map_view.visible:
		map_view.queue_redraw()
		if not linked:
			ray_local.stop()
			queued_shot=false
			return
	if start or paused or won or hp<=0:
		quiet.hide()
		detail_hud.hide()
		guidance.hide()
		message.modulate.a=1.
		ray_local.stop()
	if not linked:ray_mate.stop()
	calls.tick(dt)
	soundbank.tick(dt)
	film.tick(dt)
	circuit.tick(dt)
	paper.tick(dt)
	stories.tick(dt)
	courier.tick(dt)
	if stories.opened:return
	if not paused or linked:platform.tick(dt,kills if circuit.complete() else mini(5,kills),hero.position.distance_to(GATE))
	result_art.visible=not start and not linked and (won or hp<=0)
	if result_art.visible:
		if intercept.active:intercept.finish()
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		var variant=8 if won else 7
		if result_art.mode!=variant:
			result_art.mode=variant
			result_art.queue_redraw()
		result_art.modulate.a=move_toward(result_art.modulate.a,1.,dt*3.)
		result_info.text="УР. %d      /      ВРАГИ  %d      /      ЛУЧШАЯ СЕРИЯ  %d\nДуши  %d    •    Прокачка остаётся в следующей петле"%[lv,kills,radio.best,souls]
	else:result_art.modulate.a=0.
	pause_art.visible=paused and not linked and sheet.page==0 and hp>0 and not won and not mixer.visible and not start
	if pause_art.visible:
		radio_button.text="O    Ночной эфир" if radio.pending()>=0 else "O    Ночной эфир     /     %d из 3"%[3-radio.picked.count(-1)]
	for b in shortcuts:b.visible=pause_art.visible
	if confirm_menu and not pause_art.visible and not result_art.visible:
		confirm_menu=false
		menu_caption()
	if sheet.page:
		if hp<=0 or won:sheet.display(0)
		elif linked:sheet.refresh()
	hit_time=maxf(0,hit_time-dt)
	reticle.queue_redraw()
	if start:
		clock+=dt
		if studio.visible:
			studio_frame(dt);return
		staged.aim_at(Vector3(-4.2,.89,6.35));staged.tick(dt)
		model.animate(dt,0,0,0)
		if model.rogue:blade.pose(dt)
		else:gun.tick(dt,false,model)
		selector.preview(self,dt)
		if model.mage:wired_fx.tick(dt)
		rain.position=hero.position+UP*7
		return
	if won or hp<=0:
		trials.stop()
		if model.rogue:blade.reset()
	if not paused or linked:
		fall_team(dt)
		tick_fallen(dt)
		alarms.tick(dt);debris.tick(dt);brass_fx.tick(dt)
		if won or (hp<=0 and (not linked or mate_hp<=0)):wired_fx.reset()
		else:wired_fx.tick(dt)
	var inactive=paused or hp<=0
	if linked and (won or (hp<=0 and mate_hp<=0)):
		message.text=("ПОБЕДА" if won else "ОТРЯД ПОГИБ")+("   /   R — новая петля" if hosting else "   /   Ждём перезапуска хостом")
		message.show()
		return
	if (inactive or won) and not linked:
		message.text=""
		if hosting:message.text+="    •    F10 — выйти"
		message.show()
		return
	staged.hide()
	if not guest and calls.freeze<=0 and intercept.decision<=0.:director(dt)
	if not inactive and not won:
		field.tick(dt)
		if not start and hp>0 and not won and not linked:loop_seconds+=dt
		radio.tick(dt)
		intercept.tick(dt)
		grid_run.tick(dt)
		traps.tick(dt)
		replay.tick(dt)
	grace=maxf(0,grace-dt)
	charm_label.text="◇  ОМАМОРИ    /    1" if charm else ""
	if grace>0:charm_label.text="ЗАЩИТА    %.1f с"%grace
	reward_time-=dt
	reward_label.visible=reward_time>0
	clock+=dt
	raised=maxf(0,raised-dt);emp=maxf(0,emp-dt);surge=maxf(0,surge-dt);boost=maxf(0,boost-dt);stab=maxf(0,stab-dt)
	msg_timer-=dt
	message.visible=msg_timer>0
	for key in fx.duplicate():
		key.ttl-=dt
		if key.has("ring"):key.node.scale=Vector3.ONE*maxf(.1,6*(1-key.ttl/.39))
		if key.ttl<0:key.node.queue_free();fx.erase(key)
	var dir=Vector3.ZERO if inactive else direction()
	jump_left=maxf(0.,jump_left-dt)
	var jumping=jump_left>0.
	var progress=1.-jump_left/JUMP_TIME if jumping else 0.
	model.position.y=0.
	if energy<=1:sprint_tired=true
	if energy>=minf(20.,endurance()*.2):sprint_tired=false
	var run=not inactive and not sprint_tired and Input.is_physical_key_pressed(KEY_SHIFT) and raised<=0 and not Input.is_mouse_button_pressed(2) and energy>1 and dir!=Vector3.ZERO
	var speed=model.move_speed(run,raised>0)
	energy=clampf(energy+dt*((-9.75 if film.total==3 else -13.) if run else 17+ranks[1]*1.8),0,endurance())
	planar=planar.move_toward(dir*speed,dt*(10. if jumping else ((11.9 if model.mage else 14.6) if dir.length()>.1 else 17.)))
	var before=hero.position
	if hp>0:travel((planar+(blade.footwork() if model.rogue else Vector3.ZERO))*dt,dt)
	plant_shadow(hero,hero_shadow)
	if before.y>.002 and hero.position.y<=.001 and rain.visible:
		soundbank.contact(hero,Vector3.ZERO,1.42)
	var velocity=(hero.position-before)/maxf(dt,.00001)
	velocity.y=0.
	walk_velocity=velocity
	if not inactive:collect()
	if dir.length()>.1 and raised<=0 and stab<.3:hero.rotation.y=lerp_angle(hero.rotation.y,atan2(dir.x,dir.z),1.-exp(-dt*12.))
	turret=maxf(0,turret-dt);hit=maxf(0,hit-dt);cooldown-=dt
	if not model.rogue and not inactive and Input.is_physical_key_pressed(KEY_V) and stab<=0 and reload_time<=0 and not jumping and energy>=16:
		if guest:send_action(1);stab=.74;energy-=16
		else:bash()
	var focus=not inactive and Input.is_mouse_button_pressed(2) and not jumping and reload_time<=0
	if model.rogue and blade.tap:hero.rotation.y=PI+yaw
	zoom=move_toward(zoom,float(focus),dt*5)
	cam.fov=lerpf(52,42,zoom)
	if focus:
		raised=.18
		if cooldown<.1:hero.rotation.y=lerp_angle(hero.rotation.y,PI+yaw,minf(1,dt*13))
	if reload_time>0:
		reload_time=maxf(0,reload_time-dt)
		if reload_time<=0:ammo=capacity()
	elif not model.rogue and cooldown<.24 and not jumping and stab<=0 and (ammo==0 or (ammo<capacity() and Input.is_physical_key_pressed(KEY_R))):
		reload_time=1.58 if gun.short else .95
		soundbank.sound("click" if model.mage else ("break" if gun.short else "mag"),-7)
		raised=0
	var neck=hero.position+UP*(1.21-.42*maxf(0.,hero.position.y-jump_base)*float(jumping)+.19*zoom+.26*float(boss))
	var sway=model.blend*(1.-model.weight)*(1.-zoom)*float(raised<=0.)
	var stride_angle=model.clock*TAU/32.
	neck.y+=(.005+.008*model.sprint)*sway*sin(2.*stride_angle)-.027*model.compression
	var shoulder=.43+sway*(.016+.014*model.sprint)*sin(stride_angle)
	var pivot=city.limit(neck,neck+Vector3.RIGHT.rotated(UP,yaw)*shoulder,.13)
	var back=Vector3(0,sin(pitch),cos(pitch)).rotated(UP,yaw)
	var length=3.56-zoom*1.52+.46*model.sprint+.46*float(boss)
	if city.room_at(hero.position)!="":length=minf(length,2.52)
	if city.STORES.tier(hero.position)>=0 and hero.position.y>.1:length=minf(length,1.84)
	if back.y<-.001:length=minf(length,maxf(.05,(pivot.y-.28)/(-back.y)))
	if back.y>0 and city.room_at(hero.position)!="":length=minf(length,maxf(.21,(2.97+city.STORES.surface(hero.position)-pivot.y)/back.y))
	if hp>0:
		cam.position=city.limit(pivot,pivot+back*length,.115)
		if city.room_at(hero.position)!="":cam.position=city.room_camera(pivot,cam.position)
		if absf(hero.position.z-18.42)<5. and absf(hero.position.x)<13.:cam.position=city.shrine_camera(pivot,cam.position)
		# Sweep from the neck too, so shoulder offset cannot peek through a corner.
		cam.position=city.safe_camera(neck,cam.position,boss)
	hero.visible=hp<=0 or cam.position.distance_to(neck)>(1.28 if city.room_at(hero.position)!="" else .91)
	if hp>0 and not hero.visible:
		cam.position=hero.position+UP*1.49
		cam.fov=65. if not focus else 48.
	if film.held and hp>0:
		hero.hide()
		cam.position=hero.position+UP*1.54
		cam.fov=59.
	if hp>0:cam.look_at(cam.position-back)
	var channel=model.mage and not gun.short
	var trigger=Input.is_mouse_button_pressed(1) and not film.held
	if model.rogue:
		blade.tick(dt,trigger,Input.is_physical_key_pressed(KEY_V),focus)
		trigger=false
	var firing=channel and (trigger or test_fire) and not inactive and not jumping and reload_time<=0 and ammo>0 and stab<=0 and cooldown<=0
	if firing:
		hero.rotation.y=PI+yaw;raised=.22;queued_shot=false
		trigger=false
	if film.held:queued_shot=false
	if channel:trigger=false
	var press=trigger and not held_trigger
	held_trigger=trigger
	if press and not inactive and ammo>0 and cooldown<=0 and raised<=0 and not jumping and reload_time<=0 and stab<=0:
		raised=.39;cooldown=.105;hero.rotation.y=PI+yaw;queued_shot=true
	if inactive or jumping or reload_time>0 or stab>0:queued_shot=false
	if not model.rogue and not channel and not inactive and (test_fire or trigger or queued_shot) and ammo>0 and reload_time<=0 and cooldown<=0 and not jumping and stab<.3:
		queued_shot=false
		ammo-=1
		if guest:send_action(0);gun.kick=1.;raised=.45;hero.rotation.y=PI+yaw
		else:shot(hero,false)
		cooldown=(.63 if gun.short else .42)*(.5 if boost>0 else 1.)
	var local_walk=velocity.rotated(UP,-hero.rotation.y).normalized()
	var aiming=raised>0 or stab>.32
	var shove=sin(PI*clampf((.74-stab)/.38,0.,1.))
	var tilt=-.071*local_walk.x*minf(1.,velocity.length()/4.)
	facing_lean=lerpf(facing_lean,tilt,1.-exp(-dt*9.))
	model.rotation.z=facing_lean-.068*shove
	model.rotation.x=.145*shove-.058*gun.kick-.014*model.sprint
	model.position.z=-.109*shove
	model.animate(dt,velocity.length(),progress,hit*2.0,local_walk.x if aiming else 0.,aiming and local_walk.z<-.5 and absf(local_walk.x)<.5)
	animate_upper(model,gun,dt,reload_time,stab,aiming)
	ray_delay=maxf(-dt,ray_delay-dt)
	if firing:
		if not ray_local.visible:soundbank.sound("spark",-14,1.12)
		var deal=ray_delay<=0.
		beam_hit(deal and not guest)
		if deal:
			if guest:send_action(0)
			ray_delay+=.10
		ammo=maxf(0.,ammo-dt*31.25)
	else:ray_local.stop()
	for device in gadgets.duplicate():
		var best=15.0
		for e in enemies:
			var dist=device.node.position.distance_to(e.node.position)
			if e.rise<=.26 and dist<best and city.clear(device.node.position,e.node.position):
				best=dist
				device.node.aim_at(e.node.position+UP*(1.71 if e.big else 1.06))
		device.node.tick(dt)
		if guest:continue
		device.ttl-=dt;device.cd-=dt
		if device.ttl<=0:device.node.queue_free();gadgets.erase(device)
		elif device.cd<=0:
			var own=damage
			damage=(mate_damage if device.remote else damage)*(1.+.12*(mate_tech if device.remote else ranks[4]))
			shot(device.node,true)
			damage=own
			device.cd=.115 if (mate_boost if device.remote else boost)>0 else .245
	prize.rotation.y+=dt*2
	if not inactive and not secret and hero.position.distance_to(prize.position)<1.65:
		secret=true;prize.hide();damage+=10;notify("Реликвия  /  Катушка обратного тока     +10 урона")
	trials.pre(dt)
	for e in enemies:
		if guest:break
		if calls.freeze>0:
			if e.big:bar.size.x=280.*e.hp/e.max
			continue
		e.mark_time=maxf(0,e.mark_time-dt)
		e.bind_time=maxf(0,e.bind_time-dt)
		e.stun=maxf(e.bind_time,e.stun-dt)
		var n=e.node
		var real_target=target_for(n.position)
		var target=alarms.lure(e,real_target)
		if target==real_target:target=courier.lure(e,target)
		target=replay.lure(e,target)
		var diff=target-n.position
		diff.y=0.
		var dist=diff.length()
		if e.rise>0:
			e.rise=maxf(0,e.rise-dt)
			e.mob.tick(dt,0,false,false)
			e.life.visible=e.rise<=0
			continue
		if not linked and trials.dangerous(e):
			trials.combat(e,dt,real_target)
			continue
		if e.elite and circuit.combat(e,dt,target):continue
		if not city.clear(n.position,target):
			e.wind=0;e.warn.hide()
			e.mob.tick(dt,0,false)
			continue
		if e.big:
			bar.size.x=280*float(e.hp)/e.max
			if dist<18 and e.bind_time<=0:
				pulse-=dt
				if pulse<1.17 and not hazard.visible:
					hazard.position=target
					hazard.show()
					soundbank.sound("mask",-4,.66)
				if pulse<=0:
					pulse=2.8 if e.hp<330 else 4.0
					strike_team(hazard.position,2.24,27,.34)
					if hp>0 and hero.position.distance_to(hazard.position)<2.24 and hero.position.y<.34 and hit<=0:
						suffer(27,hazard.position);hit=.43;soundbank.sound("bash",-5,.8)
					hazard.hide()
		e.cd-=dt
		e.mob.tick(dt,e.wind,e.stun>0,dist<20 and dist>e.range*.65 and e.wind<=0)
		if e.stun>0:continue
		if e.wind>0:
			e.wind-=dt
			if e.wind<=0:
				e.warn.hide();e.cd=1.05
				strike_team(n.position,e.range,[15,11,28,34][e.kind],2. if e.big or e.kind==2 else .54)
				if hp>0 and hero.position.distance_to(n.position)<e.range and city.clear(n.position,hero.position) and hit<=0 and (e.big or e.kind==2 or hero.position.y<.54):
					if not suffer([15,11,28,34][e.kind],n.position,e):
						hit=.43;soundbank.sound("bash",-5,1.04)
		elif target!=real_target:
			if dist>.18:
				n.rotation.y=rotate_toward(n.rotation.y,atan2(diff.x,diff.z),dt*6.8)
				n.position=city.slide(n.position,diff.normalized()*minf(dist,dt*[2.15,4.15,1.46][e.kind]))
		elif dist<(40 if e.id==intercept.target_id else 32 if e.big else 20):
			n.rotation.y=rotate_toward(n.rotation.y,atan2(diff.x,diff.z),dt*6.8)
			if dist<e.range*.86 and e.cd<=0:
				e.wind=[.55,.37,.87,.69][e.kind];e.warn.show()
				soundbank.mob(e,0)
			elif dist>e.range*.65:
				var pursuit=diff.normalized()
				var pace=2.61 if e.elite else [2.15,4.15,1.46,3.83][e.kind]
				if not linked and not trials.dangerous(e):
					if e.kind==1 and dist>3.1 and dist<10.:
						var flank=pursuit.rotated(UP,.68 if e.id%2 else -.68)
						var waypoint=n.position+flank*1.52
						if city.clear(n.position,waypoint) and city.clear(waypoint,target):pursuit=flank
					elif e.kind==0:pace*=1.+.27*sin(clock*4.8+e.id)
					elif e.kind==2 and dist<5.4:pace*=1.34
				if e.id==intercept.target_id:pace*=1.22 if e.kind!=1 else 1.08
				var next_pos=city.slide(n.position,pursuit*dt*pace)
				if not e.elite or next_pos.distance_to(circuit.CENTER)<19.:n.position=next_pos
	title.visible=boss and not won;bar.visible=title.visible
	hud.get_node("BossBack").visible=title.visible
	title.text="МАШИНИСТ   /   СТАНЦИЯ 03"
	if not boss:
		for enemy in enemies:
			if (enemy.elite or enemy.flooded) and enemy.node.position.distance_to(hero.position)<22.:
				title.visible=true;bar.visible=true
				bar.size.x=280.*enemy.hp/enemy.max
				hud.get_node("BossBack").visible=true
				title.text="УТОПЛЕННИК   /   КАНАЛ" if enemy.flooded else "СМОТРИТЕЛЬ   /   ПОРТ"
				if not linked and not paused:trials.update_hud(enemy)
				break
	if boss and not linked and not paused and not enemies.is_empty():
		bar.size.x=280.*float(enemies[0].hp)/enemies[0].max
		trials.update_hud(enemies[0])
	damage_layer.color.a=hit*.45
	stats.text="УР. %d     %d / %d      ДУШИ  %d"%[lv,maxi(0,roundi(hp)),maxhp,souls]
	var goal=sheet.goal()
	goal_track.visible=goal>=0
	goal_text.text="Все характеристики на максимуме"
	if goal>=0:
		var fee=price(goal)
		goal_fill.size.x=goal_track.size.x*clampf(float(souls)/fee,0.,1.)
		goal_fill.color=Ink.JADE if souls>=fee else Color("e9be78")
		var caption=sheet.list_titles[goal] if sheet.pinned>=0 else "Развитие"
		goal_text.text="L    %s    •    %s"%[caption,"доступно" if souls>=fee else "нужно ещё %d"%[fee-souls]]
	health.size.x=284*clampf(hp/maxhp,0.,1.)
	stamina.size.x=284*clampf(energy/endurance(),0.,1.)
	medicine.text="H    Аптечка   × %d"%kits
	if model.rogue:equipment.text="Парирование!  ЛКМ ×1,65" if blade.counter_left>0. else ("Блок" if blade.blocking else ("R   Сюрикены" if field.delay<=0. else "R   %.1f с"%field.delay))
	elif reload_time>0:equipment.text="Заряд   %.1f с"%reload_time
	elif model.mage and not gun.short:equipment.text="Луч     %d%%"%ceili(ammo)
	else:equipment.text="%s      %02d / %02d"%["Веер" if model.mage else ("12К" if gun.short else ".45"),ammo,capacity()]
	task.text="Уничтожь Машиниста" if boss else circuit.task()
	guidance.visible=Input.is_physical_key_pressed(KEY_F1) and not sheet.page and not Input.is_physical_key_pressed(KEY_M) and calls.ttl<=0
	if guidance.visible:
		controls.text="ЛКМ    %s\nПКМ    Прицел\nTab      Смена %s\nR         Перезарядка\nV   Удар     Z X C   Навыки\nQ   Стоп-кадр     F   Фото\nShift    Бег\nПробел    Прыжок\nM + Tab    Журнал заданий\nT         Фонарь\nE         Осмотр / Разговор\nN         Архив\nF2   Настройки    O   Эфир"%[("Луч" if model.mage else "Огонь"),("чар" if model.mage else "оружия")]
		if model.rogue:controls.text="ЛКМ    Серия из трёх ударов\nПКМ    Парирование 0,18 с / блок\nV   Раскол      R   Сюрикены\nQ         Вихрь вокруг себя\nX    Тень и +30 сил\nF         Ускорить серию\nM + Tab    Журнал заданий\nShift    Бег\nПробел    Прыжок\nT         Фонарь\nE         Осмотр / Разговор\nN         Архив\nF2   Настройки    O   Эфир"
	if linked and guidance.visible:controls.text=controls.text.replace("M + Tab    Журнал заданий","СКМ         Метка напарнику")
	hint.text="F1  Помощь      M  Карта      F  Фото      L  Развитие      I  Инвентарь      H  Лечение"
	for i in 3:
		skill_lines[i].color=Ink.JADE if [turret,emp,surge][i]<=0 else Color("754a39")
	for i in 3:talents[i].text=[timer(turret),timer(emp),(("%.1f с"%boost if model.rogue else ("×2 %d"%ceili(boost) if model.mage else "×2")) if boost>0 else timer(surge))][i]
	var room=city.room_at(hero.position)
	zone.text=("%s   /   ТАЙНИКИ  %d / 17     •     M   КАРТА"%[(room if room!="" else ("ЗАДНИЙ ДВОР" if abs(hero.position.x)>14 else "КИСАРАГИ")),collected])
	if hero.position.z>9. and room=="":
		zone.text="ЮЖНЫЙ ХРАМ   /   ТАЙНИКИ  %d / 17     •     M   КАРТА"%collected
	elif absf(hero.position.x)>21.:
		zone.text=("%s   /   ТАЙНИКИ  %d / 17     •     M   КАРТА"%[("РЫНОК" if hero.position.x<0 else "БОЛЬНИЦА"),collected])
	if hero.position.x< -45.:zone.text="ЗАПАДНЫЙ ПОРТ    •    E   Осмотр    •    M   Карта"
	if hero.position.x>46.:zone.text="КАНАЛ   /   ТАЙНИКИ  %d / 17   •   M   КАРТА"%collected
	if absf(hero.position.z+25.)<2.45 and hero.position.x>44. and hero.position.x<50.7:zone.text="ПРИЁМНЫЙ ПОКОЙ   •   M   КАРТА"
	if boss:zone.text="ДЕПО   /   ПЛАТФОРМА 03"
	rain.visible=not boss and room=="" and not (absf(hero.position.x+35)<5.6 and absf(hero.position.z+27)<21) and not (hero.position.x>38.5 and absf(hero.position.z+26)<8)
	if linked and inactive:
		message.show()
		message.text="Esc — продолжить   /   F10 — выйти   •   Бой идёт" if paused else "Возвращение через %d сек.   /   Наблюдение за напарником"%ceili(revive_in)
		if hp<=0 and mate_hp>0 and (not my_fall or my_fall.age>=1.38):
			var eye=partner.position+UP*1.35
			cam.position=city.limit(eye,eye+Vector3(0,1.15,3.8).rotated(UP,yaw),.12)
			cam.look_at(eye)
	rain.position=hero.position+UP*7+Vector3.FORWARD.rotated(UP,yaw)*4
	quiet.tick(dt)


func timer(cd):
	return "✓" if cd<=0 else "%d с"%ceili(cd)

var hero_shadow
var partner_shadow
func plant_shadow(person,decal):
	var p=person.position
	var floor_y=city.deck(p,.08) if p.y>.02 else 0.
	var drop=maxf(0.,p.y-floor_y)
	decal.position.y=.045-drop
	decal.scale=Vector3(1.+.32*drop,1.,.76+.22*drop)
	decal.material_override.set_shader_parameter("strength",.82/(1.+drop*.93))

func shadow(n,r):
	var a=MeshInstance3D.new()
	a.mesh=PlaneMesh.new()
	a.mesh.size=Vector2.ONE*r*2.83
	var m=ShaderMaterial.new()
	m.shader=Shader.new()
	m.shader.code="""shader_type spatial;
render_mode unshaded;
uniform float strength=.87;
void fragment(){ ALBEDO=vec3(.024,.022,.021); ALPHA=strength*(1.-smoothstep(.06,.5,length(UV-.5))); }"""
	a.material_override=m
	n.add_child(a)
	a.position.y=.022
	a.scale.z=.69
	return a

func self_test():
	await get_tree().process_frame
	start=false;menu.hide();hud.show()
	set_process(false)
	var testkey=InputEventKey.new()
	testkey.pressed=true
	for side in [-1,1]:
		for z in [-23,-41]:
			var p=Vector3(0,0,z)
			for j in 90:p=city.slide(p,Vector3(side*.2,0,0))
			print("DOOR ",p)
			assert(abs(p.x)>17)
			assert(not city.clear(Vector3(0,0,z+2),Vector3(11*side,0,z+2)))
		for z in [-32,-50]:
			var p=city.slide(Vector3.ZERO+Vector3(0,0,z-.02),Vector3(18*side,0,0))
			print("ALLEY ",p)
			assert(abs(p.x)>17)
	for side in [-1,1]:
		var passage=city.slide(Vector3(0,0,-2.5 if side>0 else -6.5),Vector3(side*18,0,0))
		assert(abs(passage.x)>17)
		assert(city.slide(passage,Vector3(0,0,-47)).z<-49)
	for item in cases:
		assert(city.clear(item.position,item.position+Vector3(.1,0,.1)))
		print("LOOT ",item.position)
	assert(enemies.is_empty())
	spawn(Vector3.ZERO,false)
	var dummy=enemies[0]
	dummy.node.position=hero.position+Vector3.FORWARD*1.6
	bash()
	assert(dummy.hp<62 and dummy.stun>0)
	print("BASH ",dummy.hp)
	assert(dummy in fallen and not dummy.node.is_queued_for_deletion())
	var balance=souls
	hurt(dummy,500)
	assert(balance==souls)
	tick_fallen(1.7)
	assert(dummy.mob.age>1.5)
	tick_fallen(18.)
	assert(fallen.is_empty())
	for side in [-1,1]:
		for z in [-12,-26,-44]:
			var p=city.slide(Vector3(18*side,0,z),Vector3(17*side,0,0))
			print("EXT ",p)
			assert(absf(p.x)>34.)
		assert(city.slide(Vector3(35*side,0,-3),Vector3(0,0,-49)).z< -51)
	print("EXPANSION OK")
	reset()
	deploy()
	spawn(Vector3.ZERO,false)
	dummy=enemies[0]
	dummy.rise=0
	dummy.node.position=gadgets[0].node.position+Vector3.FORWARD*5.9
	gadgets[0].node.aim_at(dummy.node.position+UP*1.06)
	for step in 24:
		gadgets[0].node.aim_at(dummy.node.position+UP*1.06)
		gadgets[0].node.tick(.016)
	shot(gadgets[0].node,true)
	assert(dummy.hp<62)
	testkey.physical_keycode=KEY_X
	_input(testkey)
	print("TURRET + EMP ",dummy.hp," stun ",dummy.stun)
	assert(dummy.stun>0)
	testkey.physical_keycode=KEY_C
	_input(testkey)
	assert(boost>0)
	gadgets[0].cd=0
	_process(.016)
	print("BOOST interval ",gadgets[0].cd)
	reset()
	var levelup=InputEventKey.new()
	levelup.pressed=true
	levelup.physical_keycode=KEY_1
	levelup.keycode=KEY_1
	points_rng.seed=317
	seed(317)
	var seen={}
	next_spawn=10.
	testkey.physical_keycode=KEY_SPACE
	_input(testkey)
	var peak=0.
	var ground=hero.position
	for j in 55:
		_process(1./60)
		peak=maxf(peak,hero.position.y)
		assert((gun.transform*gun.GRIP).distance_to(model.transform*model.palm(gun.aim))<.0001)
	assert(peak>.76 and model.position.y==0 and jump_left==0 and hero.position.distance_to(ground)<.01)
	print("JUMP ",peak)
	for center in city.vehicles:
		for side in [-1,1]:
			land()
			hero.position=center+Vector3.RIGHT*1.25*side
			begin_jump()
			for j in 60:
				jump_left=maxf(0.,jump_left-1./60)
				travel(Vector3.LEFT*side*(.04 if j<37 else 0.),1./60)
			assert(hero.position.y>1.3 and jump_left==0)
			for j in 65:travel(Vector3.LEFT*side*.045,1./60)
			assert(hero.position.y==0 and absf(hero.position.x-center.x)>1.3)
	for center in city.vehicles:
		land()
		var approach=Vector3.FORWARD if center.z> -3 and center.z<0 else Vector3.BACK
		hero.position=center+approach*2.52
		begin_jump()
		for j in 35:
			jump_left=maxf(0.,jump_left-1./30)
			travel(-approach*(.09 if j<17 else 0.),1./30)
		print("HOOD ",center," ",hero.position)
		assert(hero.position.y>=.88)
		for j in 50:travel(approach*.08,1./30)
		assert(hero.position.y==0 and (hero.position-center).dot(approach)>2.55)
	print("CAR TESTS ",city.vehicles.size()*3)
	land();hero.position=ground
	for side in [-1,1]:
		var route=city.slide(Vector3(35*side,0,-3),Vector3.BACK*24)
		assert(route.z>20.)
		assert(absf(city.slide(route,Vector3.LEFT*side*35).x)<.1)
	for bag in aid_bags:
		hero.position=bag.position*Vector3(1,0,1)+Vector3.FORWARD*.94
		var stock_before=kits
		collect();collect()
		assert(kits==stock_before+1)
	kits=2
	hero.position=ground
	print("SOUTH OK / AID OK")
	for j in 120:
		model.animate(.016,5.9,0,0)
		gun.tick(.016,j>80,model)
		assert((gun.transform*gun.GRIP).distance_to(model.transform*model.palm(gun.aim))<.0001)
	print("GRIP OK")
	reset()
	spawn(Vector3(0,0,-1),false,0)
	enemies[0].rise=0
	assert(trace_round(Vector3(0,1.64,4),Vector3(0,1.64,-6))[2])
	assert(trace_round(Vector3(.68,1.2,4),Vector3(.68,1.2,-6))[1]==null)
	city.wall(0,1,1,.1)
	assert(trace_round(Vector3(0,1.1,4),Vector3(0,1.1,-6))[1]==null)
	city.walls.pop_back()
	city.wall(0,1,1,.1,.76)
	assert(trace_round(Vector3(0,1.1,4),Vector3(0,1.1,-6))[1]!=null)
	city.height_map.erase(city.walls.size()-1)
	city.walls.pop_back()
	print("MISS HEAD COVER OK")
	reset()
	swap_weapon()
	assert(gun.short and ammo==2)
	yaw=.20;pitch=.065
	for x in [-.32,.32,4.]:
		spawn(hero.position+Vector3(x,0,-2),false,0)
		enemies.back().rise=0
	cooldown=0;test_fire=true
	_process(.016)
	test_fire=false
	assert(ammo==1 and kills==2 and enemies.size()==1)
	cooldown=0;swap_weapon()
	assert(ammo==8 and not gun.short)
	cooldown=0;swap_weapon()
	assert(ammo==1 and gun.short)
	ammo=0;cooldown=0
	for j in 108:
		_process(1./60)
		assert((gun.transform*gun.GRIP).distance_to(model.transform*model.palm(gun.aim))<.0001)
	assert(ammo==2 and reload_time<=0)
	print("SCATTER / MAGAZINES / RELOAD OK")
	cooldown=0;swap_weapon()
	souls=0
	reset()
	for enemy_type in [0,2]:
		reset()
		spawn(hero.position+Vector3.FORWARD,false,enemy_type)
		enemies[0].rise=0;enemies[0].wind=.01
		jump_left=JUMP_TIME*.56
		_process(.016)
		assert((hp==maxhp)==(enemy_type==0))
	reset()
	print("JUMP HIT TEST OK")
	next_spawn=.38
	director(.1)
	assert(enemies.is_empty())
	for j in 17:director(5.)
	assert(enemies.size()>0 and enemies.size()<=3)
	for level in [1,3,5,7,61]:
		assert(population_limit(level)==mini(6,3+floori(level*.5)))
		assert(population_limit(level,level)==population_limit(level)+1)
	assert(population_limit(1,5)==5)
	lv=7
	for j in 28:
		director(7.)
		assert(enemies.size()<=6)
	print("HIGH LEVEL ",enemies.size())
	lv=1
	trim_population()
	assert(enemies.size()<=3)
	print("POPULATION ",enemies.size())
	reset()
	for i in 8:
		director(6.)
		assert(enemies.size()==1)
		var mob=enemies[0]
		seen[mob.kind]=true
		var previous=souls
		hurt(mob,500)
		assert(radio.chain==i+1)
		assert(souls==previous+TRIBUTES[mob.kind]+(18 if i in [2,5] else 0))
	assert(seen.size()==3 and not boss and kills==8)
	print("FARM ",souls," TYPES ",seen)
	while ranks[2]<MAX_RANK and souls>=price(2):upgrade(2)
	hero.position=GATE
	testkey.physical_keycode=KEY_E
	_input(testkey)
	assert(not boss)
	circuit.activate(0,circuit.STOPS[0]+UP)
	circuit.activate(1,circuit.STOPS[1]+UP)
	assert(enemies.back().elite)
	var sentinel=enemies.back()
	sentinel.rise=0.
	hurt(sentinel,1500)
	assert(sentinel.hp>0 and sentinel.state=="broken")
	hurt(sentinel,650)
	hero.position=Vector3(76.,0.,-60.)
	trials.pre(.016)
	var canal=enemies.back()
	assert(canal.flooded)
	canal.rise=0.
	var before_canal=souls
	hurt(canal,800)
	assert(canal.state=="broken")
	hurt(canal,700)
	assert(trials.relic and souls==before_canal+225)
	hero.position=GATE
	while ranks[0]<MAX_RANK and souls>=price(0):upgrade(0)
	_input(testkey)
	assert(boss and enemies.size()==1)
	for tick in 1800:
		if tick%120==0:await get_tree().process_frame
		if hp<maxhp-44 and kits>0:heal()
		if surge<=0:
			testkey.physical_keycode=KEY_C
			_input(testkey)
		var engine=enemies[0]
		# Respond to the telegraphs instead of tanking area hits in the test run.
		if engine.state=="aim" and engine.action==trials.SLAM:
			var away=hero.position-engine.node.position
			away.y=0.
			if away.length()<engine.size+.2:
				if absf(hero.position.x-80.)>6. or absf(hero.position.z)>11.:
					away=Vector3.RIGHT.rotated(UP,atan2(-away.x,-away.z))
					if away.dot(hero.position-Vector3(80,0,0))>0:away=-away
				travel(away.normalized()*.154,1./30.)
		if engine.state=="attack" and engine.action==trials.SURF and jump_left<=0. and energy>=18:
			var radius=lerpf(1.17,engine.size,1.-engine.timer/engine.total)
			if hero.position.distance_to(engine.aim)-radius<2.8:
				begin_jump();energy-=18
		if engine.state=="aim" and engine.action==trials.TRACK:
			var side=1. if hero.position.x<=80. else -1.
			if absf(hero.position.x-engine.lanes[0])<1.6:
				if engine.lanes.size()>1:side=signf(engine.lanes[0]-engine.lanes[1])
				travel(Vector3.RIGHT*side*.155,1./30.)
		if tick%370==0:deploy()
		if tick%245==80:shock()
		if not enemies.is_empty():
			var off=enemies[0].node.position-hero.position
			yaw=atan2(-off.x,-off.z)+asin(clampf(.43/maxf(.44,off.length()),0.,.99))
			pitch=.02
		test_fire=true
		_process(1.0/30)
		if won or hp<=0:break
	test_fire=false
	print("DEPOT ",lv," ",maxhp," ",hp," ",damage," ",kits," ",won)
	assert(won)
	for j in 100:_process(.02)
	assert(fallen.back().mob.age>1.5)
	print("CHECK kills=",kills," level=",lv," boss=",boss," won=",won," hp=",hp)
	reset()
	print("RESET ",enemies.size()," / ",hp)
	var previous_damage=damage
	var previous_max=maxhp
	for item in cases:
		hero.position=item.position*Vector3(1,0,1)
		collect();collect()
	assert(collected==cases.size() and collected==17 and damage==previous_damage+18 and maxhp==previous_max+80)
	print("CACHE CHECK ",collected)
	assert(charm)
	suffer(9999)
	assert(not charm and hp==ceil(maxhp*.3))
	suffer(9999)
	assert(hp>0)
	grace=0
	suffer(9999)
	assert(hp==0)
	hp=maxhp
	print("CHARM OK")
	souls=0
	var old_lv=lv
	upgrade(1)
	assert(lv==old_lv)
	souls=10000
	for stat in 6:
		var old=souls;var fee=price(stat)
		upgrade(stat)
		assert(souls==old-fee)
	assert(wounds(100)==97 and endurance()==115)
	sheet.display(1);sheet.select(1);sheet.purchase()
	assert(endurance()==130)
	sheet.display(2)
	hp=10;sheet.heal()
	assert(hp==55 and kits==1)
	sheet.display(0)
	assert(not paused and soundbank.clips.size()==30 and soundbank.clips.has("shards") and soundbank.clips.has("alarm"))
	mixer.toggle()
	mixer.sliders[2].value=0
	assert(AudioServer.is_bus_mute(AudioServer.get_bus_index("Steps12")))
	mixer.defaults();mixer.toggle()
	assert(not paused and not mixer.visible)
	print("STATS / INVENTORY / AUDIO OK")
	reset()
	var bal=souls
	calls.activate(2,calls.PLACES[2])
	assert(calls.flags==0)
	for i in [0,2,1]:
		var place=calls.PLACES[i]+Vector3.BACK*1.6
		assert(city.clear(place,place+Vector3.BACK*.05))
		hero.position=place;calls.press(i);calls.press(i)
	assert(calls.flags==7 and souls==bal+100)
	kills=6;circuit.flags=7;hero.position=GATE;enter_depot()
	calls.press(-1)
	var old_p=enemies[0].node.position
	for j in 35:_process(.05)
	assert(enemies[0].node.position==old_p and calls.spent)
	for j in 50:_process(.05)
	calls.press(-1)
	assert(enemies[0].node.position!=old_p and calls.freeze==0.)
	reset();assert(calls.flags==0 and not calls.spent)
	print("LINE 03 / BOTH BRANCHES / FREEZE OK")
	get_tree().quit()









# Two-player ENet session. World, hit detection, AI and loot payouts live on the host.
const PORT=30317
var hosting=false
var guest=false
var linked=false
var joining=false
var partner=Node3D.new()
var mate_model
var mate_gun
var mate_target=Vector3.ZERO
var mate_rot=0.
var mate_hp=100.
var mate_max=100
var mate_damage=32
var mate_hit=0.
var mate_jump=0.
var mate_aim=false
var mate_boost=0.
var mate_pitch=0.
var mate_load=0.
var mate_stab=0.
var mate_speed=0.
var walk_velocity=Vector3.ZERO
var mate_walk_velocity=Vector3.ZERO
var mate_status
var net_info
var address
var net_buttons=[]
var sync_timer=0.
var epoch=0
var serial=0
var firing_remote=false
var action_cd=[0.,0.,0.,0.,0.]
var revive_in=8.
var waiting_time=0.

func network_ui():
	multiplayer.peer_connected.connect(peer_arrived)
	multiplayer.peer_disconnected.connect(peer_left)
	multiplayer.connection_failed.connect(net_fail)
	multiplayer.server_disconnected.connect(net_fail)
	var net_toggle=Button.new()
	menu.add_child(net_toggle)
	net_toggle.position=Vector2(443,607)
	net_toggle.size=Vector2(153,37)
	net_toggle.text="Кооператив    +"
	Ink.style(net_toggle)
	net_panel=Control.new()
	menu.add_child(net_panel)
	net_panel.hide()
	net_toggle.pressed.connect(func():
		net_panel.visible=not net_panel.visible
		net_toggle.text="Кооператив    −" if net_panel.visible else "Кооператив    +"
		if not net_panel.visible:address.release_focus())
	Ink.panel_at(net_panel,762,366,464,268,Ink.GLASS,Ink.ORANGE)
	label(net_panel,"02    /    КООПЕРАТИВ     •     2 ИГРОКА",788,392,17,Ink.JADE)
	address=LineEdit.new()
	net_panel.add_child(address)
	address.placeholder_text="IPv4 хоста или адрес в общей VPN"
	address.position=Vector2(787,449)
	address.size=Vector2(410,46)
	address.max_length=64
	address.text_submitted.connect(func(_t):connect_game())
	for i in 2:
		var b=Button.new()
		net_panel.add_child(b)
		Ink.style(b)
		b.position=Vector2(787+i*211,508)
		b.size=Vector2(199,46)
		b.text=["Создать игру","Подключиться"][i]
		b.pressed.connect(host_game if i==0 else connect_game)
		net_buttons.append(b)
	net_info=label(net_panel,"UDP 30317    /    У обоих должна быть версия 0.53\nEsc — отменить подключение",787,577,15)
	mate_status=label(hud,"",52,184,16,Color("89e4de"))
	add_child(partner)
	mate_model=Actor.new()
	partner.add_child(mate_model)
	mate_gun=Pistol.new()
	partner.add_child(mate_gun)
	partner_shadow=shadow(partner,.46)
	var tag=Label3D.new()
	tag.text="◆  НАПАРНИК"
	tag.modulate=Color("89e4de")
	tag.font_size=28
	tag.position.y=2.14
	tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	partner.add_child(tag)
	partner.hide()

func play_now():
	tuner.install()
	quiet.restart()
	if model.rogue:
		sheet.list_titles[2]="Клинок"
		sheet.definitions[2]="Базовый урон катаны"
		sheet.definitions[3]="Урон раскола"
		sheet.definitions[4]="Мощность вихря"
		sheet.notes[2]="Усиливает всю серию и вихрь."
		sheet.notes[3]="Усиливает V и третий удар серии."
		sheet.notes[4]="Вихрь получает ещё 12% от базового урона."
	if model.mage:
		sheet.list_titles[2]="Сигнал"
		sheet.list_titles[4]="Связь"
		sheet.definitions[2]="Сила заклинаний"
		sheet.definitions[3]="Урон в ближнем бою"
		sheet.definitions[4]="Мощность Цепи и Стазиса"
		sheet.notes[2]="Повышает базовый урон заклинаний\nи ближней атаки на основе сигнала."
		sheet.notes[3]="Усиливает ближнюю атаку на V."
		sheet.notes[4]="Цепь и Стазис получают ещё 12%\nот базового урона за ранг."
	staged.hide();bar.hide();title.hide()
	if not model.rogue:gun.tick(.016,false,model)
	selector.clear_lens(self)
	start=false
	traps.enabled=true
	menu.hide()
	hud.show()
	hero.rotation.y=PI
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	cooldown=.33

func host_game():
	if joining or not start:return
	if model.rogue:
		net_info.text="Акаме пока доступна только в одиночной игре."
		return
	var peer=ENetMultiplayerPeer.new()
	if "--test-host" in OS.get_cmdline_user_args():peer.set_bind_ip("127.0.0.1")
	if peer.create_server(PORT,1)!=OK:
		net_info.text="Порт 30317 занят. Закрой другую копию хоста."
		return
	multiplayer.multiplayer_peer=peer
	hosting=true
	play_now()
	mate_status.text="ХОСТ   /   UDP 30317   •   Ждём напарника"
	print("HOST_READY")

func connect_game():
	if joining or not start:return
	if model.rogue:
		net_info.text="Акаме пока доступна только в одиночной игре."
		return
	var ip=address.text.strip_edges()
	if not ip.is_valid_ip_address() or ip.contains(":"):
		net_info.text="Укажи IPv4 хоста без порта"
		return
	var peer=ENetMultiplayerPeer.new()
	if peer.create_client(ip,PORT)!=OK:
		net_info.text="Не удалось начать подключение"
		return
	joining=true
	waiting_time=0.
	multiplayer.multiplayer_peer=peer
	net_info.text="Подключаемся…   /   Esc — отменить"
	for b in net_buttons:b.disabled=true

func net_fail():
	if guest:
		leave_session()
	elif joining:
		joining=false
		multiplayer.multiplayer_peer=OfflineMultiplayerPeer.new()
		for b in net_buttons:b.disabled=false
		net_info.text="Нет соединения. Проверь IPv4 и UDP 30317."

func leave_session():
	linked=false
	guest=false
	hosting=false
	multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer=OfflineMultiplayerPeer.new()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	get_tree().reload_current_scene.call_deferred()

func peer_arrived(id):
	if not hosting:return
	if boss or won or hp<=0:
		multiplayer.multiplayer_peer.disconnect_peer(id)
		return
	linked=true
	epoch+=1
	mate_level=1;mate_hp=100;mate_max=100;mate_damage=32;mate_boost=0;mate_hit=0
	trim_population()
	action_cd.fill(0.)
	partner.position=city.limit(hero.position,hero.position+Vector3.RIGHT*1.25,.36)
	mate_target=partner.position
	partner.show()
	paused=false
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	begin_team.rpc_id(id,epoch,partner.position,hero.position,kills,calls.flags,calls.spent,calls.freeze,alarms.broken)
	notify("Напарник в городе")
	print("TEAM_CONNECTED")

func peer_left(_id):
	if not hosting:return
	linked=false
	trim_population()
	partner.hide()
	for g in gadgets.duplicate():
		if g.remote:g.node.queue_free();gadgets.erase(g)
	mate_status.text="ХОСТ   /   Напарник отключился"
	notify("Напарник вышел")

@rpc("authority","call_remote","reliable")
func begin_team(round_id,pos,host_pos,count,links,used,remaining,glass):
	if not joining:return
	joining=false;guest=true;linked=true;epoch=round_id
	play_now()
	hero.position=pos;partner.position=host_pos;mate_target=host_pos
	partner.show()
	kills=count
	calls.flags=links;calls.spent=used;calls.freeze=remaining
	alarms.sync(glass)
	print("CLIENT_READY")

@rpc("authority","call_remote","reliable")
func new_area(round_id,depot,links,used):
	if not guest:return
	epoch=round_id
	var carry=[kits,alarms.supplies]
	reset()
	if depot:
		kits=carry[0];alarms.supplies=carry[1]
	revive_in=8.
	boss=depot
	calls.flags=links;calls.spent=used
	hero.position=Vector3(81.25,0,9.3) if boss else Vector3(1.25,0,4)
	partner.position=hero.position-Vector3.RIGHT*1.25
	mate_target=partner.position
	mate_hp=mate_max
	paused=false
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	notify("ДЕПО 03" if boss else "Новая петля")

func change_area():
	revive_in=8.
	epoch+=1
	partner.position=hero.position+Vector3.RIGHT*1.25
	mate_target=partner.position
	mate_hp=mate_max;mate_hit=0.;mate_boost=0.
	action_cd.fill(0.)
	hp=maxhp
	new_area.rpc(epoch,boss,calls.flags,calls.spent)

func player_state():
	return [hero.position,hero.rotation.y,hp,maxhp,damage,jump_left,raised>0 or stab>.32,walk_velocity.length(),gun.short,reload_time,stab,gun.kick,pitch,ranks[3],ranks[4],lv,model.mage,boost,walk_velocity,ray_local.target]

func pose_received(data):
	if not data is Array or data.size()<18 or not data[0] is Vector3 or not data[0].is_finite():return
	if (absf(data[0].x-80.)>20. if boss else (data[0].x< -86. or data[0].x>47.)) or absf(data[0].z)>70. or data[0].y< -.01 or data[0].y>2.45:return
	if not data[16] is bool:return
	mate_model=switch_body(mate_model,data[16])
	mate_target=data[0]
	mate_end=null
	if data.size()>19 and data[19] is Vector3 and data[19].is_finite() and data[19].distance_to(mate_target)<18.:mate_end=data[19]
	mate_rot=data[1]
	mate_max=clampi(data[3],100,100000)
	mate_hp=clampf(data[2],0,mate_max)
	mate_damage=clampi(data[4],32,100000)
	mate_jump=data[5]
	mate_aim=data[6]
	mate_walk_velocity=Vector3.BACK.rotated(UP,mate_rot)*clampf(data[7],0.,5.)
	if data.size()>18 and data[18] is Vector3 and data[18].is_finite():mate_walk_velocity=data[18].limit_length(5.)
	mate_speed=mate_walk_velocity.length()
	if guest:mate_boost=clampf(data[17],0.,5.)
	mate_pitch=data[12]
	mate_level=clampi(data[15],1,61)
	mate_force=clampi(data[13],0,10);mate_tech=clampi(data[14],0,10)
	if mate_load<=0 and data[9]>0:soundbank.sound("click" if mate_model.mage else ("break" if data[8] else "mag"),-11,1.,partner.position)
	mate_gun.short=data[8];mate_load=data[9];mate_stab=data[10]
	mate_gun.kick=maxf(mate_gun.kick,data[11])
	if partner.position.distance_to(mate_target)>7.:partner.position=mate_target

@rpc("any_peer","call_remote","unreliable_ordered",1)
func movement(round_id,data):
	if hosting and linked and round_id==epoch:pose_received(data)

func target_for(p):
	if linked and mate_hp>0 and city.clear(p,partner.position):
		if hp<=0 or not city.clear(p,hero.position) or p.distance_squared_to(partner.position)<p.distance_squared_to(hero.position):return partner.position
	return hero.position

func strike_team(pos,radius,amount,height):
	if linked and mate_hp>0 and partner.position.distance_to(pos)<radius and mate_hit<=0 and partner.position.y<height and city.clear(pos,partner.position):
		mate_hit=.43
		mate_hp=maxf(0,mate_hp-amount)
		take_hit.rpc(epoch,amount,pos)

@rpc("authority","call_remote","reliable")
func take_hit(round_id,amount,origin=null):
	if guest and round_id==epoch and hp>0:
		suffer(amount,origin);hit=.43;soundbank.sound("bash",-6)

@rpc("authority","call_remote","reliable")
func bounty(round_id,kind,id,front,elite,impact):
	if not guest or round_id!=epoch:return
	if elite:circuit.defeated()
	if boss and kind==3:
		won=true;hazard.hide()
	var tribute=180 if elite else TRIBUTES[kind]
	souls+=tribute
	reward_time=1.65
	reward_label.text="%s   /   +%d"%["Смотритель" if elite else TYPES[kind],tribute]
	for e in enemies:
		if e.id==id:
			soundbank.mob(e,2)
			e.mob.impact=impact;fall_enemy(e,front);e.life.hide();e.warn.hide()
			fallen.append(e);enemies.erase(e)
			if fallen.size()>10:fallen.pop_front().node.queue_free()
			break

func send_action(code):
	request_action.rpc_id(1,epoch,code,yaw,zoom,player_state(),cam.position,pitch)

@rpc("any_peer","call_remote","reliable")
func request_action(round_id,code,angle,focus,data,eye,tilt):
	if not hosting or not linked or round_id!=epoch or won or not code is int or code<0 or code>4:return
	if action_cd[code]>0 or mate_hp<=0:return
	if not eye is Vector3 or not eye.is_finite() or not is_finite(tilt) or not is_finite(angle):return
	pose_received(data)
	if mate_hp<=0:return
	if eye.distance_to(mate_target)>6.5:return
	remote_eye=eye
	remote_pitch=clampf(tilt,-.95,1.18)
	action_cd[code]=[.13 if mate_boost>0 else .30,.56,11.,7.,17.][code]
	if code==0 and mate_model.mage and not mate_gun.short:action_cd[0]=.055
	var saved=[hero,model,gun,yaw,zoom,damage,raised,energy,stab,turret,emp]
	hero=partner;model=mate_model;gun=mate_gun;yaw=angle;zoom=focus;damage=mate_damage
	firing_remote=true
	var drawn_position=hero.position
	hero.position=mate_target
	match code:
		0:shot(hero,false)
		1:bash()
		2:deploy()
		3:shock()
		4:
			mate_boost=5.
			if model.mage:send_spell([hero.position+UP*.065],3)
	firing_remote=false
	hero.position=drawn_position
	hero=saved[0];model=saved[1];gun=saved[2];yaw=saved[3];zoom=saved[4];damage=saved[5]
	raised=saved[6];energy=saved[7];stab=saved[8];turret=saved[9];emp=saved[10]

@rpc("authority","call_remote","unreliable",2)
func tracer(round_id,p,goal,auto,audible,heavy,wired,surface):
	if guest and epoch==round_id:draw_beam(p,goal,auto,audible,heavy,wired,surface)

func broadcast_world():
	var mobs=[]
	for e in enemies:
		mobs.append([e.id,e.kind,e.node.position,e.node.rotation.y,e.hp,e.wind,e.stun,e.rise,e.mob.walk>.15,e.mark_time,e.bind_time,e.elite,e.max,e.mob.impact])
	var sentries=[]
	for g in gadgets:sentries.append([g.id,g.node.position])
	world.rpc(epoch,player_state(),kills,won,mobs,sentries,hazard.visible,hazard.position,circuit.flags,circuit.stripe.visible,circuit.strip_start,circuit.strip_stop)

@rpc("authority","call_remote","unreliable_ordered",1)
func world(round_id,data,count,victory,mobs,sentries,danger,where,power,rush,from_point,to_point):
	if not guest or round_id!=epoch:return
	pose_received(data)
	kills=count;won=won or victory
	circuit.flags|=power
	if rush and not boss and not (circuit.flags&4):circuit.lane(from_point,to_point)
	else:circuit.stripe.hide()
	hazard.visible=danger and not won;hazard.position=where
	var old={}
	for e in enemies:old[e.id]=e
	for a in mobs:
		var e=old.get(a[0])
		if e==null:
			spawn(a[2],a[1]==3,a[1],a[11])
			e=enemies.back();e.id=a[0]
		old.erase(a[0])
		e.max=a[12];e.dest=a[2];e.rot=a[3]
		if a[4]<e.hp and e.mob.pain<=0:e.mob.recoil_local(a[13]);soundbank.mob(e,1)
		if a[5]>0 and e.wind<=0:soundbank.mob(e,0)
		e.hp=a[4];e.wind=a[5];e.stun=a[6];e.rise=a[7];e.moving=a[8];e.mark_time=a[9];e.bind_time=a[10]
		e.warn.visible=e.wind>0
		e.life.visible=not e.big and e.rise<=0
		e.life.scale.x=.86*float(e.hp)/e.max
		if e.big:bar.size.x=280.*e.hp/1400.
	for e in old.values():
		enemies.erase(e)
		e.life.hide();e.warn.hide()
		fall_enemy(e,false);fallen.append(e)
		if fallen.size()>10:fallen.pop_front().node.queue_free()
	old.clear()
	for g in gadgets:old[g.id]=g
	for a in sentries:
		if not old.has(a[0]):
			var n=Sentry.new()
			add_child(n);shadow(n,.68);n.position=a[1]
			gadgets.append({"node":n,"id":a[0],"ttl":9.,"cd":1.,"remote":false})
		old.erase(a[0])
	for g in old.values():gadgets.erase(g);g.node.queue_free()

func team_frame(dt):
	if joining:
		waiting_time+=dt
		if waiting_time>12.:net_fail()
	if not linked:return
	mate_hit=maxf(0,mate_hit-dt)
	mate_boost=maxf(0,mate_boost-dt)
	for i in action_cd.size():action_cd[i]=maxf(0,action_cd[i]-dt)
	var blend=1.-exp(-22.*dt)
	partner.position=partner.position.lerp(mate_target,blend)
	if guest:
		for e in enemies:
			e.node.position=e.node.position.lerp(e.dest,blend)
			e.node.rotation.y=lerp_angle(e.node.rotation.y,e.rot,blend)
			if calls.freeze<=0:e.mob.tick(dt,e.wind,e.stun>0,e.moving)
	partner.rotation.y=lerp_angle(partner.rotation.y,mate_rot,blend)
	var phase=1.-mate_jump/JUMP_TIME if mate_jump>0 else 0.
	mate_model.position.y=0.
	plant_shadow(partner,partner_shadow)
	var relative=mate_walk_velocity.rotated(UP,-partner.rotation.y).normalized()
	mate_model.animate(dt,mate_speed,phase,mate_hit*2.,relative.x if mate_aim else 0.,mate_aim and relative.z<-.5 and absf(relative.x)<.5)
	animate_upper(mate_model,mate_gun,dt,mate_load,mate_stab,mate_aim)
	partner.visible=true
	if mate_hp>0 and mate_end!=null and mate_model.mage and not mate_gun.short and not won:
		ray_mate.render(mate_gun.muzzle(),mate_end,cam.position,mate_boost>0)
	else:ray_mate.stop()
	mate_status.text=("%s   /   Напарник   %d из %d ОЗ    •    %d м"%["ХОСТ" if hosting else "ГОСТЬ",mate_hp,mate_max,hero.position.distance_to(partner.position)]) if mate_hp>0 else "Напарник ранен   /   Продержись 8 секунд"
	if hp<=0 and mate_hp>0 and not won:
		revive_in-=dt
		if revive_in<=0:
			land()
			hero.position=city.limit(partner.position,partner.position+Vector3.RIGHT*.9,.36)
			hp=ceil(maxhp*.5)
			hit=.75
			ammo=capacity()
			reload_time=0.
			notify("Возвращение в бой")
	else:revive_in=8.
	sync_timer-=dt
	if sync_timer<=0:
		sync_timer=.045
		if hosting:broadcast_world()
		else:movement.rpc_id(1,epoch,player_state())


func pair_test():
	var game=self
	var root=get_tree()
	var process_frame=get_tree().process_frame
	if "--test-host" in OS.get_cmdline_user_args():
		if "--mage" in OS.get_cmdline_user_args():game.choose(true)
		game.host_game()
		while not game.linked:await process_frame
		game.reset()
		game.next_spawn=1000.
		game.calls.activate(0,game.calls.PLACES[0])
		game.calls.activate(1,game.calls.PLACES[1])
		game.spawn(Vector3(.7,0,3.3),false,0)
		game.enemies[0].rise=0.
		game.enemies[0].wind=.3
		await get_tree().create_timer(.8).timeout
		var test_car=alarms.cars[3]
		alarms.strike(city.bullet_limit(test_car.position+Vector3(-2.,1.1,0),test_car.position+UP*1.1))
		assert(alarms.broken==8)
		print("HOST DAMAGE ",game.hp," ",game.mate_hp)
		var roof_seen=false
		while game.kills<1:
			if mate_target.y>1.3:roof_seen=true
			await process_frame
		print("HOST ROOF ",roof_seen," LEVEL ",mate_level," CAP ",population_limit(lv,mate_level))
		game.hp=0
		game.revive_in=.45
		await get_tree().create_timer(.65).timeout
		print("REVIVED ",game.hp)
		print("REMOTE CLASS ",mate_model.mage," SECONDARY ",mate_gun.short)
		print("HOST KILL ",game.souls," ",game.gadgets.size())
		for j in 5:
			game.spawn(Vector3(0,0,-1),false,1)
			game.hurt(game.enemies[0],500)
		await get_tree().create_timer(.8).timeout
		game.hero.position=game.GATE
		game.enter_depot()
		assert(not game.boss)
		game.circuit.activate(0,game.circuit.STOPS[0]+UP)
		await get_tree().create_timer(.72).timeout
		print("HOST NODES ",game.circuit.flags)
		if game.circuit.flags!=3:return
		game.hurt(game.enemies.back(),1500)
		game.enter_depot()
		print("DEPOT ",game.boss)
		await get_tree().create_timer(.7).timeout
		game.hurt(game.enemies[0],1378)
		var saw_ray=false
		while not game.won:
			if game.ray_mate.visible:saw_ray=true
			await process_frame
		print("HOST REMOTE BEAM ",saw_ray)
		print("HOST WON ",game.souls," STOP ",calls.spent)
		await get_tree().create_timer(.9).timeout
		game.reset();game.change_area()
		await get_tree().create_timer(1.).timeout
		print("LEFT ",game.linked)
	else:
		if "--mage" in OS.get_cmdline_user_args():game.choose(true)
		game.address.text="127.0.0.1"
		game.connect_game()
		while not game.linked:await process_frame
		await get_tree().create_timer(.95).timeout
		print("CLIENT DAMAGE ",game.hp," ",game.mate_hp," MOBS ",game.enemies.size())
		game.lv=5
		game.charm=true
		game.take_hit(game.epoch,9999)
		game.take_hit(game.epoch,9999)
		for k in 12:
			if alarms.broken==8:break
			await process_frame
		print("CLIENT GLASS ",alarms.broken)
		assert(alarms.broken==8)
		print("CLIENT CHARM ",game.hp," ",game.charm)
		game.hero.position=Vector3(-3.86,1.34,-27.8)
		await get_tree().create_timer(.36).timeout
		game.hero.position=game.calls.PLACES[2]+Vector3.BACK*1.55
		await get_tree().create_timer(.2).timeout
		game.calls.press(2)
		await get_tree().create_timer(.24).timeout
		print("CLIENT LINK ",game.calls.flags)
		game.hero.position=Vector3(1.75,0,4)
		await get_tree().create_timer(.18).timeout
		game.gun.short=true
		game.yaw=1.28
		game.pitch=.16
		await process_frame
		await process_frame
		game.send_action(2)
		game.send_action(0)
		await get_tree().create_timer(.42).timeout
		print("CLIENT TURRETS ",game.gadgets.size())
		game.send_action(0)
		await get_tree().create_timer(.25).timeout
		print("CLIENT KILL ",game.souls," ",game.kills)
		while game.circuit.flags==0:await process_frame
		game.hero.position=game.circuit.STOPS[1]+Vector3.BACK*1.6
		await get_tree().create_timer(.18).timeout
		game.circuit.use()
		await get_tree().create_timer(.3).timeout
		print("GUEST NODES ",game.circuit.flags," MINI ",game.enemies.size())
		while not game.boss:await process_frame
		await get_tree().create_timer(.9).timeout
		game.calls.press(-1)
		for j in 90:
			if game.calls.spent:break
			await process_frame
		print("CLIENT FREEZE ",game.calls.freeze)
		game.swap_weapon()
		await get_tree().create_timer(.38).timeout
		print("TEST READY ",game.ammo," ",game.gun.short)
		game.yaw=.13
		game.pitch=.012
		await process_frame
		await process_frame
		print("CLIENT BOSS ",game.enemies.size()," ",game.hero.position)
		game.test_fire=true
		await get_tree().create_timer(.4).timeout
		game.test_fire=false
		print("BEAM REMAINING ",game.ammo," ",game.ray_local.target)
		for j in 90:
			if game.won or not game.boss:break
			await process_frame
		print("CLIENT WON ",game.won," ",game.souls)
		for j in 180:
			if not game.boss:break
			await process_frame
		print("CLIENT RESET ",game.boss," ",game.kills," ",game.hero.position)
		game.multiplayer.multiplayer_peer.close()
	get_tree().quit()



































