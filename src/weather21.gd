extends RefCounted
const INK=Color("202329")
const PAPER=Color("e5cf99")
const SEA=Color("356358")
const SILVER=Color("948e7e")
const GOLD=Color("bc9056")
const RED=Color("b23232")
const BARK=Color("402d28")
var c
var r=RandomNumberGenerator.new()
func build(city):
	c=city
	r.seed=1703
	triage()
	shrine()
	alleys()
	vents()
	runoff()

func runoff():
	# Shop drains and dock floodlights. Store each overhead lamp in instance data.
	var spots=[]
	for s in [-1,1]:
		for z in [-4,-20,-36,-52]:
			spots.append([Vector3(s*18.49,.012,z+.46),Vector3(s*20.68,3.98,z),.0])
	for x in [-82.,-50.]:
		for z in [-22.,-2.]:
			spots.append([Vector3(x+signf(-66.-x)*1.56,.012,z+signf(-12.-z)*1.85),Vector3(x,6.83,z),.15])
	for i in 8:
		var z=31.-i*10.41
		spots.append([Vector3(-83.37,.012,z-1.),Vector3(-85.79,2.32,z),1.])
	var sh=Shader.new()
	sh.code="""shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled,fog_disabled;
varying vec3 wp;
varying vec4 lamp;
float grain(vec2 p){
 vec3 q=fract(p.xyx*vec3(.1031,.103,.0973));
 q+=dot(q,q.yzx+33.33);
 return fract((q.x+q.y)*q.z);
}
void vertex(){
 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 lamp=INSTANCE_CUSTOM;
}
void fragment(){
 vec2 p=wp.xz;
 float grit=grain(floor(p*32.));
 float dist=length(VERTEX);
 vec2 edge=UV-.5+.04*sin(p.yx*6.)+.023*sin(p*15.);
 float mask=1.-smoothstep(.32,.37,length(edge)+.057*grit);
 vec2 grid=p*1.72;
 float seed=grain(floor(grid));
 float age=fract(TIME*.96+seed*37.);
 float d=length(fract(grid)-.5+.09*sin(vec2(12.,32.)*seed));
 float wave=(1.-smoothstep(.0,.053,abs(d-.39*age)))*(1.-age);
 vec3 eye=CAMERA_POSITION_WORLD;
 vec2 reflected=mix(eye.xz,lamp.xz,eye.y/(max(.1,eye.y+lamp.y)));
 vec2 dir=normalize(lamp.xz-eye.xz+vec2(.0001));
 vec2 off=p-reflected;
 float streak=grain(floor(vec2(dot(dir,p)*32.,dot(vec2(-dir.y,dir.x),p)*5.)));
 float width=abs(dot(vec2(-dir.y,dir.x),off)+.29*(streak-.5)+wave*.24);
 float glint=exp(-width*4.-abs(dot(dir,off))*.91)*(.16+.84*streak);
 vec3 light=mix(vec3(.58,.8,1.),vec3(1.,.58,.22),lamp.w);
 ALBEDO=vec3(.075,.104,.138)+.069*grit+.88*light*glint+.23*mix(light,vec3(.69,.78,.89),.66)*wave;
 ALPHA=mask*(.72+.22*grit)*(1.-smoothstep(10.,23.,dist));
}"""
	var mat=ShaderMaterial.new()
	mat.shader=sh
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.mesh=PlaneMesh.new()
	mm.mesh.size=Vector2(2.6,4.35)
	mm.mesh.material=mat
	mm.instance_count=spots.size()
	for i in spots.size():
		var lamp=spots[i][1]
		mm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,r.randf_range(-.41,.41)),spots[i][0]))
		mm.set_instance_custom_data(i,Color(lamp.x,lamp.y,lamp.z,spots[i][2]))
	var pools=MultiMeshInstance3D.new()
	pools.name="RainPools"
	pools.multimesh=mm
	pools.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	c.add_child(pools)

