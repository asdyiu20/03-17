extends Node3D
# Dimensions in centimetres along the bore, converted to metres at the mesh boundary.
var surf=SurfaceTool.new()
var rng=RandomNumberGenerator.new()
var kick=0.0
var aim=0.0
var flash
var metal=Color("4e5053")
var black=Color("201f23")
var edge=Color("d2c4a4")
var rust=Color("8f5133")
var brass=Color("c18c4b")
var wood=Color("6b3328")
var wrap=Color("ae9271")

func tri(a,b,c,col):
	var normal=(b-a).cross(c-a).normalized()
	var shade=.64+.3*abs(normal.dot(Vector3(.52,.81,.26)))
	for p in [a,b,c]:
		surf.set_color(col*(shade*rng.randf_range(.91,1.08)))
		surf.add_vertex(p*.01)

func plate(x,width,points,c):
	var flat=PackedVector2Array()
	for p in points:flat.append(Vector2(p[0],p[1]))
	var indices=Geometry2D.triangulate_polygon(flat)
	for side in [-1,1]:
		for i in range(0,indices.size(),3):
			var a=flat[indices[i]]
			var b=flat[indices[i+1]]
			var d=flat[indices[i+2]]
			tri(Vector3(x+width*side,a.y,a.x),Vector3(x+width*side,b.y,b.x),Vector3(x+width*side,d.y,d.x),c)
	for i in points.size():
		var a=Vector3(x-width,flat[i].y,flat[i].x)
		var b=Vector3(x-width,flat[i-1].y,flat[i-1].x)
		var v=Vector3.RIGHT*width*2
		tri(a,b,a+v,c.lightened(.12))
		tri(b,b+v,a+v,c.lightened(.12))

func pipe(a,b,r,t,c,n=8):
	var f=(b-a).normalized()
	var u=f.cross(Vector3.UP if abs(f.y)<.98 else Vector3.RIGHT).normalized()
	var v=f.cross(u)
	for i in n:
		var j=TAU*i/n
		var m=cos(j)*u+sin(j)*v
		var k=cos(j+TAU/n)*u+sin(j+TAU/n)*v
		tri(a+r*m,a+r*k,b+t*m,c)
		tri(b+t*m,b+t*k,a+r*k,c)
		tri(a,a+r*m,a+r*k,c)
		tri(b,b+t*m,b+t*k,c)

func tube(y,z,end,r,c):
	pipe(Vector3(0,y,z),Vector3(0,y,end),r,r,c)

func _ready():
	rng.seed=177
	surf.begin(Mesh.PRIMITIVE_TRIANGLES)
	plate(0,3.3,[[-32,-11],[-32,2],[-29,3],[-18,4],[-7,2],[4,5],[2,-3],[-7,-6],[-10,-14],[-15,-13],[-12,-5],[-23,-7]],wood)
	plate(0,3.5,[[-33,-12],[-34,2],[-31,3],[-30,-11]],black)
	for i in 4:
		var z=-26+i*2.35
		plate(0,3.5,[[z,-7],[z-1,4],[z+.9,4],[z+2,-7]],wrap.darkened(i*.08))
	plate(0,4.2,[[-7,-4],[-8,4],[-4,7],[15,7],[21,4],[20,-2],[14,-5],[2,-5]],metal)
	plate(0,3,[[9,-3],[17,-3],[19,-11],[23,-18],[15,-21],[11,-15]],black)
	plate(0,3.25,[[12,-12],[20,-13],[21,-16],[13,-16]],rust)
	plate(0,3.6,[[19,-2],[20,5],[42,4],[47,0],[39,-4],[22,-5]],wood)
	tube(4,17,68,2.4,metal)
	tube(.3,32,58,1.45,black)
	for j in 7:
		tube(4,42+j*2.2,43.25+j*2.2,2.95,black if j%3 else brass)
	tube(4,60,67,3.35,black)
	tube(4,67,68.3,3.4,edge)
	tube(4,68.3,68.6,2.65,black)
	plate(0,.95,[[56,6],[59,11],[60,11],[61,6]],metal)
	plate(0,1.7,[[50,-.8],[63,-1.7],[73,-3],[91,-2],[76,-7],[61,-7],[57,-5],[51,-5]],Color("84878c"))
	plate(0,1.8,[[58,-5],[74,-5.7],[91,-2],[76,-7],[62,-7]],edge)
	plate(0,2.2,[[53,1],[56,1],[57,-9],[54,-9]],brass)
	for i in 5:
		var z=23+i*3.35
		plate(0,3.91,[[z,-4.7],[z+1,4],[z+2,4],[z+1,-4.7]],black)
	for s in [-1,1]:
		plate(s*4.3,.16,[[-4,1],[-4,5],[13,5],[15,1]],black)
		plate(s*4.5,.15,[[1,2],[1,4],[11,4],[10,2]],brass)
		pipe(Vector3(s*4.6,3,8),Vector3(s*6.8,3,8),1.2,1.42,metal)
		for j in 4:
			var z=-4+j*5.7
			pipe(Vector3(s*4.1,-1.9,z),Vector3(s*4.54,-1.9,z),.64,.52,edge)
		for i in 36:
			var z=rng.randf_range(-6,16)
			var y=rng.randf_range(-3.8,6)
			var a=Vector3(s*4.29,y,z)
			tri(a,a+Vector3(0,.28,.16),a+Vector3(0,.62,rng.randf_range(.55,3)),edge if i%2 else rust)
		for j in 3:
			var a=Vector3(s*3.64,-5,-28+j*2.3)
			pipe(a,a+Vector3.UP*7,.98,.98,Color("953b27"))
			pipe(a+Vector3.UP*6,a+Vector3.UP*7.5,1.03,1.03,brass)
	tube(9,-5,9,2,black)
	tube(9,6,12,2.56,metal)
	tube(9,12,12.4,2.2,Color("ba5c34"))
	for z in [-3,4]:plate(0,1.36,[[z,6],[z,11],[z+1,11],[z+1,6]],brass)
	var body=MeshInstance3D.new()
	body.mesh=surf.commit()
	var mat=ShaderMaterial.new()
	mat.shader=Shader.new()
	mat.shader.code="""shader_type spatial;
render_mode unshaded,cull_disabled;
varying vec3 pos;
void vertex(){pos=VERTEX;}
void fragment(){
 vec3 p=floor(pos*200.);
 float grit=fract(sin(dot(p,vec3(3.47,11.21,6.53)))*432.48);
 ALBEDO=COLOR.rgb*(.81+grit*.32);
 if(grit>.963)ALBEDO=mix(ALBEDO,vec3(.75,.51,.28),.38);
}"""
	body.material_override=mat
	add_child(body)
	flash=MeshInstance3D.new()
	flash.mesh=PrismMesh.new()
	flash.position=Vector3(0,.04,.815)
	flash.rotation.x=PI/2
	flash.scale=Vector3(.1,.26,.1)
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color=Color("ffdf83")
	flash.material_override=m
	add_child(flash)
	flash.hide()

func tick(dt,raised,walk,roll):
	aim=move_toward(aim,float(raised),dt*8)
	kick=maxf(0,kick-dt*7)
	position=Vector3(-.171,1.05,.21).lerp(Vector3(-.11,1.19,.224),aim)
	position.y-=.025*walk+.22*roll
	position.z-=kick*.04
	rotation=Vector3(.145-.145*aim-kick*.148,1.22*(1-aim),-.09*(1-aim))
	flash.visible=kick>.6

func muzzle():
	return to_global(Vector3(0,.04,.69))
