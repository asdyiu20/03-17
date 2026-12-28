extends Node3D
# A broken window is permanent for this loop. Distraction is host-side only.
const AMBER=Color("ffad47")
const MINT=Color("77ffda")
var game
var cars=[]
var lamps=[]
var markers=[]
var broken=0
var taken=0
var supplies=0

func healing():
	return 65 if supplies>=3 else 45
var active={}
var shards=[]
var hint
var rng=RandomNumberGenerator.new()

func setup(g):
	game=g
	rng.seed=317
	hint=g.label(g.hud,"",0,523,16,MINT,1280)
	for car in g.city.get_children():
		if car.get_script()!=preload("res://car.gd"):continue
		cars.append(car)
		var flasher=Node3D.new()
		car.add_child(flasher)
		lamps.append(flasher)
		for s in [-1,1]:
			for end in [-1,1]:
				g.block(flasher,Vector3(s*.61,.64,end*2.15),Vector3(.228,.087,.024),AMBER)
		var cross=Node3D.new()
		car.add_child(cross)
		markers.append(cross)
		if medical(cars.size()-1):
			for s in [-1,1]:
				g.block(cross,Vector3(s*.894,.544,-.005),Vector3(.014,.096,2.008),Color("246860"))
				g.block(cross,Vector3(s*.908,.546,-.46),Vector3(.024,.354,.354),Color("173938"))
				g.block(cross,Vector3(0,.625,s*2.13),Vector3(.43,.215,.024),Color("173938"))
				g.block(cross,Vector3(0,.625,s*2.148),Vector3(.16,.047,.012),MINT)
				g.block(cross,Vector3(0,.625,s*2.148),Vector3(.047,.16,.012),MINT)
				for k in [0,1]:
					g.block(cross,Vector3(s*.926,.546,-.46),Vector3(.012,.065 if k else .226,.226 if k else .065),MINT)
			var height=1.48 if car.mesh.get_aabb().end.y>1.45 else 1.33
			g.block(cross,Vector3(0,height+.035,-.39),Vector3(.83,.065,.222),Color("20272a"))
			g.block(cross,Vector3(0,height+.101,-.39),Vector3(.69,.082,.19),MINT)
	reset()

func medical(i):
	return absf(cars[i].position.z+17.1)<.05 or absf(cars[i].position.z-9.37)<.05 or cars[i].position.x< -71.

func reset():
	active.clear()
	broken=0
	taken=0
	supplies=0
	hint.text=""
	for i in cars.size():
		lamps[i].hide()
		markers[i].show()
		cars[i].material_override.set_shader_parameter("shattered",false)
	for bit in shards:bit[0].queue_free()
	shards.clear()

func strike(at):
	if game.guest or game.boss or at.y<.89 or at.y>1.5:return
	for i in cars.size():
		if broken&(1<<i):continue
		var p=cars[i].to_local(at)
		if absf(p.x)>1.12 or p.z< -2.22 or p.z>1.39:continue
		var on_hull=false
		for k in range(i*5,i*5+5):
			if game.city.tops[k].grow(.003).has_point(at):
				on_hull=true
				break
		if not on_hull:continue
		smash(i,at)
		if game.linked and game.hosting:window.rpc(game.epoch,i,at)
		return

@rpc("authority","call_remote","reliable")
func window(round_id,i,at):
	if game.guest and game.epoch==round_id:smash(i,at)

func sync(mask):
	if mask==broken:return
	for i in cars.size():
		if mask&(1<<i) and not broken&(1<<i):
			cars[i].material_override.set_shader_parameter("shattered",true)
	broken|=mask

func smash(i,at):
	sync(1<<i)
	active[i]=4.6
	game.soundbank.sound("shards",-10,1.,cars[i].position)
	for j in 17:
		if shards.size()>=60:break
		var bit=game.block(self,at,Vector3(.028,.006,rng.randf_range(.032,.095)),[Color("bedcdb"),Color("608e98"),Color("d9edf1")][j%3])
		var vel=Vector3(rng.randf_range(-2.,2.),rng.randf_range(.6,3.),rng.randf_range(-2.,2.))
		shards.append([bit,vel,1.3+rng.randf()])

func lure(enemy,target):
	if enemy.big or enemy.elite or enemy.wind>0 or active.is_empty():return target
	var p=enemy.node.position
	if p.distance_squared_to(target)<5.3:return target
	var limit=144.
	var best=target
	for i in active:
		var origin=cars[i].position
		var d=p.distance_squared_to(origin)
		if d>limit:continue
		var spot=origin+origin.direction_to(p)*2.65
		if d<7.1:spot=p
		if game.city.clear(p,spot):
			best=spot
			limit=d
	return best

func tick(dt):
	hint.text=""
	if game.boss:return
	for i in active.keys():
		var old=active[i]
		active[i]-=dt
		lamps[i].visible=active[i]>0 and fmod(old,.68)>.36
		if floori(old/.68)!=floori(active[i]/.68) and active[i]>0:
			game.soundbank.sound("alarm",-18,1.,cars[i].position)
		if active[i]<=0:active.erase(i)
	for j in range(shards.size()-1,-1,-1):
		var bit=shards[j]
		bit[2]-=dt
		if bit[2]<=0:
			bit[0].queue_free()
			shards.remove_at(j)
			continue
		var n=bit[0]
		bit[1].y-=dt*12.
		n.position+=bit[1]*dt
		if n.position.y<.037:
			n.position.y=.037
			bit[1]*=Vector3(.67,-.29,.67)
			n.rotation.x=0.
		else:n.rotate_x(dt*11.)
	if game.hp<=0 or game.paused or game.map_view.visible or game.film.held:return
	for i in cars.size():
		var car=cars[i]
		var d=car.position.distance_squared_to(game.hero.position)
		if d>72. or taken&(1<<i):continue
		if not medical(i):continue
		if not game.city.clear(game.hero.position,car.position+car.position.direction_to(game.hero.position)*2.5) and d>6.25:continue
		var v=(car.position-game.hero.position).rotated(Vector3.UP,-game.yaw)
		if broken&(1<<i):
			if d<5.4:
				taken|=1<<i
				markers[i].hide()
				game.kits+=1
				game.soundbank.sound("click",-10,1.16)
				supplies+=1
				if supplies==3:game.notify("Полевой набор   /   +1 аптечка   •   Теперь лечение даёт 65 ОЗ")
				elif supplies<3:game.notify("Полевой набор   %d / 3    •    +1 аптечка"%supplies)
				else:game.notify("Дорожная аптечка   /   +1")
			elif v.z< -absf(v.x):hint.text="Подойди к машине с крестом за аптечкой"
		elif v.z< -absf(v.x):hint.text="Разбей стекло  •  Сигнализация отвлечёт врагов  •  Внутри аптечка"
