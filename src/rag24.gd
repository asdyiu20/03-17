extends RefCounted
# Small position-based skeleton in world space, fixed substeps.
const STEP=1./90.
const R=[.142,.145,.154,.106,.106,.087,.087,.075,.075,.108,.108,.079,.079,.058,.058]
const INV=[.41,.4,.7,.76,.76,.97,.97,1.3,1.3,.7,.7,1.,1.,1.45,1.45]
const SEG=[[0,1],[1,2],[3,5],[4,6],[5,7],[6,8],[9,11],[10,12],[11,13],[12,14]]
const SKIN="""
uniform vec4 links24[30];
uniform float loose24;
uniform bool human24;
vec3 bone24(int id, vec3 p){
 vec4 u=vec4(p,1.);
 return vec3(dot(links24[id*3],u),dot(links24[id*3+1],u),dot(links24[id*3+2],u));
}
vec3 skin24(vec3 p,float mask){
 if(!human24)return bone24(int(mask+.5),p);
 int s=p.x>0.?1:0;
 float y=p.y;
 float x=abs(p.x);
 vec3 trunk=bone24(0,p);
 vec3 head=bone24(1,p);
 vec3 leg=mix(bone24(4+s,p),bone24(2+s,p),smoothstep(.365,.552,y));
 vec3 arm=mix(bone24(8+s,p),bone24(6+s,p),smoothstep(.94,1.12,y));
 float a=clamp(mask,0.,1.);
 a*=1.-smoothstep(1.25,1.43,y);
 float hair=human24?smoothstep(.105,.175,-p.z)*smoothstep(.67,.92,y):0.;
 vec3 spine=mix(leg,trunk,max(hair,smoothstep(.656,.886,y)));
 spine=mix(spine,head,smoothstep(human24?1.34:1.425,human24?1.49:1.61,y));
 return mix(spine,arm,a);
}
"""
static var shaders={}
var target
var mat
var source
var bind=[]
var points=[]
var prev=[]
var rods=[]
var bounds=[]
var size=1.
var age=0.
var rem=0.
var done=false
var initial
var drift
var decals=[]
var city
var face_down=false
var sound
var landed=false

static func prepare(shader,human):
	if shaders.has(human):return shaders[human]
	var s=Shader.new()
	var code=shader.code.replace("void vertex(){",SKIN+"\nvoid vertex(){\n vec3 rest24=VERTEX;")
	var pos=code.find("void fragment()")
	var end=code.rfind("}",pos)
	s.code=code.left(end)+"\n if(loose24>0.)VERTEX=mix(VERTEX,skin24(rest24,UV2.y),loose24);\n"+code.substr(end)
	shaders[human]=s
	return s

func join(a,b,low=1.,high=1.):
	var span=points[a].distance_to(points[b])
	rods.append([a,b,span*low,span*high])

func begin(body,game,human,impulse,loc=1.12):
	target=body
	initial=body.global_transform
	size=initial.basis.x.length()
	source=body.material_override
	mat=ShaderMaterial.new()
	mat.shader=prepare(source.shader,human)
	for param in source.shader.get_shader_uniform_list():
		var key=param.name
		var value=source.get_shader_parameter(key)
		if value!=null:mat.set_shader_parameter(key,value)
	mat.set_shader_parameter("human24",human)
	if human:mat.set_shader_parameter("flash",0.)
	else:mat.set_shader_parameter("tint",Vector3.ONE*.86)
	target.material_override=mat
	target.custom_aabb=AABB(Vector3(-5,-4,-5),Vector3(10,9,10))
	var y=.836 if human else .903
	var neck=1.35 if human else 1.46
	var x=.165 if human else .226
	var elbow=.205 if human else .226
	if human and body.mage:elbow=.157
	bind=[Vector3(0,y,0),Vector3(0,neck,0),Vector3(0,neck+.205,.03)]
	for pair in [[.105,y,0.],[.119,.454,.037],[.135,.083,-.006],[x,neck-.045,0.],[elbow,neck-.328,.008],[elbow+.008,neck-.585,.064]]:
		for side in [-1,1]:bind.append(Vector3(side*pair[0],pair[1],pair[2]))
	if not human:
		for i in 2:
			var s=1 if i else -1
			bind[5+i]=Vector3(.105*s,.483,.025)
			bind[7+i]=Vector3(.105*s,.108,0.)
			bind[9+i]=Vector3(.226*s,1.355,0.)
			bind[11+i]=Vector3(.226*s,1.057,0.)
			bind[13+i]=Vector3(.226*s,.81,.032)
	for v in bind:points.append(initial*v)
	drift=impulse.normalized()
	var sideways=initial.basis.x.normalized()
	for i in points.size():
		var h=bind[i].y
		var speed=.26+.89*h+maxf(0.,1.-absf(loc-h)*3.1)*.86
		var vel=drift*speed+Vector3.UP*(.2 if h>.5 else 0.)
		if i>=11:vel+=sideways*(1.34 if i%2==0 else -1.08)+drift*(.48 if i%2==0 else -.76)
		if i in [5,6]:vel+=initial.basis.z*.85
		if i in [7,8]:vel-=drift*.75
		prev.append(points[i]-vel*STEP)
	for bone in SEG:join(bone[0],bone[1])
	for edge in [[0,3],[0,4],[3,4],[9,10],[9,1],[10,1],[0,9],[0,10],[3,9],[4,10],[3,10],[4,9],[1,3],[1,4],[9,2],[10,2]]:
		join(edge[0],edge[1])
	join(0,2,.924,1.)
	for s in 2:
		join(3+s,7+s,.80,1.004)
		join(9+s,13+s,.35,1.005)
		join(1,5+s,.74,1.015)
		join(1,7+s,.69,1.015)
		join(0,11+s,.56,1.89)
		join(2,11+s,.58,1.37)
	join(5,6,.72,2.88)
	join(7,8,.54,3.54)
	join(11,12,.64,2.14)
	for i in game.city.walls.size():
		var box=game.city.walls[i]
		if not box.grow(4.5).has_point(initial.origin):continue
		if game.city.height_map.has(i):box.size.y=game.city.height_map[i]+1.
		bounds.append(box)
	city=game.city
	sound=game.soundbank
	face_down=drift.dot(initial.basis.z)>.1
	for q in 3:
		var d=game.shadow(target,[.44,.38,.26][q]);d.top_level=true;decals.append(d)
	write_pose()

