extends Control
const PAPER=Color("f7efdf")
const JADE=Color("8ce1ca")
const ORANGE=Color("ff6846")
const INK=Color("0c141b")
const LINE=Color("465257")
const MUTED=Color("a7b9b9")
const GOLD=Color("f4c77c")
const GLASS=Color("0b141def")
static var face
static var tall
var mode
var who=0
var anim=0.
static func typeface(wide=false):
	if not face:
		face=SystemFont.new()
		face.font_names=PackedStringArray(["Bahnschrift","Segoe UI","Arial"])
		face.font_weight=600
		tall=SystemFont.new()
		tall.font_names=PackedStringArray(["Arial Narrow","Bahnschrift","Arial"])
		tall.font_weight=700
	return tall if wide else face
static func mount(parent,kind):
	var n=new()
	n.mode=kind
	n.mouse_filter=Control.MOUSE_FILTER_IGNORE
	n.size=Vector2(1280,720)
	parent.add_child(n)
	n.set_process(kind==0)
	return n
static func style(b,accent=false):
	b.focus_mode=Control.FOCUS_NONE
	b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font",typeface())
	b.add_theme_font_size_override("font_size",17)
	for state in ["normal","hover","pressed","disabled","focus"]:
		var st=StyleBoxFlat.new()
		st.bg_color=(PAPER if accent else Color("1d2b34")) if state=="normal" else (Color("192127") if state=="disabled" else (ORANGE if accent else Color("354852")))
		if state!="disabled":
			st.border_width_bottom=2
			st.border_color=ORANGE if state!="normal" or accent else LINE
		b.add_theme_stylebox_override(state,st)
	b.add_theme_color_override("font_color",INK if accent else PAPER)
	b.add_theme_color_override("font_hover_color",PAPER)
	b.add_theme_color_override("font_pressed_color",PAPER)
	b.add_theme_color_override("font_disabled_color",Color("909da0"))
func _process(dt):
	if not is_visible_in_tree():return
	anim+=dt
	queue_redraw()
func box(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),c)
func path(pts,c,w=2):
	draw_polyline(PackedVector2Array(pts),c,w,true)
func cut(x,y,w,h,c,n=10):
	draw_colored_polygon(PackedVector2Array([Vector2(x,y),Vector2(x+w,y),Vector2(x+w,y+h-n),Vector2(x+w-n,y+h),Vector2(x,y+h)]),c)
func text_at(t,x,y,size_px,c=PAPER,compressed=false):
	draw_string(typeface(compressed),Vector2(x,y),t,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px,c)
func stripe(x,y,count,col):
	for i in count:
		var u=x+i*6
		draw_line(Vector2(u,y+8),Vector2(u+4,y),col,2,true)
func stamp(x,y,s,c,back):
	draw_set_transform(Vector2(x,y),0,Vector2.ONE*s)
	draw_rect(Rect2(-13,-16,26,28),c,true)
	box(-9,-12,18,3,back)
	box(-10,-6,9,10,back);box(1,-6,9,10,back)
	for side in [-1,1]:
		draw_circle(Vector2(side*8,8),2,back)
		draw_line(Vector2(6*side,12),Vector2(12*side,18),c,3)
	box(-7,14,14,2,c)
	draw_set_transform(Vector2.ZERO)
