extends MeshInstance3D
var mat = ShaderMaterial.new()
var clock := 0.0
var blend := 0.0
var sprint=0.
var side=0.
var cadence=0.

var action_start=272
var action_time=0.
var action_weight=0.
var lean=0.
func combat_pose(dt,mode,progress,strength):
	if mode!=action_start and action_weight>.01:
		action_weight=move_toward(action_weight,0.,dt*14.)
	else:
		action_start=mode
		action_time=clampf(progress*31.,0.,31.)
		action_weight=move_toward(action_weight,strength,dt*11.)
	mat.set_shader_parameter("act",Vector3(action_start,action_time,action_weight))

var grips=PackedVector3Array()
var idle=0.
var jump=0.
var weight=0.
var mage=false
var rogue=false
var blink_time=0.
var blink_interval=3.63
static var face_cache={}
func expression(closed):
	var id=("a" if rogue else "l" if mage else "k")+str(int(closed))
	if not face_cache.has(id):
		var face=Image.new()
		var svg=FileAccess.get_file_as_string("res://face45_"+id+".bin")
		if face.load_svg_from_string(svg)!=OK:push_error("Face texture "+id)
		face.fix_alpha_edges()
		face.generate_mipmaps()
		face_cache[id]=ImageTexture.create_from_image(face)
	return face_cache[id]

