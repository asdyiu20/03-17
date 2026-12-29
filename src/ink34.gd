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
		st.corner_radius_top_left=10
		st.corner_radius_bottom_right=10
		st.corner_detail=1
		st.skew=Vector2(.065,0.)
		st.content_margin_left=8
		st.content_margin_right=8
		st.bg_color=(PAPER if accent else Color("1a303bf5")) if state=="normal" else (Color("192127") if state=="disabled" else (ORANGE if accent else Color("354852")))
		if state!="disabled":
			st.border_width_bottom=1
			st.border_width_left=3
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
	if mode==1:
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
	elif mode in [2,3]:sheet_base()
	elif mode==4:
		for i in 6:glyph(i,165,265+i*59,GOLD)
	elif mode==5:
		for slot in 2:
			var y=268+slot*68
			var ac=sheet_color if slot==chosen_row else MUTED
			var offset=Vector2(184,y)
			cut(137,y-24,98,48,Color("08151d"),9)
			draw_set_transform(offset,-.12)
			if who==0:
				if slot==0:
					cut(-27,-10,57,9,ac,3)
					box(-25,-1,42,5,ac)
					path([Vector2(-14,0),Vector2(-20,17)],ac,11)
					path([Vector2(2,1),Vector2(0,9),Vector2(-13,9)],ac,2)
					for j in 4:box(-25+j*3,-9,1,6,INK)
				else:
					box(-14,-7,51,4,ac)
					box(-14,-2,51,3,ac)
					cut(-20,-6,16,12,ac,3)
					path([Vector2(-16,1),Vector2(-38,9)],ac,10)
					box(2,1,22,4,GOLD)
			elif who==1:
				for k in range(-2,3):
					var tip=Vector2(37,k*7 if slot else k*1.6)
					draw_line(Vector2(-28,0),tip,Color(ac,.85),1.6,true)
				draw_circle(Vector2(-26,0),8,ac)
				draw_circle(Vector2(-26,0),4,INK)
			elif slot==0:
				path([Vector2(-38,0),Vector2(-14,0)],ORANGE,6)
				box(-16,-9,3,18,GOLD)
				path([Vector2(-12,0),Vector2(22,0),Vector2(36,-4)],ac,4)
			else:
				for k in 4:
					var v=Vector2.RIGHT.rotated(k*PI*.5)
					draw_colored_polygon(PackedVector2Array([v*20,v.orthogonal()*7,-v*7]),ac)
				draw_circle(Vector2.ZERO,3,INK)
			draw_set_transform(Vector2.ZERO)
		glyph(0,165,393,JADE)
	elif mode in [7,8]:
		var color=ORANGE if mode==7 else JADE
		backdrop(self)
		for y in [327,383]:box(0,y,1280,2,Color("57606b"))
		for i in 41:
			path([Vector2(i*32+12,310),Vector2(i*32-12,403)],Color("57606b"),3)
		ticket(self,228,202,171,312,color,color,22)
		ticket(self,402,202,650,312,Color("0c151d"),color,28)
		for j in 17:draw_circle(Vector2(399,216+18*j),3,INK)
		stamp(314,268,1.53,INK,color)
		text_at("03:17",246,381,60,INK,true)
		text_at("КИСАРАГИ",264,420,17,INK)
		for j in 36:box(244+j*3.86,459,1+(j*11%3),24 if j%4 else 30,INK)
		stripe(963,229,10,color)
		text_at("ЛИНИЯ   03      /      "+("ОБРАТНЫЙ БИЛЕТ" if mode==7 else "КОНЕЧНАЯ СТАНЦИЯ"),441,248,16,color)
		text_at("СВЯЗЬ ПОТЕРЯНА" if mode==7 else "ПОЕЗД ОСТАНОВЛЕН",438,319,48,PAPER,true)
		box(441,344,565,1,LINE)
		text_at("R    /    НОВАЯ ПЕТЛЯ",441,474,20,color)
	elif mode==9:
		draw_colored_polygon(PackedVector2Array([Vector2(0,0),Vector2(344,0),Vector2(333,32),Vector2(0,32)]),Color("14232f"))
		box(0,0,3,32,ORANGE)
		path([Vector2(303,7),Vector2(319,16),Vector2(303,24),Vector2(291,12),Vector2(308,15),Vector2(318,5),Vector2(310,23)],GOLD,1.5)

# Rail stock shared by the pause screen, files, area map and equipment.
# Corners and the two punch holes are cut from the outline, not painted over.
static func ticket(c,x,y,w,h,body,accent,notch=18):
	var n=minf(notch,minf(w,h)*.18)
	var r=minf(7.,n*.46)
	var h2=h*.49
	var path=PackedVector2Array([Vector2(n,0),Vector2(w,0),Vector2(w,h2-r),Vector2(w-r,h2),Vector2(w,h2+r),Vector2(w,h-n),Vector2(w-n,h),Vector2(0,h),Vector2(0,h2+r),Vector2(r,h2),Vector2(0,h2-r),Vector2(0,n)])
	for i in path.size():path[i]+=Vector2(x,y)
	c.draw_colored_polygon(path,body)
	path.append(path[0])
	c.draw_polyline(path,Color(accent,.31),1.,true)
	c.draw_line(Vector2(x,y+n),Vector2(x+n,y),accent,2.,true)
	c.draw_line(Vector2(x+n,y),Vector2(x+minf(w*.43,180.),y),accent,3.)
	c.draw_line(Vector2(x+w-n,y+h),Vector2(x+w,y+h-n),accent,2.,true)
	if h>70:
		for j in 4:
			var at=Vector2(x+w-16-j*6,y+9)
			c.draw_line(at,at+Vector2(-4,7),Color(accent,.64),2.,true)