func glyph(id,x,y,c):
	draw_set_transform(Vector2(x,y))
	match id:
		0:
			box(-3,-10,6,20,c);box(-10,-3,20,6,c)
		1:
			draw_colored_polygon(PackedVector2Array([Vector2(3,-11),Vector2(-8,2),Vector2(-1,2),Vector2(-4,11),Vector2(8,-3),Vector2(1,-3)]),c)
		2:
			draw_arc(Vector2.ZERO,8,0,TAU,24,c,2,true)
			for i in 4:draw_line(Vector2.RIGHT.rotated(i*PI*.5)*5,Vector2.RIGHT.rotated(i*PI*.5)*12,c,2)
			draw_circle(Vector2.ZERO,1.8,c)
		3:
			path([Vector2(-5,5),Vector2(7,-7),Vector2(9,-9),Vector2(9,-4),Vector2(-3,7)],c,2)
			path([Vector2(-8,0),Vector2(0,8)],c,3)
			draw_line(Vector2(-5,5),Vector2(-10,10),c,3)
		4:
			for i in 8:draw_line(Vector2.RIGHT.rotated(i*PI/4)*6,Vector2.RIGHT.rotated(i*PI/4)*11,c,3)
			draw_arc(Vector2.ZERO,6,0,TAU,24,c,3,true)
		5:
			path([Vector2(-9,-7),Vector2(0,-10),Vector2(9,-7),Vector2(7,4),Vector2(0,11),Vector2(-7,4),Vector2(-9,-7)],c)
			box(-1,-6,2,12,c)
		6:
			for i in 3:
				box(-10+i*8,-6,5,13,c)
				draw_circle(Vector2(-7.5+i*8,-6),2.5,c)
				box(-10+i*8,8,5,2,c)
		7:
			path([Vector2(-13,0),Vector2(-8,0),Vector2(-5,-7),Vector2(0,8),Vector2(5,-11),Vector2(9,0),Vector2(13,0)],c)
	draw_set_transform(Vector2.ZERO)
