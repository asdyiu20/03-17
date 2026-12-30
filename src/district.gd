extends Node3D
var mats={}
var batches={}
var cube=BoxMesh.new()
var moon=SphereMesh.new()
var rng=RandomNumberGenerator.new()
var paper=Color("fce2b3")
var cyan=Color("65ebdf")
var red=Color("ff524c")
var steel=Color("49463e")
var dark=Color("191c19")
var font=SystemFont.new()

func mat(c):
	if not mats.has(c):
		var m=StandardMaterial3D.new()
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color=c
		mats[c]=m
	return mats[c]

func box(p,size,c,ry=0.0,rz=0.0):
	if not batches.has(c):batches[c]=[]
	batches[c].append(Transform3D(Basis(Vector3.UP,ry)*Basis(Vector3.BACK,rz)*Basis.from_scale(size),p))

func line(a,b,w,c):
	var delta=b-a
	var u=delta.normalized()
	var v=u.cross(Vector3.RIGHT if abs(u.x)<.8 else Vector3.UP).normalized()
	if not batches.has(c):batches[c]=[]
	batches[c].append(Transform3D(Basis(v*w,u*delta.length(),v.cross(u)*w),(a+b)*.5))

func sign3(t,p,c,s,ang=0.0):
	var l=Label3D.new()
	l.text=t
	l.font=font
	l.font_size=64
	l.pixel_size=s/64
	l.modulate=c
	l.outline_size=0
	l.position=p
	l.rotation.y=ang
	add_child(l)

var rust=Color("824535")
var stone=Color("949285")
var pane=Color("232929")

func shop(s,z,j):
	var x=s*6.96
	var h=2+((j*7+int(s)+4)%4)
	var wall=[stone,Color("968372"),Color("737973"),Color("716459")][j%4]
	box(Vector3(x+s*4,h*1.55,z),Vector3(8,h*3.1,8.85),wall)
	box(Vector3(x-s*.14,2.77,z),Vector3(.4,.23,8.9),steel)
	box(Vector3(x-s*.11,h*3.1,z),Vector3(.42,.36,9),wall)
	for f in range(1,h):
		for q in [-3,-1,1,3]:
			var p=Vector3(x,1.51+3.1*f,z+q)
			box(p,Vector3(.13,1.62,1.64),steel)
			box(p-Vector3(s*.078,0,0),Vector3(.03,1.45,1.48),Color("c69e68") if rng.randf()<.06 else pane)
			box(p-Vector3(s*.11,0,0),Vector3(.05,1.5,.055),steel)
			box(p-Vector3(.17*s,.82,0),Vector3(.39,.09,1.85),stone)
		if j%3==1:
			box(Vector3(x-s*.6,3.1*f,z),Vector3(1.39,.2,8.65),wall)
			box(Vector3(x-s*1.2,3.1*f+.92,z),Vector3(.065,.08,8.6),rust)
			for k in 27:box(Vector3(x-s*1.2,3.1*f+.47,z-4.16+k*.32),Vector3(.04,.94,.04),steel)
	for q in [-2,2]:
		var p=Vector3(x,1.41,z+q)
		box(p,Vector3(.23,2.59,3.65),dark)
		if j%2 or q>0:
			box(p-Vector3(.14*s,0,0),Vector3(.08,2.44,3.42),wall)
			for k in 18:box(p-Vector3(.19*s,1.17-k*.136,0),Vector3(.04,.029,3.44),steel)
		else:
			for k in [-1,0,1]:box(p+Vector3(-.14*s,.21,k*1.11),Vector3(.06,1.6,1.035),pane)
			box(p-Vector3(.34*s,.83,0),Vector3(.75,.78,3.51),steel)
	box(Vector3(x-s*.38,2.91,z),Vector3(1.2,.19,7.99),rust if j%2 else steel,0,.15*s)
	box(Vector3(x-s*.96,2.71,z),Vector3(.06,.32,8),rust if j%2 else steel)
	box(Vector3(x-s*.18,3.2,z+4.16),Vector3(.14,6.4,.15),rust)
	if j%3!=2 and z>8:
		var p=Vector3(x-1.08*s,4.23,z+3.43)
		box(p,Vector3(.91,2.92,.28),steel)
		box(p,Vector3(.79,2.78,.31),rust if j%2 else stone)
		sign3(["小\n川\n薬\n局","喫\n茶\n月","質\n店","旅\n館","本\n屋","内\n科"][j%6],p+Vector3(0,0,.17),paper if j%2 else dark,.45)
	var front=z+4.43
	for f in range(1,h):
		for q in 4:
			var p=Vector3(x+s*(1+q*1.95),1.51+3.1*f,front)
			box(p,Vector3(1.48,1.65,.14),steel)
			box(p+Vector3(0,0,.083),Vector3(1.32,1.51,.047),pane if rng.randf()>.08 else Color("be9c65"))
			box(p+Vector3(0,0,.13),Vector3(.06,1.52,.045),steel)
			box(p+Vector3(0,-.8,.14),Vector3(1.59,.12,.32),stone)
	box(Vector3(x+s*3.9,3,front+.23),Vector3(7.87,.21,.65),steel)
	for q in 3:
		var p=Vector3(x+s*(1.45+q*2.56),1.48,front)
		box(p,Vector3(2.33,2.77,.16),dark)
		box(p+Vector3(0,0,.09),Vector3(2.23,2.61,.12),wall)
		for k in 16:box(p+Vector3(0,.15*k-1.11,.16),Vector3(2.24,.031,.034),steel)
	if z==-14 and false:
		var p=Vector3(x+s*3.86,3.54,front+.32)
		box(p,Vector3(7.76,.94,.18),rust if s>0 else steel)
		sign3("丸 山 自 動 車 整 備" if s>0 else "し ら ゆ り 商 店",p+Vector3(0,0,.11),paper,.51)
		for q in [1.13,3.98,6.83]:
			var lamp=Vector3(x+s*q,4.27,front+.61)
			box(lamp,Vector3(.13,.12,1.24),steel)
			box(lamp+Vector3(0,0,.6),Vector3(.76,.14,.37),dark)
			box(lamp+Vector3(0,-.084,.6),Vector3(.65,.04,.32),paper)
	for q in 6:
		var p=Vector3(x-.26*s,rng.randf_range(.66,1.77),z+3.9-rng.randf()*.65)
		box(p,Vector3(.02,.53,.33),stone if q%2 else Color("996549"))
		for k in 3:box(p-Vector3(s*.016,.06*k,0),Vector3(.018,.021,.25),dark)

func pole(s,z):
	var p=Vector3(s*5.13,0,z)
	box(p+Vector3.UP*4.48,Vector3(.205,8.96,.205),steel)
	box(p+Vector3.UP*.89,Vector3(.23,1.2,.23),Color("ab803f"))
	for i in 4:box(p+Vector3.UP*(.45+i*.28),Vector3(.24,.13,.24),dark)
	box(p+Vector3.UP*8.46,Vector3(2.11,.1,.11),steel)
	box(p+Vector3(.24*s,6.84,0),Vector3(.63,1.12,.52),steel)
	line(p+Vector3.UP*4.53,p+Vector3(-1.35*s,5.25,0),.09,steel)
	box(p+Vector3(-1.35*s,5.25,0),Vector3(.69,.17,.42),dark)
	box(p+Vector3(-1.35*s,5.15,0),Vector3(.62,.07,.37),paper if s<0 else Color("cce3da"))
	for q in [-1,0,1,2]:
		var a=p+Vector3(q*.47,8.65 if q!=2 else 6.14,0)
		box(a,Vector3(.09,.38,.09),steel)
		for k in range(1,11):
			var b=p+Vector3(q*.47,(8.65 if q!=2 else 6.14)-(.53+q*.17)*sin(PI*k/10),-1.3*k)
			line(a,b,.036,dark)
			a=b

var walls:Array[AABB]=[]
var interiors=[]
var camera_props:Array[AABB]=[]
var shrine_banners:Array[AABB]=[]
func shrine_camera(a,b):
	for banner in shrine_banners:
		var at=banner.intersects_segment(a,b)
		if at!=null:b=at.move_toward(a,.09)
	return b

var overhead:Array[AABB]=[]
func safe_camera(origin,desired,depot):
	var low=Vector3(69.4,.24,-13.47) if depot else Vector3(-85.37,.24,-84.74)
	var high=Vector3(90.6,7.15,13.47) if depot else Vector3(89.75,16.,33.34)
	var stop=limit(origin,desired.clamp(low,high),.19)
	if room_at(origin)!="":stop=room_camera(origin,stop)
	for slab in overhead:
		if absf(origin.x-slab.position.x)>14. or absf(origin.z-slab.position.z)>15.:continue
		var contact=slab.grow(.16).intersects_segment(origin,stop)
		if contact!=null:stop=contact.move_toward(origin,.02)
	return stop

func room_camera(a,b):
	var stop=b
	for prop in camera_props:
		var at=prop.grow(.15).intersects_segment(a,stop)
		if at!=null:stop=at
	return stop
var caches=[]