func triage():
	# Fascia faces the arrival lane, clear of the two emergency lights.
	for y in [2.91,3.54]:
		c.box(Vector3(38.56,y,-26),Vector3(.22,.075,16.3),SILVER)
	c.box(Vector3(38.59,3.22,-26),Vector3(.18,.58,16.22),SEA)
	c.sign3("救 急 外 来     /     E M E R G E N C Y",Vector3(38.47,3.23,-26),PAPER,.414,-PI/2)
	for z in [-32.2,-19.8]:
		c.box(Vector3(38.454,3.23,z),Vector3(.024,.522,2.1),RED)
		c.sign3("進 入 禁 止",Vector3(38.43,3.23,z),PAPER,.308,-PI/2)
	for z in [-19,-33]:
		for i in 7:c.box(Vector3(39,1.56+i*.145,z),Vector3(.381,.073,.382),GOLD)
		c.box(Vector3(38.79,1.38,z),Vector3(.035,.48,.36),RED)
		c.box(Vector3(38.75,1.38,z),Vector3(.02,.31,.06),PAPER)
		c.box(Vector3(38.75,1.38,z),Vector3(.02,.06,.27),PAPER)
	for z in [-21,-29]:
		for side in [-1,1]:
			c.box(Vector3(44.06,1.32,z+side*1.67),Vector3(.14,2.64,.1),SILVER)
			c.box(Vector3(44.1,1.4,z+side*.8),Vector3(.07,.17,1.56),SEA)
		for y in [.87,1.66]:
			c.line(Vector3(43.97,y+.17,z+1.66),Vector3(43.97,y-.17,z-1.66),.091,GOLD)
		c.box(Vector3(44.,2.47,z),Vector3(.13,.41,2.56),INK)
		c.sign3("隔 離 区 画     0"+str(int((-z-17)/4)),Vector3(43.91,2.47,z),PAPER,.265,-PI/2)
	for z in [-23,-28]:
		var post=Vector3(41.64,0,z-.33)
		c.line(post,post+Vector3.UP*2.35,.037,SILVER)
		c.box(post+Vector3(-.14,2.34,0),Vector3(.39,.036,.038),SILVER)
		c.box(post+Vector3(-.23,2.12,0),Vector3(.145,.36,.15),PAPER)
		c.box(post+Vector3(-.23,2.08,0),Vector3(.151,.08,.157),RED)
		c.line(post+Vector3(-.23,1.95,0),post+Vector3(-.59,1.12,0),.014,INK)
		for k in 6:
			c.box(Vector3(40.9,.13*k+.12,z-.403),Vector3(1.91,.039,.037),INK)
	for j in 35:
		var p=Vector3(r.randf_range(34.1,43.5),.029,r.randf_range(-32.8,-19.2))
		var a=r.randf_range(0,PI)
		c.box(p,Vector3(.216,.009,.29),SILVER,a)
		for k in 3:c.box(p+Vector3(0,.006,.074-k*.042).rotated(Vector3.UP,a),Vector3(.132,.005,.017),RED if k==0 else INK,a)

func shrine():
	for z in [19.5,24.5]:
		var prev=Vector3(-2.51,3.34,z-.23)
		for j in range(1,21):
			var p=Vector3(-2.51+.251*j,3.34-.50*sin(PI*j/20.),z-.23)
			c.line(prev,p,.059,GOLD)
			if j%4==2:
				for k in 4:
					c.box(p+Vector3(.036*(k%2),-.078-.075*k,0),Vector3(.073,.123,.021),PAPER,0,.54 if k%2 else -.54)
			prev=p
	for side in [-1,1]:
		var anchor=Vector3(side*4.85,0,29.3)
		c.solid(anchor.x,anchor.z,.68,.68,1.02,BARK)
		var fork=anchor+Vector3(.33*side,3.82,-.6)
		c.line(anchor,fork,.47,BARK)
		for j in 8:
			var start=anchor.lerp(fork,.48+.072*j)
			var branch=start+Vector3(r.randf_range(-2.,1.4)*side,r.randf_range(.8,2.8),r.randf_range(-2.4,.74))
			c.line(start,branch,.172,BARK)
			for k in 4:
				var tip=branch+Vector3(r.randf_range(-1.3,1.3),r.randf_range(.3,1.4),r.randf_range(-1.4,.31))
				c.line(branch,tip,.06,BARK)
				for m in 4:
					var hue=[Color("633121"),Color("973626"),RED,Color("824535")][r.randi_range(0,3)]
					c.box(tip+Vector3(r.randf()-.5,r.randf()*.47,r.randf()-.5),Vector3(.67,.19,.56),hue,r.randf()*3,r.randf()-.5)
		for j in 93:
			var p=Vector3(side*r.randf_range(.2,5.1),.056,r.randf_range(20.3,30.))
			c.box(p,Vector3(.068,.008,.113),GOLD if j%3==0 else RED,r.randf()*PI)

