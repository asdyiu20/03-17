extends RefCounted

# Architectural dressing only. Nothing here participates in pathfinding.
const BLACK = Color("10181e")
const BLUE = Color("2a454d")
const SLATE = Color("4c6466")
const FROST = Color("93e1ec")
const BONE = Color("bab49d")
const TICKET = Color("f7c373")
const STOP = Color("ff6637")
const U = Vector3.UP
const R = Vector3.RIGHT

func build(city):
	_concourse(city)
	_clock(city)
	_trusses(city)
	for side in [-1,1]:
		_train(city,side)
		_platform(city,side)

func _clock(city):
	# A station clock stopped at 03:17. Hands and tick marks are geometry.
	var hub=Vector3(80,6.34,-12.86)
	for i in 32:
		var t=TAU*i/32.
		var dir=Vector3(sin(t),cos(t),0)
		city.box(hub+dir*.43,Vector3(.191,.925,.14),BLACK,0,-t)
		city.box(hub+dir*.94,Vector3(.191,.125,.23),SLATE,0,-t)
		city.box(hub+dir*.866+Vector3.BACK*.125,Vector3(.175,.037,.034),FROST,0,-t)
	for i in 12:
		var t=TAU*i/12.
		city.box(hub+Vector3(.725*sin(t),.725*cos(t),.12),Vector3(.053,.21 if i%3==0 else .109,.038),FROST,0,-t)
	var p=hub+Vector3.BACK*.157
	for t in [TAU*17./60.,TAU*(3.+17./60.)/12.]:
		city.line(p,p+Vector3(sin(t),cos(t),0)*(.68 if t>1.75 else .493),.064,TICKET)
	city.box(p,Vector3(.153,.153,.104),STOP,0,.785)
	for side in [-1,1]:
		city.line(hub+R*side*.96,Vector3(80+side*7.7,6.34,-12.25),.15,BLUE)
		city.line(hub+R*side*1.71,Vector3(80+side*2.7,7.44,-12.82),.12,BLUE)
		city.box(Vector3(80+side*2.2,5.63,-13.02),Vector3(2.27,.064,.05),FROST)

func _concourse(city):
	# Frame the original shutter and retain its destination lettering.
	for s in [-1,1]:
		var x=80+s*2.74
		city.box(Vector3(x,2.58,-13.14),Vector3(.31,5.16,.19),BLACK)
		city.box(Vector3(x,2.34,-13.028),Vector3(.074,3.8,.046),FROST)
		for j in 5:
			city.box(Vector3(x,.23+j*.25,-12.996),Vector3(.355,.118,.043),TICKET if j%2==0 else BLACK,0,-.46*s)
		for j in 3:
			city.box(Vector3(80+s*(.64+.81*j),2.65,-13.216),Vector3(.073,2.82,.094),BLUE)
		city.box(Vector3(80+s*5.49,1.04,-13.18),Vector3(4.72,.23,.09),BLUE)
		city.box(Vector3(80+s*5.49,1.24,-13.15),Vector3(4.72,.053,.08),BONE)
		var board=Vector3(80+s*4.85,4.27,-10.65)
		for k in [-1,1]:
			city.box(board+Vector3(k*1.43,1.82,0),Vector3(.049,2.71,.05),SLATE)
		city.box(board,Vector3(4.12,1.32,.19),SLATE)
		city.box(board+Vector3.BACK*.103,Vector3(4.,1.21,.04),BLACK)
		city.box(board+Vector3(0,.485,.137),Vector3(3.92,.095,.028),FROST if s<0 else TICKET)
		city.sign3("03:17 　最 終" if s<0 else "回 送　　03",board+Vector3(0,.139,.149),TICKET,.385)
		city.sign3("各駅停車　 上野方面" if s<0 else "運転見合せ　 入線禁止",board+Vector3(0,-.286,.153),BONE,.195)
		# The opposite end is a tiled transfer hall with a dark service gate.
		city.box(Vector3(80+4.65*s,2.04,13.61),Vector3(6.41,4.08,.182),BLUE)
		for j in 10:
			city.box(Vector3(80+4.65*s,.18+j*.381,13.504),Vector3(6.4,.352,.052),SLATE)
		city.box(Vector3(80+s*4.65,2.4,13.452),Vector3(6.4,.23,.052),BLACK)
		city.box(Vector3(80+s*4.65,2.35,13.41),Vector3(6.39,.05,.044),TICKET)
		city.box(Vector3(80+s*4.65,3.05,13.423),Vector3(4.72,.7,.08),BLACK)
		city.sign3("乗り換え　→" if s<0 else "←　中央改札口",Vector3(80+s*4.65,3.05,13.345),FROST,.385,PI)
		city.box(Vector3(80+s*.69,1.7,13.578),Vector3(1.34,3.4,.31),BLACK)
		city.box(Vector3(80+s*.69,2.1,13.397),Vector3(.99,1.3,.07),SLATE)
		city.line(Vector3(80+s*1.28,.82,13.296),Vector3(80-s*1.28,2.34,13.296),.104,TICKET)
	city.box(Vector3(80,3.84,13.445),Vector3(3.04,.69,.19),BLACK)
	city.sign3("出 口   /   EXIT",Vector3(80,3.84,13.284),TICKET,.35,PI)
	city.box(Vector3(80,4.476,-13.16),Vector3(5.5,.1,.18),SLATE)