var height_map={}
func wall(x,z,w,d,top=5.):
	if top<5.:height_map[walls.size()]=top
	walls.append(AABB(Vector3(x-w*.5,-1,z-d*.5),Vector3(w,6,d)))
	if space.owner_city:space.setup(self)

func solid(x,z,w,d,h,c):
	wall(x,z,w,d,h)
	box(Vector3(x,h*.5,z),Vector3(w,h,d),c)

var space=preload("res://passage25.gd").new()
func limit(a:Vector3,b:Vector3,r=.23):
	return space.cast(a,b,r)

# Probe just above the sole so a horizontal sweep clears the supporting roof.
func foot_slide(p,delta):
	var probe=Vector3.UP*.244
	return space.slide(p+probe,delta,.235)-probe

func slide(p:Vector3,delta:Vector3):
	return space.slide(p,delta)

func clear(a,b):
	return space.clear(a,b)

func room_at(p):
	for room in interiors:
		if room.area.has_point(Vector2(p.x,p.z)):return room.title
	return ""

const STORES=preload("res://shops27.gd")
func room(s,z,id):
	var x=11.*s
	var accent=STORES.TINT[id-4] if id>=4 else [Color("537c72"),rust,Color("705044"),Color("435567")][id]
	var title=STORES.TITLES[id-4] if id>=4 else ["Аптека","Автомастерская","Кофейня","Бюро станции"][id]
	var jp=STORES.JP[id-4] if id>=4 else ["小川薬局","丸山整備","珈琲・夜","駅務室"][id]
	interiors.append({"area":Rect2(x-4,z-4.5,8,9),"title":title})
	var top=3.20 if id<4 or id%2==1 else 6.39
	overhead.append(AABB(Vector3(x-4,top,z-4.5),Vector3(8,1.,9)))
	for side in [-1,1]:
		# Lintel and canopy are above walking height but can block the camera.
		overhead.append(AABB(Vector3(x+side*4.08-.42,2.52,z-1.17),Vector3(.84,1.06,2.34)))
	if id<4:caches.append(Vector3(x+1.9*s,.58,z-2.27))
	if id<4 or id%2==1:box(Vector3(x,5.7,z),Vector3(8,5,8.98),stone)
	box(Vector3(x,.011,z),Vector3(8,.022,9),Color("867b67") if id==2 else Color("707674"))
	for side in [-1,1]:
		solid(x,z+side*4.4,8,.2,3.2,stone)
		box(Vector3(x,.6,z+side*4.28),Vector3(8,1.2,.06),accent)
		var xx=x+side*3.92
		for k in [-1,1]:
			solid(xx,z+2.81*k,.16,3.38,3.2,accent)
			box(Vector3(xx,1.75,z+2.81*k),Vector3(.22,1.49,2.9),pane)
			for q in [-1,0,1]:box(Vector3(xx,1.75,z+2.81*k+q*.89),Vector3(.26,1.5,.05),steel)
			box(Vector3(xx,5.47,z+2.45*k),Vector3(.25,1.76,2.93),pane)
		box(Vector3(xx,2.87,z),Vector3(.18,.66,2.29),steel)
		box(Vector3(xx+side*.19,3.17,z),Vector3(.36,.98,5.1),accent)
		sign3(jp,Vector3(xx+side*.39,3.18,z),paper,.55,side*PI/2)
		box(Vector3(xx+side*.26,2.58,z),Vector3(.5,.058,1.87),paper)
		box(Vector3(xx+side*.22,1.45,z+.98),Vector3(.18,.54,.12),Color("f7ce77"))
		box(Vector3(x+side*1.94,3.12,z),Vector3(.3,.08,2),paper)
		for q in [-1,1]:line(Vector3(xx,2.47,z+q*1.08),Vector3(xx,0,z+q*1.08),.09,steel)
	for q in 7:
		var xx=x-3+q
		box(Vector3(xx,.031,z),Vector3(.015,.01,8.58),steel)
		box(Vector3(x,.031,z+q-3),Vector3(7.86,.01,.015),steel)
	if id>=4:
		STORES.new().build(self,id-4)
		return
	if id==1:
		for q in [-1,1]:
			solid(x+q*1.38,z+2.4,.34,.44,2.88,rust)
			box(Vector3(x+q*.86,.26,z+2.4),Vector3(1.15,.24,.31),steel)
		solid(x-1.6,z-3.41,2.85,1.12,1.,rust)
		for j in 5:box(Vector3(x-1.6,.15+j*.18,z-2.83),Vector3(2.63,.045,.09),steel)
	elif id==2:
		for q in [-1,1]:
			for k in [-1,1]:
				if k<0 and q*s>0:continue
				var xx=x+q*1.91
				var zz=z+2.52*k
				wall(xx,zz+.25*k,1.78,1.88,1.03)
				box(Vector3(xx,.78,zz),Vector3(1.45,.09,1.06),accent)
				box(Vector3(xx,.39,zz),Vector3(.24,.78,.24),dark)
				box(Vector3(xx,.89,zz),Vector3(.14,.16,.13),stone)
				box(Vector3(xx,.48,zz+.91*k),Vector3(1.74,.94,.46),rust)
	else:
		solid(x,z+2.19,4.62,.81,1.01,accent)
		box(Vector3(x,1.06,z+2.19),Vector3(4.84,.12,.98),stone)
		box(Vector3(x,1.36,z+2.23),Vector3(.59,.48,.5),steel)
		box(Vector3(x,1.36,z+1.97),Vector3(.48,.36,.04),dark)
	for k in [-1,1]:
		var zz=z+3.99*k
		if id==1 and k<0:continue
		solid(x,zz,6.12,.52,2.48,steel)
		for j in 5:
			box(Vector3(x,.27+j*.46,zz-k*.12),Vector3(6.11,.07,.63),stone)
			for i in 17:
				var h=rng.randf_range(.14,.37)
				if rng.randf()>.72:continue
				box(Vector3(x+i*.34-2.76,.31+h*.5+j*.46,zz-k*.29),Vector3(.24,h,.23),[accent,stone,rust,Color("b1a68d")][(i+j)%4])
	if id==0:
		for wh in [Vector3(.11,.29,1.4),Vector3(.11,1.4,.29)]:box(Vector3(x-s*4.21,4.95,z),wh,Color("eb6651"))

func lanes(s):
	
	for z in [-.5,-54.5]:
		solid(14*s,z,14,.32,3.6,steel)
	for k in 7:
		var z=-4-k*8
		if k%2:continue
		solid(24*s,z,6,7.99,rng.randf_range(6,14),stone if k%2 else steel)
		for j in 3:
			box(Vector3(s*20.94,2,z+j*2-2),Vector3(.18,3.88,1.93),pane)
		var x=s*19.98
		var paint=[Color("966136"),Color("326473"),Color("813d36"),Color("457254")][(k/2+int(s>0))%4]
		solid(x,z,1.39,1.96,1.22,paint)
		for j in 4:box(Vector3(x-s*.7,.59,z-.72+j*.48),Vector3(.06,1.05,.08),paint.lightened(.13))
		box(Vector3(x-s*.746,.79,z),Vector3(.02,.23,.49),paper)
		box(Vector3(x,1.23,z),Vector3(1.46,.12,2.04),dark)
		line(Vector3(s*15,4.5,z),Vector3(s*21,5.7,z-2),.045,dark)
		box(Vector3(s*20.68,3.99,z),Vector3(.77,.15,1.72),paper)
		for q in 3:
			box(Vector3(s*15.13,1.4,z+q*.27),Vector3(.15,2.8,.17),rust)
			wall(s*15.13,z+q*.27,.15,.17)
	for z in [-32,-50]:
		for i in 5:
			box(Vector3((7.7+i*.79)*s,.014,z),Vector3(.46,.018,1.88),stone)
		solid(13*s,z+2.81,2.1,1.42,1.45,rust)
		box(Vector3(13*s,1.46,z+2.81),Vector3(2.24,.09,1.5),steel)

