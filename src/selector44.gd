extends "res://ink34.gd"
# Platform ticket. The selection, preview camera and combat HUD share one index.
const ACCENTS=[Color("ff8555"),Color("7ee7dd"),Color("ff6271")]
const NAMES=["КУРИСУ","ЛЕЙН","АКАМЕ"]
const ROLES=["Инженер","Маг сети","Ловкач"]
const MOVES=[["Турель","Импульс","Форсаж"],["Цепь","Стазис","Резонанс"],["Вихрь","Тень","Азарт"]]
const TECH=["Поставь турель рядом с врагом и ударь двойным импульсом.","Пометь врагов лучом, затем бей «Цепью» по группе.","Блокируй перед ударом и отвечай усиленной атакой."]
var timed=false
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

# Single transparent plane behind the subject. Depth testing keeps the
# character and equipment sharp without rendering the world a second time.
var lens=MeshInstance3D.new()
var optics=ShaderMaterial.new()

func mount_lens(camera):
	lens.mesh=QuadMesh.new()
	lens.mesh.size=Vector2(12.,8.)
	lens.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	optics.shader=Shader.new()
	optics.shader.code="""shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;
uniform sampler2D city : hint_screen_texture, filter_linear, repeat_disable;
uniform vec3 accent;
uniform vec2 focus;
uniform float zoom;
uniform float fade;
void fragment(){
 vec2 uv=SCREEN_UV;
 vec2 p=(uv-focus)*vec2(1.77778,1.);
 vec2 r=vec2(1./1280.,1./720.)*(1.9+zoom*1.6);
 vec3 lights=texture(city,uv).rgb*.16;
 for(int i=0;i<8;i++){
  float angle=float(i)*2.399963;
  vec2 offs=vec2(cos(angle),sin(angle))*(.55+.165*float(i));
  lights+=texture(city,uv+offs*r).rgb*.105;
 }
 float luma=dot(lights,vec3(.25,.65,.1));
 vec3 base=mix(lights,vec3(luma),.19)*vec3(.44,.55,.72);
 base+=lights*smoothstep(.35,.8,max(lights.r,max(lights.g,lights.b)))*.41;
 float aura=exp(-dot(p,p)*9.);
 base+=accent*(.082+.13*fade)*aura;
 base+=vec3(.018,.035,.068)*aura;
 ALBEDO=base;
 ALPHA=.87+.1*zoom;
}"""
	lens.material_override=optics
	camera.add_child(lens)
	lens.hide()

func clear_lens(g):
	lens.hide()
	g.model.mat.set_shader_parameter("showcase",0.)

func focus_lens(g,k):
	if not g.signal_fx.enabled:
		clear_lens(g)
		return
	lens.position.z=-lerpf(3.2,1.46,k)
	lens.show()
	var pos=g.cam.unproject_position(g.hero.position+Vector3.UP*1.49)
	var c=ACCENTS[who]
	optics.set_shader_parameter("accent",Vector3(c.r,c.g,c.b))
	optics.set_shader_parameter("focus",pos/g.cam.get_viewport().get_visible_rect().size)
	optics.set_shader_parameter("zoom",k)
	optics.set_shader_parameter("fade",exp(-age*4.))
	g.model.mat.set_shader_parameter("showcase",1.)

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
	focus_lens(g,k)
	g.staged.visible=who==0 and zoom<.24 and not obstructed

