extends "res://ink34.gd"
const Selector=preload("res://selector44.gd")
var g
var portrait:Texture2D
var last=-1
func setup(game):
	g=game
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	size=Vector2(1280,720)
	visibility_changed.connect(refresh)

func refresh():
	if not visible or not g:return
	who=g.hud_art.who
	if last!=who:
		last=who
		var art=Image.new()
		var path="res://pass_"+["kurisu","lain","akame"][who]+".bin"
		if art.load_jpg_from_buffer(FileAccess.get_file_as_bytes(path))==OK:
			portrait=ImageTexture.create_from_image(art)
	queue_redraw()

func _draw():
	if not g:return
	var ac=Selector.ACCENTS[who]
	var r=g.radio
	var zone="Депо" if g.boss else g.map_view.area()
	backdrop(self)
	ticket(self,151,88,283,544,Color("182731"),ac,27)
	ticket(self,438,88,691,544,Color("0c171ffb"),ac,27)
	for j in 28:draw_circle(Vector2(434,105+19*j),3.7,Color("081016"))
	stamp(198,132,.83,ac,INK)
	text_at("ЛИНИЯ  03    /    ПАУЗА",227,138,16,PAPER)
	if portrait:draw_texture_rect(portrait,Rect2(182,173,222,320),false)
	box(182,489,222,4,ac)
	text_at(Selector.NAMES[who],181,535,32,PAPER,true)
	text_at(Selector.ROLES[who]+"   /   Ур. %d"%g.lv,183,563,17,ac)
	for j in 51:box(183+j*4.3,585,1+(j*13%3),17 if j%5 else 23,Color(MUTED,.82))
	text_at("КИСАРАГИ    /    "+zone.to_upper(),475,134,17,ac)
	var elapsed=int(g.loop_seconds)
	var time="%02d:%02d"%[elapsed/60,elapsed%60]
	draw_string(typeface(),Vector2(858,134),"В ПЕТЛЕ   "+time,HORIZONTAL_ALIGNMENT_RIGHT,229,16,MUTED)
	box(475,155,612,1,LINE)
	var values=[str(g.souls),str(g.kills),"%d / %d"%[g.collected,g.cases.size()],str(g.kits)]
	for i in 4:
		var x=477+158*i
		text_at(["ДУШИ","УБИЙСТВА","ТАЙНИКИ","АПТЕЧКИ"][i],x,188,14,MUTED)
		text_at(values[i],x,224,29,GOLD if i==0 else PAPER,true)
	box(475,245,612,1,LINE)
	if g.grid_run.active:
		text_at("Последний ток",476,282,22)
		text_at("%s     /     Заряд %.1f с     /     Удержи круг 5 секунд"%[g.grid_run.NAMES[g.grid_run.choice],g.grid_run.charge],476,322,16,JADE)
	elif g.intercept.active:
		var mission=g.intercept
		text_at("Перехват    /    "+mission.NAMES[mission.stage],476,282,21,GOLD)
		text_at("%02d с"%ceili(mission.decision if mission.decision>0. else mission.remaining),1014,282,20,GOLD)
		for j in 3:box(477+j*205,297,196,6,JADE if j<mission.stage else GOLD if j==mission.stage else LINE)
		text_at("P   Забрать %d душ   /   Следующая цель — %d   /   Таймер на паузе"%[mission.POT[mission.stage],mission.POT[mission.stage+1]] if mission.decision>0. else "Победи отмеченную цель до конца отсчёта. Таймер на паузе.",477,329,15,PAPER)
	else:
		text_at("Чистая серия",476,282,22)
		var done=r.awarded
		var notice="Получена аптечка" if done else "Серия   %d / 6"%r.chain
		draw_string(typeface(),Vector2(782,281),notice,HORIZONTAL_ALIGNMENT_RIGHT,304,17,JADE if done else ac)
		for i in 6:
			box(477+i*103,297,96,6,JADE if done else ac if i<r.chain else LINE)
		text_at("Лучшая серия за эту петлю   ×%d"%r.best if done else "Победи шестерых без ранений. Между убийствами — до 12 секунд.",477,329,15,MUTED)
	box(475,350,612,1,LINE)
	for i in 3:
		var x=477+206*i
		var idx=r.picked[i]
		var col=r.COLORS[i] if r.opened[i] else MUTED
		var song=r.SONG[idx] if idx>=0 else ("Выбрать" if r.opened[i] else "Нет сигнала")
		for b in 4:box(x+b*4,383-3*b,2,4+3*b,col)
		text_at(r.BAND[i]+" FM",x+24,386,14,col)
		text_at(song,x,412,17,PAPER if idx>=0 else col)
	box(475,435,612,1,LINE)