func alleys():
	for side in [-1,1]:
		for z in [-4,-20,-36,-52]:
			var p=Vector3(20.46*side,2.57,z)
			for j in [-1,1]:
				var unit=p+Vector3(0,0,.98*j)
				c.box(unit,Vector3(.66,.8,1.53),SILVER)
				c.box(unit+Vector3(-.34*side,0,0),Vector3(.04,.64,1.36),INK)
				for k in 8:c.box(unit+Vector3(-.373*side,.276-k*.08,0),Vector3(.033,.023,1.33),SILVER)
				c.line(unit+Vector3(0,-.52,0),unit+Vector3(.41*side,.26,0),.059,INK)
				for k in 4:
					c.box(Vector3(side*19.98,.275+k*.24,z+j*.79),Vector3(1.422,.089,.129),SEA)
				c.box(Vector3(side*19.27,.77,z),Vector3(.024,.23,.49),PAPER)
			for k in 6:
				c.box(Vector3(side*19.98,1.306,z+.32*k-.8),Vector3(1.39,.047,.049),INK)
			c.sign3("可燃",Vector3(side*19.25,.78,z),INK,.168,-side*PI/2)
			for q in [-1,1]:
				var a=Vector3(20.6*side,4.14,z+q)
				for j in range(1,9):
					var b=Vector3((20.6-.713*j)*side,4.14-.62*sin(PI*j/8),z+q-.27*j)
					c.line(a,b,.023,INK)
					a=b

func vents():
	var shader=Shader.new()
	shader.code="""shader_type spatial;
render_mode unshaded,blend_add,depth_draw_never,cull_disabled,fog_disabled;
void vertex(){
 MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(INV_VIEW_MATRIX[0].xyz,0.),vec4(0.,1.,0.,0.),vec4(INV_VIEW_MATRIX[2].xyz,0.),MODEL_MATRIX[3]);
}
void fragment(){
 vec2 p=UV;
 float life=1.-p.y;
 float t=TIME*1.6+MODEL_MATRIX[3].z;
 float offset=.09*sin(p.y*6.+t)+.026*sin(17.*p.y+t*1.6);
 float x=(p.x-.5+life*(.21+offset))/(.071+.39*life);
 float cloud=.74+.21*cos(19.*life-3.*t+x*2.)+.15*sin(41.*life-6.*t+x*5.);
 ALBEDO=vec3(.57,.69,.83);
 ALPHA=.37*cloud*exp(-x*x*2.)*smoothstep(.0,.08,life)*p.y*p.y*(1.-smoothstep(8.,26.,length(VERTEX)));
}"""
	var mesh=QuadMesh.new()
	mesh.size=Vector2(2.4,1.9)
	var mat=ShaderMaterial.new()
	mat.shader=shader
	mesh.material=mat
	for p in [Vector3(-4.31,0,0),Vector3(4.31,0,-10),Vector3(-4.31,0,-20),Vector3(4.31,0,-35),Vector3(-4.31,0,-50),Vector3(18,0,-14),Vector3(-18,0,-25)]:
		var n=MeshInstance3D.new()
		n.mesh=mesh
		n.position=p+Vector3.UP*.96
		n.visibility_range_end=28.
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		c.add_child(n)
