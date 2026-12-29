extends CanvasLayer
# A separate glass layer. Never sample or distort the aiming view.
static var enabled=true
var g
var material=ShaderMaterial.new()
var pulse=0.
var beat=0.
var state=-1
var copy=BackBufferCopy.new()
var glass=ColorRect.new()
var toggle=Button.new()

func setup(game):
	g=game
	layer=64
	process_mode=Node.PROCESS_MODE_ALWAYS
	process_priority=100
	add_child(copy)
	copy.copy_mode=BackBufferCopy.COPY_MODE_VIEWPORT
	add_child(glass)
	glass.mouse_filter=Control.MOUSE_FILTER_IGNORE
	glass.size=Vector2(1280,720)
	var sh=Shader.new()
	sh.code="""shader_type canvas_item;
uniform sampler2D screen:hint_screen_texture,filter_nearest,repeat_disable;
uniform float glitch;
uniform vec3 tint;
float hash(vec2 p){
 vec3 v=fract(p.xyx*vec3(.1031,.103,.0973));
 v+=dot(v,v.yzx+33.33);
 return fract((v.x+v.y)*v.z);
}
void fragment(){
 vec2 uv=SCREEN_UV;
 vec2 px=SCREEN_PIXEL_SIZE;
 float t=floor(TIME*19.);
 float row=hash(vec2(floor(uv.y*42.),t));
 float line=step(.69,row)*glitch;
 float head=fract(TIME*.19);
 float band=1.-smoothstep(.0,.034,abs(uv.y-head));
 float edge=smoothstep(.22,.48,abs(uv.x-.5));
 line+=band*edge*.18*step(.63,row);
 vec2 d=vec2(px.x*(row-.91)*93.*line,0.);
 vec3 col=texture(screen,clamp(uv+d,vec2(.001),vec2(.999))).rgb;
 col+=tint*band*(.015+.043*edge);
 col+=tint*.074*edge*glitch;
 if(line>.01){
  col.r=texture(screen,uv+d+px*vec2(4.*glitch,0.)).r;
  col.b=texture(screen,uv+d-px*vec2(3.*glitch,0.)).b;
 }
 float noise=hash(floor(uv/px)+vec2(t*9.,t*31.))-.5;
 float trace=fract(uv.y-.068*TIME);
 col+=noise*(.052+.09*line);
 col*=.986+.014*sin(uv.y/px.y*3.141593);
 col+=tint*.022*(1.-smoothstep(.0,.08,trace));
 float x=uv.x+.31*uv.y;
 float shine=abs(x-(-.28+fract(TIME*.079)*2.65));
 col+=vec3(.74,.87,1.)*(.067*exp(-shine*19.)+.03*exp(-shine*105.));
 vec2 halo=(uv-vec2(.121,.12))*vec2(1.7,1.);
 col+=tint*.065*exp(-dot(halo,halo)*21.);
 COLOR=vec4(col,1.);
}"""
	material.shader=sh
	glass.material=material
	g.mixer.add_child(toggle)
	toggle.position=Vector2(353,490)
	toggle.size=Vector2(572,34)
	g.Ink.style(toggle)
	toggle.pressed.connect(flip)
	refresh()
	hide()

func flip():
	enabled=not enabled
	refresh()

func refresh():
	toggle.text="F8     Эффекты экрана     /     "+("Вкл" if enabled else "Выкл")
	state=-1

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_F8:
		flip()
		get_viewport().set_input_as_handled()

# Screen transitions, including modals that pause the scene tree.
# The compass, hit indicators, dialogue captions and pickup notices stay clean.
func surface():
	if g.tuner.playing:return 200+g.tuner.station
	if g.mixer.visible:return 10
	if g.radio.visible:return 20+g.radio.band
	if g.map_view.guide.book.visible:return 30+g.map_view.guide.book.selected
	if g.map_view.guide.contact.active:return 40
	if g.stories.opened:return 50+g.stories.page
	if g.sheet.page:return 70+g.sheet.page
	if g.start:
		if g.studio.visible:return 80+g.pose_index
		if g.net_panel.visible:return 99
		return g.hud_art.who
	if g.result_art.visible:return 100 if g.won else 101
	if g.pause_art.visible:return 110+int(g.confirm_menu)
	if g.map_view.visible:return 120+int(g.map_view.journal)
	if g.guidance.visible:return 130
	if g.film.held:return 140
	if g.circuit.locked and g.circuit.card.visible:return 150
	if g.paused or get_tree().paused:return 160
	return -1

func _process(dt):
	var current=surface() if enabled else -1
	visible=current>=0
	copy.copy_mode=BackBufferCopy.COPY_MODE_VIEWPORT if visible else BackBufferCopy.COPY_MODE_DISABLED
	if not visible:
		state=-1
		return
	if current!=state:
		state=current
		pulse=.28
		beat=0.
		var c=g.selector.ACCENTS[g.hud_art.who]
		material.set_shader_parameter("tint",Vector3(c.r,c.g,c.b))
	pulse=maxf(0.,pulse-dt)
	beat=fposmod(beat+dt,5.7)
	var flutter=.15*(1.-smoothstep(.0,.086,absf(beat-4.9)))
	material.set_shader_parameter("glitch",maxf(flutter,smoothstep(0.,.28,pulse)))