func _ready():
	rng.seed=317
	font.font_names=PackedStringArray(["Yu Gothic","Meiryo","Noto Sans CJK JP","Arial"])
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("1c294a")
	env.fog_enabled=true
	env.fog_light_color=env.background_color
	env.fog_light_energy=1.
	env.fog_density=.019
	get_viewport().world_3d.environment=env
	preload("res://ruins28.gd").new().build(self)
	wall(0,34,92,1)
	wall(0,-62,50,1)
	for s in [-1,1]:
		lanes(s)
		for j in 11:
			if j in [2,5,7]:continue
			if j in [0,1,3]:
				room(s,13-j*9,4+[0,1,3].find(j)*2+int(s>0))
				continue
			if j in [4,6]:
				room(s,13-j*9,(0 if j==4 else 2)+(1 if s>0 else 0))
				continue
			wall(s*10.83,13-j*9,8.35,9)
			shop(s,13-j*9,j+int(s+1))
		for j in 7:
			pole(s,14-13*j)
			wall(s*5.13,14-13*j,.27,.27)
		for k in [0,5]:
			var p=Vector3(s*5.98,.49,-8.22+1.38*k)
			solid(p.x,p.z,.16,.16,.99,steel)
			box(p+Vector3.UP*.31,Vector3(.17,.13,.17),Color("bf9c56"))
		park(Vector3(s*9.39,0,-5.62 if s>0 else -2.72),s<0,PI-.08 if s<0 else .12*s)
		park(Vector3(s*3.86,0,-17.1 if s>0 else -27.8),s>0,PI+.06*s)
		for z in range(-72,20):
			if z>=-9 and z<0:continue
			box(Vector3(5.8*s,-.048,z+.5),Vector3(2.4,.11,.99),Color("777366"))
			box(Vector3(4.62*s,-.063,z+.5),Vector3(.22,.15,.982),stone)
			box(Vector3(4.14*s,.003,z+.5),Vector3(.093,.004,1),Color("b8ad89"))
			if z%5==0:
				box(Vector3(4.31*s,.009,z),Vector3(.29,.012,.67),dark)
				for k in 7:box(Vector3(4.31*s,.02,z+k*.087-.26),Vector3(.28,.019,.031),steel)
		for j in 75:
			box(Vector3(s*rng.randf_range(3.43,4.43),.014,rng.randf_range(-63,10)),Vector3(.11,.009,.18),stone if j%3 else rust,rng.randf()*3)
		for z in [-9.7,.67]:
			for j in 11:box(Vector3(-3.75+.75*j,.007,z),Vector3(.414,.009,2.16),Color("cabea4"))
		var p=Vector3(s*5,0,-8.6 if s==1 else -.56)
		wall(p.x,p.z,.2,.2)
		box(p+Vector3.UP*2.7,Vector3(.16,5.4,.16),steel)
		box(p+Vector3(-1.65*s,5.05,0),Vector3(3.3,.14,.14),steel)
		box(p+Vector3(-3*s,4.87,0),Vector3(1.5,.56,.47),dark)
		for k in [-1,0,1]:
			var light=p+Vector3(-3*s+.45*k,4.87,.26)
			box(light,Vector3(.29,.29,.045),Color("ff4926") if k==1 else steel,0,.785)
			box(light+Vector3(0,.22,.07),Vector3(.41,.05,.27),dark)
		for z in [-31,-36]:
			wall(s*5.6,z,1.66,1.4)
			box(Vector3(s*5.6,2.85,z),Vector3(1.66,5.7,1.4),stone)
			box(Vector3(0,5.63,z),Vector3(31,1.2,.48),rust)
	for z in range(-61,15,4):
		if (z<-11 or z>1) and (z< -38 or z> -29):box(Vector3(0,.006,z),Vector3(.1,.005,2.35),Color("b69354"))
	box(Vector3(0,6.24,-33.5),Vector3(35,.53,6),steel)
	for i in 60:box(Vector3(i*.4-12,7,-30.6),Vector3(.049,1.25,.04),steel)
	box(Vector3(0,7.6,-30.6),Vector3(26,.07,.08),steel)
	box(Vector3(0,5,-67),Vector3(35,10,7),stone)
	box(Vector3(0,2,-63.4),Vector3(10,4,.27),dark)
	for x in [-5,-3,3,5]:box(Vector3(x,2,-62),Vector3(.45,4,.45),steel)
	box(Vector3(0,4.26,-62),Vector3(13,.55,4),steel)
	sign3("如 月 駅",Vector3(0,5.49,-63.39),paper,1.22)
	extensions()
	depot()
	tokyo()
	station_street()
	south()
	lived_in()
	preload("res://line03.gd").build(self)
	preload("res://avenue.gd").new().build(self)
	preload("res://depot21.gd").new().build(self)
	preload("res://interior21.gd").new().build(self)
	preload("res://weather21.gd").new().build(self)
	preload("res://west22.gd").new().build(self)
	preload("res://east25.gd").new().build(self)
	# Project bulky furniture into the same collision set as the walls.
	for item in camera_props:
		var ext=item.size
		if item.position.y>1.36 or item.end.y<.46 or ext.x*ext.z<.24:continue
		var m=item.get_center()
		wall(m.x,m.z,ext.x,ext.z,item.end.y)
	space.setup(self)
	for col in batches:
		var mi=MultiMeshInstance3D.new()
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=cube
		mm.instance_count=batches[col].size()
		for i in mm.instance_count:mm.set_instance_transform(i,batches[col][i])
		mi.multimesh=mm
		# Keep CPU placements for the offline exporter. A headless MultiMesh reads back identity.
		mi.set_meta("placements",batches[col])
		var shader=ShaderMaterial.new()
		shader.shader=preload("res://night.gdshader")
		shader.set_shader_parameter("paint",col)
		shader.set_shader_parameter("fault",float(neon_colors.get(col,0)))
		shader.set_shader_parameter("neon",1.0 if col.v>.79 else 0.0)
		street_materials.append(shader)
		mi.material_override=shader
		add_child(mi)





var vehicles=[]
var tops=[]
func deck(p,margin=.232):
	var h=STORES.surface(p)
	for rect in tops:
		if absf(p.x-rect.position.x)<2.+margin and rect.grow(margin).has_point(Vector3(p.x,0,p.z)):
			h=maxf(h,rect.end.y)
	return h

func park(p,wagon,angle):
	vehicles.append(p)
	var car=preload("res://car.gd").new()
	add_child(car)
	car.build(wagon)
	car.position=p
	car.rotation.y=angle
	if absf(p.z+17.1)<.01:car.hazards()
	for i in range(-2,3):
		var mid=p+Vector3(0,0,i*.83).rotated(Vector3.UP,angle)
		var top=[1.49,1.49,1.49,1.11,.89][i+2] if wagon else [.89,1.34,1.34,1.06,.89][i+2]
		wall(mid.x,mid.z,1.81,.9,top)
		var hull=walls[-1]
		hull.size.y=top+1.
		walls[-1]=hull
		tops.append(hull)

func depot():
	var amber=Color("f7c373")
	var rail=Color("777672")
	var blood=Color("992f22")
	var lamp=Color("ff6637")
	sign3("▼   03   ▼",Vector3(0,2.4,-62.2),amber,.51)
	for side in [-1,1]:
		box(Vector3(side*2.39,1.58,-62),Vector3(.09,3.16,.11),amber)
		wall(80+side*8.15,0,.4,29)
		solid(80,side*14.,22,.44,8.,steel)
		var x=80+side*9.6
		box(Vector3(x,1.65,0),Vector3(2.94,3.54,27.7),Color("857b69"))
		box(Vector3(x,3.58,0),Vector3(3.1,.38,27.72),steel)
		for j in 12:
			var z=-12.65+j*2.29
			var face=x-side*1.49
			box(Vector3(face,2.25,z),Vector3(.11,1.46,2.07),dark)
			box(Vector3(face-side*.07,2.25,z),Vector3(.06,1.29,1.94),pane if j%5 else Color("d69955"))
			box(Vector3(face-side*.124,2.25,z),Vector3(.04,1.36,.06),steel)
			box(Vector3(face-side*.098,1.26,z),Vector3(.11,.24,2.3),blood)
			box(Vector3(face-side*.16,3.19,z),Vector3(.1,.04,2.28),Color("aaa393"))
			if j%3==0:
				for k in [-1,1]:
					box(Vector3(face-side*.174,1.64,z+.48*k),Vector3(.088,3.19,.93),rail)
					box(Vector3(face-side*.23,2.24,z+.48*k),Vector3(.046,1.14,.65),dark)
		for j in 8:
			var z=-12.25+j*3.5
			box(Vector3(80+side*7.7,3.71,z),Vector3(.34,7.44,.38),rust)
			box(Vector3(80+side*7.7,2.11,z+.23),Vector3(.26,.64,.086),lamp)
			line(Vector3(80+side*7.7,4.36,z),Vector3(80,7.21,z),.19,steel)
			box(Vector3(80+side*3.1,5.47,z),Vector3(.27,.092,2.06),amber if j%3 else dark)
		for dx in [1.32,2.64,6.85]:
			box(Vector3(80+side*dx,.012,0),Vector3(.115,.029,28),rail if dx<6 else amber)
		for j in 42:
			box(Vector3(80+side*1.98,.004,j*.66-13.53),Vector3(2.15,.011,.21),steel)
		for j in 6:
			var x2=80+side*(3.25+j*.76)
			box(Vector3(x2,3,-13.7),Vector3(.49,6,.45),rust)
			box(Vector3(x2,3.22,-13.4),Vector3(.07,3,.2),lamp)
	box(Vector3(80,-.13,0),Vector3(22,.26,29),Color("554942"))
	for side in [-1,1]:box(Vector3(80+side*10.6,4,0),Vector3(.45,8,28),dark)
	box(Vector3(80,7.72,0),Vector3(24,.5,30),dark)
	box(Vector3(80,2.75,-13.57),Vector3(5.3,5.5,.48),dark)
	for j in 17:box(Vector3(80, .16+j*.254,-13.31),Vector3(5.17,.071,.11),steel)
	sign3("終 電   /   03",Vector3(80,4.88,-13.21),amber,.68)



