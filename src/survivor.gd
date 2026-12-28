extends MeshInstance3D
static var assets={}
var kind=0
var mat
var phase=0.
var walk=0.
var stride=0.
var pain=0.
var hit_side=3
var impact=Vector3(0.,1.15,-1.)
var last_pose=Vector4(0.,3.,0.,0.)
var last_kick=Vector3.ZERO
var fall_seconds=1.
var follow=0.
var death=0
var age=0.
var action=0.
var action_weight=0.
var head_frames=PackedVector3Array()

# Reconstruct one head marker per frame from four noncoplanar skull vertices.
# Only the marker table remains on CPU. Vertex animation still runs on GPU.
static func skull_track(bind,data,w,k,unique):
	var center=Vector3(0,1.633,.072)
	if unique:center.z=[.072,.09,.111,.082][k]
	var base=[]
	var ids=[]
	for i in w:
		if bind[4*i+3]!=1.:continue
		var v=Vector3(bind[4*i],bind[4*i+1],bind[4*i+2])
		if v.distance_squared_to(center)>.20*.20:continue
		if base.size()==1 and v.distance_to(base[0])<.067:continue
		if base.size()==2 and (v-base[0]).cross(base[1]-base[0]).length()<.006:continue
		if base.size()==3 and absf((v-base[0]).dot((base[1]-base[0]).cross(base[2]-base[0])))<.00045:continue
		base.append(v);ids.append(i)
		if ids.size()==4:break
	var track=PackedVector3Array()
	if ids.size()<4:return track
	var a=base[0]
	var t=Basis(base[1]-a,base[2]-a,base[3]-a).inverse()*(center-a)
	var weights=[1.-t.x-t.y-t.z,t.x,t.y,t.z]
	for f in 168:
		var p=Vector3.ZERO
		for i in 4:
			var j=6*(w*f+ids[i])
			p+=Vector3(data.decode_half(j),data.decode_half(j+2),data.decode_half(j+4))*weights[i]
		track.append(p)
	return track

func head_sample(clip,value):
	var i=clampi(int(value),0,23)
	var j=(i+1)%24 if clip<2 else mini(i+1,23)
	return head_frames[clip*24+i].lerp(head_frames[clip*24+j],value-i)

func head_center():
	if head_frames.is_empty():return Vector3(0,1.67,0)
	var p=head_sample(0,phase).lerp(head_sample(1,stride),walk)
	if last_pose.x>0.:p=p.lerp(head_sample(2,clampf(action,0.,23.)),last_pose.x)
	if last_pose.w>0.:p=p.lerp(head_sample(int(last_pose.y),last_pose.z),last_pose.w)
	if last_kick.length_squared()>.000001:
		var axis=Vector3(last_kick.z,0.,-last_kick.x)
		var arc=axis.cross(p-Vector3.UP*.86)
		p+=arc+.5*axis.cross(arc)
		p+=Vector3(.19*last_kick.x,0.,last_kick.y)*smoothstep(1.44,1.69,1.633)
	return p

