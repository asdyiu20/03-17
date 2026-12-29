extends Node3D
var g
var stars=[]
var delay=0.
var plane
var flight=0.
var props=[]
var parcels=[]
var claimed={}
var last=-1

func setup(game):
	g=game
	for z in [-51.,29.]:
		for i in [0,2,4]:
			var p=Vector3(-81.+5.96*i,0,z-signf(z)*1.83)
			var n=Node3D.new()
			add_child(n)
			n.position=p
			g.block(n,Vector3.UP*1.16,Vector3(.66,.62,.22),Color("26343d"))
			g.block(n,Vector3.UP*1.16,Vector3(.48,.44,.25),Color("d59337"))
			g.block(n,Vector3.UP*1.16,Vector3(.31,.09,.28),Color("f4ebcf"))
			g.block(n,Vector3.UP*1.16,Vector3(.09,.31,.28),Color("f4ebcf"))
			parcels.append(n)

func reset():
	for s in stars:s.node.queue_free()
	stars.clear()
	delay=0.
	if is_instance_valid(plane):plane.queue_free()
	plane=null
	last=-1

func near_box():
	if g.boss or g.linked:return -1
	for i in parcels.size():
		if not claimed.has(i) and parcels[i].position.distance_to(g.hero.position)<2.05:return i
	return -1

func loot():
	var i=near_box()
	if i<0:return false
	claimed[i]=true
	parcels[i].hide()
	g.souls+=24
	g.kits+=1
	g.soundbank.sound("click",-8,.85)
	g.notify("Портовый резерв   /   +1 аптечка   •   +24 души")
	return true

func throw_stars():
	if delay>0. or g.film.held or g.blade.blocking or g.linked:return
	var eye=g.cam.position
	var dir=-g.cam.global_basis.z
	var target=g.trace_round(eye,eye+dir*22.)[0]
	var origin=g.hero.position+Vector3.UP*1.29
	var palm=g.city.bullet_limit(origin,origin+g.cam.global_basis.x*.24+dir*.24)
	if (target-palm).dot(dir)<.01:return
	delay=2.4
	g.soundbank.sound("click",-9,1.48)
	for k in [-1,0,1]:
		var n=Node3D.new()
		add_child(n)
		n.position=palm
		for j in 4:
			var edge=g.block(n,Vector3(.029,0,.076).rotated(Vector3.UP,j*PI/2.),Vector3(.056,.022,.16),Color("dae1dc"))
			edge.rotation.y=j*PI/2.-.31
		g.block(n,Vector3.ZERO,Vector3(.09,.033,.09),Color("9e2924"))
		stars.append({"node":n,"dir":palm.direction_to(target).rotated(Vector3.UP,k*.105),"left":17.})

func tick(dt):
	var index=near_box()
	if index>=0 and last!=index:g.notify("E   /   Вскрыть портовый резерв")
	last=index
	delay=maxf(0.,delay-dt)
	for i in range(stars.size()-1,-1,-1):
		var s=stars[i]
		var n=s.node
		var distance=minf(s.left,dt*26.)
		var dest=n.position+s.dir*distance
		var hit=g.trace_round(n.position,dest)
		n.position=hit[0]
		n.rotation.y+=dt*33.
		s.left-=distance
		if hit[1]!=null:
			g.hurt(hit[1],g.damage*(1.15 if hit[2] else .72),false,s.dir,hit[0],false,5)
			g.hit_time=.12
		if hit[1]!=null or s.left<=0. or n.position.distance_to(dest)>.001:
			n.queue_free()
			stars.remove_at(i)
	if is_instance_valid(plane):
		flight+=dt
		for prop in props:prop.rotation.z+=dt*31.
		plane.position+=plane.basis.z*dt*14.
		plane.position.y+=dt*flight*.22
		if flight>6.5:
			plane.queue_free()
			plane=null

func flyover():
	flight=0.
	props.clear()
	plane=Node3D.new()
	add_child(plane)
	var front=Vector3.FORWARD.rotated(Vector3.UP,g.yaw)
	plane.position=g.hero.position+front*22.-g.cam.global_basis.x*30.+Vector3.UP*8.6
	plane.rotation.y=g.yaw+PI/2.
	var metal=Color("657276")
	var trim=Color("c85830")
	var hull=MeshInstance3D.new()
	hull.mesh=SphereMesh.new()
	hull.mesh.radial_segments=10
	hull.mesh.rings=8
	hull.material_override=g.city.mat(metal)
	plane.add_child(hull)
	hull.rotation.x=PI/2.
	hull.scale=Vector3(1.54,4.52,1.7)
	for j in 6:
		for side in [-1,1]:
			g.block(plane,Vector3(side*.72,.16,1.65-j*.57),Vector3(.09,.24,.31),Color("202834"))
	g.block(plane,Vector3(0,.15,3.54),Vector3(.94,.77,.71),Color("263038"))
	g.block(plane,Vector3(0,.32,.49),Vector3(10.6,.19,1.45),metal)
	g.block(plane,Vector3(0,.6,-3.),Vector3(4.,.14,.86),metal)
	g.block(plane,Vector3(0,1.,-2.87),Vector3(.16,1.61,.91),trim)
	for side in [-1,1]:
		props.append(g.block(plane,Vector3(side*2.08,.14,2.04),Vector3(.12,2.7,.06),Color("21252b")))
		g.block(plane,Vector3(side*4.98,.32,.49),Vector3(.66,.21,1.49),trim)
		g.block(plane,Vector3(side*2.08,.14,.95),Vector3(.69,.7,1.81),Color("364248"))
		g.block(plane,Vector3(side*2.08,.14,1.9),Vector3(.46,.48,.12),Color(3.,2.6,1.5))