func lantern(p):
	var fire=Color("f58149")
	line(p+Vector3.UP*.94,p,.025,dark)
	for j in 4:box(p,Vector3(.32,.54,.32),fire,PI*j/8)
	for h in [-.29,.29]:box(p+Vector3.UP*h,Vector3(.25,.06,.25),dark)
	for h in [-.19,0,.19]:box(p+Vector3.UP*h,Vector3(.4,.014,.4),rust)

func extensions():
	for s in [-1,1]:
		for z in [-.54,-54.5]:
			if z> -1:
				solid(26.9*s,z,12.2,.37,4.2,steel)
				solid(41.1*s,z,8.2,.37,4.2,steel)
			else:solid(33*s,z,24.4,.37,4.2,steel)
			for i in 12:
				box(Vector3((22+i*2)*s,4.7,z),Vector3(.06,1.25,.06),rust)
			box(Vector3(33*s,5.25,z),Vector3(24,.07,.07),rust)
		if s>0:
			for band in [[-54.5,-45.4],[-40.6,-36.8],[-32.2,-27.45],[-22.55,-.5]]:
				solid(46.,(band[0]+band[1])*.5,2.,band[1]-band[0],21.,stone)
			for z in [-43.,-34.5]:
				box(Vector3(46.,12.6,z),Vector3(2.,16.8,4.82),stone)
				box(Vector3(44.87,3.8,z),Vector3(.32,.68,4.9),Color("275452"))
				sign3("東  ▶  運 河",Vector3(44.65,3.78,z),paper,.47,-PI/2)
				for k in [-1,1]:
					for i in 8:box(Vector3(44.91,.16+i*.3,z+2.35*k),Vector3(.16,.3,.11),Color("cc963c") if i%2 else dark)
				for j in 9:box(Vector3(43.2+.49*j,.014,z),Vector3(.23,.015,2.4),paper)
		else:
			for limits in [[-54.5,-46.5],[-39.5,-14.5],[-7.5,-.5]]:
				solid(-46,(limits[0]+limits[1])*.5,2.,limits[1]-limits[0],10,stone)
			for z in [-43.,-11.]:box(Vector3(-46,7.3,z),Vector3(2.,5.4,7.),stone)
		for j in 6:
			var z=-5-j*9
			for i in (3 if s<0 else 6):
				for k in 4:
					var p=Vector3(45*s,1.88+3.03*i,z+k*2.16-3.1)
					if i==0 and ((s<0 and minf(absf(p.z+43),absf(p.z+11))<4.25) or (s>0 and minf(absf(p.z+25),minf(absf(p.z+43),absf(p.z+34.5)))<3.41)):
						rng.randf()
						continue
					box(p,Vector3(.24,1.91,1.8),steel)
					box(p-Vector3(s*.14,0,0),Vector3(.12,1.72,1.63),Color("d9b677") if rng.randf()<.055 else dark)
					box(p-Vector3(s*.23,0,0),Vector3(.06,1.79,.054),steel)
					box(p-Vector3(s*.19,.97,0),Vector3(.52,.094,2.01),stone)
			if s<0 or minf(absf(z+47.4),absf(z+38.9))>2.66:box(Vector3(s*44.6,5,z+4.4),Vector3(.21,10,.17),rust)
		for z in [-12,-28,-44]:
			var p=Vector3(21.3*s,3.54,z)
			box(p,Vector3(.37,1.,7.94),steel if s<0 else rust)
			sign3("西口   商 店 街" if s<0 else "東口   救 急",p-Vector3(s*.21,0,0),paper,.63,-s*PI/2)
			box(p-Vector3(0,.61,0),Vector3(.6,.11,4.3),paper)
			for k in [-1,1]:
				box(p+Vector3(0,-1.89,k*3.86),Vector3(.23,3.42,.24),rust)
				for i in 7:box(Vector3((21.5+i*.86)*s,.007,z+k*2.59),Vector3(.47,.012,.14),stone)
			for j in 26:
				box(Vector3(s*rng.randf_range(19.,28.),.024,z+rng.randf_range(-3.2,3.2)),Vector3(.14,.013,.21),stone if j%2 else rust,rng.randf()*3.)
		for z in [-4,-20,-36,-52]:
			box(Vector3(s*27,2.55,z),Vector3(.16,4.94,7.77),steel)
			for k in 17:box(Vector3(s*27.12,.34+k*.216,z),Vector3(.09,.066,7.84),stone)
			for j in 4:
				box(Vector3(s*27.1,5.88,z+j*1.95-2.85),Vector3(.33,1.49,1.55),pane)
			for k in 2:
				line(Vector3(s*27.,5.42+k*.37,z),Vector3(s*36.,4.51+k*.29,z+2),.032,dark)
				line(Vector3(s*36.,4.51+k*.29,z+2),Vector3(s*45.,6.5+k*.37,z+3.6),.032,dark)
		for j in 100:
			var p=Vector3(s*rng.randf_range(27.5,44.5),.016,rng.randf_range(-53,-1))
			box(p,Vector3(.19,.012,.28),stone if j%4 else steel,rng.randf()*3)
	market()
	hospital()

func market():
	var blue=Color("32464a")
	var cloth=Color("a3492e")
	for side in [-1,1]:
		box(Vector3(-35+side*2.83,5.22,-27.2),Vector3(5.96,.14,42.),steel,0,-.26*side)
		for j in 11:
			var z=-7.19-j*4
			var x=-35+side*5.35
			var cross=side<0 and j in [1,9]
			if cross:
				for offset in [-1.96,1.96]:
					solid(x,z+offset,.17,.17,4.73,rust)
				box(Vector3(x,4.42,z),Vector3(.26,.26,4.26),rust)
			else:solid(x,z,.17,.17,4.73,rust)
			line(Vector3(x,4.46,z),Vector3(-35,5.95,z),.17,dark)
			line(Vector3(x,3.11,z),Vector3(x-1.6*side,4.72,z),.083,steel)
			box(Vector3(-35,4.49,z),Vector3(10.7,.1,.1),steel)
			if j%2==0:lantern(Vector3(-35+side*2.37,3.56,z))
			if j in [1,5,9]:continue
			var dye=[blue,rust,cloth,steel][(j+side+2)%4]
			var front=-35+side*3.74
			solid(front,z,1.33,3.64,.89,dye)
			box(Vector3(front,.93,z),Vector3(1.47,.11,3.79),stone)
			box(Vector3(x,1.58,z),Vector3(.1,2.92,3.87),dark)
			wall(x,z,.16,3.87)
			for i in 10:
				var p=Vector3(front,2.99,z-1.78+i*.395)
				var c=dye if i%3 else stone
				box(p,Vector3(3.36,.1,.396),c,0,.17*side)
				box(p-Vector3(1.63*side,.5,0),Vector3(.064,.41,.38),c)
			for i in 5:
				var p=Vector3(front,1.076,z-1.39+i*.68)
				box(p,Vector3(.94,.19,.59),Color("674733"))
				box(p+Vector3.UP*.11,Vector3(.85,.05,.51),dark)
				if rng.randf()<.47:continue
				for q in 7:
					box(p+Vector3(rng.randf_range(-.32,.32),.157,rng.randf_range(-.19,.19)),Vector3(.127,.12,.128),rust if j%2 else Color("83804d"),.37,.37)
			sign3(["鮮 魚","青 果","精 肉","食 堂"][j%4],Vector3(front-side*1.67,2.51,z),paper,.326,-side*PI/2)
	for z in [-7.16,-23.16,-39.16]:
		box(Vector3(-35,4.19,z),Vector3(5.38,1.17,.23),rust)
		sign3("如 月  市 場",Vector3(-35,4.2,z+.129),paper,.677)
		sign3("如 月  市 場",Vector3(-35,4.2,z-.129),paper,.677,PI)
	for j in 26:
		box(Vector3(-35,.013,-1.6-2*j),Vector3(.44,.015,1.93),steel)
		for i in 8:box(Vector3(-35,.024,-2.36-2*j+.22*i),Vector3(.37,.012,.066),dark)
	for z in [-16,-32,-48]:
		solid(-42.48,z,1.85,1.85,1.19,blue)
		for h in [.13,.48,.8,1.18]:box(Vector3(-42.48,h,z),Vector3(1.91,.055,1.9),steel)