func _trusses(city):
	for i in 8:
		var z=-12.25+i*3.5
		city.box(Vector3(80,5.988,z),Vector3(15.53,.145,.16),BLUE)
		for s in [-1,1]:
			var x=80+s*4.42
			city.line(Vector3(80+s*7.48,4.18,z),Vector3(80+s*5.42,5.937,z),.12,SLATE)
			city.box(Vector3(x,5.735,z),Vector3(.23,.565,.174),BLACK)
			city.box(Vector3(x,5.375,z),Vector3(.47,.19,2.43),SLATE)
			for k in [-1,1]:
				city.box(Vector3(x+k*.124,5.235,z),Vector3(.085,.089,2.26),FROST if (i+s)%3!=0 else BLACK)
			if i==7:continue
			var start=Vector3(80+s*.63,6.19,z)
			var bend=start+Vector3(0,-.61,1.75)
			city.line(start,bend,.046,BLACK)
			city.line(bend,start+Vector3.BACK*3.5,.046,BLACK)
	for x in [-5.6,-2.36,2.36,5.6]:
		city.box(Vector3(80+x,6.86,0),Vector3(.203,.31,27.7),SLATE)
		city.box(Vector3(80+x,6.69,0),Vector3(.31,.041,27.7),BLUE)

func _train(city,s):
	var x=80+s*7.792
	for j in 12:
		var z=-12.65+j*2.29
		if j%3==0:
			city.box(Vector3(x,1.64,z),Vector3(.035,3.09,.043),BLACK)
			city.box(Vector3(x,2.998,z),Vector3(.044,.094,1.816),BLUE)
			city.box(Vector3(x,3.173,z),Vector3(.035,.076,.29),STOP if j==3 else SLATE)
		else:
			city.box(Vector3(x+s*.146,1.38,z),Vector3(.06,.046,2.28),BONE)
			city.box(Vector3(x+s*.159,.46,z),Vector3(.054,.14,2.28),BLUE)
		if j==1 or j==7:
			city.sign3("モハ  03 - 17",Vector3(x,.896,z),BONE,.165,-s*PI/2)
	for j in 8:
		var z=-12.25+j*3.5
		var p=Vector3(80+s*7.7,0,z)
		city.box(p+U*.21,Vector3(.5,.42,.55),BLUE)
		for k in 3:
			city.box(p+U*(.7+.23*k),Vector3(.376,.114,.4),BONE if k!=1 else BLACK)
		city.box(p+U*3.92,Vector3(.48,.16,.63),SLATE)
		city.box(p+Vector3(-s*.205,2.16,0),Vector3(.09,1.43,.327),BLACK)
		city.box(p+Vector3(-s*.27,2.83,0),Vector3(.05,.074,.294),FROST)
		if j%2==0:city.sign3("如\n月",p+Vector3(-s*.277,2.15,0),BONE,.243,-s*PI/2)

func _platform(city,s):
	# Thin printed markings and debris stay below the boots.
	for j in 27:
		var z=-13.+j
		city.box(Vector3(80+s*6.53,.012,z),Vector3(.42,.009,.947),BLUE)
		city.box(Vector3(80+s*6.53,.019,z),Vector3(.275,.008,.088),BONE)
		if j%3==1:
			city.box(Vector3(80+s*3.34,.011,z),Vector3(.051,.008,1.41),BONE)
	for z in [-9.2,-2.2,4.8,11.8]:
		for k in [-1,1]:
			city.line(Vector3(80+s*5.45,.025,z+k*.344),Vector3(80+s*5.95,.025,z),.036,BONE)
	for j in 8:
		var z=-12.25+j*3.5
		if (j+s)%3==0:continue
		for i in 4:
			var p=Vector3(80+s*(4.45+.13*sin(i*7.+j)),.009+i*.003,z+.205*cos(i*4.))
			city.box(p,Vector3(.14+.13*sin(i*3.4),.004,.42+.14*i),SLATE,i*.029)
	var rng=RandomNumberGenerator.new()
	rng.seed=1234+s
	for j in 24:
		var p=Vector3(80+s*rng.randf_range(3.8,6.06),.021,rng.randf_range(-12.,12.))
		city.box(p,Vector3(.134,.005,.204),BONE if j%4 else BLUE,rng.randf_range(0.,PI))
