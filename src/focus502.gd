extends RefCounted

# Both the prompt and the physical E key resolve the same eligible actions.
# A wheel selection expires when the object leaves reach.
var options=[]
var active={}
var pinned=""
var age=0.

func clear():
	options.clear()
	active={}
	pinned=""
	age=0.

func offer(kind,index,caption,point,anchor):
	options.append({"key":kind+str(index),"kind":kind,"index":index,"label":caption,
		"point":point,"distance":anchor.distance_to(point)})

func scan(g,delta=0.,wheel=0):
	if g.boss or g.start or g.won or g.paused or g.hp<=0 or g.map_view.visible or g.film.held or g.get_tree().paused:
		clear()
		return
	options.clear()
	var p=g.hero.position
	var eye=p+Vector3.UP
	if p.distance_to(g.GATE)<3.4:
		offer("gate",0,"Войти в депо" if g.circuit.complete() and not g.guest else "Проверить ворота",g.GATE+Vector3.UP,eye)
	if g.calls.callback_ready() and p.distance_to(g.calls.PLACES[0])<2.34:
		offer("callback",0,"Ответить себе" if g.calls.shadow_here() else "Линия 00   /   Снять трубку",g.calls.PLACES[0]+Vector3.UP*1.25,eye)
	var i=g.calls.nearest(p)
	if i>=0:offer("phone",i,"Снять трубку",g.calls.PLACES[i]+Vector3.UP*1.25,eye)
	i=g.circuit.nearest(p)
	if i>=0 and not g.circuit.locked:
		var action="Осмотреть камеру 12" if i==2 else ("Читать журнал" if g.circuit.flags&(1<<i) else "Подать питание")
		offer("panel",i,action,g.circuit.STOPS[i]+Vector3.UP,eye)
	if not g.linked:
		local_actions(g,p,eye)
	if options.is_empty():
		clear()
		return
	options.sort_custom(func(a,b):return a.distance<b.distance)
	var index=0
	var old=active.get("key","")
	var locked=false
	for j in options.size():
		if options[j].key==pinned:
			index=j
			locked=true
			break
		# Do not flash between two adjacent targets while standing still.
		if options[j].key==old and options[j].distance<options[0].distance+.10:index=j
	if not locked:pinned=""
	if wheel!=0 and options.size()>1:
		index=posmod(index+wheel,options.size())
		pinned=options[index].key
		g.soundbank.sound("click",-19,1.12)
	var next=options[index]
	age=age+delta if old==next.key and active.label==next.label and wheel==0 else 0.
	active=next

func local_actions(g,p,eye):
	var book=g.map_view.guide.book
	var c=g.courier
	var i=c.near()
	if i>=0 and not c.unsafe(i):
		var action=book.npc_action(i)
		if action!="":offer("person",i,book.PEOPLE[i]+"   /   "+action,c.people[i].position+Vector3.UP*1.38,eye)
	for j in book.parcels.size():
		if book.errands[j]!=1:continue
		var point=book.parcels[j].position
		if point.distance_to(p)<=1.9 and g.city.room_at(p)==book.SHOPS[j]:
			offer("parcel",j,"Забрать   /   "+book.CARGO[j],point,eye)
	var events=c.events
	for j in events.list.size():
		var item=events.list[j]
		if item.done or not item.seen:continue
		var point=events.point(item)
		if p.distance_to(point)>2.25 or not g.city.clear(p,point):continue
		var action=events.action_for(item)
		if item.kind==1:action+="   /   %d с"%ceili(item.left)
		if action!="":offer("event",j,action,point+Vector3.UP*.8,eye)
	var s=g.stories
	i=s.near_bag()
	if i>=0:offer("bag",i,"Обыскать багаж",Vector3(s.BAGS[i].x,.69,s.BAGS[i].y),eye)
	i=s.where()
	if i>=0:
		for j in 3:
			if not s.in_reach(i,j):continue
			var action="Обыскать   /   "+s.OBJECT[i] if j==2 else "Читать   /   "+s.NOTES[2*i+j][0]
			offer("story",3*i+j,action,s.at(i,j),eye)
	var m=g.paper
	i=m.nearby()
	if i>=0 and m.available(i) and (i<4 or g.flashlight):
		offer("paper",i,m.WORDS[i],m.P[i]+Vector3.UP*.55,eye)
	if not m.farewell and m.near_flowers():
		offer("flowers",0,"Привязать журавля" if m.has(3) else "Записка у светофора",m.CROSSING+Vector3.UP*.72,eye)
	i=m.station_near()
	if i>=0 and m.cooldown<=0. and m.active==i:
		offer("relay",i,"Замкнуть цепь",m.RELAYS[i]+Vector3.UP,eye)
	i=g.field.near_box()
	if i>=0:offer("supply",i,"Вскрыть портовый резерв",g.field.parcels[i].position+Vector3.UP,eye)
	i=g.traps.near_box(p)
	if i>=0:offer("breaker",i,"Обесточить   /   +35 душ",g.traps.sites[i].box+Vector3.UP*.6,eye)
	i=g.tuner.nearby()
	if i>=0:offer("tuner",i,"Настроить приёмник",g.tuner.SITES[i]+Vector3.UP*1.22,eye)

func use(g,e):
	var shown=active.get("key","")
	scan(g)
	if active.is_empty() or (shown!="" and active.key!=shown):return
	var i=active.index
	var book=g.map_view.guide.book
	match active.kind:
		"gate":
			if g.guest:g.notify("Вход в депо открывает хост")
			else:g.enter_depot()
		"phone":g.calls.press(i)
		"callback":g.calls.answer_self()
		"panel":g.circuit.use()
		"person":
			if not book.interact():g.courier.handle(e)
		"parcel":book.take_parcel(i)
		"event":g.courier.events.interact(i)
		"bag":g.stories.inspect(i)
		"story":g.stories.read_at(floori(i/3.),i%3)
		"paper","flowers","relay":g.paper.use(active.kind)
		"supply":g.field.loot()
		"tuner":g.tuner.begin()
		"breaker":g.traps.disarm(i)
	clear()
