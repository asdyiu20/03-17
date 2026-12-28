extends "res://ink34.gd"
# Optional solo opening. Only unclaimed bounty is at stake.
const POT=[0,45,105,210]
const LIMIT=[30.,25.,23.]
const ORDER=[0,1,2]
const NAMES=["Последний пассажир","Безбилетник","Контролёр"]
var g
var active=false
var stage=0
var remaining=0.
var decision=0.
var target_id=-1
var target:Node3D
var banner=""
var hold=0.
var restore_guide=false

func setup(game):
	g=game
	size=Vector2(1280,720)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	z_index=2
	hide()

func begin():
	if g.linked or g.boss or g.start or active:return
	restore_guide=g.map_view.guide.running
	g.map_view.guide.running=false
	active=true
	stage=0
	remaining=LIMIT[0]
	g.next_spawn=0.
	g.soundbank.sound("fork",-14,.78)

func clear_target():
	target=null
	target_id=-1

func finish(reason="",pay=false):
	if active:
		g.map_view.guide.running=restore_guide
		if pay:
			g.souls+=POT[stage]
			g.soundbank.sound("fork",-13,1.38)
			if stage==3:
				g.turret=0.
				g.emp=0.
				g.surge=0.
				g.kits+=1
	active=false
	decision=0.
	clear_target()
	stage=0
	banner=reason
	hold=3.8 if reason!="" else 0.
	if hold<=0.:hide()
	queue_redraw()

func cash():
	if decision<=0. or not active or not stage or g.hp<=0 or g.paused or g.linked:return
	finish("Перехват   /   +%d душ"%POT[stage],true)

func mark(e):
	target=e.node
	target_id=e.id
	e.max=roundi(e.max*[1.35,2.1,1.6][stage])
	e.hp=e.max
	g.soundbank.sound("fork",-15,.88+.14*stage)

func defeated(e):
	if not active or e.id!=target_id:return
	clear_target()
	stage+=1
	if stage==3:
		finish("+210 душ    /    +1 перевязка    /    Умения готовы",true)
		return
	remaining=LIMIT[stage]
	decision=5.
	g.next_spawn=0.
	g.soundbank.sound("fork",-14,1.17)

func tick(dt):
	hold=maxf(0.,hold-dt)
	if active and decision>0.:
		decision=maxf(0.,decision-dt)
		if decision<=0.:g.next_spawn=0.
	elif active:
		if target_id>=0 and not is_instance_valid(target):
			clear_target()
			g.next_spawn=0.
		remaining-=dt
		if remaining<=0.:finish("Сигнал потерян    /    Ставка сгорела" if stage else "Перехват   /   Время вышло")
	visible=active or hold>0.
	if visible:queue_redraw()

func _draw():
	if not g or g.paused or g.hp<=0 or g.won or g.start or g.boss:return
	if hold>0.:
		var col=JADE if banner.contains("+") else ORANGE
		cut(425,24,430,45,GLASS)
		draw_string(typeface(),Vector2(435,53),banner,HORIZONTAL_ALIGNMENT_CENTER,410,17,col)
		return
	if not active:return
	var choosing=decision>0.
	var hot=remaining<7.
	var ac=ORANGE if hot else GOLD
	var w=352
	var x=640-w/2
	cut(x,21,w,77 if stage else 53,GLASS,9)
	for i in 3:
		draw_circle(Vector2(x+18+i*13,41),4,JADE if i<stage else ac if i==stage else LINE)
	text_at("Забрать или рискнуть?" if choosing else NAMES[stage],x+60,47,17,PAPER)
	draw_string(typeface(true),Vector2(x+229,48),"%02d с"%ceili(decision if choosing else remaining),HORIZONTAL_ALIGNMENT_RIGHT,100,21,ac)
	box(x+15,58,w-37,3,LINE)
	box(x+15,58,(w-37)*clampf(decision/5. if choosing else remaining/LIMIT[stage],0.,1.),3,ac)
	if stage:
		text_at("P   Взять %d   /   Ждать и рискнуть за %d"%[POT[stage],POT[stage+1]] if choosing else "На кону %d душ    /    Цель %d из 3"%[POT[stage],stage+1],x+16,85,16,JADE if choosing else MUTED)
	if not is_instance_valid(target):return
	var pos=target.global_position+Vector3.UP*2.52
	var cam=g.cam
	var rel=cam.to_local(pos)
	var point=cam.unproject_position(pos) if rel.z<-.05 else Vector2(-1,-1)
	if not Rect2(46,111,1188,512).has_point(point):
		var dir=Vector2(rel.x,rel.z).normalized()
		if dir.length_squared()<.2:dir=Vector2.DOWN
		point=Vector2(640,360)+dir*207.
		var axis=dir.orthogonal()
		path([point-dir*10+axis*8,point,point-dir*10-axis*8],ac,3)
	else:
		path([point+Vector2(-9,-7),point,point+Vector2(9,-7)],INK,6)
		path([point+Vector2(-9,-7),point,point+Vector2(9,-7)],ac,3)
	draw_string_outline(typeface(),point+Vector2(-40,-14),"%d м"%ceili(target.position.distance_to(g.hero.position)),HORIZONTAL_ALIGNMENT_CENTER,80,15,4,INK)
	draw_string(typeface(),point+Vector2(-40,-14),"%d м"%ceili(target.position.distance_to(g.hero.position)),HORIZONTAL_ALIGNMENT_CENTER,80,15,ac)