func _init(wired=false,sword=false):
	rogue=sword
	mage=wired
	var palm=FileAccess.get_file_as_bytes("res://akamaGrip.bin" if rogue else "res://lainGrip.bin" if mage else "res://grip.bin").to_float32_array()
	for i in range(0,palm.size(),3):grips.append(Vector3(palm[i],palm[i+1],palm[i+2]))
	var arms=FileAccess.get_file_as_bytes("res://akamaMask.bin" if rogue else "res://lainMask.bin" if mage else "res://armMask.bin").to_float32_array()
	var binary = preload("res://poses45.gd").bytes_for("akama" if rogue else "lain" if mage else "actor")
	var count = binary.decode_u32(0)
	var ni = binary.decode_u32(4)
	var width = binary.decode_u32(8)
	var height = binary.decode_u32(12)
	var start_idx = 16+count*24
	var first = start_idx+ni*4
	var data = binary.slice(16,start_idx).to_float32_array()
	var idx = binary.slice(start_idx,first).to_int32_array()
	var buf = binary.slice(first)
	var xyz = buf.to_float32_array()
	var pos = PackedVector3Array()
	var uvs = PackedVector2Array()
	var ids = PackedVector2Array()
	var colors = PackedColorArray()
	for i in count:
		var j = i*6
		var k = int(data[j])*3
		pos.append(Vector3(xyz[k],xyz[k+1],xyz[k+2]))
		uvs.append(Vector2(data[j+1],data[j+2]))
		ids.append(Vector2(data[j],arms[int(data[j])] if int(data[j])<arms.size() else -1.))
		colors.append(Color(data[j+3],data[j+4],data[j+5]))
	var arr = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX]=pos
	arr[Mesh.ARRAY_COLOR]=colors
	arr[Mesh.ARRAY_TEX_UV]=uvs
	arr[Mesh.ARRAY_TEX_UV2]=ids
	arr[Mesh.ARRAY_INDEX]=idx
	mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	custom_aabb=AABB(Vector3(-1,-.4,-1),Vector3(2,2.6,2))
	mat.shader=Shader.new()
	mat.shader.code="""
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D frames : filter_nearest;
uniform sampler2D atlas : source_color, filter_nearest;
uniform sampler2D face_open : source_color, filter_linear_mipmap;
uniform sampler2D face_closed : source_color, filter_linear_mipmap;
uniform vec3 tape_tint = vec3(0.0);
uniform float blink;
uniform float showcase=0.;
varying float fringe;
varying vec3 rest_pos;
uniform vec4 phase;
uniform vec3 act;
uniform float angle_up;
varying float gear;
varying float skin_part;
uniform float flash;
uniform float raised;
uniform bool wired;
uniform bool blade_user;
uniform vec2 gait;
uniform vec4 transfer;
uniform vec4 breeze;
uniform vec2 bridge;
uniform float airborne;
uniform vec2 settle;
varying float level;
vec3 pose(int id, float t, int start, int span){
 int f=int(t)%span;
 return mix(texelFetch(frames,ivec2(id,start+f),0).xyz,texelFetch(frames,ivec2(id,start+(f+1)%span),0).xyz,fract(t));
}
void vertex(){
 int id=int(UV2.x+0.5);
 rest_pos=VERTEX;
 fringe=(wired && id>=240 && id<1121) ? 1. : 0.;
 // Regions follow the source pose tracks, including wrapped UV seams.
 bool neck=wired ? (id>=1586 && id<1634) : (id>=361 && id<395);
 bool hands=wired ? ((id>=3005 && id<3123)||(id>=3929 && id<4047)) :
                    ((id>=2284 && id<2376)||(id>=3093 && id<3185));
 bool arms=wired && ((id>=2645 && id<2805)||(id>=3637 && id<3797));
 bool ears=wired ? (id>=1501 && id<1504) : (id>=395 && id<433);
 skin_part=id<(wired ? 240 : 361) ? 1. : (neck ? 2. : (hands || arms || ears ? 3. : 0.));
 // Let the shoulders lead the loose arms by a fraction of a stride.
 bool locks=blade_user && (UV2.y < -1.5 || UV2.y>4.5);
 float loose=mod(phase.y+32.-transfer.w*(locks?0.:clamp(UV2.y,0.,1.)),32.);
 VERTEX=mix(pose(id,phase.x,0,32),pose(id,loose,32,32),phase.z);
 VERTEX=mix(VERTEX,pose(id,loose,176,32),gait.x*phase.z);

 vec3 firing=mix(pose(id,phase.x,88,32),pose(id,phase.y,120,32),phase.z);
 firing=mix(firing,pose(id,phase.y,208,32),gait.y*phase.z);
 gear=wired ? 1. : 1.-step(-.5,UV2.y);
 float torso=clamp(UV2.y,0.,1.);
 if(UV2.y>1.5 && UV2.y<4.5) gear=1.;
 if(locks) torso=0.;
 VERTEX=mix(VERTEX,firing,raised);
 if(blade_user){
  float body_turn=(act.x>=272.) ? 1. : smoothstep(.83,1.23,VERTEX.y);
  torso=max(torso,body_turn);
 }
 if(act.z>0.) VERTEX=mix(VERTEX,pose(id,act.y,int(act.x),32),act.z*torso);
 if(bridge.y>0.) VERTEX=mix(VERTEX,pose(id,31.,int(bridge.x),32),bridge.y*torso);
 vec2 joint=VERTEX.yz-vec2(1.33,0.);
 float rot=angle_up*torso;
 VERTEX.yz=vec2(1.33,0.)+mat2(vec2(cos(rot),sin(rot)),vec2(-sin(rot),cos(rot)))*joint;
 VERTEX=mix(VERTEX,pose(id,phase.w,240,32),airborne);
 // Weight passes over the supporting boot. Counter-turn the chest,
 // damping the effect again above the neck to steady the sight line.
 float hips=smoothstep(.15,.83,VERTEX.y);
 float ribs=smoothstep(.84,1.26,VERTEX.y);
 float head=smoothstep(1.38,1.65,VERTEX.y);
 float gait_scale=1.-(blade_user && act.x>=272. ? act.z : 0.);
 float twist=gait_scale*transfer.x*mix(-.48*hips,1.,ribs)*(1.-.84*head);
 VERTEX.xz=mat2(vec2(cos(twist),-sin(twist)),vec2(sin(twist),cos(twist)))*VERTEX.xz;
 VERTEX.xy+=gait_scale*hips*vec2(transfer.y*(1.-1.35*ribs),transfer.z);
 if(locks){
  float length_mask=clamp(UV2.y<0.?-UV2.y-2.:UV2.y-5.,0.,1.);
  float tip=length_mask*length_mask;
  float wave=breeze.z-3.1*length_mask+VERTEX.x*6.;
  float stream=breeze.x;
  VERTEX.x+=tip*(breeze.y+(.018+.048*stream)*sin(wave)+.038*sin(wave*.5));
  VERTEX.z-=tip*(.43*stream+.043*stream*sin(2.*wave)+.11*airborne);
  VERTEX.y+=tip*(.215*stream*stream+.06*stream*cos(wave)+breeze.w);
 }
 level=VERTEX.y;
 float support=smoothstep(.12,.77,level);
 vec2 hip=VERTEX.yz-vec2(.79,0.);
 float cs=cos(settle.x);
 float sn=sin(settle.x);
 VERTEX.yz+=support*(mat2(vec2(cs,sn),vec2(-sn,cs))*hip-hip-vec2(settle.y,0.));
}
void fragment(){
 vec3 texel=texture(atlas,UV).rgb;
 vec3 c=wired ? texel*COLOR.rgb : mix(texel*pow(COLOR.rgb,vec3(0.52)),COLOR.rgb,gear);
 vec3 n=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
 if(UV.x<0.) c=COLOR.rgb;
 if(skin_part>.5){
  // One diffuse response across all exposed skin, including the forehead.
  // Limit facet contrast so individual low-poly triangles don't stand out.
  float light=.968+.032*abs(n.z)+.019*n.y;
  vec3 skin=vec3(.756,.613,.542)*light;
  if(skin_part<1.5){
   vec2 paint=wired ? UV*2. : UV+vec2(3.,0.);
   float side=abs(paint.x-.5);
   float contour=.047*smoothstep(.24,.43,side)+.026*smoothstep(.74,.94,paint.y);
   vec2 cheek=(vec2(side,paint.y)-vec2(.215,.595))*vec2(10.,16.);
   skin=skin*(1.-contour)+vec3(.021,-.009,-.005)*exp(-dot(cheek,cheek));
   vec4 ink=texture(face_open,paint);
   vec4 lid=texture(face_closed,paint);
   c=mix(mix(skin,ink.rgb*.86,ink.a),mix(skin,lid.rgb*.86,lid.a),blink);
  }else{
   // Only the narrow contact below the jaw receives an occlusion shadow.
   float jaw=skin_part<2.5 ? smoothstep(1.37,1.435,level) : 0.;
   c=skin*(1.-.045*jaw);
  }
 }else{
  float rim=pow(1.-abs(n.z),2.)*smoothstep(.15,1.51,level);
  float lit=clamp(.83+.12*n.y-.065*n.x+.095*abs(n.z),.59,1.07);
  bool new_hair=UV.x<-.9 || fringe>.5;
  c*=lit;
  c+=rim*mix(vec3(.05,.088,.14),vec3(.14,.071,.036),.5+.5*n.x);
  c+=vec3(.019,.032,.051)*smoothstep(1.37,1.77,level);
  if(new_hair){
   // Highlights follow the rest pose so they stay on the same locks in motion.
   vec3 tint=blade_user ? vec3(.32,.44,.74) : (wired ? vec3(.58,.27,.39) : vec3(.86,.43,.235));
   float strand=rest_pos.x*325.+rest_pos.z*154.+rest_pos.y*37.;
   float streak=.72+.18*cos(strand)+.10*sin(strand*2.7);
   float band=rest_pos.y-(wired ? 1.60 : 1.607)+.32*abs(rest_pos.x)-.009*n.x;
   float gloss=1.-smoothstep(.007,.027,abs(band));
   float thread=1.-smoothstep(.001,.004,abs(band-.013));
   c+=tint*streak*(.074+.092*showcase)*(gloss+.49*thread);
   c+=vec3(.025,.034,.052)*smoothstep(1.47,1.66,rest_pos.y);
   c+=vec3(.13,.21,.29)*showcase*rim*(.7-.28*n.x);
  }else if(showcase>0.){
   c+=showcase*rim*mix(vec3(.085,.14,.21),vec3(.19,.084,.032),.5+.5*n.x);
  }
 }
 ALBEDO=mix(c*vec3(.97,.98,1.),vec3(1.,.38,.29),flash);
 if(tape_tint.r>0.0){
  float band=fract((FRAGCOORD.y+TIME*27.)*.2);
  if(band<.37){discard;}
  ALBEDO=tape_tint*(.55+dot(c,vec3(.34))+.32*band);
 }
}"""
	mat.set_shader_parameter("face_open",expression(false))
	mat.set_shader_parameter("face_closed",expression(true))
	blink_interval=4.47 if rogue else 3.63
	mat.set_shader_parameter("wired",mage)
	mat.set_shader_parameter("blade_user",rogue)
	var tex=Image.new()
	tex.load_png_from_buffer(FileAccess.get_file_as_bytes("res://akamaAtlas.bin" if rogue else "res://lainAtlas.bin" if mage and FileAccess.file_exists("res://akamaAtlas.bin" if rogue else "res://lainAtlas.bin") else "res://atlas.bin"))
	mat.set_shader_parameter("atlas",ImageTexture.create_from_image(tex))
	mat.set_shader_parameter("frames",ImageTexture.create_from_image(Image.create_from_data(width,height,false,Image.FORMAT_RGBF,buf)))
	material_override=mat