static func load_type(k,special=false,civilian=false):
	var key=k+8 if civilian else k+4 if special and k!=3 else k
	if assets.has(key):return
	var unique=special or k==3
	var f=FileAccess.open(("res://local32_%d.bin" if civilian else "res://crew25_%d.bin" if unique else "res://foe%d.bin")%k,FileAccess.READ)
	var w=f.get_32()
	var n=f.get_32()
	var ni=f.get_32()
	var packed=f.get_buffer(8*n)
	var indices=f.get_buffer(ni*4).to_int32_array()
	var data=f.get_buffer(w*168*6)
	var frames=ImageTexture.create_from_image(Image.create_from_data(w,168,false,Image.FORMAT_RGBH,data))
	var bind=FileAccess.get_file_as_bytes(("res://localbind32_%d.bin" if civilian else "res://bind25_%d.bin" if unique else "res://bind24_%d.bin")%k).to_float32_array()
	var verts=PackedVector3Array()
	var colors=PackedColorArray()
	var ids=PackedVector2Array()
	for i in range(0,n*8,8):
		var id=packed.decode_u32(i)
		ids.append(Vector2(id,bind[id*4+3]))
		colors.append(Color8(packed[i+4],packed[i+5],packed[i+6],packed[i+7]))
		verts.append(Vector3(bind[id*4],bind[id*4+1],bind[id*4+2]))
	var arr=[]
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX]=verts
	arr[Mesh.ARRAY_COLOR]=colors
	arr[Mesh.ARRAY_TEX_UV2]=ids
	arr[Mesh.ARRAY_INDEX]=indices
	var shape=ArrayMesh.new()
	shape.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	var m=ShaderMaterial.new()
	m.shader=Shader.new()
	m.shader.code="""shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D frames:filter_nearest;
uniform bool warden=false;
uniform int identity=0;
uniform vec4 tempo;
uniform vec4 pose;
uniform vec3 kick;
uniform vec3 collapse;
uniform vec3 tint;
uniform float fade;
varying vec3 rest;
vec3 frame(int id,float phase,int clip){
 int i=int(phase);
 int j=clip<2?(i+1)%24:min(i+1,23);
 return mix(texelFetch(frames,ivec2(id,24*clip+i),0).xyz,texelFetch(frames,ivec2(id,24*clip+j),0).xyz,fract(phase));
}
void vertex(){
 rest=VERTEX;
 int id=int(UV2.x+.5);
 if(collapse.z>=1.){
  VERTEX=frame(id,collapse.y,int(collapse.x));
 }else{
  vec3 a=mix(frame(id,tempo.x,0),frame(id,tempo.y,1),tempo.z);
  if(pose.x>0.)a=mix(a,frame(id,tempo.w,2),pose.x);
  if(pose.w>0.)a=mix(a,frame(id,pose.z,int(pose.y)),pose.w);
  // Pivot about the pelvis. Boots stay planted during the shoulder response.
  if(dot(kick,kick)>0.000001){
   float upper=smoothstep(.70,1.31,rest.y);
   vec3 axis=vec3(kick.z,0.,-kick.x);
   vec3 offset=a-vec3(0.,.86,0.);
   vec3 arc=cross(axis,offset);
   a+=upper*(arc+.5*cross(axis,arc));
   a.xz+=vec2(.19*kick.x,kick.y)*smoothstep(1.44,1.69,rest.y);
  }
  if(collapse.z>0.)a=mix(a,frame(id,collapse.y,int(collapse.x)),collapse.z);
  VERTEX=a;
 }
}
void fragment(){
 vec3 cell=floor(rest*108.);
 float noise=fract(sin(dot(cell,vec3(7.7,23.1,76.4)))*4313.);
 if(noise<fade)discard;
 float dirt=smoothstep(.35,1.,sin(41.*rest.x+sin(28.*rest.z))*sin(30.*rest.y+noise*.7));
 ALBEDO=COLOR.rgb*tint*(.85+.28*noise-dirt*.31)*(.7+.3*smoothstep(.0,.48,rest.y));
 if(identity>0){
  vec3 n=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
  vec3 glow=identity==1?vec3(.02,.91,.85):vec3(1.,.095,.009);
  vec3 trim=identity==2?vec3(.39,.154,.052):vec3(.14,.29,.41);
  float rim=pow(max(0.,1.-abs(n.z)),2.6);
  float streak=smoothstep(.45,1.,sin(floor(rest.x*61.)*.91+rest.y*3.+floor(rest.z*44.)));
  float spec=.75+.27*abs(dot(n,normalize(vec3(-.43,.74,.45))));
  ALBEDO=ALBEDO*(1.04-.215*streak)*spec+trim*(.177*rim+.028*smoothstep(.9,1.8,rest.y));
  float emissive=1.-COLOR.a;
  float pulse=.88+.16*sin(TIME*3.4+rest.x*4.)+.06*sin(TIME*31.);
  float r=length(vec3(abs(rest.x),rest.y,rest.z)-(identity==2?vec3(.008,1.623,.228):vec3(.043,1.622,.171)));
  float spill=1.-smoothstep(.0,identity==2?.223:.09,r);
  ALBEDO+=glow*(emissive*1.63+spill*spill*.68)*(pulse+pose.x*.64);
 }
}"""
	m.set_shader_parameter("frames",frames)
	m.set_shader_parameter("identity",k if unique else 0)
	assets[key]=[shape,m,skull_track(bind,data,w,k,unique)]

func build(_big,type=0,elite=false,flooded=false,civilian=false):
	kind=type
	var variant=(elite and kind==2) or (flooded and kind==1)
	load_type(kind,variant,civilian)
	var key=kind+8 if civilian else kind+4 if variant else kind
	mesh=assets[key][0]
	mat=assets[key][1].duplicate()
	head_frames=assets[key][2]
	material_override=mat
	custom_aabb=AABB(Vector3(-2,-.25,-2.5),Vector3(4,3.5,5))
	phase=randf_range(0,22)
	tick(.0,0,false)