static func panel_at(parent,x,y,w,h,body,accent):
	var p=Control.new()
	p.position=Vector2(x,y)
	p.size=Vector2(w,h)
	p.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(p)
	p.draw.connect(ticket.bind(p,0,0,w,h,body,accent,26))
	return p

static func backdrop(c):
	c.draw_rect(Rect2(0,0,1280,720),Color("040b14dc"))
	for i in 12:
		var x=i*122.
		c.draw_line(Vector2(x+130,0),Vector2(x-144,720),Color("80ccd50b"),1.5)
	for i in 7:
		c.draw_line(Vector2(0,79+i*94),Vector2(1280,79+i*94),Color("80ccd509"),1.)
	for corner in [Vector2(42,40),Vector2(1238,680)]:
		c.draw_line(corner-Vector2(10,0),corner+Vector2(10,0),Color("7e999e"),1.)
		c.draw_line(corner-Vector2(0,10),corner+Vector2(0,10),Color("7e999e"),1.)

var relay_wins=0
var sheet_art
var sheet_color=ORANGE
var chosen_row=0
var preview_rank=0
var ranks=[]
var row_cost=0.
var health=1.
var stamina=1.

func sheet_base():
	backdrop(self)
	var ac=sheet_color
	ticket(self,89,47,1101,143,Color("101c25fa"),ac,27)
	ticket(self,89,201,516,402,Color("0d1922f7"),ac,21)
	ticket(self,617,201,573,402,Color("11222bfa"),ac,24)
	ticket(self,89,615,1101,54,Color("0b151ce6"),ac,14)
	# Die-cut identification photo and printed line number.
	if sheet_art:
		var mask=PackedVector2Array([Vector2(0,13),Vector2(13,0),Vector2(77,0),Vector2(77,92),Vector2(64,105),Vector2(0,105)])
		var uvs=PackedVector2Array()
		for i in mask.size():
			uvs.append(Vector2(mask[i].x/77.,mask[i].y/111.))
			mask[i]+=Vector2(115,66)
		draw_colored_polygon(mask,Color.WHITE,uvs,sheet_art)
		mask.append(mask[0])
		draw_polyline(mask,ac,1.3,true)
		for j in 26:box(118,72+j*3,71,1,Color("09121b2b"))
	text_at("КИСАРАГИ    /    03:17",215,87,14,ac)
	text_at("РАЗВИТИЕ" if mode==2 else "ИНВЕНТАРЬ",214,129,32,PAPER,true)
	for j in 17:box(428,61+j*7,1,3,Color(ac,.32))
	if relay_wins>0:
		var tone=JADE if relay_wins>=2 else GOLD
		cut(798,141,134,30,Color(tone,.12),8)
		glyph(1,815,156,tone)
		text_at("ЭХО   −3 с" if relay_wins>=2 else "ЗАСАДЫ   1/2",833,161,13,tone)
	else:
		for j in 23:box(807+j*5.4,148,1+(j*13)%3,13 if j%4 else 19,Color(MUTED,.63))
	box(451,132,688,1,LINE)
	stripe(1126,639,6,ac)
	if mode==2:
		# Six-spoke summary. The selected axis shows the next rank in colour.
		var hub=Vector2(1096,329)
		for j in range(1,5):
			var shape=PackedVector2Array()
			for i in 7:shape.append(hub+Vector2.UP.rotated(i*TAU/6.)*j*14.)
			draw_polyline(shape,Color("39535b"),1.,true)
		if ranks.size()==6:
			var area=PackedVector2Array()
			for i in 6:
				var axis=Vector2.UP.rotated(i*TAU/6.)
				draw_line(hub,hub+axis*56,ac if chosen_row==i else LINE,1.,true)
				area.append(hub+axis*(5.+5.1*ranks[i]))
				draw_circle(hub+axis*56.,3. if chosen_row==i else 2.,ac if chosen_row==i else MUTED)
			var step=Vector2.UP.rotated(chosen_row*TAU/6.)
			if preview_rank>ranks[chosen_row]:
				var next=hub+step*(5.+5.1*preview_rank)
				draw_circle(next,5.,ac)
				draw_circle(next,2.,INK)
			draw_colored_polygon(area,Color(ac,.31))
			area.append(area[0])
			draw_polyline(area,ac,1.7,true)
		for j in 38:
			var f=clampf(row_cost*38.-j,0.,1.)
			var x=647+j*13
			box(x,455,10,7,LINE)
			if f>0.:box(x,455,10*f,7,JADE if row_cost>=1. else ac)
	else:
		for i in 2:
			var power=health if i==0 else stamina
			var tone=Color("f27c69") if i==0 else JADE
			for j in 24:
				box(817+j*6,257+i*25,4,6,tone if power*24>j else LINE)
		for j in 15:box(120+j*32,406,19,1,LINE)