func _draw():
	var ac=ACCENTS[who]
	var mouse=get_local_mouse_position()
	for i in 92:box(i*9,0,9,720,Color(.018,.036,.059,.99*(1.-smoothstep(.42,1.,i/92.))))
	for i in 32:box(0,720-6*(i+1),1280,6,Color(.015,.028,.045,.95*pow(1.-i/32.,2)))
	Stock.file(self)
	box(80,40,40,40,ac)
	stamp(100,59,.8,INK,ac)
	text_at("КИСАРАГИ    /    ТОКИО",135,57,17,INK)
	text_at("ЛИНИЯ  03      •      2004",135,78,14,Color("58473d"))
	for j in 35:
		var amp=3+absf(sin(j*.48+anim*1.8))*(5.+7.*sin(j*.37+anim))
		box(460+j*3.9,62-amp,2,amp*2,Color("66362b"))
	for j in 4:
		var x=80+98*j+(23 if j>1 else 0)
		cut(x,101,92,111,Color("26343d"),6)
		box(x,101,92,2,Color(PAPER,.16))
		draw_string(typeface(true),Vector2(x,194),"0317"[j],HORIZONTAL_ALIGNMENT_CENTER,92,105,PAPER)
		box(x,155,92,3,Color("0c151dfa"))
		box(x,158,92,1,Color(PAPER,.16))
		box(x,154,4,8,LINE)
		box(x+88,154,4,8,LINE)
	for y in [139,176]:draw_circle(Vector2(285,y),5,Color(ac,.78+.22*sin(anim*3.)))
	cut(497,101,99,111,ac,7)
	text_at("ПУТЬ",521,127,17,INK)
	text_at("03",509,191,63,INK,true)
	text_at("ПОСЛЕДНИЙ ПОЕЗД",78,251,35,INK,true)
	for j in 35:box(446+j*4.25,223,1+(j*43)%3,20 if j%5 else 27,Color("58473d"))
	box(88,279,498,2,Color("634838"))
	for j in 3:
		var c=ACCENTS[j]
		draw_circle(Vector2(103+174*j,280),9,c if who==j else LINE)
		draw_circle(Vector2(103+174*j,280),4,INK)
	var lamp=Vector2(103+174*who,280)
	for j in 5:draw_circle(lamp,12+j*4,Color(ac,.032))
	if not obstructed:
		cut(1034,44,163,36,Color(GLASS,.78),7)
		draw_circle(Vector2(1053,62),5,Color(ac,.8+.2*sin(anim*3.)))
		text_at("КАМЕРА   /   0"+str(who+1),1068,68,16,PAPER)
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
	Stock.scrap(self,77,394,522,134,Color("162633"),-.006)
	box(80,397,3,126,ac)
	text_at(["Пистолет   /   Обрез","Луч   /   Веер","Катана   /   Сюрикены"][who],99,426,19,PAPER)
	text_at(["Tab   Сменить","Tab   Сменить","R   Бросок"][who],459,426,15,ac)
	box(99,437,474,1,LINE)
	for j in 3:
		var x=99+j*156
		box(x,449,25,24,Color(ac,.16))
		text_at(["Z","X","C"][j],x+7,467,16,ac)
		text_at(MOVES[who][j],x+33,467,16)
	var hover=Rect2(80,540,257,56).has_point(mouse)
	var hunt=Rect2(349,540,247,56).has_point(mouse)
	text_at(TECH[who] if hover else ("Перехват   /   Убей 3 цели на время. До 210 душ." if hunt or timed else "Сюжет   /   Исследуй город без ограничения времени."),99,504,16,MUTED if hover else GOLD)
	var hot=Rect2(80,540,257,56).has_point(mouse)
	cut(80,540,257,56,ac if hot else Color("25323b"),9)
	box(80,540,5,56,ac)
	text_at("В ГОРОД",101,577,22,INK if hot else PAPER,true)
	text_at("ENTER   ›",240,575,17,INK if hot else PAPER)
	cut(349,540,247,56,GOLD if hunt or timed else Color("30261c"),9)
	box(349,540,247,2,GOLD)
	box(362,560,16,16,INK if hunt or timed else GOLD)
	box(364,562,12,12,GOLD if hunt or timed else Color("30261c"))
	if timed:box(367,565,6,6,INK)
	text_at("Перехват",388,575,18,INK if hunt or timed else GOLD,true)
	text_at("ПРОБЕЛ",508,574,15,INK if hunt or timed else PAPER)
	text_at("←  →   Выбор       F8   Эффекты       Esc   Выход",81,677,15,MUTED)
	if not obstructed:
		cut(725,637,474,41,Color(GLASS,.85),10)
		glyph([6,7,3][who],749,657,ac)
		text_at("ЛКМ   Вращать      Колесо   Зум      ПКМ   Сброс",776,663,15,PAPER)
		box(725,676,474*clampf(zoom,0.,1.),2,ac)
	text_at("0.53",1204,666,14,MUTED)
