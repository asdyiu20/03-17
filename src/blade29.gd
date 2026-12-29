extends Node3D
var g
var preview=false
var demo_cut=0
const PARRY_TIME=.18
const PARRY_LOCK=.52
const RIPOSTE_TIME=1.15
var from_guard=false
var tap=false
var guard_was_down=false
var parry_left=0.
var parry_lock=0.
var counter_left=0.
var counter_hit=false
var flash_left=0.
var sparks=MeshInstance3D.new()

func build_sparks():
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 19:
		var a=2.4*i
		var d=Vector3(cos(a),sin(a),.4*sin(4.*a))
		var side=Vector3(-sin(a),cos(a),0.)*(.009+.004*(i%3))
		st.set_color(Color("ffa23e") if i%3==0 else Color("fff3b4"))
		for p in [d*.058,d*.14+side,d*(.245+.087*(i%4)),d*.058,d*(.245+.087*(i%4)),d*.14-side]:
			st.add_vertex(p)
	sparks.mesh=st.commit()
	sparks.material_override=steel
	sparks.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sparks)
	sparks.top_level=true
	sparks.hide()

func deflect(attacker):
	if attacker==null or parry_left<=0. or not blocking:return false
	parry_left=0.
	counter_left=RIPOSTE_TIME
	flash_left=.24
	g.energy=minf(g.endurance(),g.energy+15.)
	g.hit_vector=Vector3.ZERO
	g.grace=maxf(g.grace,.18)
	if not g.trials.dangerous(attacker):
		attacker.wind=0.
		attacker.warn.hide()
		attacker.stun=maxf(attacker.stun,1.05)
		attacker.mob.recoil(g.hero.basis.z,1.27)
	sparks.global_transform=Transform3D(g.hero.global_basis,g.hero.global_position+Vector3.UP*1.35+g.hero.basis.z*.56)
	sparks.show()
	g.soundbank.sound("click",-5,1.27)
	g.soundbank.sound("fork",-9,1.52)
	return true

func timing(dt,guard):
	parry_left=maxf(0.,parry_left-dt)
	parry_lock=maxf(0.,parry_lock-dt)
	counter_left=maxf(0.,counter_left-dt)
	flash_left=maxf(0.,flash_left-dt)
	if flash_left>0.:
		var t=1.-flash_left/.24
		sparks.scale=Vector3.ONE*(.36+1.12*sqrt(t))*(1.-smoothstep(.59,1.,t))
	else:sparks.hide()
	if duration>0 or g.jump_left>0 or g.energy<12:parry_left=0.
	elif blocking and guard and not guard_was_down and parry_lock<=0.:
		parry_left=PARRY_TIME
		parry_lock=PARRY_LOCK
	guard_was_down=guard
	blocking=blocking or parry_left>0.

var carry=0.
var guard_blend=0.
var queued=0.
var contact=0.
var link=false
var previous=0
var heading=Vector3.BACK
var prior=Vector3.BACK
func footwork():
	if duration<=0 or wide or preview or contact>0:return Vector3.ZERO
	var u=clock/duration
	var speed=[1.43,1.12,1.94][cut]*sin(PI*clampf((u-.1)/.4,0.,1.))
	for enemy in g.enemies:
		var v=enemy.node.position-g.hero.position
		if v.length()<1.25 and v.dot(g.hero.basis.z)>.0:return Vector3.ZERO
	return g.hero.basis.z*speed
var clock=0.
var duration=0.
var cut=0
var next=0
var window=0.
var wide=false
var blocking=false
var trail=ImmediateMesh.new()
var ribbon=MeshInstance3D.new()
var history=[]
var steel=StandardMaterial3D.new()
func _init():
	steel.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	steel.cull_mode=BaseMaterial3D.CULL_DISABLED
	steel.vertex_color_use_as_albedo=true
	build_sparks()
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(steel)
	for i in 12:
		var rings=[]
		for j in [i,i+1]:
			var t=j/12.
			var p=Vector3(0,.086*t*t,.145+t*.99)
			var w=.031*(1.-t*.32)*(0. if j==12 else 1.)
			rings.append([p+Vector3.UP*w,p+Vector3(.007,-w*.38,0),p-Vector3.UP*w,p+Vector3(-.007,-w*.38,0)])
		for k in 4:
			for m in [0,1,2,0,2,3]:
				st.set_color(Color(["8693ac","fcf5e2","d5eafa","58617a"][k]))
				st.add_vertex(rings[int(m==1 or m==2)][(k+int(m>=2))%4])
	var edge=MeshInstance3D.new()
	edge.mesh=st.commit()
	add_child(edge)
	piece(.025,.35,-.056,"280f19")
	for i in 11:piece(.029,.016,-.207+i*.03,"ae2531",.29 if i%2 else -.29)
	piece(.032,.026,-.234,"af8056")
	piece(.097,.024,.115,"92202b")
	piece(.081,.008,.13,"451622")
	piece(.038,.03,.146,"d2a463")
	for i in 8:
		var a=i*TAU/8.
		var stud=piece(.009,.013,.136,"cc9857")
		stud.position+=Vector3(cos(a),sin(a),0)*.063
	ribbon.mesh=trail
	add_child(ribbon)
	ribbon.top_level=true
	var tint=steel.duplicate()
	tint.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	ribbon.material_override=tint

