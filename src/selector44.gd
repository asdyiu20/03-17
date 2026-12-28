extends "res://ink34.gd"
# Platform ticket. The selection, preview camera and combat HUD share one index.
const ACCENTS=[Color("ff8555"),Color("7ee7dd"),Color("ff6271")]
const NAMES=["КУРИСУ","ЛЕЙН","АКАМЕ"]
const ROLES=["Инженер","Маг сети","Ловкач"]
const MOVES=[["Турель","Импульс","Форсаж"],["Цепь","Стазис","Резонанс"],["Вихрь","Тень","Азарт"]]
const TECH=["Поставь турель рядом с врагом и ударь двойным импульсом.","Пометь врагов лучом, затем бей «Цепью» по группе.","Блокируй перед ударом и отвечай усиленной атакой."]
var yaw=0.
var zoom=0.
var target=0.
var dragging=false
var age=0.
var obstructed=false

func setup(parent):
	parent.add_child(self)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	size=Vector2(1280,720)
	mode=0

func pick(i):
	who=i
	age=0.
	yaw=0.
	dragging=false

func button_at(pos):
	for i in 3:
		if Rect2(80+174*i,302,166,82).has_point(pos):return i
	return -1

func inspect(e):
	if e is InputEventMouseButton:
		if e.button_index==MOUSE_BUTTON_LEFT and not e.pressed:dragging=false
		if e.position.x<624:return
		if e.button_index==MOUSE_BUTTON_LEFT:dragging=e.pressed
		if e.pressed:
			if e.button_index==MOUSE_BUTTON_WHEEL_UP:target=minf(1.,target+.25)
			if e.button_index==MOUSE_BUTTON_WHEEL_DOWN:target=maxf(0.,target-.25)
			if e.button_index==MOUSE_BUTTON_RIGHT:
				yaw=0.
				target=0.
	elif e is InputEventMouseMotion and dragging:
		yaw+=e.relative.x*.009

func preview(g,dt):
	age+=dt
	obstructed=g.net_panel.visible or g.mixer.visible
	if obstructed:dragging=false
	zoom=lerpf(zoom,target,1.-exp(-dt*12.))
	var k=smoothstep(0.,1.,zoom)
	var h=lerpf(.89,1.452,k)
	var offset=lerpf(-1.04,-.365,k)
	g.cam.fov=52.
	g.cam.position=g.hero.position+Vector3(offset-.155*(1.-k),h+.085*(1.-k),lerpf(2.40,.875,k))
	g.cam.look_at(g.hero.position+Vector3(offset,h,.065))
	g.hero.rotation.y=[-.43,-.21,-.57][who]+yaw+.048*sin(anim*.77)+.28*exp(-age*7.)
	g.staged.visible=who==0 and zoom<.24 and not obstructed

func _draw():
	var ac=ACCENTS[who]
	var mouse=get_local_mouse_position()
	for i in 92:box(i*9,0,9,720,Color(.018,.036,.059,.99*(1.-smoothstep(.42,1.,i/92.))))
	for i in 32:box(0,720-6*(i+1),1280,6,Color(.015,.028,.045,.95*pow(1.-i/32.,2)))
	box(80,42,38,38,ac)
	stamp(99,60,.77,INK,ac)
	text_at("КИСАРАГИ    /    ТОКИО",133,60,17)
	text_at("ЛИНИЯ  03      •      2004",133,79,14,MUTED)
	box(342,61,254,1,LINE)
	stripe(539,53,10,ac)
	text_at("03:17",76,207,147,Color(ac,.32),true)
	text_at("03:17",71,202,147,PAPER,true)
	text_at("ПОСЛЕДНИЙ ПОЕЗД",78,248,37,PAPER,true)
	for j in 35:box(446+j*4.25,218,1+(j*43)%3,23 if j%5 else 30,Color(PAPER,.77))
	text_at("ВЫБОР ПЕРСОНАЖА",80,284,14,ac)
	box(248,278,348,1,LINE)
	for j in 3:
		var x=80+174*j
		var sel=who==j
		var over=button_at(mouse)==j
		var col=ACCENTS[j]
		cut(x,302,166,82,Color("263942") if over else Color("152631f5") if sel else Color("0d1922df"),10)
		box(x,302,166,3 if sel else 1,col if sel or over else LINE)
		box(x+12,319,23,22,col if sel else LINE)
		text_at(str(j+1),x+19,336,15,INK if sel else PAPER)
		text_at(NAMES[j],x+45,337,20,col if sel else PAPER,true)
		text_at(ROLES[j],x+45,365,16,PAPER if sel else MUTED)
		if sel:
			draw_circle(Vector2(x+23,360),5,col)
			draw_circle(Vector2(x+23,360),2,INK)
	cut(80,397,514,126,Color("101c25ec"),14)
	box(80,397,3,126,ac)
	text_at(["Пистолет   /   Обрез","Луч   /   Веер","Катана   /   Сюрикены"][who],99,426,19,PAPER)
	text_at(["Tab   Сменить","Tab   Сменить","R   Бросок"][who],459,426,15,ac)
	box(99,437,474,1,LINE)
	for j in 3:
		var x=99+j*156
		box(x,449,25,24,Color(ac,.16))
		text_at(["Q","E","F"][j],x+7,467,16,ac)
		text_at(MOVES[who][j],x+33,467,16)
	text_at(TECH[who],99,504,15,MUTED)
	var hot=Rect2(80,540,319,56).has_point(mouse)
	box(80,540,319,56,ac if hot else PAPER)
	box(80,540,6,56,ac)
	text_at("ВЫЙТИ В ГОРОД",101,576,22,INK)
	text_at("ENTER   ›",310,575,17,INK)
	text_at("←  →    Сменить персонажа                   Esc    Выход",81,677,15,MUTED)
	if not obstructed:
		cut(725,637,474,41,Color(GLASS,.85),10)
		glyph([6,7,3][who],749,657,ac)
		text_at("ЛКМ   Вращать      Колесо   Зум      ПКМ   Сброс",776,663,15,PAPER)
		box(725,676,474*clampf(zoom,0.,1.),2,ac)
	text_at("0.45",1216,666,14,MUTED)
