extends Node3D
var ink=Color("171626")
var red=Color("e04031")
var iron=Color("686274")
var bone=Color("cebda2")
var st=SurfaceTool.new()
var clock=0.0
var body
var col
func facet(a,b,c,color):
	var d=(b-a).cross(c-a).normalized()
	var k=.44+.64*abs(d.dot(Vector3(.45,.75,.49)))
	for p in [a,b,c]:
		st.set_color(color*k)
		st.add_vertex(p)
func loft(rings,color,count=9,rags=false):
	var rows=[]
	for ring in rings:
		var row=[]
		for j in count:
			var u=TAU*j/count
			var dy=.28 if rags and rows.size()==0 and j%2==0 else 0.
			row.append(Vector3(ring[0]+sin(u)*ring[3],ring[1]+dy,ring[2]+cos(u)*ring[4]))
		if rows.size()>0:
			var old=rows.back()
			for i in count:
				var c=color.darkened(.19 if rags and i%3==0 else 0.0)
				facet(old[i-1],row[i],old[i],c)
				facet(old[i-1],row[i-1],row[i],c)
		rows.append(row)
	for line in [rows[0],rows.back()]:
		for i in range(2,count):facet(line[0],line[i-1],line[i],color)
func rod(a,b,w,c):
	var u=(a-b).normalized()
	var v=u.cross(Vector3.BACK).normalized()*w
	var k=u.cross(v)
	for i in 6:
		var x=v.rotated(u,i*TAU/6)
		var y=v.rotated(u,(i+1)*TAU/6)
		facet(a+x,b+x,b+y,c);facet(a+x,b+y,a+y,c)
var kind=0
var step=0.
func build(big,type=0):
	kind=type
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if kind==1:
		loft([[0,.77,-.08,.24,.14],[0,1.3,0,.2,.17],[0,1.57,.04,.39,.2]],Color("744031"),12)
		for s in [-1,1]:
			loft([[s*.22,.03,.13,.087,.17],[s*.22,.13,.02,.08,.08],[s*.2,.48,.19,.09,.11],[s*.125,.91,-.06,.128,.136]],Color("342727"))
			rod(Vector3(s*.23,1.36,-.07),Vector3(s*.47,1.89,-.47),.055,bone)
	elif kind==2:
		loft([[0,.09,0,.54,.32],[0,1.19,0,.47,.39],[0,1.5,0,.62,.34]],Color("544c37"),14,true)
		for j in 6:
			loft([[0,.56+j*.145,0,.53,.393],[0,.66+j*.145,0,.51,.39]],iron,10)
		for s in [-1,1]:
			rod(Vector3(s*.51,.47,.26),Vector3(s*.81,1.05,.28),.103,iron)
			loft([[s*.68,.5,.34,.19,.17],[s*.68,1.1,.33,.23,.21]],Color("704c35"),8)
	else:
		loft([[0,.12,-.1,.42,.29],[0,.8,-.05,.29,.2],[0,1.22,0,.24,.15],[0,1.53,.04,.48,.26],[0,1.67,.1,.18,.16]],Color("2e2c3b"),18,true)
	loft([[0,1.35,0,.38,.26],[0,1.59,.01,.51,.31],[0,1.7,.12,.19,.16]],Color("484252"),12)
	loft([[0,1.48,.21,.115,.12],[0,1.73,.19,.233,.22],[0,1.96,.14,.192,.189],[0,2.025,.14,.05,.09]],ink)
	loft([[0,1.51,.397,.036,.035],[0,1.72,.386,.168,.085],[0,1.88,.349,.165,.06],[0,1.93,.31,.06,.03]],bone,10)
	for s in [-1,1]:
		rod(Vector3(.02*s,1.737,.47),Vector3(.13*s,1.78,.44),.029,ink)
		rod(Vector3(.055*s,1.757,.493),Vector3(.09*s,1.768,.484),.015,red)
		loft([[s*.56,.75,.2,.05,.055],[s*.55,1.06,0,.09,.11],[s*.422,1.51,0,.13,.17]],Color("373344"))
		loft([[s*.56,.6,.24,.061,.084],[s*.56,.8,.2,.077,.081]],red)
		for j in 3:
			var mid=Vector3(s*(.55+j*.047),.425,.29)
			rod(Vector3(s*.56,.66,.23),mid,.024,bone)
			rod(mid,mid+Vector3(-.06*s,-.17,.145),.015,bone)
		rod(Vector3(s*.08,1.51,.315),Vector3(s*.211,.89,.113),.028,red)
		if not big and kind==0:
			rod(Vector3(.145*s,1.88,.34),Vector3(.285*s,2.26,.19),.046,bone)
	if kind==2:
		for j in 4:rod(Vector3(-.2,1.62+j*.082,.486),Vector3(.2,1.62+j*.082,.486),.028,iron)
	if kind==1:
		for j in 6:rod(Vector3((j-2.5)*.045,1.69,.485),Vector3((j-2.5)*.059,1.43,.505),.014,bone)
	if big:
		loft([[0,1.91,.23,.26,.33],[0,1.955,.2,.26,.33],[0,2.12,.135,.29,.27]],iron)
		loft([[0,1.96,.14,.27,.27],[0,2.01,.14,.28,.28]],red)
		rod(Vector3(.6,.15,.25),Vector3(.68,2,.19),.042,bone)
		loft([[.68,1.6,.19,.38,.14],[.68,1.83,.19,.42,.16],[.68,2.09,.19,.3,.12]],Color("8c3d37"))
		for i in 3:rod(Vector3(.49+.17*i,1.66,.35),Vector3(.49+.17*i,1.94,.35),.034,bone)
	body=MeshInstance3D.new()
	body.mesh=st.commit()
	col=ShaderMaterial.new()
	col.shader=Shader.new()
	col.shader.code="""shader_type spatial;
render_mode unshaded,cull_disabled;
uniform vec3 motion;
uniform vec3 tint;
void vertex(){
 float arm=smoothstep(.35,.52,abs(VERTEX.x))*(1.-smoothstep(.75,1.51,VERTEX.y));
 float legs=1.-smoothstep(.14,.89,VERTEX.y);
 float stride=sin(motion.x)*sign(VERTEX.x)*motion.y;
 VERTEX.z+=.24*stride*legs+arm*(motion.z*.68-.15*stride);
 VERTEX.y+=.13*max(0.,stride)*legs+arm*.57*motion.z;
 VERTEX.x+=.035*sin(motion.x)*motion.y*VERTEX.y;
}
void fragment(){ALBEDO=COLOR.rgb*tint;}"""
	body.material_override=col
	add_child(body)
	clock=randf()*TAU
func tick(dt,wind,stunned,moving=false):
	clock+=dt
	var beat=[5.7,11.3,3.8,4.6][kind]
	if moving and not stunned:step+=dt*beat
	var reach=sin(PI*clampf(1.-wind/.32,0.,1.)) if wind>0 else 0.
	body.position.y=.025+.021*sin(clock*2.7)+.042*absf(sin(step))
	body.rotation.x=(.29 if kind==1 else .0)-wind*.25+reach*.22+sin(clock*1.6)*.025
	body.rotation.z=.034*sin(clock*2.1)
	col.set_shader_parameter("motion",Vector3(step,float(moving and not stunned),reach))
	col.set_shader_parameter("tint",Vector3(.42,.93,1.) if stunned else Vector3(1.48,.57,.36) if wind>0 else Vector3.ONE)