func piece(radius,h,z,col,tilt=0.):
	var obj=MeshInstance3D.new()
	var mesh=CylinderMesh.new()
	mesh.radial_segments=8
	mesh.rings=1
	mesh.top_radius=radius
	mesh.bottom_radius=radius
	mesh.height=h
	obj.mesh=mesh
	obj.position.z=z
	obj.rotation.x=PI*.5+tilt
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color(col)
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	obj.material_override=mat
	add_child(obj)
	return obj

func reset():
	guard_was_down=false
	tap=false
	from_guard=false
	parry_left=0.
	parry_lock=0.
	counter_left=0.
	counter_hit=false
	flash_left=0.
	sparks.hide()
	preview=false
	contact=0.
	link=false
	guard_blend=0.
	queued=0.
	carry=0.
	g.model.rotation.y=0.
	clock=0.
	duration=0.
	next=0
	window=0.
	blocking=false
	history.clear()
	trail.clear_surfaces()

func demo():
	if duration>0:return
	preview=true
	from_guard=false
	clock=0.
	cut=demo_cut
	demo_cut=(demo_cut+1)%3
	wide=false
	duration=[.41,.4,.6][cut]

func strike(which,area=false):
	if duration>0 or g.jump_left>0 or g.hp<=0:return false
	var cost=21 if area else [9,10,15][which]
	if g.energy<cost:return false
	counter_hit=counter_left>0. and not area
	if counter_hit:counter_left=0.
	parry_left=0.
	g.energy-=cost
	from_guard=blocking or guard_blend>.65 or flash_left>0.
	link=not from_guard and window>.46 and not wide and not area and which==next and which!=0
	previous=cut
	prior=heading
	cut=which
	wide=area
	clock=0.
	blocking=false
	duration=(.62 if wide else [.41,.4,.6][which])*(.72 if g.boost>0 else 1.)
	next=0 if area else (cut+1)%3
	window=duration+.55
	g.hero.rotation.y=PI+g.yaw
	g.raised=duration+.07
	return true

func shadow_step():
	if g.emp<=0 and g.hp>0:
		g.emp=9.
		g.grace=maxf(g.grace,.85)
		g.energy=minf(g.endurance(),g.energy+30.)
		g.soundbank.sound("click",-9,.77)
		g.notify("ТЕНЬ   /   +30 выносливости")

func skill(code):
	match code:
		KEY_Z:
			if g.turret<=0 and strike(0,true):g.turret=6.
		KEY_C:
			if g.surge<=0:
				g.surge=18.
				g.boost=6. if g.stories.owns(2) else 5.
				g.soundbank.sound("break",-10,1.35)
				g.notify("АЗАРТ   /   Быстрые удары")
		_:return false
	return true

func damage(which,area):
	return g.damage*(2.5*(1.+g.ranks[4]*.12) if area else [1.32,1.52,2.35+.32*g.ranks[3]][which])

func impact():
	var forward=g.hero.basis.z
	for e in g.enemies.duplicate():
		var v=e.node.position-g.hero.position
		if absf(v.y)>1.25:continue
		v.y=0.
		if v.length()>(2.65 if wide else 2.12)+(.68 if g.trials.dangerous(e) else 0.):continue
		if not wide and v.normalized().dot(forward)<(.57 if cut==2 else .21):continue
		if not g.city.clear(g.hero.position,e.node.position):continue
		if (wide or cut==2) and not g.trials.dangerous(e):
			e.stun=maxf(e.stun,.46)
			e.wind=0.
			e.warn.hide()
		g.hurt(e,damage(cut,wide)*(1.65 if counter_hit else 1.),false,v.normalized(),e.node.position+Vector3.UP*1.05,false,4 if counter_hit else (3 if wide else cut))
		g.hit_time=.135
		contact=.038 if cut<2 else .061

