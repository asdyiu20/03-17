extends Node3D
const Parts=preload("res://parts.gd")
const GRIP=Vector3(0,-.021,-.014)
var slide
var kick=0.
var aim=0.
var short=false
var frame=Node3D.new()
var stock=Node3D.new()
var tubes=Node3D.new()
var reload_phase=0.
var strike=0.
var swap=0.
var mesh_builder
func timber(p,size,col,tilt=0.):
	var pts=[]
	for i in 8:
		var b=Vector3(1 if i&1 else -1,1 if i&2 else -1,1 if i&4 else -1)
		pts.append(p+(b*size*.5).rotated(Vector3.RIGHT,tilt))
	var k=0
	for j in [0,2,3,0,3,1,4,5,7,4,7,6,0,1,5,0,5,4,2,6,7,2,7,3,0,4,6,0,6,2,1,3,7,1,7,5]:
		mesh_builder.set_color(Color(col)*[.53,.81,.47,1.,.79,.67][int(k/6)])
		mesh_builder.add_vertex(pts[j])
		k+=1

func tube(x,z,end,r,col):
	for i in 12:
		for j in [0,1,3,0,3,2]:
			var a=TAU*(i+(j%2))/12
			mesh_builder.set_color(Color(col)*(.7+.28*sin(TAU*(i+.5)/12)))
			mesh_builder.add_vertex(Vector3(x+r*cos(a),.048+r*sin(a),end if j>1 else z))

func bake(node):
	var part=MeshInstance3D.new()
	part.mesh=mesh_builder.commit()
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	part.material_override=mat
	node.add_child(part)

func _ready():
	add_child(frame);add_child(stock);stock.add_child(tubes)
	var f=FileAccess.open("res://pistol.bin",FileAccess.READ)
	Parts.part(f,frame)
	slide=Parts.part(f,frame)
	scale=Vector3.ONE*1.14
	mesh_builder=SurfaceTool.new()
	mesh_builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	timber(Vector3(0,.028,-.016),Vector3(.069,.065,.132),"635c50")
	timber(Vector3(0,-.016,-.078),Vector3(.05,.063,.17),"78422b",-.54)
	timber(Vector3(0,-.059,-.15),Vector3(.053,.068,.018),"241f1d",-.54)
	for j in 4:timber(Vector3(0,-.032-j*.004,-.096-j*.008),Vector3(.053,.066,.006),"38302b",-.54)
	timber(Vector3(0,-.034,.029),Vector3(.014,.007,.072),"aea088")
	timber(Vector3(0,-.018,.062),Vector3(.015,.039,.008),"786b54")
	for x in [-.035,.035]:
		timber(Vector3(x,.027,.014),Vector3(.005,.026,.026),"bd965b")
		timber(Vector3(x,.027,.014),Vector3(.007,.009,.009),"322f2c")
	bake(stock)
	mesh_builder=SurfaceTool.new();mesh_builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	tubes.position.z=.044
	for x in [-.017,.017]:
		tube(x,-.018,.344,.017,"545257")
		tube(x,.33,.346,.018,"a89e91")
		tube(x,.31,.346,.014,"161516")
		timber(Vector3(x,.048,.314),Vector3(.027,.027,.003),"101013")
	timber(Vector3(0,.018,.13),Vector3(.058,.034,.174),"83482e")
	for i in 8:timber(Vector3(0,.017,.087+i*.012),Vector3(.059,.035,.004),"4a3024")
	timber(Vector3(0,.065,.155),Vector3(.007,.004,.36),"736e63")
	timber(Vector3(0,.071,.327),Vector3(.006,.009,.008),"daaa61")
	bake(tubes)
	stock.hide()

var focus_node:Node3D
func wired(on):
	frame.visible=not on and not short
	stock.visible=not on and short
	if not on:
		if focus_node:focus_node.hide()
		return
	if not focus_node:
		focus_node=Node3D.new()
		add_child(focus_node)
		focus_node.position=Vector3(0,.085,.097)
		for j in 3:
			var m=MeshInstance3D.new()
			var mat=StandardMaterial3D.new()
			mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.albedo_color=[Color("90faff"),Color("867bff"),Color("edffff")][j]
			m.material_override=mat
			if j==2:
				m.mesh=BoxMesh.new();m.scale=Vector3.ONE*.044
			else:
				var tor=TorusMesh.new()
				tor.rings=12;tor.ring_segments=4
				tor.inner_radius=.066+.019*j;tor.outer_radius=tor.inner_radius+.005
				m.mesh=tor
			m.rotation.z=j*.83
			focus_node.add_child(m)
	focus_node.show()

func attach(actor):
	wired(actor.mage)
	if actor.mage:
		focus_node.rotation=Vector3(actor.idle*.62,actor.idle*.31,actor.idle*.22)
		focus_node.scale=Vector3.ONE*(1.+kick*.6+.09*sin(actor.idle*1.57)+.21*float(short))
	actor.mat.set_shader_parameter("raised",aim)
	actor.mat.set_shader_parameter("angle_up",actor.elevation)
	var wave=actor.clock*TAU/32.
	var swing=actor.blend*(1.-aim)*(1.-actor.weight)*(1.-actor.action_weight)
	var flex=lerpf(.238,.43,actor.sprint)*cos(wave-.48)*swing
	rotation.x=lerpf(1.30-.26*actor.sprint,0.,aim)-flex+.035*sin(2.*wave-.68)*aim*actor.blend-(.19 if short else .10)*kick+actor.rotation.x+actor.bend+.47*swap+.29*reload_phase+actor.elevation
	rotation.y=-.065*(1.-aim)+.080*sin(wave-.6)*swing-.55*reload_phase+.65*strike
	rotation.z=actor.rotation.z-.057*sin(wave-.91)*swing-.46*reload_phase
	if not actor.mage and kick>0.:
		# A quick wrist snap, followed by a slower, slightly underdamped recovery.
		var t=1.-kick
		var lift=smoothstep(.0,.17,t)*(1.-smoothstep(.17,.85,t))
		rotation.x+=(.19 if short else .10)*kick-(.21 if short else .125)*lift+.036*sin(PI*smoothstep(.63,1.,t))
		rotation.z-=(.065 if short else .036)*lift
	position=actor.transform*actor.palm(aim)-transform.basis*GRIP

func tick(dt,raised,actor):
	frame.visible=not short
	stock.visible=short
	swap=move_toward(swap,0.,dt*3.5)
	aim=move_toward(aim,float(raised),dt*(8. if raised else 4.5))
	attach(actor)
	kick=maxf(0,kick-dt*((4.1 if short else 6.) if actor.mage else (3.25 if short else 4.65)))
	slide.position.z=-.042*smoothstep(.42,.85,kick)
	tubes.rotation.x=reload_phase*.68

func muzzle():
	if focus_node and focus_node.visible and focus_node.is_inside_tree():return focus_node.global_position
	return to_global(Vector3(0,.048,.39) if short else Vector3(0,.07,.213))