func hospital():
	preload("res://ward33.gd").new().build(self)
	var ambulance=Color("c2bfab")
	var canvas=Color("72795b")
	box(Vector3(44.66,3.6,-26),Vector3(.81,1.49,13),rust)
	sign3("如 月 市 立 病 院    救 急 入 口",Vector3(44.2,3.61,-26),paper,.92,-PI/2)
	box(Vector3(41.8,3.09,-26),Vector3(6.6,.24,16),steel)
	for z in [-19,-33]:
		solid(39,z,.36,.36,3.1,stone)
		for j in 4:box(Vector3(39,.37+j*.28,z),Vector3(.4,.11,.4),rust)
	for z in [-21,-25,-29]:
		box(Vector3(41,2.93,z),Vector3(3.81,.06,.26),paper)
		if z==-25:continue
		box(Vector3(44.58,1.48,z),Vector3(.46,2.96,3.65),dark)
		for side in [-1,1]:
			box(Vector3(44.32,1.61,z+side*.893),Vector3(.08,1.74,1.66),pane)
			line(Vector3(44.15,.52,z+side*1.76),Vector3(44.15,2.46,z-side*1.76),.118,rust)
	for z in [-21,-29]:wall(44.64,z,.84,3.8)
	for wh in [Vector3(.3,1.15,4.4),Vector3(.3,4.4,1.15)]:box(Vector3(40.91,7.2,-25),wh,Color("ff513a"))
	for z in [-6,-14,-37,-48]:
		var x=30.25 if z in [-6,-37] else 40.55
		solid(x,z,4.2,5.2,2.34,canvas)
		for side in [-1,1]:
			box(Vector3(x+side*1.07,2.82,z),Vector3(2.52,.109,5.64),canvas,0,-side*.434)
			box(Vector3(x,1.15,z+side*2.64),Vector3(1.52,2.28,.074),dark)
			for q in [-1,1]:
				line(Vector3(x+q*2.16,2.36,z+side*2.69),Vector3(x,3.36,z+side*2.69),.096,steel)
				box(Vector3(x+q*2.1,1.19,z+side*2.61),Vector3(.08,2.38,.08),steel)
			for size in [Vector3(.46,.13,.06),Vector3(.13,.46,.06)]:box(Vector3(x+side*1.41,1.74,z+side*2.64),size,Color("e15132"))
	for j in 8:
		box(Vector3(30.58,.009,-15-j*2.54),Vector3(5.93,.014,.078),stone)
	park(Vector3(30.,0,-20),true,.064)
	park(Vector3(31.,0,-29),false,-.16)
	for z in [-23,-28]:
		var p=Vector3(40.9,.85,z)
		solid(p.x,z,1.95,.79,.87,steel)
		box(p+Vector3.UP*.1,Vector3(2.03,.19,.86),ambulance)
		box(p+Vector3(.55,.23,0),Vector3(.53,.19,.67),stone,0,-.09)
		for q in [-1,1]:
			box(p+Vector3(0,.25,q*.44),Vector3(2.,.053,.052),Color("9b9891"))
			box(p+Vector3(q*.95,.122,0),Vector3(.044,.36,.9),steel)
	for z in [-11,-24,-39,-51]:
		for j in 4:
			box(Vector3(35.3,.014,z+j*.44),Vector3(2.1,.013,.208),stone)
		box(Vector3(35.31,.023,z-1.08),Vector3(.123,.018,1.14),stone)



var street_materials=[]
func torch(on):
	for m in street_materials:m.set_shader_parameter("torch",on)

func tokyo():
	var amber=Color("f49e55")
	var jade=Color("20635c")
	var blue=Color("24446c")
	var ivory=Color("e5cf99")
	# The shopping district starts past the crossing.
	for s in [-1,1]:
		var px=4.95*s
		box(Vector3(px,2.52,-10.93),Vector3(.23,5.04,.23),jade)
		wall(px,-10.93,.23,.23)
		for y in [.16,3.54,4.62]:
			box(Vector3(px,y,-10.93),Vector3(.34,.24,.34),steel)
		line(Vector3(px,3.4,-10.93),Vector3(px*.71,4.48,-10.93),.115,jade)
		for i in 5:
			var p=Vector3(s*(2.61+i*.49),4.09,-10.93)
			line(p,p+Vector3.UP*.49,.02,dark)
			if not (s<0 and i==2):lantern(p)
		for j in 4:
			var z=[3.45,-13.1,-30.8,-58.][j]
			if j==0 or j==3:
				var p=Vector3(5.58*s,4.57+j%2*.25,z)
				for k in [-1,1]:line(p+Vector3(0,k*1.17,0),p+Vector3(1.46*s,k*1.17,0),.09,steel)
				broken_blade(p,3.36,"古\n本\n屋",j+int(s+1))
			for k in 3:
				var tie=Vector3(6.53*s,5.9+k*.47,z+1.)
				line(tie,tie+Vector3(-6.53*s,-1.34,-2.5),.026,dark)
				line(tie+Vector3(-6.53*s,-1.34,-2.5),tie+Vector3(-13.06*s,.16,-5.),.026,dark)
		# Damaged restaurant front, split curtains and evacuation tape.
		for zz in [-14.,-58.]:
			for i in 7:
				var pos=Vector3(s*5.87,2.29,zz-3.1+i*.54)
				if zz==-14.:
					if i in [2,6]:
						var hook=Vector3(s*6.37,2.38,zz+(-1.68 if i==2 else 1.68))
						line(hook,hook+Vector3.UP*.43,.02,dark)
						lantern(hook)
					continue
				box(pos,Vector3(.04,.69-.07*(i%3),.51),blue if s>0 else rust)
				if i%2==1:lantern(pos+Vector3(-.32*s,.05,0))
			for j in 4:
				var p=Vector3(s*6.66,.25+j*.47,zz+2.01)
				line(p+Vector3(0,-.17,-1.53),p+Vector3(0,.27,1.58),.135,rust)
			for j in 16:
				box(Vector3(s*rng.randf_range(4.3,6.48),.035,zz+rng.randf_range(-2.2,3.5)),Vector3(.16,.06,.37),stone if j%3 else rust,rng.randf()*3.)
		# Drinks machines with broken light strips.
		var v=Vector3(6.045*s,0,1.98 if s<0 else -16.9)
		wall(v.x,v.z,.82,1.25,1.92)
		box(v+Vector3.UP*.96,Vector3(.82,1.92,1.25),rust if s<0 else ivory)
		box(v+Vector3(-.425*s,1.35,0),Vector3(.04,.85,1.11),dark)
		for row in 3:
			for i in 9:
				if (i+row*2)%7==0:continue
				box(v+Vector3(-.457*s,1.12+.25*row,-.48+.12*i),Vector3(.06,.158,.087),[amber,ivory,blue,rust][(row+i)%4])
			box(v+Vector3(-.465*s,1.01+.25*row,0),Vector3(.046,.037,1.1),paper if row==1 else stone)
		box(v+Vector3(-.44*s,.38,0),Vector3(.09,.24,.86),dark)
		box(v+Vector3(-.44*s,.73,.32),Vector3(.08,.23,.21),steel)
		for j in 3:
			var z=-4.-j*16.
			box(Vector3(s*24,12,z),Vector3(5,24,5.7),stone)
			for floor_id in 7:
				box(Vector3(s*21.46,5+floor_id*2.85,z),Vector3(.16,1.58,4.86),pane)
	# Commuter train stranded on the girders.
	for j in 3:
		var x=-12.8+j*12.98
		box(Vector3(x,8.48,-33.5),Vector3(12.7,3.34,2.86),stone)
		box(Vector3(x,10.22,-33.5),Vector3(12.5,.24,2.48),steel)
		box(Vector3(x,10.53,-33.5),Vector3(5.1,.42,1.6),steel)
		for side in [-1,1]:
			var p=Vector3(x,8.94,-33.5+side*1.45)
			box(p+Vector3(0,-.92,0),Vector3(12.62,.26,.055),jade)
			box(p+Vector3(0,-1.12,0),Vector3(12.62,.094,.056),amber)
			for i in 10:
				var a=p+Vector3(-5.54+i*1.23,0,0)
				if i in [1,5,8]:box(a-Vector3.UP*.52,Vector3(1.2,2.47,.085),steel)
				box(a+Vector3(0,0,.05*side),Vector3(1.01,1.06,.07),Color("bf9160") if i==3 and j==1 else pane)
				box(a+Vector3(0,0,.1*side),Vector3(.05,1.1,.04),steel)
	for i in 13:
		var p=Vector3(-6+i,5.09,-30.7)
		line(p,p+Vector3(1,1.03,0),.108,steel)
		line(p+Vector3.UP,p+Vector3.RIGHT,.108,steel)
	box(Vector3(0,4.74,-10.93),Vector3(10.16,.27,.39),jade)
	box(Vector3(0,4.59,-10.93),Vector3(5.17,1.42,.45),dark)
	box(Vector3(0,4.59,-10.93),Vector3(4.99,1.28,.47),jade)
	sign3("如 月 駅 前 商 店 街",Vector3(0,4.77,-10.68),paper,.48)
	sign3("K I S A R A G I     •     S O U T H",Vector3(0,4.26,-10.68),ivory,.18)
	# Broken wire, stalled crossing, warning signs.
	for i in 9:
		var a=Vector3(-4.9+i*.42,4.53-.04*i*i,-10.56+i*.13)
		line(a,a+Vector3(.42,-.04*(2*i+1),.13),.04,dark)
	for j in 3:
		var p=Vector3(2.93+.47*j,.42,-9.6-.61*j)
		box(p,Vector3(.16,.78,.16),rust,0,.36)
		box(p-Vector3.UP*.36,Vector3(.46,.052,.44),dark)
		box(p+Vector3(-.046,.134,0),Vector3(.18,.13,.18),ivory,0,.36)
	# Densely hung lanterns and shop blades down the market.
	for j in 10:
		var z=-8.24-j*4
		for s in [-1,1]:
			var x=-35+s*2.05
			var p=Vector3(x,2.72,z)
			if j in [1,5,9]:continue
			box(p,Vector3(.58,1.14,.28),dark)
			box(p,Vector3(.52,1.06,.31),stone if s<0 else rust)
			line(p+Vector3(-.26,.27,.189),p+Vector3(.24,-.1,.19),.035,dark)
			sign3(["酒\n場","焼\n鳥","寿\n司","餃\n子"][j%4],p+Vector3(0,0,.17),dark if s<0 else stone,.32)
			for k in 3:
				var a=Vector3(-35+s*1.74,2.48+.14*cos(j+k),z-.45-.54*k)
				if (j+k)%5:lantern(a)
			for i in 10:
				box(Vector3(-35+s*4.74,1.8,z+.4-i*.265),Vector3(.08,1.69,.06),rust)
			box(Vector3(-35+s*4.8,1.68,z-.82),Vector3(.08,1.23,2.59),Color("c48446") if (j+s)%3==0 else pane)

	# Evacuated checkpoint. Leave a path through the central lanes.
	for i in 2:
		var s=1 if i==0 else -1
		var p=Vector3(s*3.48,0,-10.85 if i==0 else -22.)
		wall(p.x,p.z,1.67,.43,1.73)
		for a in [-.72,.72]:
			var foot=p+Vector3(a,0,0)
			box(foot+Vector3.UP*.52,Vector3(.069,1.04,.08),steel)
			box(foot+Vector3.UP*.06,Vector3(.17,.105,.63),steel)
		box(p+Vector3.UP*.76,Vector3(1.63,.43,.09),Color("cbaa61"))
		for j in 11:
			box(p+Vector3(-.72+j*.144,.76,.05),Vector3(.079,.411,.036),dark,0,-.36)
		var board=p+Vector3(.14,1.34,.0)
		box(board,Vector3(1.56,.74,.1),dark)
		box(board,Vector3(1.5,.67,.12),Color("963429"))
		sign3("立 入 禁 止",board+Vector3(0,.086,.07),paper,.245)
		sign3("封 鎖  /  03:17",board+Vector3(0,-.184,.07),ivory,.13)
		for j in 24:
			var a=p+Vector3(rng.randf_range(-.95,.95),.038,rng.randf_range(.15,2.1))
			box(a,Vector3(.21,.006,.29),stone if j%4 else ivory,rng.randf()*3.)
	# Fallen utility mast on the west curb.
	var stump=Vector3(-4.84,0,-6.02)
	var tip=Vector3(-3.82,.38,-1.64)
	line(stump+Vector3.UP*1.77,tip,.185,steel)
	line(tip-Vector3(.8,0,0),tip+Vector3(.8,0,0),.09,steel)
	for i in 4:
		var p=tip+Vector3(-.64+.42*i,0,0)
		box(p+Vector3.UP*.09,Vector3(.084,.21,.084),stone)
		line(p,Vector3(-3.18+i*.34,.02,-3.93),.023,dark)
	for j in 6:
		var p=stump.lerp(tip,j*.2)
		if j in [1,2,3,4]:wall(p.x,p.z,.41,1.25,1.77-j*.27)
		for i in 12:
			var a=p+Vector3(rng.randf_range(-.93,.89),.079,rng.randf_range(-.71,.86))
			box(a,Vector3(.24,.14,.38)*rng.randf_range(.36,1.38),stone if i%2 else steel,rng.randf()*3.,rng.randf()*.65)
	# Charred fascia and buckled frames.
	for j in 6:
		var p=Vector3(-7.93-1.11*j,1.66,-9.16)
		line(p+Vector3(-.6,-.9,0),p+Vector3(.57,1.07,.06),.124,dark)
		line(p+Vector3(-.49,.6,0),p+Vector3(.6,-.41,.03),.125,rust)
		for i in 6:
			box(p+Vector3(rng.randf_range(-.56,.56),-1.51,rng.randf_range(.1,.77)),Vector3(.39,.25,.35),steel if i%2 else dark,.4,.32)

