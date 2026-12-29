extends RefCounted
const Ink=preload("res://ink34.gd")
const NAMES=["Последний поезд","Линия 03","Письма Мио","Сторона А","Мосты","Медный звон","Плёнка","Спасение","Последний ток"]
var tracked=-1

func nearest(g,locations):
	var best=null
	var dist=INF
	for p in locations:
		var d=p.distance_squared_to(g.hero.position)
		if d<dist:
			best=p
			dist=d
	return best

# Each entry returns the current step, its destination and completion state.
func entry(g,i):
	match i:
		8:return g.grid_run.entry()
		0:
			var q=g.circuit
			var left=[]
			for k in 2:
				if not (q.flags&(1<<k)):left.append(q.STOPS[k])
			if left.size()>0:return ["Подай питание на узлы 01 и 02 в порту. Нажми E у щитка.",nearest(g,left),false]
			if (q.flags&4)==0:
				var p=q.CENTER
				for e in g.enemies:
					if e.elite:p=e.node.position
				return ["Победи Смотрителя на площади западного порта.",p,false]
			if g.kills<6:return ["Зачисти путь к станции. Побеждено %d из 6 врагов."%g.kills,null,false]
			return ["Войди в депо на севере по E. Вернуться уже не получится.",g.GATE,false]
		1:
			var c=g.calls
			if c.flags==7:
				if c.callback_ready():return ["Q   Стоп-кадр. У перехода снова звонит телефон.",null,true]
				return ["Заряды потрачены." if c.spent else "Q   Стоп-кадр на 4 с. Зарядов %d."%(2 if c.extra else 1),null,true]
			var left=[]
			for k in 3:
				if c.ready_at(k):left.append(c.PLACES[k])
			var p=nearest(g,left)
			return ["E   /   Ответь на звонок. "+c.NAMES[c.PLACES.find(p)]+".",p,false]
		2:
			var m=g.paper
			if m.farewell:return ["Золотой журавль у перехода. Получено +8 выносливости.",null,true]
			if m.has(3):return ["Привяжи золотого журавля у светофора по E.",m.CROSSING,false]
			var left=[]
			for k in 4:
				if m.available(k):left.append(m.P[k])
			var p=nearest(g,left)
			return [["E   /   Прочти письмо в чемодане у перехода.","Забери красного журавля в кофейне.","Найди синего журавля в бюро станции.","Верни журавлей к табличкам у южного храма."][m.P.find(p)],p,false]
		3:
			var c=g.courier
			if c.step>=4:return [c.HINT[4],null,true]
			return ["E   /   "+c.HINT[c.step],c.people[c.ROUTE[c.step]].position,false]
		4:
			var m=g.paper
			var left=[]
			for k in 3:
				if not (m.locks&(1<<k)):left.append(m.RELAYS[k])
			if left.is_empty():return ["Три реле замкнуты. Пробой защиты боссов +20%.",null,true]
			return ["Нажми E в зелёной зоне реле. Замкнуто %d из 3."%m.locks_count(),nearest(g,left),false]
		5:
			if g.trials.drowned:return ["Утопленник повержен. Урон в депо +17%.",null,true]
			var p=g.EAST.CENTER
			for e in g.enemies:
				if e.flooded:p=e.node.position
			return ["Найди Утопленника на восточном канале.",p,false]
		6:
			var left=[]
			for k in 3:
				if g.film.album[k]==null:left.append(g.film.SPOTS[k])
			if left.is_empty():return ["Альбом собран. Бег расходует на 25% меньше сил.",null,true]
			var p=nearest(g,left)
			return ["F   /   Сними объект «%s». Кадры %d из 3."%[g.film.SUBJECTS[g.film.SPOTS.find(p)],g.film.total],p,false]
		7:
			var c=g.courier
			var left=[]
			for k in 3:
				if c.pending[k]:left.append(c.people[k].position)
			var n=c.paid.count(true)
			if n==3:return ["Все трое в безопасности.",null,true]
			return [("Отгони врагов и помоги по E." if left else "Ищи красный плюс на карте.")+" Спасено %d из 3."%n,nearest(g,left),false]
	return ["",null,true]

func select(g,i):
	if g.linked or i<0 or i>=NAMES.size():return
	if tracked==i:
		tracked=-1
	elif not entry(g,i)[2]:
		tracked=i
		g.courier.events.selected=-1
	g.soundbank.sound("click",-16,1.08)

func target(g):
	if tracked<0 or g.linked:return null
	var row=entry(g,tracked)
	if row[2]:tracked=-1
	return row[1]

func card_rect(i):
	return Rect2(354 if i==8 else 61+(i%2)*586,128+floori(i/2.)*96,572,88)

func click(g,p):
	for i in NAMES.size():
		if card_rect(i).has_point(p):
			select(g,i)
			return

func draw(m):
	var g=m.scene
	Ink.backdrop(m)
	m.draw_rect(Rect2(61,44,1158,3),Ink.ORANGE)
	m.label_at(Vector2(162,94),"ЗАДАНИЯ",Ink.PAPER,32,220)
	m.label_at(Vector2(633,94),g.circuit.task(),Ink.GOLD,19,540)
	m.label_at(Vector2(1089,94),"Tab    /    К карте",Ink.JADE,18,240)
	for i in NAMES.size():
		var row=entry(g,i)
		var slot=card_rect(i)
		var x=slot.position.x
		var y=slot.position.y
		var on=tracked==i
		var tint=Ink.JADE if on or row[2] else (Ink.ORANGE if i==0 else Ink.GOLD)
		Ink.ticket(m,x,y,572,88,Color("1a333a") if on or slot.has_point(m.get_local_mouse_position()) else Color("14202a"),tint,14)
		m.draw_rect(Rect2(x+18,y+16,31,31),tint)
		if row[2]:
			m.draw_polyline(PackedVector2Array([Vector2(x+24,y+31),Vector2(x+30,y+37),Vector2(x+43,y+24)]),Ink.INK,3,true)
		else:m.label_at(Vector2(x+33,y+32),str(i+1),Ink.INK,17,30)
		m.draw_string(Ink.typeface(),Vector2(x+64,y+39),NAMES[i],HORIZONTAL_ALIGNMENT_LEFT,290,21,Ink.PAPER)
		var state="Готово" if row[2] else ("В поиске" if row[1]==null else "%s  %d м"%[g.circuit.direction_to(row[1]),ceili(row[1].distance_to(g.hero.position))])
		if on:state="◆   "+state
		m.draw_string(Ink.typeface(),Vector2(x+360,y+38),state,HORIZONTAL_ALIGNMENT_RIGHT,189,17,tint)
		m.draw_string(Ink.typeface(),Vector2(x+19,y+71),row[0],HORIZONTAL_ALIGNMENT_LEFT,538,16,Ink.MUTED)
	m.draw_rect(Rect2(61,611,1158,1),Ink.LINE)
	m.label_at(Vector2(640,651),"ЛКМ или 1 – 9    Отследить цель / снять метку        /        Tab    Карта        /        Отпусти M для возврата в город",Ink.PAPER,17,1140)
