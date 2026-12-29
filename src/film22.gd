extends Control
# A private contact sheet. No photos leave the viewport or get written to disk.
const MARKS=[Vector3(0,8.94,-31.85),Vector3(0,3.54,19.5),Vector3(44.06,7.2,-26)]
const SPOTS=[Vector3(0,0,-18.),Vector3(0,0,10.),Vector3(34,0,-26)]
const SUBJECTS=["Электричка","Ворота храма","Красный крест"]
const INK=Color("111820")
const PAPER=Color("f0dfbd")
const GOLD=Color("ffc66e")
const GREEN=Color("73efd4")
var g
var album=[null,null,null]
var selected=-1
var flash=0.
var total=0
var held=false
var frame=Rect2(326,179,628,354)
func setup(game):
	g=game
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	size=Vector2(1280,720)
	hide()
func inside(i):
	var p=g.hero.position
	var r=[7.,6.5,6.][i]
	return Vector2(p.x-SPOTS[i].x,p.z-SPOTS[i].z).length()<r
func detect():
	for i in 3:
		if not inside(i) or g.cam.is_position_behind(MARKS[i]):continue
		var point=g.cam.unproject_position(MARKS[i])
		if point.distance_to(Vector2(640,360))>106.:continue
		var dir=g.cam.position.direction_to(MARKS[i])
		var end=MARKS[i]-dir*.42
		if g.city.bullet_limit(g.cam.position,end).distance_to(end)>.05:continue
		return i
	return -1
func tick(dt):
	var active=not g.start and not g.paused and not g.boss and g.hp>0 and not g.won and not g.sheet.page and not Input.is_physical_key_pressed(KEY_M) and not g.mixer.visible
	var down=Input.is_physical_key_pressed(KEY_F) and active
	if held and not down and active and selected>=0:capture(selected)
	held=down
	flash=maxf(0.,flash-dt)
	visible=active and (held or flash>0)
	if held:selected=detect()
	if visible:queue_redraw()
func capture(i):
	if DisplayServer.get_name()=="headless":return
	var pic=get_viewport().get_texture().get_image()
	if pic==null or pic.is_empty():return
	var factor=minf(pic.get_width()/1280.,pic.get_height()/720.)
	var dims=Vector2i((frame.size-Vector2(12,8))*factor)
	var shot=pic.get_region(Rect2i((pic.get_size()-dims)/2,dims))
	shot.resize(320,180,Image.INTERPOLATE_LANCZOS)
	var fresh=album[i]==null
	album[i]=ImageTexture.create_from_image(shot)
	flash=.135
	g.soundbank.sound("click",-8,1.29)
	if fresh:
		total+=1
		if total==3:
			g.souls+=90
			g.notify("Три кадра    /    +90 душ    •    Бег тратит на 25% меньше сил")
		else:g.notify(SUBJECTS[i]+"    •    Снято %d / 3"%total)
	else:g.notify("Кадр обновлён    /    "+SUBJECTS[i])
func text_at(p,t,color,sz=16):
	draw_string(ThemeDB.fallback_font,p,t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,color)
func _draw():
	if not held:
		draw_rect(frame,Color(1.,.92,.74,flash*3.1))
		return
	var tint=GREEN if selected>=0 else PAPER
	for q in [Rect2(0,0,1280,179),Rect2(0,533,1280,187),Rect2(0,179,326,354),Rect2(954,179,326,354)]:
		draw_rect(q,Color(.018,.021,.036,.84))
	draw_rect(frame,tint,false,1.)
	for corner in [Vector2(326,179),Vector2(954,179),Vector2(326,533),Vector2(954,533)]:
		var s=(Vector2(640,360)-corner).sign()
		draw_line(corner,corner+Vector2(s.x*38.,0),tint,4.)
		draw_line(corner,corner+Vector2(0,s.y*38.),tint,4.)
	for side in [-1,1]:
		draw_line(Vector2(640,360+side*176),Vector2(640,360+side*167),tint,2.)
	text_at(Vector2(326,148),"КИСАРАГИ    /    35 мм       •       %d / 3"%total,GOLD,19)
	text_at(Vector2(770,148),"ISO  400     1/125     F 2.8",PAPER,15)
	var help="М   /   Ищи точки съёмки на карте"
	for i in 3:
		if inside(i):help="Наведи центр кадра на объект    /    "+SUBJECTS[i]
	if selected>=0:help="Отпусти F    /    "+SUBJECTS[selected]
	text_at(Vector2(326,566),help,tint,19)
	for i in 3:
		var box=Rect2(326+i*214,581,200,112)
		draw_rect(box,INK)
		if album[i]!=null:draw_texture_rect(album[i],box,false)
		draw_rect(box,GREEN if album[i]!=null else Color("736c60"),false,1.)
		draw_rect(Rect2(box.position+Vector2(0,82),Vector2(200,30)),Color(.02,.03,.046,.83))
		text_at(box.position+Vector2(9,103),"0%d   %s"%[i+1,SUBJECTS[i]],PAPER,15)
