extends MeshInstance3D
var st=SurfaceTool.new()
var paint
var rubber=Color("151516")
var trim=Color("393735")
var chrome=Color("aba997")
var glass=Color("364349")

func face(a,b,c,d,col):
	var normal=(b-a).cross(c-a).normalized()
	var light=.62+.37*abs(normal.y)+.08*normal.z
	for p in [a,b,c,a,c,d]:
		st.set_color(col*light)
		st.set_normal(normal)
		st.add_vertex(p)

func slab(p,size,col):
	var u=Vector3.RIGHT*size.x*.5
	var v=Vector3.UP*size.y*.5
	var w=Vector3.BACK*size.z*.5
	for s in [-1,1]:
		var a=p+s*u
		face(a-v-w,a+v-w,a+v+w,a-v+w,col)
		a=p+s*v
		face(a-u-w,a+u-w,a+u+w,a-u+w,col)
		a=p+s*w
		face(a-u-v,a+u-v,a+u+v,a-u+v,col)

func wheel(s,z):
	var rings=[[.63,.285],[.66,.323],[.822,.323],[.857,.296],[.86,.211],[.864,.198],[.84,.177],[.843,.062],[.87,.05],[.87,0.]]
	var colors=[rubber,trim,rubber,Color("282727"),chrome,trim,Color("151619"),chrome,trim]
	for i in 20:
		var a=Vector3(0,sin(TAU*i/20.),cos(TAU*i/20.))
		var b=Vector3(0,sin(TAU*(i+1)/20.),cos(TAU*(i+1)/20.))
		var center=Vector3(0,.325,z)
		for j in 9:
			var l=rings[j];var r=rings[j+1]
			var p=center+Vector3.RIGHT*s*l[0]
			var q=center+Vector3.RIGHT*s*r[0]
			face(p+a*l[1],p+b*l[1],q+b*r[1],q+a*r[1],chrome if j==6 and i%2 else colors[j])
		if i<10:
			var h=center+Vector3.RIGHT*s*.874
			face(h+a*.354,h+b*.354,h+b*.385,h+a*.385,paint.lightened(.12))
			face(h+a*.355,h+b*.355,h+b*.355-Vector3.RIGHT*s*.23,h+a*.355-Vector3.RIGHT*s*.23,rubber)

