extends Node3D
# A short pool shared by both players. No new nodes during a sprint.
var rings=[]
var head=0
func spray_mesh():
	# Stamp + ten faceted droplets in one draw. UV2.y is flight duration.
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var quad=[Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]
	for uv in quad:
		st.set_uv(uv)
		st.set_uv2(Vector2.ZERO)
		st.add_vertex(Vector3(uv.x-.5,0,uv.y-.5)*.87)
	for i in 10:
		var angle=i*2.4
		var end=Vector3(cos(angle),0,sin(angle))*(.17+.15*fposmod(i*.413,1.))
		for uv in quad:
			st.set_uv(uv)
			st.set_uv2(Vector2(1.,.34+.35*fposmod(i*.733,1.)))
			st.add_vertex(end)
	return st.commit()

func _ready():
	var plane=spray_mesh()
	var sh=Shader.new()
	sh.code="""shader_type spatial;
render_mode unshaded,blend_add,depth_draw_never,cull_disabled,fog_disabled;
uniform float time_left=0.;
varying float spray;
varying float fade;
void vertex(){
 spray=UV2.x;
 fade=1.-smoothstep(8.,22.,distance(CAMERA_POSITION_WORLD,MODEL_MATRIX[3].xyz));
 if(spray>.5){
  float t=1.-time_left;
  float flight=UV2.y;
  float f=min(t/flight,1.);
  vec3 right=normalize((vec4(INV_VIEW_MATRIX[0].xyz,0.)*MODEL_MATRIX).xyz);
  VERTEX*=.18+.82*f;
  VERTEX.y=t*max(0.,flight-t)*1.12;
  VERTEX+=right*(UV.x-.5)*.026;
  VERTEX.y+=(UV.y-.5)*(.027+.05*abs(2.*f-1.));
  fade*=1.-smoothstep(.65,1.,f);
 }
}
void fragment(){
 vec2 p=UV-.5;
 float t=1.-time_left;
 if(spray>.5){
  ALBEDO=vec3(.64,.8,.93);
  ALPHA=.78*fade*(1.-smoothstep(.27,.58,abs(p.x)+abs(p.y)));
 }else{
  float a=atan(p.y,p.x+.0001);
  float d=length(p)+.009*sin(a*8.+t);
  float radius=.07+.36*(1.-time_left*time_left);
  float ring=1.-smoothstep(.0,.022,abs(d-radius));
  float inner=1.-smoothstep(.0,.018,abs(d-radius*.63));
  ALBEDO=vec3(.44,.67,.91);
  ALPHA=fade*(.48*ring+.26*inner)*time_left*(.58+.42*cos(5.*a+sin(a*14.)));
 }
}"""
	for j in 10:
		var n=MeshInstance3D.new()
		n.mesh=plane
		n.extra_cull_margin=.3
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.material_override=ShaderMaterial.new()
		n.material_override.shader=sh
		n.hide()
		add_child(n)
		rings.append([n,0.])
func contact(point,amount):
	if rings.is_empty():return
	var r=rings[head]
	head=(head+1)%rings.size()
	r[0].position=point+Vector3.UP*.033
	r[0].rotation.y=point.x*3.1+point.z*2.37
	r[0].scale=Vector3.ONE*amount
	r[0].show()
	r[1]=1.
func tick(dt):
	for r in rings:
		if r[1]<=0.:continue
		r[1]=maxf(0.,r[1]-dt*2.15)
		r[0].material_override.set_shader_parameter("time_left",r[1])
		if r[1]<=0.:r[0].hide()
