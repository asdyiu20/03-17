extends RefCounted
# Broad phase shared by line tests, camera sweeps and the walking controller.
const CELL=6.
const SKIN=.006
var owner_city
var bins={}
var walls=[]
var bounds=[]
var seen=PackedInt32Array()
var sequence=0
var result=PackedInt32Array()

func setup(city):
	owner_city=city
	bins.clear();bounds.clear()
	walls=city.walls
	seen.resize(walls.size())
	for i in walls.size():
		var w=walls[i]
		var projectile=w
		if city.height_map.has(i):projectile.size.y=city.height_map[i]+1.
		bounds.append(projectile)
		for x in range(floori(w.position.x/CELL),floori(w.end.x/CELL)+1):
			for z in range(floori(w.position.z/CELL),floori(w.end.z/CELL)+1):
				var key=Vector2i(x,z)
				if not bins.has(key):bins[key]=[]
				bins[key].append(i)

func near(a:Vector3,b:Vector3,r:float):
	if walls.size()!=bounds.size():setup(owner_city)
	var x0=floori((minf(a.x,b.x)-r)/CELL)
	var x1=floori((maxf(a.x,b.x)+r)/CELL)
	var z0=floori((minf(a.z,b.z)-r)/CELL)
	var z1=floori((maxf(a.z,b.z)+r)/CELL)
	if x0==x1 and z0==z1:return bins.get(Vector2i(x0,z0),[])
	sequence+=1
	result.clear()
	for x in range(x0,x1+1):
		for z in range(z0,z1+1):
			for i in bins.get(Vector2i(x,z),[]):
				if seen[i]==sequence:continue
				seen[i]=sequence
				result.append(i)
	return result

func cast(a:Vector3,b:Vector3,r:float,shot=false):
	var reach=a.distance_to(b)
	if reach<.00001:return b
	var stop=b
	var pool=bounds if shot else walls
	for i in near(a,b,r):
		var box:AABB=pool[i]
		if r>0.:box=box.grow(r)
		var at=box.intersects_segment(a,stop)
		if at!=null:stop=at
	if r<=0. or stop==b:return stop
	return stop.move_toward(a,SKIN)

func clear(a:Vector3,b:Vector3):
	for i in near(a,b,0.):
		if walls[i].intersects_segment(a,b)!=null:return false
	return true

func free_at(p:Vector3,r=.23):
	for i in near(p,p,r):
		if walls[i].grow(r).has_point(p):return false
	return true

# Project out of the union, not one wall at a time (which oscillates at seams).
func recover(p:Vector3,r=.23):
	if free_at(p,r):return p
	var best=p
	var distance=INF
	var options=[]
	for i in near(p,p,r+1.6):
		var box=walls[i].grow(r+SKIN)
		if p.y<box.position.y or p.y>=box.end.y:continue
		var nearest=p.clamp(box.position,box.end)
		if nearest.distance_squared_to(p)>2.57:continue
		for x in [box.position.x,box.end.x]:
			options.append(Vector3(x,p.y,p.z))
			for z in [box.position.z,box.end.z]:options.append(Vector3(x,p.y,z))
		for z in [box.position.z,box.end.z]:options.append(Vector3(p.x,p.y,z))
	for q in options:
		var d=p.distance_squared_to(q)
		if d<distance and free_at(q,r):
			best=q;distance=d
	# A concave corner formed by two different boxes may have no free axial exit.
	if distance>.25:
		for ring in [.04,.08,.16,.28,.44,.67,1.,1.45,2.,3.,4.]:
			if ring*ring>distance:break
			for i in 16:
				var q=p+Vector3(cos(i*PI/8.),0.,sin(i*PI/8.))*ring
				if free_at(q,r):return q
	return best

func slide(p:Vector3,delta:Vector3,r=.23):
	var start=recover(p,r)
	var mid=cast(start,start+Vector3(delta.x,0,0),r)
	return cast(mid,mid+Vector3(0,0,delta.z),r)
