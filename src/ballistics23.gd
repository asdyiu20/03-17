extends Node3D
# Cosmetic fragments only. Damage, cover and alarm state are authoritative.
var g
var rng=RandomNumberGenerator.new()
var moving=[]
var pool=[]
var brass=Color("dfb477")
var grit=Color("a09687")
var spark=Color("ffc75a")
var flash=Color("fff2be")
var plume=[]
var free_cards=[]
var card=QuadMesh.new()
var muzzle_shader=Shader.new()
var smoke_shader=Shader.new()

func setup(game):
	g=game
	rng.seed=17323
	muzzle_shader.code="""shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never;
uniform float life;
uniform float seed_angle;
void fragment(){
	vec2 p=UV*2.-1.;
	float r=length(p);
	float a=atan(p.y,p.x+.0001)+seed_angle;
	float rays=pow(max(0.,cos(5.*a+.57*sin(3.*a))),8.);
	float lobe=.17+.54*rays+.08*sin(7.*a+life*3.);
	float flame=1.-smoothstep(lobe*.45,lobe+.075,r);
	float core=1.-smoothstep(.015,.23,r);
	float halo=pow(max(0.,1.-r),2.);
	ALBEDO=vec3(1.,.28,.032)*(.68*halo+flame)+vec3(1.,.74,.23)*core;
	ALPHA=(1.-smoothstep(.21,1.,life))*(1.-smoothstep(.8,1.,r));
}"""
	smoke_shader.code="""shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_never;
uniform float life;
uniform float seed_angle;
void fragment(){
	vec2 p=UV*2.-1.;
	float a=atan(p.y,p.x+.0001)+seed_angle+life*.86;
	float r=length(p)+.086*sin(a*5.)+.058*sin(a*9.+life*2.);
	float grain=fract(sin(dot(floor(UV*38.),vec2(23.79,11.12)))*317.73);
	ALBEDO=mix(vec3(.94,.49,.21),vec3(.48,.49,.52),smoothstep(.0,.29,life));
	ALPHA=.39*(1.-smoothstep(.04,1.,r))*(1.-life)*(.75+.25*grain);
}"""

func reset():
	for item in plume:
		item.n.hide()
		free_cards.append(item.n)
	plume.clear()
	for part in moving:
		part.n.hide()
		pool.append(part.n)
	moving.clear()

func puff(p,vel,size,seconds,smoke):
	if plume.size()>=30:return
	var n
	if free_cards.is_empty():
		n=MeshInstance3D.new()
		n.mesh=card
		n.material_override=ShaderMaterial.new()
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(n)
	else:n=free_cards.pop_back()
	n.material_override.shader=smoke_shader if smoke else muzzle_shader
	n.material_override.set_shader_parameter("life",0.)
	n.material_override.set_shader_parameter("seed_angle",rng.randf()*TAU)
	n.position=p
	n.basis=g.cam.global_basis.orthonormalized().scaled(Vector3.ONE*size)
	n.show()
	plume.append({n=n,v=vel,s=size,age=0.,duration=seconds,smoke=smoke})

func discharge(p,goal,heavy,auto):
	var dir=p.direction_to(goal)
	var power=1.54 if heavy else (.82 if auto else 1.)
	var base=p+dir*.054
	puff(base,dir*1.35,.61*power,.082 if heavy else .065,false)
	puff(base+dir*.076,dir*2.7,.28*power,.052,false)
	for j in (3 if heavy else 2):
		var drift=Vector3(rng.randf_range(-.24,.24),.32+j*.055,rng.randf_range(-.16,.16))
		puff(base+dir*.06*j,dir*(.36+.5*j)+drift,.083*power,.53-.075*j,true)
	for i in (6 if heavy else 3):
		var spread=Vector3(rng.randf_range(-1.,1.),rng.randf_range(-.51,1.3),rng.randf_range(-.45,.45))
		fragment(base,dir*rng.randf_range(1.7,3.8)+spread,1,rng.randf_range(.047,.105),.03)

func tick_plume(dt):
	for i in range(plume.size()-1,-1,-1):
		var item=plume[i]
		item.age+=dt
		var t=item.age/item.duration
		var n=item.n
		if t>=1.:
			n.hide()
			free_cards.append(n)
			plume.remove_at(i)
			continue
		if item.smoke:item.v=item.v.lerp(Vector3(.11,.38,0),1.-exp(-dt*5.7))
		n.position+=item.v*dt
		var factor=(1.+3.7*t) if item.smoke else (1.+.32*sin(t*PI)-.55*t)
		n.basis=g.cam.global_basis.orthonormalized().scaled(Vector3.ONE*item.s*factor)
		n.material_override.set_shader_parameter("life",t)

func fragment(p,v,kind,ttl,floor_y):
	if moving.size()>=54:return
	var n
	if pool.is_empty():
		n=g.block(self,p,Vector3.ONE,brass)
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	else:n=pool.pop_back()
	n.show()
	n.position=p
	n.rotation=Vector3.ZERO
	n.scale=[Vector3(.017,.017,.041),Vector3(.012,.012,.08),Vector3(.032,.025,.018),Vector3(.035,.035,.022)][kind]
	n.material_override=g.city.mat([brass,spark,grit,flash][kind])
	moving.append({n=n,v=v,t=ttl,kind=kind,floor_y=floor_y,spin=rng.randf_range(8.,16.),rest=false})

func eject(p,goal):
	var dir=p.direction_to(goal)
	var right=dir.cross(Vector3.UP).normalized()
	var at=p-dir*.145+right*.04
	var vel=right*rng.randf_range(1.35,2.27)+Vector3.UP*rng.randf_range(1.12,1.87)-dir*.58
	fragment(at,vel,0,4.2,.032)

func contact(p,goal):
	var toward=goal.direction_to(p)
	var flat=goal.y<.03
	var metal=false
	if not flat:
		for car in g.alarms.cars:
			if car.position.distance_squared_to(goal)>8.:continue
			var q=car.to_local(goal)
			if absf(q.x)<1.17 and absf(q.z)<2.28 and q.y<1.53:
				if q.y>.89:return
				metal=true
				break
	var base=goal+toward*.045
	if flat:base.y=.055
	for i in (7 if metal else 4):
		var dir=Vector3(rng.randf_range(-1.,1.),rng.randf_range(.15,1.35),rng.randf_range(-1.,1.))
		dir+=toward*.77
		var hot=metal or (i==0 and not flat)
		fragment(base,dir*(2.34 if hot else 1.03),1 if hot else (3 if flat else 2),rng.randf_range(.09,.22) if hot else .31,.028)

func tick(dt):
	tick_plume(dt)
	for i in range(moving.size()-1,-1,-1):
		var part=moving[i]
		var n=part.n
		part.t-=dt
		if part.t<=0:
			n.hide()
			pool.append(n)
			moving.remove_at(i)
			continue
		if part.rest:continue
		part.v.y-=12.5*dt
		var next=n.position+part.v*dt
		if part.kind==0:
			if next.y<1.62:
				var roof=g.city.deck(next,.01)
				if roof>0. and n.position.y>=roof:part.floor_y=roof+.023
				else:part.floor_y=.032
		if next.y<=part.floor_y:
			next.y=part.floor_y
			if part.kind!=0:part.t=0.
			elif absf(part.v.y)>.94:
				part.v*=Vector3(.69,-.38,.69)
				part.spin*=.54
			else:
				part.rest=true
				n.rotation.x=0.
		n.position=next
		if part.kind==1:n.look_at(n.position+part.v)
		elif not part.rest:
			n.rotate_x(dt*part.spin)
			n.rotate_y(dt*part.spin*.76)
