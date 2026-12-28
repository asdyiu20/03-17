extends Node3D
const SHOP=preload("res://shops27.gd")
# Short split curtains beneath the existing awnings. One mesh for all six fronts.
func _ready():
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for id in 6:
		var center=SHOP.POS[id]
		var side=signf(center.x)
		var count=[4,2,3,4,2,5][id]
		var width=[.61,.71,.74,.57,.65,.56][id]
		for strip in count:
			for row in 6:
				for col in 6:
					for corner in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
						var u=(col+corner.x)/6.
						var v=(row+corner.y)/6.
						var z=(strip+u-count*.5)*width+.027*(.5-u)
						var h=[.42,.34,.57,.48,.39,.69][id]+.034*cos(strip*3.+id)
						var hem=.009*sin(strip*8.+col+corner.x)
						if id==5 and strip==3 and col+corner.x==2:hem+=.103
						st.set_uv(Vector2(u,v))
						st.set_uv2(Vector2(id,strip))
						st.set_color(SHOP.TINT[id])
						st.add_vertex(center+Vector3(-side*(4.59+.021*sin(u*TAU)),2.76-h*v+hem*pow(v,5),z))
	var obj=MeshInstance3D.new()
	obj.mesh=st.commit()
	obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat=ShaderMaterial.new()
	mat.shader=Shader.new()
	mat.shader.code="""shader_type spatial;
render_mode cull_disabled, unshaded;
varying float fold;
void vertex(){
 float t=TIME*2.7+VERTEX.z*2.2;
 float wind=(.45+.32*sin(TIME*1.6)+.19*cos(TIME*3.1));
 fold=sin(12.57*UV.x+.45*sin(t)*UV.y);
 VERTEX.x+=UV.y*UV.y*(wind*.128*sin(t)+.031*fold);
 VERTEX.y+=.022*wind*UV.y*cos(t);
}
void fragment(){
 vec2 p=floor((UV-.5)*48.+.5)/48.;
 float x=abs(p.x);
 float y=p.y;
 float r=length(p);
 int id=int(UV2.x+.1);
 bool mark=false;
 if(id==5){
  mark=(y>.005 && r<.31 && y<.234)||(y>.246 && y<.28 && x<.14);
  mark=mark || (y<-.034 && y>-.285 && abs(fract((p.x+.023*sin(y*31.))*6.+.5)-.5)<.104 && x<.23);
 }else if(id==2){
  mark=(r<.325 && r>.26)||(r<.23 && r>.21)||(r<.132 && r>.042);
 }else if(id==1){
  mark=(x<.077 && abs(y)<.29)||(abs(y)<.09 && x<.24);
 }else if(id==3){
  mark=abs(r-.31)<.026 || (r<.238 && y>.048*sin(p.x*19.));
 }else if(id==4){
  mark=(max(x,abs(y)*1.32)<.31 && r>.166) || r<.11;
 }else{
  mark=(max(x,abs(y+.02))<.24 && (x<.06 || abs(y+.02)<.06));
 }
 float grain=fract(sin(dot(floor(UV*87.),vec2(12.9,71.2)))*417.51);
 bool hem=abs(y-.394)<.019 || abs(y-.442)<.009;
 vec3 ink=mix(COLOR.rgb,vec3(.69,.51,.31),float((mark||hem)&&grain>.09)*.89);
 ALBEDO=ink*(.68+.21*fold+.21*grain)*(.62+.52*UV.y);
}"""
	obj.material_override=mat
	obj.visibility_range_end=48.
	add_child(obj)
