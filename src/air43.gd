extends "res://ink34.gd"
# Three independent channels, one recording per channel in each loop.
const BAND=["88.3","94.7","103.1"]
const COLORS=[Color("ff825d"),Color("7fe3cc"),Color("f7c878")]
const GROUP=["БОЙ","ГОРОД","ГЛУБОКИЙ ЭФИР"]
const SONG=["В упор","Без помех","Петля","Переливание","Под напряжением","Бронеплёнка","Вторая жизнь","Обрыв связи","Перегрузка"]
const NOTES=[
	["Урон выше на 25%, если","до цели не больше 4 м."],
	["После 6 с без ранений","урон выше на 18%.","Удар сбрасывает бонус."],
	["Каждая победа сокращает","перезарядку Q, E и F","на 2,5 секунды."],
	["За каждого врага ты","восстанавливаешь 8 ОЗ."],
	["Пока выносливость выше","70%, урон выше на 20%."],
	["При запасе здоровья ниже","половины получаешь","на 30% меньше урона."],
	["Один раз за забег вернись","с 45% здоровья и защитой","на 2 секунды."],
	["На 50% больше урона","врагам с последней третью","здоровья. Работает на боссах."],
	["Наносишь на 35% больше","урона, но и получаешь","на 20% больше."]]
var g
var picked=[-1,-1,-1]
var opened=[false,false,false]
var signals=0
var drowned=false
var spent=false
var safe=0.
var band=0
var cursor=0
var chain=0
var window=0.
var best=0
var awarded=false
var bonus_left=0.
var flash=0.
var caption=""
var last_mouse

func setup(game):
	g=game
	size=Vector2(1280,720)
	z_index=90
	process_mode=Node.PROCESS_MODE_WHEN_PAUSED
	mouse_filter=Control.MOUSE_FILTER_STOP
	hide()

func reset():
	picked=[-1,-1,-1]
	opened=[false,false,false]
	signals=0
	drowned=false
	spent=false
	safe=0.
	chain=0
	window=0.
	best=0
	awarded=false
	bonus_left=0.
	flash=0.
	caption=""

func pending():
	for i in 3:
		if opened[i] and picked[i]<0:return i
	return -1

func places():
	var count=signals
	for i in range(1,4):
		if g.map_view.guide.book.completed(i):count+=1
	return count

func tick(dt):
	if g.linked:return
	safe=minf(6.,safe+dt)
	bonus_left=maxf(0.,bonus_left-dt)
	flash=maxf(0.,flash-dt)
	window=maxf(0.,window-dt)
	if window<=0.:chain=0
	var n=places()
	var ready=[g.kills>=3,n>0,n>=3 or drowned or g.paper.locks==7]
	for i in 3:
		if ready[i] and not opened[i]:
			opened[i]=true
			caption="O    Ночной эфир    /    "+BAND[i]+" FM"
			flash=5.
			g.soundbank.sound("fork",-13,.84+i*.12)

func outgoing(e):
	if g.linked:return 1.
	var mult=1.
	if picked[0]==0 and e.node.position.distance_squared_to(g.hero.position)<=16.:mult+=.25
	if picked[0]==1 and safe>=6.:mult+=.18
	if picked[1]==4 and g.energy>g.endurance()*.7:mult+=.2
	if picked[2]==7 and e.hp*3<=e.max:mult+=.5
	if picked[2]==8:mult+=.35
	return mult

func incoming():
	if g.linked:return 1.
	safe=0.
	chain=0
	window=0.
	var mult=.7 if picked[1]==5 and g.hp*2<g.maxhp else 1.
	return mult*1.2 if picked[2]==8 else mult

func defeat(e):
	if g.linked or e.big or g.hp<=0:return 0
	if e.flooded:drowned=true
	if picked[0]==2:
		g.turret=maxf(0.,g.turret-2.5)
		g.emp=maxf(0.,g.emp-2.5)
		g.surge=maxf(0.,g.surge-2.5)
	if picked[1]==3:g.hp=minf(g.maxhp,g.hp+8.)
	chain+=1
	best=maxi(best,chain)
	if chain>=6 and not awarded:
		awarded=true
		bonus_left=3.5
		g.kits+=1
		g.soundbank.sound("fork",-12,1.3)
	window=12.
	return 18 if chain%3==0 else 0

func open_panel():
	if g.linked or visible or get_tree().paused:return
	band=maxi(0,pending())
	cursor=0
	last_mouse=Input.mouse_mode
	g.queued_shot=false
	get_tree().paused=true
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	show()
	queue_redraw()

func close_panel():
	hide()
	get_tree().paused=false
	Input.mouse_mode=last_mouse