func ground(i):
	var r=R[i]*size
	if i==1 or i==0:r+=.016*size
	if i in [7,8] and face_down:r+=.087*size*smoothstep(.22,.6,age)
	var p=points[i]
	var last=prev[i]
	var floor_y=r+.024
	for b in bounds:
		if p.x<b.position.x-r or p.x>b.end.x+r or p.z<b.position.z-r or p.z>b.end.z+r or p.y>=b.end.y+r:continue
		if last.y>=b.end.y-.025:
			floor_y=maxf(floor_y,b.end.y+r)
			continue
		var dx=p.x-b.get_center().x
		var dz=p.z-b.get_center().z
		var sx=b.size.x*.5+r-absf(dx)
		var sz=b.size.z*.5+r-absf(dz)
		if sx<sz:p.x+=sx*signf(dx)
		else:p.z+=sz*signf(dz)
	if p.y<floor_y:
		p.y=floor_y
		if i==1 and not landed:
			landed=true
			sound.sound("bash",-16,.71,p)
		prev[i]=p.lerp(last,.62)
		prev[i].y=p.y
	points[i]=p

func solve():
	for i in 15:
		var here=points[i]
		points[i]=here+(here-prev[i])*.994+Vector3.DOWN*(13.8*STEP*STEP)
		prev[i]=here
	for j in 5:
		# Knees hinge forward in the moving pelvis frame. Allow a little hip rotation.
		var lateral=(points[4]-points[3]).normalized()
		var anterior=lateral.cross(points[1]-points[0]).normalized()
		for s in 2:
			var hip=points[3+s]
			var ankle=points[7+s]
			var knee=points[5+s]
			var bend=knee-(hip+ankle)*.5
			var sideways=bend.dot(lateral)
			var deficit=minf(0.,bend.dot(anterior)+.018*size)
			var bias=lateral*(sideways-clampf(sideways,-.042*size,.042*size))+anterior*deficit
			points[5+s]-=bias*.43
			points[7+s]+=bias*.64
			var reach=(ankle-hip).dot(lateral)*(1 if s else -1)
			if reach<-.028*size:points[7+s]+=lateral*(1 if s else -1)*(-.028*size-reach)*.65
		for rod in rods:
			var a=rod[0];var b=rod[1]
			var delta=points[b]-points[a]
			var d=delta.length()
			if d<.00001 or (d>=rod[2] and d<=rod[3]):continue
			var fix=delta*((d-clampf(d,rod[2],rod[3]))/(d*(INV[a]+INV[b])))
			points[a]+=fix*INV[a];points[b]-=fix*INV[b]
		for i in 15:ground(i)

func basis_at(vec,right):
	var y=vec.normalized()
	var z=right.cross(y)
	if z.length_squared()<.0001:z=Vector3.FORWARD.cross(y)
	if z.length_squared()<.0001:z=Vector3.UP.cross(y)
	z=z.normalized()
	return Basis(y.cross(z),y,z)

func write_pose():
	for i in 3:
		var mid=[points[0].lerp(points[1],.46),points[5].lerp(points[6],.5),points[2]][i]
		var y=city.deck(mid,.0)
		if y>mid.y:y=0.
		decals[i].global_position=Vector3(mid.x,y+.049+.002*i,mid.z)
		decals[i].material_override.set_shader_parameter("strength",.82*(1.-smoothstep(.17,1.22,mid.y-y)))
	var data=PackedVector4Array()
	var inv=target.global_transform.affine_inverse()
	var right=(points[10]-points[9]).normalized()
	var chest=basis_at(points[1]-points[0],right)
	for i in SEG.size():
		var a=SEG[i][0];var b=SEG[i][1]
		var along=bind[b]-bind[a]
		var rest_dir=chest*along.normalized()
		var dir=(points[b]-points[a]).normalized()
		var rot=Basis(Quaternion(rest_dir,dir))*chest
		var tr=inv*Transform3D(rot*size,points[a]-rot*bind[a]*size)
		var r=tr.basis.transposed()
		for j in 3:data.append(Vector4(r[j].x,r[j].y,r[j].z,tr.origin[j]))
	mat.set_shader_parameter("links24",data)
	mat.set_shader_parameter("loose24",smoothstep(.0,.195,age))

func step(dt):
	if done:return
	rem+=minf(dt,.075)
	while rem>=STEP:
		rem-=STEP
		age+=STEP
		solve()
	write_pose()
	done=age>=2.55

func restore():
	for d in decals:
		if is_instance_valid(d):d.queue_free()
	if is_instance_valid(target):
		target.material_override=source
		target.custom_aabb=AABB(Vector3(-1,-.4,-1),Vector3(2,2.6,2))