func recoil(direction=Vector3.ZERO,height=1.15):
	var incoming=global_basis.orthonormalized().transposed()*Vector3(direction.x,0.,direction.z).normalized()
	if incoming.length_squared()<.001:incoming=Vector3(0.,0.,-1.)
	recoil_local(Vector3(incoming.x,height,incoming.z))

func recoil_local(local_impact):
	impact=local_impact
	pain=.4
	# The baked left and right clips shift the hips in opposite directions.
	hit_side=(3 if impact.x>0 else 4) if absf(impact.x)>.12 else 7-hit_side

func forward_fall():
	return impact.z>0.

func fall(front):
	death=6 if front else 5
	age=0.
	pain=0.
	fall_seconds=[.92,.82,1.03,1.26][kind]
	# Carry momentum through the handoff even if this was a one-shot kill.
	if last_kick.length_squared()<.0001:last_kick=kick_pose(.19)

func kick_pose(t):
	var strength=[1.,1.12,.74,.38][kind]
	var pulse=strength*smoothstep(0.,.15,t)*(1.-smoothstep(.20,.80,t))
	var head=smoothstep(1.43,1.54,impact.y)
	var delayed=strength*smoothstep(.04,.23,t)*(1.-smoothstep(.24,.65,t))*head
	var lean=pulse*lerpf(.085,.18,head)
	return Vector3(impact.x*lean,impact.z*.07*delayed,impact.z*lean)

func tick(dt,wind,stunned,moving=false):
	var reach=[.55,.37,.87,.69][kind]
	if death:
		if age>=19.:return
		var settled=age>=1.3
		age+=dt
		if settled:
			if age>17. and kind!=3:mat.set_shader_parameter("fade",smoothstep(17.,19.,age))
			return
		var t=minf(age/fall_seconds,1.)
		var handoff=smoothstep(.015,.19,t)
		# Earlier buckle on leg hits, followed by the clip's authored landing.
		var bend=1.-smoothstep(.64,.86,impact.y)
		var frame_time=t+bend*.115*(1.-smoothstep(.08,.52,t))
		mat.set_shader_parameter("collapse",Vector3(death,frame_time*23.,handoff))
		mat.set_shader_parameter("kick",last_kick*(1.-handoff))
		rotation.y=impact.x*(.22 if death==6 else -.22)*smoothstep(.05,.70,t)
		mat.set_shader_parameter("tint",Vector3.ONE*(1.-.26*smoothstep(.52,1.3,age)))
		return
	pain=maxf(0,pain-dt)
	phase=fposmod(phase+dt*[10.,14.,8.,9.][kind],24.)
	walk=move_toward(walk,float(moving and not stunned and wind<=0),dt*6.7)
	stride=fposmod(stride+dt*[33.,46.,26.,37.][kind]*walk,24.)
	if wind>0:
		action=15.6*(1.-wind/reach)
		follow=.34
		action_weight=move_toward(action_weight,1.,dt*12.)
	elif follow>0 and not stunned:
		follow=maxf(0.,follow-dt)
		action=23.-7.4*follow/.34
		action_weight=smoothstep(0.,.16,follow)
	else:
		follow=0
		action_weight=move_toward(action_weight,0.,dt*8.)
	var t=clampf(1.-pain/.4,0.,1.)
	var mix_hit=smoothstep(0.,.1,t)*(1.-smoothstep(.54,1.,t))
	if stunned and pain<=0:
		t=.31+.025*sin(phase);mix_hit=.69
	mat.set_shader_parameter("tempo",Vector4(phase,stride,walk,clampf(action,0,23)))
	var leg=(1.-smoothstep(.64,.86,impact.y)) if pain>0. else 0.
	var weight=mix_hit*(.42 if kind==3 else 1.)
	# Clip 5/6 begins with bent knees. Sample only its standing-to-crouch
	# section and reverse it, leaving the full fall for lethal hits.
	if leg>.01:
		var bend=smoothstep(0.,.31,t)*(1.-smoothstep(.36,1.,t))
		last_pose=Vector4(action_weight,6. if forward_fall() else 5.,7.3*bend,weight*leg)
	else:
		var rear=smoothstep(-.4,.75,impact.z) if pain>0. else 0.
		last_pose=Vector4(action_weight,hit_side,23.*t,weight*(1.-.77*rear))
	last_kick=kick_pose(t) if pain>0. else Vector3.ZERO
	mat.set_shader_parameter("pose",last_pose)
	mat.set_shader_parameter("kick",last_kick)
	mat.set_shader_parameter("tint",Vector3(.69,.78,.85) if stunned else Vector3(1.+pain*.86,1.-pain*.28,1.-pain*.33))