func choose_track():
	if not opened[band] or picked[band]>=0:return
	picked[band]=band*3+cursor
	caption=BAND[band]+" FM    /    "+SONG[picked[band]]
	flash=3.
	g.soundbank.sound("click",-8,1.08)
	var next=pending()
	if next<0:close_panel()
	else:
		band=next
		cursor=0

func _input(e):
	if not visible:return
	get_viewport().set_input_as_handled()
	if e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_O,KEY_ESCAPE:close_panel()
			KEY_TAB:band=(band+1)%3;cursor=0
			KEY_LEFT,KEY_A:cursor=posmod(cursor-1,3)
			KEY_RIGHT,KEY_D:cursor=(cursor+1)%3
			KEY_1,KEY_2,KEY_3:cursor=e.physical_keycode-KEY_1
			KEY_ENTER,KEY_KP_ENTER:choose_track()
	elif e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		if Rect2(1045,77,122,48).has_point(e.position):close_panel()
		for i in 3:
			if Rect2(114+i*354,154,344,52).has_point(e.position):band=i;cursor=0
			if Rect2(114+i*354,269,344,286).has_point(e.position):
				cursor=i
		if Rect2(860,579,305,56).has_point(e.position):choose_track()
	queue_redraw()

func _process(dt):
	if visible:
		anim+=dt
		queue_redraw()

func _draw():
	if not visible or not g:return
	var tint=COLORS[band]
	var locked=not opened[band]
	var fixed=picked[band]>=0
	box(0,0,1280,720,Color("03090eea"))
	cut(82,52,1116,619,Color("101c24"),24)
	box(82,52,1116,4,tint)
	stamp(141,104,1.3,tint,INK)
	text_at("НОЧНОЙ ЭФИР",186,118,39,PAPER,true)
	text_at("КИСАРАГИ    /    03:17",505,112,16,MUTED)
	text_at("Esc    Закрыть",1053,111,17,PAPER)
	for i in 3:
		var x=114+i*354
		var active=band==i
		var col=COLORS[i] if active else Color("203440")
		var pen=INK if active else PAPER
		cut(x,154,344,52,col,9)
		text_at(BAND[i]+"  FM",x+17,187,19,pen)
		var status=SONG[picked[i]] if picked[i]>=0 else ("Выбрать" if opened[i] else "Нет сигнала")
		draw_string(typeface(),Vector2(x+120,187),status,HORIZONTAL_ALIGNMENT_RIGHT,205,16,pen)
	var progress=["Победи трёх врагов    %d / 3"%mini(3,g.kills),"Закончи событие на карте или выполни поручение жителя","События и поручения  %d/3     •     или мосты  %d/3     •     или победи Утопленника"%[mini(3,places()),g.paper.locks_count()]]
	var hint=progress[band] if locked else ("Запись действует до конца забега" if fixed else "Выбери одну запись до конца забега")
	text_at(GROUP[band]+"     /     "+hint,116,245,17,tint)
	for i in 3:
		var id=band*3+i
		var on=picked[band]==id if fixed else cursor==i
		var x=114+i*354
		var ink=tint if on and not locked else MUTED
		cut(x,269,344,286,Color("233844") if on else Color("152631"),15)
		box(x,269,344,3,ink if on else LINE)
		text_at("0"+str(i+1),x+21,306,20,ink)
		text_at("REC  /  "+BAND[band],x+228,305,15,ink)
		for j in 59:
			var h=3.+absf(sin(j*.91+id)*cos(j*.24+id*2.))*24.
			if on and not locked:h*=.87+.13*sin(anim*5.+j*.18)
			box(x+24+5*j,350-h,3,2*h,ink if on or j%5==0 else LINE)
		text_at(SONG[id],x+22,415,27,PAPER if on else MUTED)
		for j in NOTES[id].size():text_at(NOTES[id][j],x+22,452+j*25,18,PAPER if on else MUTED)
		if on and not locked:box(x+22,532,50,4,tint)
	text_at("Tab   Частота       1 – 3   Запись       O   Назад",116,603,16,PAPER)
	text_at("Каждые 3 победы без ранений дают 18 душ. Между победами до 12 с.",116,631,15,MUTED)
	var can=not locked and not fixed
	cut(860,579,305,56,tint if can else LINE)
	var action="Enter    Настроить" if can else ("Частота закрыта" if locked else "Запись активна")
	if band==2 and picked[2]==6 and spent:action="Заряд потрачен"
	draw_string(typeface(),Vector2(860,614),action,HORIZONTAL_ALIGNMENT_CENTER,305,19,INK if can else PAPER)
