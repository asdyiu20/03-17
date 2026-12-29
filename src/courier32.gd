extends Node3D
const Person=preload("res://survivor.gd")
const SITES=[Vector3(-6.07,0,5.35),Vector3(37.25,0,-26.8),Vector3(-34.1,0,-18.6)]
const NAMES=["Рэн  /  магазин пластинок","Ая  /  приёмный покой","Исао  /  крытый рынок"]
const SPEECH=[
	"Мать спрятала голос брата на кассете. Его привезли в больницу на востоке. Отнесёшь Ае?",
	"Он здесь. Утром пришёл в себя и просил за отца. Найди Исао под фонарями на западном рынке.",
	"Слышишь стук на записи? Это он по батарее стучал. Дважды — значит, дома. Скажи Рэну, что я иду.",
	"Два раза. Я уже и забыл этот звук. Оставь себе плеер. Мне сейчас надо открыть дверь."]
const ROUTE=[0,1,2,0]
const HINT=["Рэн · у пластинок рядом со стартом","Ая · больница на востоке","Исао · крытый рынок на западе","Рэн · вернись к магазину пластинок","Плеер Рэна · +5 ОЗ за аптечку"]
var g
var step=0
var people=[]
var card
var body
var title
var time=0.
var previous=-1
var pins=[]
var pending=[false,false,false]
var paid=[false,false,false]
var outbound=[true,true,true]
const PATHS=[Vector3.RIGHT*5.7,Vector3.FORWARD*5.8,Vector3.FORWARD*6.4]
const HIDES=[Vector3.LEFT*.38,Vector3.BACK*.43,Vector3.BACK*5.85]
var events=preload("res://events33.gd").new()
func reset_loop():
	time=0.
	previous=-1
	for i in 3:
		people[i].position=SITES[i]
		pending[i]=false
		paid[i]=false
		outbound[i]=true
	events.roll()
func lure(e,target):
	if not visible or g.linked or g.boss or e.wind>0 or g.trials.dangerous(e):return target
	var p=e.node.position
	if p.distance_to(target)<3.7:return target
	for i in 3:
		if pending[i] and p.distance_to(people[i].position)<7.8 and g.city.clear(p,people[i].position):
			return people[i].position
	return target
func setup(game):
	g=game
	for i in 3:
		var actor=Person.new()
		add_child(actor)
		actor.build(false,i,false,false,true)
		actor.position=SITES[i]
		actor.rotation.y=[1.57,-1.57,-1.57][i]
		actor.visibility_range_end=32.
		people.append(actor)
		var pin=Label3D.new()
		actor.add_child(pin)
		pins.append(pin)
		pin.position=Vector3.UP*2.08
		pin.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		pin.text="◇  "+NAMES[i].split("  /")[0]
		pin.font_size=38
		pin.outline_size=8
		pin.modulate=Color("ffdd98")
		pin.pixel_size=.0047
		pin.visibility_range_end=13.
	add_child(events)
	events.setup(g)
	reset_loop()
	card=g.panel(g.hud,310,459,660,114,Color(.032,.038,.051,.94))
	g.panel(card,0,0,4,114,Color("d89b53"))
	title=g.label(card,"",19,9,16,Color("ffdd98"))
	body=g.label(card,"",19,37,17,Color("f1e7d5"),620)
	body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	body.size.y=72
	card.hide()
func near():
	if g.stories.opened or g.sheet.page or g.mixer.visible or g.start or g.boss or g.linked or g.won or g.paused or g.hp<=0 or g.map_view.visible or g.film.held:return -1
	for i in 3:
		if g.hero.position.distance_to(people[i].position)<2.35 and g.city.clear(g.hero.position,people[i].position):return i
	return -1
func unsafe(i):
	for e in g.enemies:
		if e.hp>0 and e.node.position.distance_to(people[i].position)<7.8 and g.city.clear(e.node.position,people[i].position):return true
	return false
func handle(e):
	if not (e is InputEventKey and e.pressed and not e.echo and e.physical_keycode==KEY_E):return false
	var i=near()
	if i<0:return events.interact()
	if unsafe(i):return false
	if pending[i]:
		pending[i]=false
		paid[i]=true
		g.souls+=35
		g.energy=g.endurance()
		g.notify("Спасение   /   +35 душ   •   силы восстановлены")
		g.soundbank.sound("click",-12,1.08)
		if step>=4 or i!=ROUTE[step]:return true
	if step<4 and i==ROUTE[step]:
		previous=i
		time=7.
		body.text=SPEECH[step]
		step+=1
		var reward=85 if step==4 else 20
		g.souls+=reward
		if i==1:g.kits+=1
		g.soundbank.sound("click",-12,1.08)
		title.text=NAMES[i]+"     •     +%d душ     /     "%reward+HINT[step]
		card.show()
	return true
func tick(dt):
	visible=not g.start and not g.boss and not g.linked
	card.hide()
	events.info.hide()
	events.compass.hide()
	if not visible or not events.active():return
	events.tick(dt)
	var i=near()
	time=maxf(0.,time-dt)
	for j in 3:
		var a=people[j]
		var v=g.hero.position-a.position
		if v.length_squared()>1024.:continue
		var danger=unsafe(j)
		if danger and not paid[j] and v.length()<16.:pending[j]=true
		var hiding=danger or pending[j]
		var dest=SITES[j]+(HIDES[j] if hiding else (PATHS[j] if outbound[j] else Vector3.ZERO))
		var delta=dest-a.position
		var moving=delta.length()>.08 and (hiding or v.length()>2.7)
		if moving:
			var dir=delta.normalized()
			a.rotation.y=rotate_toward(a.rotation.y,atan2(dir.x,dir.z),dt*7.)
			a.position=g.city.slide(a.position,dir*minf(delta.length(),dt*(3.25 if hiding else .93)))
		else:
			if not hiding and delta.length()<=.08:outbound[j]=not outbound[j]
			if v.length_squared()<49.:a.rotation.y=rotate_toward(a.rotation.y,atan2(v.x,v.z),dt*2.75)
		a.tick(dt*(1.68 if hiding else .8),0.,false,moving)
		if hiding and not moving:a.mat.set_shader_parameter("pose",Vector4(0.,6.,6.4,.91))
		pins[j].text=("!   " if danger else ("+   " if pending[j] else "◇  "))+NAMES[j].split("  /")[0]
		pins[j].modulate=Color("ff785a") if danger else Color("81e7cd") if pending[j] else Color("ffdd98")
	if i<0:return
	card.show()
	if previous==i and time>0.:return
	time=0.
	title.text=NAMES[i]+"     /     Сторона А"
	if unsafe(i):body.text="Тише. Сначала разберись с теми, кто рядом."
	elif pending[i]:body.text="E    Помочь подняться   /   +35 душ"
	elif step<4 and i==ROUTE[step]:body.text="E    Поговорить"
	elif step==4:body.text=["Слышал? Кто-то постучал два раза.","В палате уже не так тихо.","За мной скоро придут. Спасибо."][i]
	else:body.text="Сторона А    /    "+HINT[step]