func bullet_limit(a,b):
	return space.cast(a,b,0.,true)
func station_street():
	var persimmon=Color("f23e23")
	var apricot=Color("ffb64f")
	var pearl=Color("fff1cb")
	var indigo=Color("152342")
	var pool=Color("29cef0")
	var pink=Color("f45286")
	var tea=Color("298a69")
	var wood=Color("4b241c")
	var gold=Color("ef9135")
	var lamps=[persimmon,pool,pink,apricot,pearl]
	# Glass corner shop facing the crossing
	var c=Vector3(-10.72,0,-8.81)
	wall(c.x,c.z+.13,7.88,.56)
	box(c+Vector3.UP*2.08,Vector3(7.84,4.16,.27),indigo)
	for j in 9:
		var p=c+Vector3(3.43-j*.856,1.53,.168)
		box(p,Vector3(.793,2.44,.084),Color("87aaa6") if j in [0,1,6,7] else Color("273849"))
		if j in [2,3]:
			box(p+Vector3(0,-.12,.071),Vector3(.043,.63,.033),stone)
		else:
			for k in 4:
				box(p+Vector3(0,-.87+k*.33,.079),Vector3(.75,.053,.04),dark)
				for m in 5:
					if rng.randf()<.33:continue
					box(p+Vector3(m*.14-.28,-.75+.33*k,.064),Vector3(.104,.168,.03),[rust,steel,stone,tea,apricot][rng.randi_range(0,4)])
		box(p+Vector3(0,.61,.077),Vector3(.82,.079,.036),tea)
	for y in [2.91,4.01]:
		lit_panel(c+Vector3(0,y,.27),Vector3(7.9,.13,.41),pool,5)
	lit_panel(c+Vector3(0,3.46,.17),Vector3(7.91,.96,.53),pearl,5)
	box(c+Vector3(0,3.08,.46),Vector3(7.91,.09,.028),tea)
	sign3("夜 明 マ ー ト    24H",c+Vector3(0,3.52,.46),indigo,.589)
	for j in 4:
		box(c+Vector3(2.16-j*.83,4.72,.23),Vector3(.69,1.07,.05),[rust,steel,stone,wood][j])
		sign3(["営","業","中","！"][j],c+Vector3(2.16-j*.83,4.72,.269),indigo,.52)
	# Two-storey timber izakaya with tiled eaves
	for side in [1,-1]:
		var origin=Vector3(10.82*side,0,-8.83 if side==1 else -54.98)
		box(origin+Vector3.UP*3.25,Vector3(7.89,6.51,.3),wood)
		for j in 8:
			var p=origin+Vector3(-3.29+j*.94,1.43,.178)
			for k in 2:
				var a=p+Vector3.UP*(k*3.08)
				box(a,Vector3(.819,2.42,.09),Color("e67f32") if (k+j)%4!=1 else Color("422b26"))
				for h in 5:
					box(a+Vector3(-.34+h*.17,0,.065),Vector3(.049,2.45,.039),wood)
				for h in [-.79,.02,.78]:
					box(a+Vector3(0,h,.067),Vector3(.88,.045,.04),wood)
			box(p+Vector3(0,.79,.49),Vector3(.913,.79,.055),indigo)
			sign3(["炭","火","焼","鳥","・","如","月","屋"][j],p+Vector3(0,.79,.53),pearl,.51)
		for h in [2.93,6.15]:
			for i in 4:
				var w=8.12+i*.127
				box(origin+Vector3(0,h+.34-i*.106,.16+i*.172),Vector3(w,.11,.44),Color("262939"))
				for j in 35:
					box(origin+Vector3(j*.237-4.03,h+.4-i*.106,.16+i*.172),Vector3(.067,.07,.45),steel)
			for j in [-1,1]:
				line(origin+Vector3(j*3.7,h-.04,.82),origin+Vector3(j*4.54,h+.164,.82),.151,steel)
		for j in 7:
			var p=origin+Vector3(-3.52+j*1.14,3.91,.76)
			lantern(p)
			sign3("酒",p+Vector3(0,0,.224),wood,.219)
	# Narrow infill towers with lit office floors, stair rails and roof signs
	for s in [-1,1]:
		for i in 6:
			var z=[-11.,-17.,-24.,-39.,-43.,-59.][i]
			var floors=5+(i*3+s+7)%6
			var x=s*(9.63+(i%2)*2.21)
			var h=floors*2.71
			var edge=Vector3(x-2.49*s,0,z)
			var lift=2.71 if s<0 and i<2 else 0.
			box(Vector3(x,4.2+lift+h*.5,z),Vector3(4.93,h,3.24),[stone,steel,Color("3c4656")][i%3])
			for j in floors:
				var p=edge+Vector3(0,5.61+lift+j*2.71,0)
				box(p,Vector3(.22,1.65,2.88),dark)
				for k in 3:
					box(p+Vector3(-.129*s,0,-.91+k*.91),Vector3(.06,1.41,.84),[Color("435460"),Color("e8ae63"),pane,pane][rng.randi_range(0,3)])
				box(p+Vector3(0,-1.,0),Vector3(.48,.13,3.26),steel)
				for k in 4:
					box(p+Vector3((.61+k*1.21)*s,0,1.634),Vector3(1.09,1.45,.064),[pane,pane,Color("6391ab"),Color("e4b984")][rng.randi_range(0,3)])
			box(Vector3(x,h+lift+4.66,z),Vector3(2.,1.43,2.),steel)
			box(Vector3(x,h+lift+5.73,z),Vector3(.075,1.25,.075),dark)
			box(Vector3(x,h+lift+6.41,z),Vector3(.128,.16,.128),persimmon)
		var words=["生\nビ\nー\nル","東\n京\n劇\n場","漫\n画","居\n酒\n屋","駅\n前\n通","営\n業\n中","薬","音\n楽\n館"]
		for i in 8:
			var z=[-8.91,-14.97,-20.4,-24.95,-30.,-39.,-43.,-56.][i]
			var p=Vector3(s*(5.2+.49*(i%2)),5.64+(i%3)*1.21,z)
			var k=(i+(3 if s>0 else 0))%8
			var color=lamps[(i+(0 if s>0 else 1))%5]
			var height=4.5 if k!=6 else 2.08
			for y in [-1.4,1.4]:
				box(p+Vector3(s*.97,y,-.31),Vector3(2.58,.11,.129),steel)
			var phase=0
			if s<0 and i==0:phase=1
			if s>0 and i==2:phase=2
			if s<0 and i==4:phase=3
			if s>0 and i==7:phase=4
			if phase:
				box(p,Vector3(1.34,height,.47),dark)
				lit_panel(p,Vector3(1.19,height-.15,.51),color,phase)
				for face in [-1,1]:
					sign3(words[k],p+Vector3(0,0,.27*face),indigo,.714,0 if face>0 else PI)
			else:broken_blade(p,height,words[k],i+int(s+1))
		# Clusters of cables crossing the avenue
		for i in 4:
			var a=Vector3(s*6.8,7.88+i*.204,-8.)
			var b=Vector3(0,6.7+i*.179,-6.24)
			line(a,b,.027,dark)
	# Route board and radial rail clock above the arcade arch
	var arch=Vector3(0,5.98,-10.65)
	box(arch,Vector3(6.6,.89,.23),indigo)
	box(arch+Vector3.UP*.481,Vector3(6.67,.053,.25),steel)
	sign3("←  西口市場       如月駅 ↑       東口 →",arch+Vector3.BACK*.13,pearl,.34)
	for s in [-1,1]:
		for i in 5:
			var p=Vector3(s*(2.7+.46*i),3.93,-10.63)
			box(p+Vector3.UP*.72,Vector3(.041,.107,.041),pearl)
	# Yellow tactile paving, curb returns and two crossing stop lines
	for s in [-1,1]:
		for i in 59:
			var p=Vector3(4.94*s,.023,7.-i*1.09)
			if p.z<.15 and p.z> -9.7:continue
			box(p,Vector3(.361,.019,1.04),Color("c49b43"))
			for q in [-1,0,1]:box(p+Vector3(q*.095,.014,0),Vector3(.039,.011,.95),Color("ad8535"))
		box(Vector3(s*2.2,.015,-10.96 if s>0 else 2.12),Vector3(4.03,.008,.23),stone)

