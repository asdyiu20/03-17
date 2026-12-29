extends "res://ink34.gd"
# Animation only runs while the deck is on screen.
var deck
var hover=-1

func _process(dt):
	if not is_visible_in_tree():return
	anim+=dt
	var p=get_local_mouse_position()
	hover=-1
	for i in 3:
		if Rect2(95+i*370,206,348,384).has_point(p):hover=i
	queue_redraw()

func _draw():
	if not deck:return
	backdrop(self)
	var ac=deck.COLORS[deck.track]
	ticket(self,85,54,1110,134,Color("101c25"),ac,27)
	stamp(139,119,1.52,ac,INK)
	text_at("ПОЛЕВАЯ ЗАПИСЬ    /    03:17",194,103,14,ac)
	text_at("КАССЕТЫ",192,145,35,PAPER,true)
	text_at("4   Эхо повторяет путь за 3 с. У ловушки приманивает врагов в круг. Ещё раз 4 — подрыв.",455,158,14)
	for i in 3:
		var x=95+i*370
		var sel=i==deck.track
		var col=deck.COLORS[i]
		var y=202 if sel else (209 if hover==i else 215)
		var stock=Color("14232f").lerp(col,.13 if sel else (.06 if hover==i else 0.))
		ticket(self,x,y,348,380,stock,col if sel or hover==i else LINE,26)
		text_at("0%d    /    %s"%[i+1,deck.NAMES[i].to_upper()],x+24,y+40,19,col,true)
		cassette(x+24,y+55,i,col,sel)
		text_at(deck.INFO[i][0],x+24,y+270,20,PAPER)
		text_at(deck.INFO[i][1],x+24,y+296,17,col)
		for j in 23:box(x+22+j*13,y+313,8,1,LINE)
		text_at("%.1f м   /   %d с"%[deck.REACH[i],int(deck.recharge(i))],x+24,y+351,16,MUTED)
		var tab=col if sel else (PAPER if hover==i else LINE)
		cut(x+175,y+327,146,34,tab,10)
		text_at("ИГРАЕТ" if sel else "%d   Выбрать"%(i+1),x+195,y+350,16,INK if sel or hover==i else PAPER)
	ticket(self,85,611,1110,57,Color("0a151f"),ac)
	var status="Две цели за раз   /   +25 душ и −5 с отката"
	if not deck.available():status="Эхо доступно на улицах в обычной одиночной игре"
	elif deck.remaining>0.:status="Идёт запись. Смена кассеты доступна после подрыва."
	text_at(status,109,647,17,ac)
	text_at("Цепных реакций    %02d"%deck.doubles,947,647,16,PAPER)
	var traps=deck.g.traps
	if traps.enabled and not deck.g.linked:
		var col=JADE if traps.wins>=2 else GOLD
		var label="Контактор   /   Откат −3 с" if traps.wins>=2 else "Поймай врагов в двух засадах"
		if traps.wins+traps.remaining_sites()<2:label="До следующей петли"
		box(548,626,1,25,LINE)
		box(927,626,1,25,LINE)
		box(575,639,45,2,LINE)
		for j in 2:
			var pin=Vector2(580+j*34,640)
			draw_circle(pin,11.,INK)
			draw_circle(pin,8.,col,false,1.5,true)
			if traps.wins>j:draw_circle(pin,5.,col)
		text_at(label,642,646,16,col)

func cassette(x,y,i,col,sel):
	draw_set_transform(Vector2(x+150,y+94),-.04 if sel else .014,Vector2.ONE)
	ticket(self,-150,-88,300,188,Color("070e14"),Color("435360"),12)
	ticket(self,-148,-92,296,184,Color("23313a"),Color("1a222b"),12)
	for a in [-1,1]:
		for b in [-1,1]:
			var bolt=Vector2(136*a,80*b)
			draw_circle(bolt,3.8,LINE)
			draw_line(bolt-Vector2(1.7,1.7),bolt+Vector2(1.7,1.7),INK,1.5)
	cut(-128,-78,256,123,Color("ded9c5"),10)
	box(-128,-72,256,26,col)
	box(-128,-44,256,3,INK)
	text_at(["A","B","C"][i],-113,-52,19,INK,true)
	text_at("KSR   /   TYPE 0%d"%(i+1),-70,-53,13,INK)
	for j in 18:box(63+j*3,-69,1+(j%3)*.5,19,INK)
	for j in 4:box(-128,13+j*7,256,5,col.darkened(.12*j))
	cut(-101,-35,202,59,Color("111820"),9)
	box(-34,-20,68,28,Color("455460"))
	for j in 9:box(-29+j*7,-17,1,6 if j%2 else 12,INK)
	for side in [-1,1]:
		var pin=Vector2(side*66,-6)
		draw_circle(pin,27,Color("4a3831"))
		draw_circle(pin,20,Color("efe5cf"))
		draw_circle(pin,16,INK)
		for k in 6:
			var u=Vector2.RIGHT.rotated(TAU*k/6.+(anim*1.6 if sel else .2))
			draw_line(pin+u*11,pin+u*17,PAPER,5)
	draw_colored_polygon(PackedVector2Array([Vector2(-94,90),Vector2(-79,54),Vector2(79,54),Vector2(94,90)]),Color("0d161c"))
	for k in [-66,-40,40,66]:draw_circle(Vector2(k,73),6,LINE)
	draw_set_transform(Vector2.ZERO,0.,Vector2.ONE)