func sample_hand(first,t):
	var i=int(t)%32
	return grips[first+i].lerp(grips[first+(i+1)%32],fposmod(t,1.))

# Local and replicated actors share the same damped response.
var last_speed=0.
var bend=0.
var spring=0.
var compression=0.
var last_air=0.
func follow_through(dt,speed,air):
	if dt<=0.:return
	var accel=clampf((speed-last_speed)/dt,-18.,15.)
	last_speed=speed
	if last_air>.34 and air<=.001:compression=1.
	last_air=air
	var desired=(accel*.005+compression*.161+sprint*(.038 if mage else .059))*(1.-weight)
	var remaining=minf(dt,.1)
	while remaining>.00001:
		var step=minf(remaining,.008)
		spring+=((desired-bend)*252.-spring*24.)*step
		bend+=spring*step
		remaining-=step
	compression=maxf(0.,compression-dt*3.55)
	var dip=.071*sin(PI*compression)*compression
	mat.set_shader_parameter("settle",Vector2(bend,dip))

var elevation=0.
var transfer=Vector4.ZERO
var bridge=Vector2.ZERO
var wind=0.
var sweep=0.
var hair_phase=0.
var facing=null
func flow(dt,speed):
	if dt<=0.:return
	var angle=get_parent().rotation.y+rotation.y
	if facing==null:facing=angle
	var rate=wrapf(angle-facing,-PI,PI)/dt
	facing=angle
	var drive=smoothstep(.15,5.1,speed)
	wind=lerpf(wind,drive,1.-exp(-dt*(6.8 if drive>wind else 4.7)))
	sweep=lerpf(sweep,clampf(rate*.051,-.32,.32),1.-exp(-dt*7.))
	hair_phase=fposmod(hair_phase+dt*(2.37+wind*7.),TAU*2.)
	mat.set_shader_parameter("breeze",Vector4(wind,sweep,hair_phase,compression*.108))
