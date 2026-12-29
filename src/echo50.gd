extends "res://ink34.gd"
# Keep only the transforms and shader pose of the last three seconds.
# Both meshes share the same vertex frames, atlas and face textures.
const POSE=["phase","act","gait","transfer","breeze","airborne","settle","bridge","angle_up","raised"]
const NAMES=["Перегрузка","Обратная связь","Тихая зона"]
const COLORS=[Color("ff8565"),Color("82ebce"),Color("9fbfff")]
const REACH=[3.7,4.,5.6]
const RELOAD=[17.,20.,14.]
const INFO=[["Взрыв • 72 урона","Оглушение на 0,7 с"],["Импульс • 28 урона","За цель +14 ОЗ, до 42"],["Помехи • 16 урона","Оглушение на 3,5 с"]]
const LENGTH=4.
var g
var ghost=MeshInstance3D.new()
var field=Node3D.new()
var light=StandardMaterial3D.new()
var history=[]
var tape=[]
var track=0
var cursor=0
var clock=0.
var remaining=0.
var wait=0.
var ring=0.
var note=""
var ttl=0.
var prompted=false
var doubles=0
var hits=0
var caught=0
var relay_anchor=null

func setup(game):
	g=game
	size=Vector2(1280,720)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	z_index=2
	g.add_child(ghost)
	g.add_child(field)
	ghost.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	light.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	for i in 36:
		var a=i*TAU/36.
		var part=g.block(field,Vector3(sin(a),.09,cos(a)),Vector3(.124,.035,.014),PAPER)
		part.rotation.y=a
		part.material_override=light
	reset_loop()

func reset_loop():
	relay_anchor=null
	history.clear()
	tape.clear()
	remaining=0.
	clock=0.
	wait=0.
	ring=0.
	ttl=0.
	prompted=false
	doubles=0
	hits=0
	ghost.hide()
	field.hide()
	hide()

func available():
	return not (g.start or g.won or g.boss or g.hp<=0 or g.linked or g.hosting or g.guest or g.intercept.active)

func change(i):
	if remaining>0. or i<0 or i>=NAMES.size():return
	track=i
	g.soundbank.sound("click",-16,.85+.14*i)
	g.signal_fx.pulse=maxf(.15,g.signal_fx.pulse)

func capture():
	var pose=[]
	for name in POSE:pose.append(g.model.mat.get_shader_parameter(name))
	return [clock,g.model.global_transform,pose]

func playback(t):
	while cursor+1<tape.size() and tape[cursor+1][0]<=t:cursor+=1
	var a=tape[cursor]
	var b=tape[mini(cursor+1,tape.size()-1)]
	var weight=clampf((t-a[0])/maxf(.001,b[0]-a[0]),0.,1.)
	ghost.global_transform=a[1].interpolate_with(b[1],weight)
	if relay_anchor!=null:ghost.position=relay_anchor
	for j in POSE.size():
		if a[2][j]!=null:ghost.material_override.set_shader_parameter(POSE[j],a[2][j])
	field.position=ghost.position
	field.position.y=maxf(0.,field.position.y)
	field.scale=Vector3(REACH[track],1.,REACH[track])

func trigger():
	if not available() or g.paused or g.film.held or g.circuit.locked or g.get_tree().paused:return
	if remaining>0.:
		burst()
		return
	if wait>0.:
		g.notify("Эхо   /   Перемотка %d с"%ceili(wait))
		return
	relay_anchor=g.traps.project()
	tape=history.duplicate()
	tape.append(capture())
	cursor=0
	remaining=LENGTH
	ring=0.
	ttl=0.
	prompted=true
	ghost.mesh=g.model.mesh
	ghost.material_override=g.model.mat.duplicate()
	ghost.material_override.set_shader_parameter("tape_tint",Vector3(COLORS[track].r,COLORS[track].g,COLORS[track].b))
	ghost.show()
	field.show()
	playback(tape[0][0])
	light.albedo_color=COLORS[track]
	g.soundbank.sound("fork",-12,.83)

