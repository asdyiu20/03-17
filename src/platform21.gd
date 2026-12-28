extends Node3D
# The barrier sits behind the playable border. The existing interaction and
# the host remain authoritative for entry to the boss scene.
var shutter=MeshInstance3D.new()
var lamps=[]
var lifted=0.
var charge=0.
var windows=ShaderMaterial.new()
var previous=-1
var ready_to_open=false
var open_material
var closed_material
var amber_material
func color(v):
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color=Color(v)
	return m
func _ready():
	position=Vector3(0,0,-61.68)
	windows.shader=preload("res://passengers21.gdshader")
	var glass=BoxMesh.new()
	glass.size=Vector3(1.002,1.053,.009)
	glass.material=windows
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=glass
	mm.instance_count=20
	for side in 2:
		for i in 10:
			mm.set_instance_transform(i+10*side,Transform3D(Basis.IDENTITY,Vector3(-5.36+1.23*i,8.94,28.18+(-1.542 if side==0 else 1.542))))
	var carriage=MultiMeshInstance3D.new()
	carriage.multimesh=mm
	add_child(carriage)
	var panel=BoxMesh.new()
	panel.size=Vector3(5.31,3.55,.105)
	shutter.mesh=panel
	shutter.position.y=1.775
	var sh=Shader.new()
	sh.code="""shader_type spatial;
render_mode unshaded;
void fragment(){
 vec2 uv=UV;
 float ridge=fract(uv.y*26.);
 vec3 col=mix(vec3(.116,.153,.177),vec3(.31,.345,.36),ridge);
 if(uv.y>.48 && uv.y<.57)col=mix(vec3(.056,.067,.075),vec3(.84,.49,.147),step(.5,fract(uv.x*19.+uv.y*9.)));
 if(uv.y>.80 && uv.y<.85)col=vec3(.58,.14,.06);
 if(ridge<.12)col*=.44;
 float dust=fract(sin(dot(floor(uv*vec2(193.,114.)),vec2(12.9898,78.233)))*43758.5453);
 ALBEDO=col*(.63+dust*.27+.15*cos(uv.x*9.))*smoothstep(-.32,.37,1.-uv.y);
}"""
	var mat=ShaderMaterial.new()
	mat.shader=sh
	shutter.material_override=mat
	add_child(shutter)
	open_material=color("7cf1c9")
	closed_material=color("662b25")
	amber_material=color("ff903e")
	var bar=BoxMesh.new()
	bar.size=Vector3(.687,.122,.16)
	for i in 6:
		var lamp=MeshInstance3D.new()
		lamp.mesh=bar
		lamp.position=Vector3((i-2.5)*.775,3.69,.13)
		lamp.material_override=closed_material
		add_child(lamp)
		lamps.append(lamp)
func tick(dt,kills,dist):
	var next=move_toward(charge,1. if kills>=6 else 0.,dt*.57)
	if charge!=next:
		charge=next
		windows.set_shader_parameter("charge",charge)
	if previous!=kills:
		for i in 6:
			lamps[i].material_override=open_material if kills>=6 else (amber_material if kills>i else closed_material)
		previous=kills
	if kills<6:ready_to_open=false
	elif dist<18.:ready_to_open=true
	if ready_to_open and lifted>=1.:return
	if not ready_to_open and lifted<=0.:return
	lifted=move_toward(lifted,1. if ready_to_open else 0.,dt*.83 if ready_to_open else 1.)
	var height=maxf(.002,1.-smoothstep(.0,1.,lifted))
	shutter.scale.y=height
	shutter.position.y=3.55-1.775*height
	shutter.visible=lifted<1.
func objective(hero,yaw,guest):
	var delta=(Vector3(0,0,-60)-hero).rotated(Vector3.UP,-yaw)
	if delta.length()<3.4:return "Вход в депо   /   Ждём хоста" if guest else "G    /    Войти в депо"
	var arrow=["↑","↗","→","↘","↓","↙","←","↖"][posmod(roundi(atan2(delta.x,-delta.z)*4./PI),8)]
	return "Станция открыта     %s   %d м"%[arrow,roundi(delta.length())]
