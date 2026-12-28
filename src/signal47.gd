extends CanvasLayer
# A separate glass layer. Never sample or distort the aiming view.
static var enabled=true
var g
var material=ShaderMaterial.new()
var pulse=0.
var state=-1
var copy=BackBufferCopy.new()
var glass=ColorRect.new()
var toggle=Button.new()

func setup(game):
	g=game
	layer=6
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
 float line=step(.79,row)*glitch;
 vec2 d=vec2(px.x*(row-.91)*93.*line,0.);
 vec3 col=texture(screen,uv+d).rgb;
 if(line>.01){
  col.r=texture(screen,uv+d+px*vec2(4.*glitch,0.)).r;
  col.b=texture(screen,uv+d-px*vec2(3.*glitch,0.)).b;
 }
 float noise=hash(floor(uv/px)+vec2(t*9.,t*31.))-.5;
 float trace=fract(uv.y-.068*TIME);
 col+=noise*(.043+.09*line);
 col*=.986+.014*sin(uv.y/px.y*3.141593);
 col+=tint*.022*(1.-smoothstep(.0,.08,trace));
 float x=uv.x+.31*uv.y;
 float shine=abs(x-(-.28+fract(TIME*.079)*2.65));
 col+=vec3(.74,.87,1.)*(.04*exp(-shine*18.)+.012*exp(-shine*110.));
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

func _process(dt):
	visible=enabled and not g.mixer.visible and not g.studio.visible and not g.net_panel.visible and (g.start or g.pause_art.visible or g.result_art.visible)
	if not visible:
		state=-1
		return
	var current=g.hud_art.who+(0 if g.start else 3 if g.pause_art.visible else 6)
	if current!=state:
		state=current
		pulse=.21
		var c=g.selector.ACCENTS[g.hud_art.who]
		material.set_shader_parameter("tint",Vector3(c.r,c.g,c.b))
	pulse=maxf(0.,pulse-dt)
	material.set_shader_parameter("glitch",smoothstep(0.,.21,pulse))