func near(e,dist):
	if e.big or e.elite or e.flooded or e.hp<=0 or e.rise>.05:return false
	var p=e.node.position
	return p.distance_squared_to(ghost.position)<=dist*dist and g.city.clear(p+Vector3.UP,ghost.position+Vector3.UP)

func lure(e,target):
	if remaining<=0. or e.wind>0. or not near(e,14.):return target
	return ghost.position

func recharge(i):
	return RELOAD[i]-(3. if g.traps.wins>=2 else 0.)

func burst():
	if tape.is_empty():return
	remaining=0.
	wait=recharge(track)
	ring=.32
	ghost.hide()
	tape.clear()
	hits=0
	for e in g.enemies.duplicate():
		if not near(e,REACH[track]):continue
		hits+=1
		e.stun=maxf(e.stun,[.7,1.,3.5][track])
		e.wind=0.
		e.warn.hide()
		g.hurt(e,[72.,28.,16.][track],false,ghost.position.direction_to(e.node.position))
	if track==1:g.hp=minf(g.maxhp,g.hp+mini(42,hits*14))
	if hits>=2:
		doubles+=1
		g.souls+=25
		wait-=5.
		note="Цепная реакция   ×%d      +25 душ    /    Откат −5 с"%hits
	else:
		note="Эхо рассеялось   /   Целей нет" if hits==0 else NAMES[track]+"   /   Цель поражена"
	ttl=2.3
	g.soundbank.sound("spark",-11,.78+.15*track)

func tick(dt):
	if not available():
		if remaining>0. or ring>0. or not history.is_empty():reset_loop()
		return
	if relay_anchor!=null and remaining>0. and g.calls.freeze>0.:return
	clock+=dt
	ttl=maxf(0.,ttl-dt)
	if history.is_empty() or clock-history.back()[0]>=.046:
		history.append(capture())
		while history.size()>1 and clock-history[0][0]>3.:history.pop_front()
	if remaining>0.:
		remaining=maxf(0.,remaining-dt)
		playback(tape[0][0]+LENGTH-remaining)
		caught=0
		for e in g.enemies:
			if near(e,REACH[track]):caught+=1
		light.albedo_color=COLORS[track].lerp(PAPER,.23+.22*sin(clock*12.))
		if remaining<=0.:burst()
	else:
		wait=maxf(0.,wait-dt)
		if ring>0.:
			ring=maxf(0.,ring-dt)
			var r=REACH[track]*(1.+.42*(1.-ring/.32))
			field.scale=Vector3(r,1.+ring*13.,r)
			light.albedo_color=PAPER.lerp(INK,1.-ring/.32)
			field.visible=ring>0.
	if not prompted and clock>1.3 and not g.grid_run.active and not g.grid_run.hint:
		note="4   Вызвать эхо     /     Ещё раз 4 — взорвать"
		prompted=true
		ttl=5.
	visible=remaining>0. or ttl>0. or wait>0.
	if visible:queue_redraw()

func _draw():
	if not available() or g.paused or g.map_view.visible or g.film.held or g.guidance.visible:return
	var color=COLORS[track]
	if remaining>0.:
		var tint=GOLD if caught>=2 else color
		ticket(self,442,462,396,54,GLASS,tint)
		var action="4   Подрыв"
		if relay_anchor!=null:action="Приманка"
		text_at("%s     /     В круге %d     /     %.1f с"%[action,caught,remaining],468,494,17,tint)
		box(463,504,350*remaining/LENGTH,3,tint)
	elif ttl>0.:
		ticket(self,398,466,484,46,GLASS,color)
		draw_string(typeface(),Vector2(414,495),note,HORIZONTAL_ALIGNMENT_CENTER,452,16,color)
	elif wait>0.:
		cut(333,643,88,46,GLASS)
		text_at("4   %d с"%ceili(wait),345,673,16,color)
