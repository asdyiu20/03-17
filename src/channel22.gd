extends Node3D
# One persistent effect per player. Hits are simulated separately from rendering.
var target=null
var core=MeshInstance3D.new()
var end=MeshInstance3D.new()
var heat=0.
func _ready():
	hide()
	var mat=ShaderMaterial.new()
	mat.shader=Shader.new()
	mat.shader.code="""shader_type spatial;
render_mode unshaded,blend_add,depth_draw_never,cull_disabled,fog_disabled;
uniform bool tip=false;
uniform float surge=0.;
void vertex(){
 if(tip){
  MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(INV_VIEW_MATRIX[0].xyz,0.),vec4(INV_VIEW_MATRIX[1].xyz,0.),vec4(INV_VIEW_MATRIX[2].xyz,0.),MODEL_MATRIX[3]);
 }
}
void fragment(){
 vec2 uv=UV-.5;
 float t=TIME;
 float a=abs(uv.x);
 float pulse=sin(43.*uv.y+t*31.);
 float edge=sin(76.*uv.y+t*13.)*.107+sin(25.*uv.y-t*20.)*.065;
 float filament=exp(-abs(uv.x-edge)*92.);
 float value=exp(-a*9.)*.74+exp(-a*56.)+.39*filament+.19*exp(-a*5.)*(.54+.46*pulse);
 if(tip){
  float r=length(uv);
  value=exp(-r*11.)+exp(-abs(r-.19-.016*sin(t*17.))*88.)*.61+exp(-a*120.-abs(uv.y)*6.)*.56+exp(-abs(uv.y)*104.-a*5.)*.46;
 }
 vec3 color=mix(vec3(.12,.75,1.),vec3(1.,.34,.12),surge);
 ALBEDO=mix(color,vec3(.88,1.,1.),smoothstep(.62,1.18,value));
 ALPHA=min(value,1.);
}"""
	core.mesh=QuadMesh.new()
	core.material_override=mat
	add_child(core)
	end.mesh=QuadMesh.new()
	end.mesh.size=Vector2(.59,.59)
	end.material_override=mat.duplicate()
	end.material_override.set_shader_parameter("tip",true)
	add_child(end)
func stop():
	target=null
	hide()
func render(a,b,eye,boosted):
	if a.distance_squared_to(b)<.001:
		stop();return
	target=b
	var up=a.direction_to(b)
	var x=up.cross(eye-a).normalized()
	if x.length_squared()<.2:x=up.cross(Vector3.RIGHT if absf(up.x)<.8 else Vector3.UP).normalized()
	core.transform=Transform3D(Basis(x*(.32 if boosted else .22),up*a.distance_to(b),x.cross(up)),(a+b)*.5)
	end.position=b+b.direction_to(eye)*.028
	if heat!=float(boosted):
		heat=float(boosted)
		core.material_override.set_shader_parameter("surge",heat)
		end.material_override.set_shader_parameter("surge",heat)
	show()