func _draw():
	if mode==0:
		for i in 96:box(i*9,0,9,720,Color(.018,.035,.057,.99*(1.-smoothstep(.19,1.,i/96.))))
		for i in 32:box(0,720-6*(i+1),1280,6,Color(.015,.028,.045,.93*pow(1.-i/32.,2)))
		box(76,51,43,43,ORANGE)
		stamp(97,72,.89,INK,ORANGE)
		text_at("КИСАРАГИ    /    ТОКИО",135,71,18)
		text_at("ЛИНИЯ  03      •      2004",135,91,14,MUTED)
		box(338,72,257,1,LINE)
		stripe(538,64,10,ORANGE)
		text_at("03:17",69,260,184,Color("662f28"),true)
		text_at("03:17",65,256,184,PAPER,true)
		text_at("ПОСЛЕДНИЙ ПОЕЗД",77,313,39,PAPER,true)
		for j in 35:box(469+j*3,281,1+(j*7%3),24 if j%5 else 29,Color("c4b498"))
		box(79,346,512,2,LINE)
		box(79,346,512*fposmod(anim*.085,1.),2,ORANGE)
		for j in 4:
			draw_circle(Vector2(79+j*171,347),5,PAPER)
			draw_circle(Vector2(79+j*171,347),2,INK)
		draw_circle(Vector2(79+512*fposmod(anim*.085,1.),347),5,ORANGE)
		cut(80,442,516,76,Color("0e1821e9"))
		box(80,442,3,76,ORANGE)
		box(80,540,319,56,GOLD if Rect2(80,540,319,56).has_point(get_local_mouse_position()) else PAPER)
		box(80,540,7,56,ORANGE)
		text_at("ВЫЙТИ В ГОРОД",105,576,22,INK)
		text_at("ENTER   ›",312,575,17,INK)
		text_at("WASD    Движение       /       Мышь    Камера       /       Esc    Выход",81,665,15,MUTED)
		text_at("03:17     /     0.42",1096,666,16,PAPER)
	elif mode==1:
		cut(30,26,365,108,GLASS,16)
		box(30,26,4,108,ORANGE)
		box(48,39,33,33,ORANGE)
		stamp(64,55,.69,INK,ORANGE)
		glyph(0,59,86,Color("fa8069"));glyph(1,59,108,JADE)
		cut(818,26,430,105,GLASS)
		box(818,26,430,2,ORANGE)
		stripe(831,40,4,ORANGE)
		box(835,88,394,1,LINE)
		cut(980,609,268,84,GLASS,15)
		glyph([6,7,3][who],1008,634,GOLD)
		glyph(0,1008,670,JADE)
		box(1035,652,189,1,LINE)
		for i in 3:
			var x=30+i*177
			cut(x,608,171,48,GLASS,9)
			box(x+9,618,28,28,PAPER)
		cut(30,662,525,31,Color("0a141cda"))
	elif mode in [2,3]:
		box(0,0,1280,720,Color(.017,.032,.048,.87))
		cut(94,47,1092,626,Color("0e171f"),22)
		box(94,47,1092,3,ORANGE)
		box(138,76,45,45,ORANGE)
		stamp(160,98,.92,INK,ORANGE)
		text_at("03:17",195,105,31,PAPER,true)
		text_at("КИСАРАГИ",280,103,15,MUTED)
		box(139,137,1001,1,LINE)
		box(139,603,1001,1,LINE)
		stripe(1084,630,9,ORANGE)
		if mode==2:
			cut(612,204,528,391,Color("18252e"),14)
			box(612,204,4,391,ORANGE)
		else:
			cut(624,204,516,393,Color("18252e"),14)
			box(624,204,4,393,ORANGE)
	elif mode==4:
		for i in 6:glyph(i,165,265+i*59,GOLD)
	elif mode==5:
		glyph([6,7,3][who],166,263,GOLD)
		glyph([2,4,5][who],166,319,GOLD)
		glyph(0,166,374,JADE)
	elif mode==6:
		box(0,0,1280,720,Color(.018,.035,.057,.79))
		cut(270,179,740,420,Color("0c151df5"),19)
		box(270,179,740,3,ORANGE)
		stamp(640,245,1.34,ORANGE,INK)
		box(321,383,638,1,LINE)
		for j in 3:
			draw_circle(Vector2(321+319*j,383),5,ORANGE)
			draw_circle(Vector2(321+319*j,383),2,INK)
		stripe(940,194,8,ORANGE)
	elif mode in [7,8]:
		var color=ORANGE if mode==7 else JADE
		box(0,0,1280,720,Color(.012,.024,.044,.74))
		for y in [327,383]:box(0,y,1280,2,Color("57606b"))
		for i in 41:
			path([Vector2(i*32+12,310),Vector2(i*32-12,403)],Color("57606b"),3)
		cut(228,202,824,312,Color("0c151d"),22)
		box(228,202,824,5,color)
		box(228,206,171,308,color)
		for j in 17:draw_circle(Vector2(399,216+18*j),3,INK)
		stamp(314,268,1.53,INK,color)
		text_at("03:17",246,381,60,INK,true)
		text_at("КИСАРАГИ",264,420,17,INK)
		for j in 36:box(244+j*3.86,459,1+(j*11%3),24 if j%4 else 30,INK)
		stripe(963,229,10,color)
		text_at("ЛИНИЯ   03      /      "+("ОБРАТНЫЙ БИЛЕТ" if mode==7 else "КОНЕЧНАЯ СТАНЦИЯ"),441,248,16,color)
		text_at("СВЯЗЬ ПОТЕРЯНА" if mode==7 else "ПОЕЗД ОСТАНОВЛЕН",438,319,48,PAPER,true)
		box(441,344,565,1,LINE)
		text_at("R     /     ВЕРНУТЬСЯ В ГОРОД" if mode==7 else "R     /     НАЧАТЬ НОВУЮ ПЕТЛЮ",440,472,21,color)
	elif mode==9:
		draw_colored_polygon(PackedVector2Array([Vector2(0,0),Vector2(344,0),Vector2(333,32),Vector2(0,32)]),Color("14232f"))
		box(0,0,3,32,ORANGE)
		path([Vector2(303,7),Vector2(319,16),Vector2(303,24),Vector2(291,12),Vector2(308,15),Vector2(318,5),Vector2(310,23)],GOLD,1.5)
