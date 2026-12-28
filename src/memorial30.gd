extends Node3D
# A roadside tribute tied to the existing crossing signal.
var st=SurfaceTool.new()

func tri(a,b,c,tint):
	st.set_color(tint)
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)

func quad(a,b,c,d,tint):
	tri(a,b,c,tint)
	tri(a,c,d,tint)

func stem(a,b,w,tint):
	var side=(b-a).cross(Vector3.BACK).normalized()*w
	quad(a-side,a+side,b+side,b-side,tint)

func tube(p,r,h,c):
	for i in 8:
		var a=p+Vector3.RIGHT.rotated(Vector3.UP,i*TAU/8.)*r
		var b=p+Vector3.RIGHT.rotated(Vector3.UP,(i+1)*TAU/8.)*r
		quad(a,b,b+Vector3.UP*h,a+Vector3.UP*h,c.darkened(.09*(i%4)))
		tri(a+Vector3.UP*h,b+Vector3.UP*h,p+Vector3.UP*h,c)

func crane(p,ink):
	var breast=p+Vector3(0,-.045,.012)
	var neck=p+Vector3(-.052,.065,0)
	tri(p,neck,breast,ink)
	tri(neck,neck+Vector3(.007,-.021,0),neck+Vector3(-.036,-.018,.002),ink.darkened(.26))
	tri(breast,p,p+Vector3(.071,.041,0),ink.darkened(.28))
	for side in [-1,1]:
		var apex=p+Vector3(.027*side,.039,.096*side)
		var ridge=p+Vector3(-.021,.003,.026*side)
		tri(apex,ridge,breast,ink.darkened(.16))
		tri(apex,ridge,p+Vector3(.037,-.014,.016*side),ink)

func setup(_g):
	position=Vector3(-5.,.019,-.56)
	rotation.y=.83
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var red=Color("c9412d")
	var paper=Color("eadbc2")
	var leaf=Color("466447")
	var base=Vector3(0,.37,.144)
	for j in 17:
		var a=j*2.399
		var h=base+Vector3(.16*sin(a),.24+.054*cos(a*3.),.062*cos(a))
		stem(base,h,.005,leaf)
		var mid=h.lerp(base,.38)
		tri(mid,mid+Vector3(.025,.034,0),mid+Vector3(.074,.042,.016),leaf.lightened(.11))
		var ink=[paper,Color("d89b37"),red,paper][j%4]
		for k in 8:
			var v=Vector3.RIGHT.rotated(Vector3.BACK,TAU*k/8.)
			var w=v.rotated(Vector3.BACK,.81)
			tri(h,h+v*.046,h+w*.035,ink.darkened(.065*(k%3)))
		tri(h+Vector3(-.013,-.009,.003),h+Vector3(.014,-.011,.003),h+Vector3(0,.015,.003),Color("e19b34"))
	quad(base+Vector3(-.037,-.167,.04),base+Vector3(.041,-.156,.04),base+Vector3(.116,.139,.054),base+Vector3(-.113,.113,.054),Color("a98662"))
	tri(base+Vector3(-.113,.114,.055),base+Vector3(.038,-.015,.057),base+Vector3(.116,.14,.055),paper)
	tube(Vector3(0,.335,0),.216,.039,red)
	tube(Vector3(0,1.52,0),.133,.038,red)
	for side in [-1,1]:
		var start=Vector3(.068*side,1.532,.123)
		var end=Vector3(.161*side,.798+.138*side,.143)
		stem(start,end,.0027,Color("998775"))
		for i in 5:
			crane(start.lerp(end,.13+i*.213),[red,paper,Color("e8ad51"),Color("4b95ad"),paper][(i+side+1)%5])
		var jar=Vector3(side*.151,0,.136)
		tube(jar,.075,.035,Color("393133"))
		tube(jar+Vector3.UP*.035,.059,.127,Color("ff993c"))
		tube(jar+Vector3.UP*.162,.07,.022,Color("802821"))
		tube(jar+Vector3.UP*.184,.041,.013,Color("352828"))
		for i in 6:
			var p=jar+Vector3.RIGHT.rotated(Vector3.UP,i*TAU/6.)*.061
			stem(p,p+Vector3.UP*.17,.004,Color("622a23"))
	var mesh=MeshInstance3D.new()
	mesh.mesh=st.commit()
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mesh.material_override=mat
	mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mesh.visibility_range_end=25.
	add_child(mesh)
	st=null