# Narrow, individual faults. Light falls to a dull filament rather than flashing white.
var neon_colors={}
func lit_panel(p,dims,c,phase):
	var tint=Color(c.r,c.g,c.b,1.-phase*.001)
	neon_colors[tint]=phase
	box(p,dims,tint)

func broken_blade(p,h,word,seed_id):
	var a=h*.5
	var metal=Color("645a50")
	var chipped=Color("756d5d")
	var deep=Color("181921")
	var glaze=[Color("514041"),Color("314454"),Color("504537")][seed_id%3]
	for side in [-1,1]:
		box(p+Vector3(side*.63,.0,0),Vector3(.084,h,.314),metal)
		box(p+Vector3(0,side*(a-.04),0),Vector3(1.34,.087,.326),metal)
	for j in 5:
		box(p+Vector3(0,-a+.18+(h-.36)*j/4.,0),Vector3(1.21,.055,.062),rust)
	for side in [-1,1]:
		box(p+Vector3(.38*side,.0,.044),Vector3(.039,h-.2,.049),chipped)
	var chars=word.split("\n")
	var unit=(h-.16)/chars.size()
	var gap=seed_id%chars.size()
	for j in chars.size():
		var y=a-.08-unit*(j+.5)
		var b=p+Vector3(0,y,0)
		if j==gap:
			line(b+Vector3(-.57,unit*.39,.11),b+Vector3(-.31,-.23,.1),.044,dark)
			line(b+Vector3(-.31,-.23,.1),b+Vector3(.03,-.39,.18),.034,dark)
			box(b+Vector3(.46,.13,.12),Vector3(.176,unit*.62,.063),glaze,0,-.27)
			continue
		if j==(gap+1)%chars.size() and chars.size()>2:
			box(b+Vector3(-.3,.09,.04),Vector3(.55,unit*.83,.28),glaze,0,.19)
			box(b+Vector3(.33,-.11,.02),Vector3(.44,unit*.64,.22),glaze,0,.32)
			line(b+Vector3(-.56,.36,.19),b+Vector3(-.14,-.27,.2),.024,chipped)
			continue
		box(b,Vector3(1.17,unit*.97,.32),glaze)
		for face in [-1,1]:
			sign3(chars[j],b+Vector3(0,0,.179*face),Color("928b78"),.66,0 if face>0 else PI)
			var crack=b+Vector3(.18,.04,.203*face)
			line(b+Vector3(-.36,unit*.48,.203*face),crack,.038,deep)
			line(crack,b+Vector3(-.17,-unit*.48,.203*face),.036,deep)
			line(crack,b+Vector3(.56,-.17,.203*face),.028,deep)
	var anchor=p+Vector3(-.57,-a,0)
	line(anchor,anchor+Vector3(.22,-.53,.1),.031,dark)
	line(anchor+Vector3(.22,-.53,.1),anchor+Vector3(.09,-.77,.16),.024,dark)
	var foot=Vector3(p.x,.056,p.z)
	box(foot,Vector3(.83,.045,.58),glaze,.39,.042)
	box(foot+Vector3(.22,.024,.32),Vector3(1.21,.068,.071),metal,-.37,.066)
	for i in 15:
		var q=foot+Vector3(rng.randf_range(-.71,.69),rng.randf_range(.006,.057),rng.randf_range(-.97,.91))
		box(q,Vector3(rng.randf_range(.058,.29),.032,rng.randf_range(.08,.27)),[chipped,metal,glaze,deep][i%4],rng.randf()*3.,rng.randf_range(-.32,.32))



func yatai(x,z,word,dye):
	var wood=Color("763d23")
	wall(x,z,3.32,1.43,1.12)
	box(Vector3(x,.52,z),Vector3(3.2,.96,1.34),wood)
	for i in 16:box(Vector3(x-1.5+i*.2,.54,z-.69),Vector3(.158,.86,.036),rust)
	box(Vector3(x,1.02,z),Vector3(3.55,.09,1.76),stone)
	for a in [-1,1]:
		for b in [-1,1]:box(Vector3(x+a*1.52,1.68,z+b*.57),Vector3(.08,1.78,.08),wood)
		box(Vector3(x+a*1.15,.54,z+.72),Vector3(.25,1.08,.12),dark)
		lantern(Vector3(x+a*1.59,1.81,z-.94))
	box(Vector3(x,2.52,z),Vector3(3.89,.16,2.2),tile_roof)
	for j in 7:
		var px=x+(j-3)*.384
		if j!=5:box(Vector3(px,2.19,z-.98),Vector3(.365,.61,.038),dye,0,.033*sin(j))
		box(Vector3(px,1.93,z-1.01),Vector3(.36,.03,.022),paper)
	sign3(word,Vector3(x,2.23,z-1.024),paper,.39,PI)
	box(Vector3(x+.55,1.14,z),Vector3(1.33,.16,.68),dark)
	for j in 9:
		box(Vector3(x+.04+j*.122,1.25,z-.15),Vector3(.021,.017,.74),wood)
		box(Vector3(x+.04+j*.122,1.266,z),Vector3(.08,.063,.33),rust)
	for j in 4:
		var p=Vector3(x-1.21+j*.17,1.2,z-.24)
		box(p,Vector3(.114,.27,.11),steel if j%2 else red)
		box(p+Vector3.UP*.15,Vector3(.068,.086,.07),dark)
	for a in [-1,1]:
		var px=x+a*.81
		solid(px,z-1.35,.27,.27,.49,steel)
		box(Vector3(px,.49,z-1.35),Vector3(.47,.084,.44),dye)