func palm(aim):
	var loose=fposmod(clock-transfer.w,32.)
	var free=sample_hand(0,idle).lerp(sample_hand(32,loose),blend).lerp(sample_hand(176,loose),sprint*blend)
	var firing=sample_hand(88,idle).lerp(sample_hand(120,clock),blend).lerp(sample_hand(208,clock),side*blend)
	var shoulder=Vector3(0,1.33,0)
	var palm_pos=free.lerp(firing,aim).lerp(sample_hand(action_start,action_time),action_weight)
	if bridge.y>0.:palm_pos=palm_pos.lerp(sample_hand(int(bridge.x),31.),bridge.y)
	var grip=(shoulder+(palm_pos-shoulder).rotated(Vector3.RIGHT,elevation)).lerp(sample_hand(240,jump),weight)
	var hips=smoothstep(.15,.83,grip.y)
	var ribs=smoothstep(.84,1.26,grip.y)
	var head=smoothstep(1.38,1.65,grip.y)
	var gait_scale=1.-action_weight if rogue and action_start>=272 else 1.
	grip=grip.rotated(Vector3.UP,gait_scale*transfer.x*lerpf(-.48*hips,1.,ribs)*(1.-.84*head))
	grip+=gait_scale*hips*Vector3(transfer.y*(1.-1.35*ribs),transfer.z,0.)
	var hip=Vector3.UP*.79
	var offset=(grip-hip).rotated(Vector3.RIGHT,bend)+hip-Vector3.UP*(.071*sin(PI*compression)*compression)
	return grip.lerp(offset,smoothstep(.12,.77,grip.y))