func tick(dt,attack,heavy,guard):
	guard=guard or tap
	tap=false
	if guard and not attack and not heavy:
		queued=0.
		if duration>0 and clock>=duration*.82:
			duration=0.
			contact=0.
			link=false
	window=maxf(0.,window-dt)
	if window<=0:next=0
	queued=maxf(0.,queued-dt)
	if attack and duration>0 and duration-clock<.14:queued=.165
	if duration<=0 and (attack or heavy or queued>0) and not (guard and not guard_was_down):
		if strike(2 if heavy else next):queued=0.
	blocking=guard and duration<=0 and g.energy>=12 and g.jump_left<=0
	timing(dt,guard)
	if duration<=0:return
	var old=clock
	if contact>0:
		var delay=minf(dt,contact)
		contact-=delay
		dt-=delay
		g.raised+=delay
	clock+=dt
	if old<duration*.26 and clock>=duration*.26:g.soundbank.sound("bash",-9,1.36+cut*.06)
	if not preview and old<duration*.45 and clock>=duration*.45 and g.hp>0:impact()
	if clock>=duration:
		duration=0.
		preview=false

func pose(dt):
	var body=g.model
	var u=clock/duration if duration>0 else 1.
	var t=smoothstep(.235,.68,u)
	var weight=smoothstep(0.,.19,u)*(1.-smoothstep(.67,1.,u))
	var spin=smoothstep(.15,.79,u)
	var chaining=duration>0 and not wide and cut<2 and queued>0.
	if chaining and u>.66:weight=1.
	if (link or from_guard) and duration>0 and u<.18:weight=1.
	body.rotation.y=(spin*TAU if wide and duration>0 else 0.)
	var defending=duration<=0 and (blocking or flash_left>0.)
	guard_blend=move_toward(guard_blend,float(defending),dt*12.)
	if defending and flash_left>0.:
		body.action_start=88
		body.action_weight=1.
		guard_blend=1.
	if (link or from_guard) and duration>0 and body.action_start!=272+32*cut:
		body.action_start=272+32*cut
	var lift=1.-flash_left/.24 if flash_left>0. else 0.
	body.combat_pose(dt,272+32*cut if duration>0 else (88 if defending else body.action_start),u if duration>0 else (lift if defending else body.action_time/31.),weight if duration>0 else guard_blend)
	var bridge=(1.-smoothstep(0.,.21,u)) if (link or from_guard) and duration>0 else 0.
	body.bridge=Vector2(88 if from_guard else 272+32*previous,bridge)
	body.mat.set_shader_parameter("bridge",body.bridge)
	position=body.palm(0.)
	var a=(t-.5)*2.94*(1 if cut==0 else -1)
	if wide and duration>0:a=-1.24+.32*t
	var dir=Vector3(sin(a),(.5-t)*(.26 if wide else (-.81 if cut==1 else .95)),cos(a))
	if cut==2:dir=Vector3(.1,0.,1.).rotated(Vector3.RIGHT,lerpf(-1.32,.78,t))
	var run=body.sprint*body.blend
	var travel=maxf(body.blend,body.weight)
	carry=lerpf(carry,travel,1.-exp(-dt*12.)) if dt>0 else travel
	var wave=body.clock*TAU/32.-.58
	var yaw=lerpf(-.56,-2.62-.32*run,carry)+.062*sin(wave)*travel
	var pitch=-.48+.37*run+.074*travel*cos(wave)+.11*body.weight
	var rest=Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))
	var target=dir.normalized() if duration>0 else Vector3(-.758,.86,.21).normalized()
	if defending and flash_left>0.:
		target=target.rotated(Vector3.BACK,-.94*pow(sin(PI*lift),2.))
	var facing=rest.slerp(target,body.action_weight)
	if duration<=0 and not blocking and guard_blend==0.:
		facing=heading if queued>0. and cut<2 and g.energy>=([9,10,15][next]) else rest
	heading=facing.slerp(prior,bridge)
	basis=Basis.looking_at(heading,Vector3.UP,true)
	if defending and flash_left>.1:sparks.global_position=to_global(Vector3(0,.012,.43))
	trail.clear_surfaces()
	if duration<=0 or u<.22 or u>.75:
		history.clear()
		return
	history.append([to_global(Vector3(0,0,.42)),to_global(Vector3(0,.084,1.13)),clock])
	while history.size()>1 and clock-history[0][2]>.084:history.pop_front()
	if history.size()<2:return
	trail.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for p in history:
		trail.surface_set_color(Color(1,.03,.06,0.))
		trail.surface_add_vertex(p[0])
		trail.surface_set_color(Color(1,.74 if counter_hit else .15,.21 if counter_hit else .11,.42*maxf(0.,1.-(clock-p[2])/.084)))
		trail.surface_add_vertex(p[1])
	trail.surface_end()