func build(wagon):
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	paint=Color("a49985") if wagon else Color("663635")
	var rear=-1.98 if wagon else -1.53
	var roof=-1.78 if wagon else -.85
	var high=1.48 if wagon else 1.33
	var profile=[[-2.08,.76,.81],[-1.95,.86,.88],[-1.36,.875,.91],[.93,.872,.866],[1.68,.852,.794],[2.015,.785,.724],[2.08,.72,.68]]
	for s in [-1,1]:
		var last=[]
		for row in profile:
			var z=row[0];var x=s*row[1];var y=row[2]
			var pts=[Vector3(x,.714,z),Vector3(x*.956,y-.025,z),Vector3(x*.854,y,z),Vector3(0,y+.024,z)]
			if last.size():
				for j in 3:face(last[j],last[j+1],pts[j+1],pts[j],paint.lightened(.14) if j==1 else paint)
			last=pts
		for z in [-1.32,1.32]:
			wheel(s,z)
			for i in 10:
				var a=PI*i/10.;var b=PI*(i+1)/10.
				var p=Vector3(s*.87,.325+.354*sin(a),z+.354*cos(a))
				var q=Vector3(s*.87,.325+.354*sin(b),z+.354*cos(b))
				face(p,q,Vector3(s*.87,.717,q.z),Vector3(s*.87,.717,p.z),paint)
		for seg in [[-2.08,-1.674,.76,.87],[-.966,.966,.87,.87],[1.674,2.08,.87,.72]]:
			var a=Vector3(s*seg[2],.235,seg[0]);var b=Vector3(s*seg[3],.235,seg[1])
			face(a,b,b+Vector3.UP*.481,a+Vector3.UP*.481,paint)
		var a=Vector3(s*.813,.889,rear);var b=Vector3(s*.817,.85,.987)
		var c=Vector3(s*.654,high,.222);var d=Vector3(s*.654,high,roof)
		face(a,b,c,d,glass)
		for pair in [[a,d,.113],[b,c,-.054],[a.lerp(b,.55),d.lerp(c,.61),.086],[a.lerp(b,.19),d.lerp(c,.17),.044]]:
			var p=pair[0]+Vector3.RIGHT*.009*s;var q=pair[1]+Vector3.RIGHT*.009*s;var t=Vector3.BACK*pair[2]
			face(p,q,q+t,p+t,paint if absf(pair[2])>.09 else rubber)
		face(d,c,c+Vector3(-s*.654,.043,0),d+Vector3(-s*.654,.043,0),paint.lightened(.09))
		for z in [-.84,-.14,.91]:
			slab(Vector3(s*.874,.55,z),Vector3(.012,.62,.012),trim)
		for z in [-.714,.01]:slab(Vector3(s*.878,.747,z),Vector3(.03,.032,.148),chrome)
		slab(Vector3(s*.873,.42,0),Vector3(.02,.041,1.94),trim)
		slab(Vector3(s*.869,.257,0),Vector3(.032,.068,1.97),paint.darkened(.29))
		slab(Vector3(s*.91,.963,.735),Vector3(.22,.094,.146),paint)
		slab(Vector3(s*.94,.963,.657),Vector3(.152,.07,.012),glass)
		slab(Vector3(s*.555,.617,2.081),Vector3(.42,.126,.055),Color("cdc3a6"))
		slab(Vector3(s*.741,.617,2.11),Vector3(.068,.102,.018),Color("c27839"))
		slab(Vector3(s*.56,.682,-2.085),Vector3(.42,.175,.038),Color("ab2622"))
		slab(Vector3(s*.53,.654,-2.108),Vector3(.32,.041,.013),Color("b77756"))
		slab(Vector3(0,.46,s*2.016),Vector3(1.48,.438,.123),paint)
		slab(Vector3(0,.364,s*2.067),Vector3(1.57,.196,.137),trim)
		slab(Vector3(0,.476,s*2.102),Vector3(1.56,.032,.076),chrome)
		slab(Vector3(0,.36,s*2.14),Vector3(.396,.161,.014),Color("c4baa1"))
		for i in 5:slab(Vector3((i-2)*.061,.355,s*2.15),Vector3(.03,.074,.009),trim)
		if wagon:slab(Vector3(s*.536,high+.05,-.76),Vector3(.049,.072,1.9),trim)
	face(Vector3(-.818,.849,.99),Vector3(.818,.849,.99),Vector3(.654,high,.222),Vector3(-.654,high,.222),glass)
	face(Vector3(-.813,.889,rear),Vector3(.813,.889,rear),Vector3(.654,high,roof),Vector3(-.654,high,roof),glass)
	slab(Vector3(0,.624,2.089),Vector3(.68,.14,.026),rubber)
	for i in 4:slab(Vector3(0,.57+.032*i,2.11),Vector3(.681,.011,.014),chrome)
	for k in [-1,1]:
		var a=Vector3(k*.34,.881,.944)
		face(a,a+Vector3(.43,.079,-.108),a+Vector3(.43,.091,-.108),a+Vector3.UP*.012,rubber)
		slab(Vector3(k*.546,.701,-2.116),Vector3(.29,.012,.008),Color("e04825"))
		slab(Vector3(k*.534,.266,2.142),Vector3(.193,.055,.027),Color("bbb395"))
	slab(Vector3(0,.209,0),Vector3(1.41,.11,3.98),rubber)
	slab(Vector3(0,.017,0),Vector3(1.61,.017,3.94),Color("100e0e"))
	mesh=st.commit()
	var mat=ShaderMaterial.new()
	mat.shader=Shader.new()
	mat.shader.code="""shader_type spatial;
render_mode unshaded,cull_disabled;
uniform bool shattered=false;
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
 vec3 r=reflect(-VIEW,NORMAL);
 float h=fract(sin(dot(floor(p*95.),vec3(3.71,7.19,42.18)))*4352.);
 float stripe=smoothstep(.86,1.,sin(r.x*6.+r.y*8.));
 vec3 base=COLOR.rgb*(.66+.23*h+.14*p.y);
 float shine=smoothstep(.2,.52,p.y)*smoothstep(.085,.29,COLOR.r);
 if(p.y>.85 && COLOR.b>COLOR.r+.014){
  if(shattered){
   vec2 pane=vec2(p.x+p.z,p.y);
   float shard=fract(sin(dot(floor(pane*vec2(36.,21.)),vec2(19.2,33.1)))*3991.);
   float rim=1.-smoothstep(.88,.96,p.y+.043*shard);
   base=vec3(.039,.052,.064)+vec3(.46,.61,.64)*rim*shard;
  }else{
  float sky=smoothstep(.04,.65,r.y+.3);
  float row=step(.51,fract((r.x+.25*r.z)*8.));
  float reflection=step(.73,fract((r.y+r.z*.16)*10.))*row;
  base*=.43+.75*sky;
  base+=vec3(.087,.077,.055)*reflection+vec3(.125,.14,.15)*sky;
  base+=vec3(.075)*smoothstep(.93,.985,sin(23.*r.x+5.*r.z));
  }
 }
 base*=.83+.17*smoothstep(.31,.78,p.y);
 ALBEDO=base+vec3(.18,.19,.175)*shine*(.4+stripe);
}"""
	material_override=mat

# Residual battery power on the abandoned wagon by the first crossing.
func hazards():
	var sh=Shader.new()
	sh.code="""shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never;
uniform bool asphalt=false;
void fragment(){
 float t=fract(TIME*.65);
 float blink=smoothstep(.03,.095,t)*(1.-smoothstep(.31,.44,t));
 vec2 p=UV-.5;
 float w=exp(-dot(p,p)*14.);
 if(asphalt){
  float grit=fract(sin(dot(floor(UV*vec2(65.,117.)),vec2(19.2,33.1)))*3991.);
  w*=.29+.48*grit;
 }else{
  w=exp(-dot(p,p)*12.)*.39+step(abs(p.x),.13)*step(abs(p.y),.067);
 }
 ALBEDO=vec3(1.,.49,.064);
 ALPHA=blink*w*(1.-smoothstep(12.,32.,length(VERTEX)));
}"""
	for ground in [false,true]:
		var mat=ShaderMaterial.new()
		mat.shader=sh
		mat.set_shader_parameter("asphalt",ground)
		for s in [-1,1]:
			var n=MeshInstance3D.new()
			n.mesh=PlaneMesh.new() if ground else QuadMesh.new()
			n.mesh.size=Vector2(1.05,3.8) if ground else Vector2(.76,.67)
			n.position=Vector3(s*.619,.03,-3.51) if ground else Vector3(s*.615,.67,-2.14)
			n.material_override=mat
			n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(n)