func move_speed(run,aiming):
	if rogue:return 5.26 if run else (1.57 if aiming else 1.94)
	if mage:return 4.46 if run else (.93 if aiming else 1.04)
	return 4.68 if run else (1.45 if aiming else 1.68)

func animate(dt,speed,progress,flash,strafe=0.,backwards=false):
	# The support phase covers 1/16 stride per two samples. Drive it with
	# actual displacement and blend into a separate flight/recovery cycle.
	var walk_stride=.927 if mage else 1.32
	var run_stride=2.35 if mage else 2.73
	var run_mix=smoothstep(1.25 if mage else 1.78,4.14 if mage else 4.38,speed)
	sprint=lerpf(sprint,run_mix,1.-exp(-dt*20.))
	side=lerpf(side,absf(strafe),1.-exp(-dt*19.))
	var stride=lerpf(lerpf(walk_stride,run_stride,sprint),.72 if mage else .8,side)
	var rate=minf(68.,32.*speed/stride)
	var toward=-1. if backwards or strafe<-.5 else 1.
	# Follow actual distance on acceleration, brake before the support foot slides.
	cadence=lerpf(cadence,toward*rate,1.-exp(-dt*(46. if speed>last_speed else 62.)))
	clock=fposmod(clock+dt*cadence,32.)
	mat.set_shader_parameter("gait",Vector2(sprint,side))
	blend=lerpf(blend,smoothstep(.035,.72 if mage else 1.04,speed),1.-exp(-dt*(22. if speed>last_speed else 13.)))
	idle=fposmod(idle+dt*4.,32.)
	if mage:blink_interval=5.13
	if blink_interval>0.:
		blink_time=fposmod(blink_time+dt,blink_interval)
		mat.set_shader_parameter("blink",smoothstep(.0,.049,blink_time-blink_interval+.15)*(1.-smoothstep(.09,.15,blink_time-blink_interval+.15)))
	jump=clampf(progress*31.,0.,31.)
	weight=smoothstep(.0,.11,progress)*(1.-smoothstep(.85,1.,progress))
	follow_through(dt,speed,progress)
	if rogue:flow(dt,speed)
	var wave=clock*TAU/32.
	var load=blend*(1.-weight)*(1.-side*.8)
	var torque=lerpf(.044 if mage else .061,.09,sprint)*cos(wave-.32)
	var shift=lerpf(.012 if mage else .009,.015,sprint)*sin(wave+.39*sprint)
	var contact=lerpf(.004 if mage else .006,.012,sprint)*sin(2.*wave-.94)
	var lag=lerpf(1.26 if mage else .88,.63,sprint)*clampf(cadence/24.,-1.,1.)
	transfer=Vector4(torque,shift,-contact,lag)*load
	mat.set_shader_parameter("transfer",transfer)
	mat.set_shader_parameter("airborne",weight)
	mat.set_shader_parameter("phase",Vector4(idle,clock,blend,jump))
	mat.set_shader_parameter("flash",flash)