var tile_roof=Color("243036")
func bus_stop(x,z):
	var mint=Color("386361")
	var bag=Color("854427")
	for a in [-1,1]:
		solid(x+a*2.35,z,.12,.12,2.8,mint)
		box(Vector3(x+a*1.17,1.45,z+.02),Vector3(2.28,1.96,.07),pane)
		box(Vector3(x+a*1.46,.25,z-.48),Vector3(.19,.5,.5),steel)
	wall(x,z-.27,4.7,1.,2.55)
	box(Vector3(x,2.78,z-.64),Vector3(5.18,.18,2.06),mint)
	box(Vector3(x,2.47,z-1.54),Vector3(4.85,.54,.11),mint)
	sign3("如 月 神 社 前    ・    03",Vector3(x,2.48,z-1.62),paper,.38,PI)
	for j in 6:
		var px=x-1.76+j*.69
		box(Vector3(px,.54,z-.46),Vector3(.65,.12,.65),mint)
		box(Vector3(px,.82,z-.15),Vector3(.65,.6,.11),mint)
	for j in 4:
		var p=Vector3(x-1.6+j*.94,1.64,z-.076)
		box(p,Vector3(.62,.85,.042),ash_paper if j!=2 else rust,0,j*.029)
		for k in 6:box(p+Vector3(0,.27-.097*k,-.028),Vector3(.45-.03*(k%3),.031,.02),steel)
	for i in 2:
		var p=Vector3(x+1.4-i*.64,.91,z-.51)
		box(p,Vector3(.49,.61,.32),bag if i else dark)
		box(p+Vector3.UP*.331,Vector3(.23,.08,.04),steel)
		for a in [-1,1]:box(p+Vector3(a*.16,0,0),Vector3(.04,.62,.34),stone)

func lived_in():
	yatai(-10.,24.6,"焼 き 鳥",Color("942f23"))
	yatai(-16.,24.6,"お で ん",Color("20345a"))
	bus_stop(14.,25.7)
	bus_stop(28.,25.7)
	var rope=Color("b18754")
	var wood=Color("633121")
	for s in [-1,1]:
		# Votive plaques and fortunes on the two shrine fences.
		var x=s*5.45
		var z=23.8
		for a in [-1,1]:solid(x+a*1.57,z,.16,.18,2.23,wood)
		wall(x,z,3.3,.28,2.2)
		box(Vector3(x,2.29,z),Vector3(3.75,.21,.92),tile_roof)
		for row in 3:
			var y=1.98-row*.46
			box(Vector3(x,y,z),Vector3(3.2,.067,.08),rope)
			for j in 9:
				if (j+row*2+s)%5==0:continue
				var p=Vector3(x-1.32+j*.329,y-.21,z-.08)
				line(p,p+Vector3.UP*.21,.014,paper)
				box(p,Vector3(.285,.219,.066),rope if s<0 else stone,0,.16*sin(j*13+row))
				box(p-Vector3.BACK*.041,Vector3(.08,.113,.016),rust)
		for j in 3:
			var px=s*(4.48+j*1.68)
			var p=Vector3(px,0,18.42)
			solid(px,p.z,.115,.115,3.5,wood)
			shrine_banners.append(AABB(p+Vector3(.34*s-.47,1.18,-.21),Vector3(.94,2.4,.42)))
			box(p+Vector3(.34*s,2.38,0),Vector3(.62,2.08,.042),Color("973626"))
			sign3("奉\n納",p+Vector3(.34*s,2.54,-.04),paper,.42,PI)
		# Power lines, bollards and curbside clutter.
		for j in 4:
			var px=(10+j*10)*s
			solid(px,17.4,.22,.22,6.1,steel)
			box(Vector3(px,5.51,17.4),Vector3(.16,.19,2.4),dark)
			for k in 4:box(Vector3(px,.52+k*.22,17.4),Vector3(.24,.124,.24),rope)
			if j<3:
				for k in [-1,0,1]:
					var p=Vector3(px,5.65,17.4+k*.86)
					var sag=p+Vector3(s*5.,-.78+k*.09,0)
					line(p,sag,.032,dark);line(sag,p+Vector3(s*10.,0,0),.032,dark)
			for k in 6:
				var p=Vector3(px+cos(k*3.)*1.59,.026,17.4+sin(k*4.)*1.19)
				box(p,Vector3(.24,.012,.34),stone if k%2 else ash_paper,k*.63)
		for j in 6:
			var px=(18.4+2.42*j)*s
			solid(px,3.96,1.48,.76,.74,wood if j%2 else steel)
			for k in [-1,1]:box(Vector3(px+.54*k,.39,3.96),Vector3(.067,.81,.82),dark)
		for j in 4:
			var x1=41.72*s
			var z1=16.5+j*1.32
			solid(x1,z1,.41,.42,.13,dark)
			for k in 6:box(Vector3(x1,.16+k*.09,z1),Vector3.ONE*(.31-.04*k),paper if k==3 else rust)
		for j in 8:
			box(Vector3(s*32,.022,18.43+j*.72),Vector3(2.52,.012,.386),ash_paper)
		for z2 in [-12,-28,-44]:
			for j in 5:
				box(Vector3(19.2*s+sin(j)*.83,.023,z2+cos(j*5.)*1.7),Vector3(.26,.012,.39),stone,j*1.4)
	for z in [19.5,24.5]:
		for i in 12:
			var p=Vector3(-2.4+i*.4,3.01-.32*sin(PI*i/12),z)
			line(p,Vector3(p.x+.4,3.01-.32*sin(PI*(i+1)/12),z),.064,rope)
			if i%2:box(p-Vector3.UP*.16,Vector3(.083,.32,.034),paper,0,.29)
var ash_paper=Color("b0a58c")

func south():
	var red=Color("973626")
	var tile=Color("243036")
	var ash=Color("6b6960")
	var gold=Color("c49b52")
	solid(0,34,91,.62,3.8,steel)
	for s in [-1,1]:
		if s>0:solid(45.5,16.5,1.1,34,10,stone)
		else:
			solid(-45.5,8.,1.1,17.,10,stone)
			solid(-45.5,28.5,1.1,10.,10,stone)
		# Two paths around the shuttered row, linked to the market and hospital.
		for j in 3:
			var x=s*(19.+j*5.)
			solid(x,10,4.98,10,5.6+j,ash)
			for k in [-1,1]:
				box(Vector3(x,1.61,10+5.04*k),Vector3(4.21,3.22,.11),steel)
				for i in 12:box(Vector3(x,.23+i*.246,10+5.11*k),Vector3(4.16,.031,.041),dark)
				box(Vector3(x,3.52,10+5.4*k),Vector3(4.93,.18,1.02),red if j==1 else tile)
				box(Vector3(x,3.25,10+5.22*k),Vector3(1.7,.063,.12),paper if j==0 else dark)
			sign3(["古 書","写真館","青 山 米 店"][j],Vector3(x,4.21,15.09),paper,.55)
		for j in 6:
			box(Vector3((33+j*2.15)*s,.013,9.4),Vector3(.082,.02,5.1),stone)
		park(Vector3(38*s,0,9.37),s<0,.07*s)
		for x in [9,18,27,36]:
			solid(x*s,30,7.88,6.8,6.+x*.17,ash)
			for k in 3:
				box(Vector3(x*s,2.1+k*1.94,26.54),Vector3(6.99,1.21,.17),dark)
				for q in [-2,0,2]:box(Vector3(x*s+q,2.1+k*1.94,26.41),Vector3(.1,1.23,.12),steel)
			box(Vector3(x*s,3.27,25.9),Vector3(7.96,.21,1.6),tile)
		for j in 10:box(Vector3((6+j*4)*s,.014,21),Vector3(2,.012,.12),gold)
		for z in [19.5,24.5]:
			solid(s*2.55,z,.38,.38,4.08,red)
			box(Vector3(s*2.55,.44,z),Vector3(.46,.88,.46),dark)
			lantern(Vector3(2.07*s,2.44,z))
		for z in [26.9,29.3]:
			solid(3.55*s,z,.52,.52,1.03,ash)
			box(Vector3(3.55*s,1.24,z),Vector3(.43,.48,.43),paper)
			box(Vector3(3.55*s,1.54,z),Vector3(.85,.15,.85),tile)
	for z in [19.5,24.5]:
		for y in [3.38,4.04]:box(Vector3(0,y,z),Vector3(7.1,.24,.34),red)
		box(Vector3(0,4.25,z),Vector3(7.95,.21,.56),tile)
		box(Vector3(0,3.69,z),Vector3(.68,.94,.46),dark)
		sign3("稲荷",Vector3(0,3.72,z-.244),gold,.26,PI)
	for i in 18:box(Vector3(0,.018,18+i*.67),Vector3(3.7,.032,.64),ash if i%2 else steel)
	solid(0,32,8,3,4,Color("552b21"))
	for i in range(-9,10):box(Vector3(i*.36,1.71,30.39),Vector3(.087,3.42,.22),red)
	for j in 8:box(Vector3(0,3.67+.21*j,31.9),Vector3(10.-j*.38,.26,6.-j*.69),tile)
	for x in [-2,2]:lantern(Vector3(x,2.64,29.6))
	box(Vector3(0,4.66,19.5),Vector3(3.82,.7,.21),tile)
	sign3("南 参 道",Vector3(0,4.66,19.38),paper,.48,PI)










