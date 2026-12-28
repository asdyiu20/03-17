extends Node3D
# Cosmetic only. Each family shares one mesh and draw call. No physics bodies,
# navigation obstacles, network events or changes to the encounter RNG.
const HEIGHT = [.16, .258, .58]
const RADIUS = [.046, .049, .165]
const TILT = [PI*.5, PI*.5, PI*.5+.23]
const FLOOR = .019
const UP = Vector3.UP
var game
var batches: Array[MultiMesh] = []
var items: Array = []
var awake: Array = []
var last: Array = [null,null]
var rng = RandomNumberGenerator.new()

func _skin(k):
	var rings = [
		[[0.,.039,"939a98"],[.013,.046,"aa3329"],[.046,.046,"f7d8a7"],[.065,.046,"ae281d"],[.13,.046,"b9bdba"],[.15,.039,"ebe0bc"],[.16,.039,"7c898c"]],
		[[0.,.043,"203b37"],[.021,.049,"487567"],[.05,.049,"ddbc72"],[.117,.049,"8f3727"],[.14,.049,"36554c"],[.174,.048,"65887b"],[.205,.02,"395946"],[.24,.02,"c4703e"],[.258,.022,"deaa6e"]],
		[[0.,.231,"191e26"],[.037,.231,"444246"],[.05,.151,"d54a2b"],[.23,.11,"dad8ba"],[.304,.092,"e34822"],[.404,.068,"e8e8d1"],[.467,.054,"df4527"],[.57,.03,"fea060"],[.58,.03,"452b27"]]
	][k]
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in range(-1,rings.size()):
		var low=rings[maxi(0,j)]
		var high=rings[mini(j+1,rings.size()-1)]
		var count=4 if k==2 and j<2 else 8
		for i in count:
			var u=Vector3.RIGHT.rotated(UP,(i+.5)*TAU/count)
			var v=Vector3.RIGHT.rotated(UP,(i+1.5)*TAU/count)
			var a=UP*(low[0]-HEIGHT[k]*.5)
			var b=UP*(high[0]-HEIGHT[k]*.5)
			var r0=low[1] if j>=0 else 0.
			var r1=high[1] if j<rings.size()-1 else 0.
			var col=Color(low[2])*(.75+.22*u.x-.09*u.z)
			col.a=1.
			st.set_color(col)
			for p in [a+u*r0,b+u*r1,b+v*r1,a+u*r0,b+v*r1,a+v*r0]:
				st.add_vertex(p)
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo=true
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	st.set_material(m)
	return st.commit()

func setup(g):
	game=g
	rng.seed=232317
	for k in 3:
		var batch=MultiMesh.new()
		batch.transform_format=MultiMesh.TRANSFORM_3D
		batch.mesh=_skin(k)
		batches.append(batch)
		var view=MultiMeshInstance3D.new()
		view.multimesh=batch
		view.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(view)
	# Badly parked cones, scattered drink containers around station exits.
	var counts=[0,0,0]
	for site in [Vector2(-1.62,1.56),Vector2(3.1,-7.),Vector2(-4.2,-17.),Vector2(2.6,-25.),Vector2(-2.8,-39.),Vector2(3.5,-50.),Vector2(3.4,16.),Vector2(-17.,-11.),Vector2(18.,-43.),Vector2(-35.,-12.),Vector2(35.,-28.),Vector2(-47.,20.),Vector2(-48.,-11.),Vector2(-47.,-43.),Vector2(-64.,-17.),Vector2(-81.,-7.),Vector2(-65.,20.)]:
		var s=signf(site.x)
		for k in [2,0,1,0]:
			var p=Vector3(site.x,FLOOR,site.y)
			if k!=2:
				p+=Vector3(-s*rng.randf_range(.32,1.82),0,rng.randf_range(-.95,.95))
			if not game.city.clear(p-Vector3(.3,0,.3),p+Vector3(.3,0,.3)):continue
			var tilt=TILT[k] if k!=2 and rng.randf()<.56 else 0.
			items.append({k=k,id=counts[k],start=p,tilt=tilt,heading=rng.randf()*TAU})
			counts[k]+=1
	for k in 3:batches[k].instance_count=counts[k]
	reset()

func reset():
	awake.clear()
	last=[null,null]
	for it in items:
		it.p=it.start
		it.angle=it.tilt
		it.yaw=it.heading
		it.v=Vector3.ZERO
		it.age=-1.
		_pose(it)

func _pose(it):
	var k=it.k
	var rot=Basis(UP,it.yaw)*Basis(Vector3.RIGHT,it.angle)
	it.center=it.p+UP*(HEIGHT[k]*.5*cos(it.angle)+RADIUS[k]*sin(it.angle))
	batches[k].set_instance_transform(it.id,Transform3D(rot,it.center))

func _launch(it,dir,force):
	if it.age>=0. and it.age<.35:return
	if it.age<0.:
		if awake.size()>=12:return
		awake.append(it)
	it.age=0.
	var impulse=dir.slide(UP)
	if impulse.length_squared()<.001:impulse=Vector3.FORWARD
	impulse=impulse.normalized().rotated(UP,rng.randf_range(-.38,.38))
	it.yaw=atan2(impulse.x,impulse.z)
	it.v=(impulse+UP*rng.randf_range(.33,.56))*force*(.56 if it.k==2 else 1.)
	it.spin=rng.randf_range(-5.,5.)

func shot(a:Vector3,b:Vector3):
	if a.distance_squared_to(b)<.001:return
	for it in items:
		var p=it.center
		var point=Geometry3D.get_closest_point_to_segment(p,a,b)
		if point.distance_squared_to(p)<(.1+HEIGHT[it.k]*.5)**2:
			_launch(it,b-a,7.)

func _kick(i,pos):
	var prev=last[i]
	last[i]=pos
	if prev==null or pos.y>.43:return
	var d=pos-prev
	if d.length_squared()<.000001 or d.length_squared()>1.:return
	for it in items:
		if pos.distance_squared_to(it.p)<(.35+RADIUS[it.k])**2:
			_launch(it,d,3.8)

func tick(dt):
	if dt<=0.:return
	_kick(0,game.hero.position)
	if game.linked:_kick(1,game.partner.position)
	else:last[1]=null
	if awake.is_empty():return
	var t=minf(dt,.05)
	for i in range(awake.size()-1,-1,-1):
		var it=awake[i]
		it.age+=t
		it.angle=move_toward(it.angle,TILT[it.k],t*(6. if it.k==2 else 10.))
		it.yaw+=it.spin*t
		it.v.y-=12.*t
		var end=it.p+it.v*t
		var hit=game.city.limit(it.p,end,RADIUS[it.k])
		if hit.distance_squared_to(end)>.000001:
			it.v.x*=-.42
			it.v.z*=-.42
			end=hit
		if end.y<=FLOOR:
			end.y=FLOOR
			it.v.y=-it.v.y*.36 if it.v.y<-.85 else 0.
			it.v=it.v.move_toward(Vector3.ZERO,5.*t)
			it.spin=move_toward(it.spin,0.,10.*t)
		it.p=end
		if (it.age>.46 and it.v.length_squared()<.01) or it.age>2.5:
			it.p.y=FLOOR
			it.angle=TILT[it.k]
			it.age=-1.
			awake.remove_at(i)
		_pose(it)
