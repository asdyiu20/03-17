extends RefCounted

# Dress the existing envelope; no changes to the navigation or collision map.
const INK=Color("20272d")
const GREEN=Color("356358")
const TIN=Color("70827b")
const BRASS=Color("bc9056")
const OXIDE=Color("963429")
const CLOTH=Color("b23232")
const SILVER=Color("bac2b6")
const BLUE=Color("24446c")
const LIGHT=Color("e5cf99")
const OFF=Color("424b50")
var c

func build(city):
	c=city
	terminal()
	viaduct()
	shopfronts()
	# A trail of abandoned commuter umbrellas from the crossing to the station.
	var cloth=SurfaceTool.new()
	cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in [[-2.8,-1.23,.56], [4.1,-13.1,-.62],[-5.48,-23.96,2.1],[4.15,-35.52,.8],[-1.95,-53.41,-.46],[3.16,-57.93,2.8]]:
		umbrella(cloth,Vector3(row[0],.024,row[1]),row[2])
	var prop=MeshInstance3D.new()
	prop.mesh=cloth.commit()
	var fabric=StandardMaterial3D.new()
	fabric.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	fabric.vertex_color_use_as_albedo=true
	fabric.cull_mode=BaseMaterial3D.CULL_DISABLED
	prop.material_override=fabric
	prop.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	c.add_child(prop)

func terminal():
	# Copper relief and a stepped gable enclosing the stopped station clock.
	c.box(Vector3(0,5.51,-63.44),Vector3(10.73,1.77,.062),INK)
	c.box(Vector3(0,7.99,-63.29),Vector3(11.6,3.2,.46),GREEN)
	for i in 12:
		c.box(Vector3(0,9.58+i*.21,-63.37),Vector3(12.1-i*1.03,.22,.71),GREEN)
	for s in [-1,1]:
		var apex=Vector3(0,12.12,-62.87)
		var eave=Vector3(6.6*s,9.45,-62.87)
		c.line(apex,eave,.28,INK)
		c.line(apex+Vector3.UP*.15,eave+Vector3.UP*.15,.106,TIN)
		c.line(apex-Vector3.UP*.24,eave-Vector3.UP*.24,.08,BRASS)
		for j in 4:
			var p=Vector3((2.12+j*.96)*s,8.0,-63.)
			c.box(p,Vector3(.88,2.52,.185),INK)
			c.box(p+Vector3.BACK*.104,Vector3(.72,2.33,.092),TIN if j==0 or (s<0 and j==2) else OFF)
			c.box(p+Vector3.BACK*.17,Vector3(.05,2.42,.036),INK)
			for k in [-.62,.62]:c.box(p+Vector3(0,k,.17),Vector3(.79,.055,.036),INK)
		var pier=Vector3(5.36*s,7.06,-62.94)
		c.box(pier,Vector3(.5,5.36,.74),TIN)
		for k in [-2.26,1.89,2.42]:c.box(pier+Vector3.UP*k,Vector3(.78,.24,.89),GREEN)
		# Two shaded bays and hanging departure screens under the existing canopy.
		var bay=Vector3(s*3.94,1.96,-63.23)
		c.box(bay,Vector3(1.95,3.54,.21),OFF)
		for j in 4:c.box(bay+Vector3(-.72+j*.48,-.17,.155),Vector3(.367,2.59,.096),INK)
		c.box(bay+Vector3(0,1.03,.27),Vector3(1.89,.59,.19),OXIDE)
		c.sign3("運 転 見 合 せ",bay+Vector3(0,1.03,.396),LIGHT,.218)
		for x in [2.98,5.]:
			var p=Vector3(s*x,2.03,-62.)
			c.box(p,Vector3(.505,4.14,.525),GREEN)
			for h in [-1.76,1.65]:
				c.box(p+Vector3.UP*h,Vector3(.653,.46,.649),TIN)
			c.line(p+Vector3(0,.64,.18),p+Vector3(0,1.92,1.86),.128,INK)
			c.box(p+Vector3(0,.19,.28),Vector3(.376,.87,.024),SILVER)
			c.box(p+Vector3(0,.49,.3),Vector3(.34,.14,.026),OXIDE)
		for x in [1.32,3.88]:
			c.box(Vector3(x*s,3.92,-61.34),Vector3(1.84,.17,.48),INK)
			c.box(Vector3(x*s,3.826,-61.34),Vector3(1.57,.026,.29),LIGHT if x<2 else SILVER)
		# The gate geometry stays behind the existing z=-61.5 level boundary.
		for x in [1.23,2.29]:
			var gate=Vector3(x*s,.53,-62.52)
			c.box(gate,Vector3(.34,1.05,1.39),TIN)
			c.box(gate+Vector3.UP*.49,Vector3(.38,.17,1.43),INK)
			c.box(gate+Vector3(0,.318,.708),Vector3(.28,.136,.04),CLOTH)
			c.box(gate+Vector3(0,.322,.74),Vector3(.16,.037,.036),LIGHT)
		for j in 4:
			var p=Vector3((1.14+.52*j)*s,1.58,-63.08)
			c.box(p,Vector3(.074,3.21,.075),TIN)
	c.box(Vector3(0,4.23,-59.93),Vector3(13.45,.49,.225),GREEN)
	c.box(Vector3(0,4.49,-59.93),Vector3(13.48,.06,.24),BRASS)
	c.box(Vector3(0,4.22,-59.78),Vector3(4.09,.45,.11),INK)
	c.sign3("K I S A R A G I     /     南 口",Vector3(0,4.22,-59.709),LIGHT,.238)
	c.box(Vector3(0,6.45,-62.94),Vector3(11.7,.17,.56),BRASS)
	var hub=Vector3(0,8.72,-62.81)
	for i in 12:
		var r=i*PI/12.
		c.box(hub,Vector3(.44,3.43,.319),INK,0,r)
		c.box(hub+Vector3.BACK*.179,Vector3(.41,3.12,.117),BRASS,0,r)
		c.box(hub+Vector3.BACK*.253,Vector3(.37,2.91,.067),LIGHT,0,r)
		var d=Vector3(sin(2*r),cos(2*r),0)
		c.line(hub+d*1.06+Vector3.BACK*.32,hub+d*1.34+Vector3.BACK*.32,.081,INK)
	for hand in [[17./60.,1.22,.079],[(3.+17./60.)/12.,.81,.135]]:
		var a=hand[0]*TAU
		var m=hub+Vector3.BACK*.39
		var d=Vector3(sin(a),cos(a),0)
		c.line(m-d*.18,m+d*hand[1],hand[2],INK)
	c.box(hub+Vector3.BACK*.49,Vector3(.211,.211,.09),OXIDE,0,PI/4)

func viaduct():
	# Exposed steelwork and a detached pantograph on the parked train.
	for s in [-1,1]:
		for z in [-31.,-36.]:
			var p=Vector3(5.6*s,0,z)
			for h in [.22,1.27,4.79]:
				c.box(p+Vector3.UP*h,Vector3(1.787,.32,1.52),INK)
			var label_p=p+Vector3(0,2.72,.746)
			c.box(label_p,Vector3(1.56,2.22,.075),GREEN)
			c.sign3("西口" if s<0 else "東口",label_p+Vector3(0,.57,.062),LIGHT,.413)
			c.sign3("←" if s<0 else "→",label_p+Vector3(0,-.126,.062),LIGHT,.668)
			c.sign3("市 場" if s<0 else "病 院",label_p+Vector3(0,-.733,.062),SILVER,.27)
		for i in 3:
			c.line(Vector3(s*(2.68+i*.35),5.04,-30.88),Vector3(s*(2.68+i*.35),5.04,-36.15),.138,OFF)
		for z in [-32.21,-34.85]:
			c.line(Vector3(4.76*s,3.09,z),Vector3(2.93*s,5.93,z),.181,OFF)
			c.line(Vector3(4.76*s,3.09,z),Vector3(5.6*s,3.09,-31. if z> -33 else -36.),.13,INK)
		for h in [5.06,6.06]:c.box(Vector3(s*3.2,h,-30.56),Vector3(6.48,.115,.347),TIN)
		for j in range(1,6):
			c.box(Vector3(j*s,5.55,-30.51),Vector3(.083,.935,.141),OXIDE)
		c.line(Vector3(0,10.48,-33.5),Vector3(s*1.06,11.33,-33.5),.091,INK)
		c.line(Vector3(s*1.06,11.33,-33.5),Vector3(0,12.01,-33.5),.074,INK)
	c.line(Vector3(-7.,12.,-33.5),Vector3(7.,12.,-33.5),.045,INK)
	c.box(Vector3(0,5.52,-30.31),Vector3(3.84,.743,.16),BLUE)
	c.sign3("↑   如 月 駅    30 m",Vector3(0,5.55,-30.216),LIGHT,.368)
	c.box(Vector3(0,5.17,-30.216),Vector3(3.75,.058,.048),BRASS)
	# Emergency call box on the inbound pillar.
	var cab=Vector3(-5.59,.83,-30.08)
	c.box(cab,Vector3(.84,1.46,.34),OXIDE)
	c.box(cab+Vector3.BACK*.176,Vector3(.71,1.31,.064),CLOTH)
	c.sign3("消 火 栓",cab+Vector3(0,.35,.226),LIGHT,.167)
	c.box(cab+Vector3(.23,-.1,.24),Vector3(.05,.21,.066),INK)

func shopfronts():
	for s in [-1,1]:
		for z in [-23.,-41.]:
			# Slim second-floor residential balconies with corrugated sunshades.
			var clr=GREEN if (z== -23.)==(s<0) else OXIDE
			var p=Vector3(s*6.79,4.,z)
			c.box(p,Vector3(.89,.151,8.52),OFF)
			for k in [-1,1]:
				var window=p+Vector3(s*.23,1.42,k*2.39)
				c.box(window,Vector3(.093,2.14,3.54),INK)
				for i in 4:
					c.box(window+Vector3(-s*.072,.03,i*.85-1.28),Vector3(.085,1.92,.767),TIN if k==s and i==1 else OFF)
			c.box(p+Vector3(-s*.47,1.11,0),Vector3(.085,.069,8.63),TIN)
			c.box(p+Vector3(-s*.47,.39,0),Vector3(.063,.56,8.62),clr)
			for i in 17:
				c.box(p+Vector3(-s*.47,.61,i*.518-4.14),Vector3(.061,1.12,.061),TIN)
			c.box(p+Vector3(-s*.27,2.54,0),Vector3(1.46,.209,8.73),OFF,0,s*.14)
			c.box(p+Vector3(-s*.96,2.37,0),Vector3(.08,.27,8.73),clr)
			c.box(p+Vector3(-s*.9,2.23,-1.7),Vector3(.093,.1,3.76),TIN)
			for k in [-1,1]:
				var v=p+Vector3(-s*.83,1.33,k*4.06)
				c.line(v-Vector3.UP*1.17,v+Vector3.UP*1.1,.105,OFF)
			# Weathered route enamel on the side nearest the approach.
			var q=p+Vector3(-s*.81,-1.08,1.93)
			c.box(q,Vector3(1.43,.97,.135),INK)
			c.box(q+Vector3.BACK*.093,Vector3(1.30,.84,.072),clr)
			c.sign3(("薬" if s<0 else "整 備") if z== -23. else ("珈 琲" if s<0 else "駅 務"),q+Vector3.BACK*.141,LIGHT,.43 if s<0 and z== -23. else .331)
			c.box(q+Vector3(0,-.397,.141),Vector3(1.29,.069,.043),BRASS)
	# Torn notices wrapped around the existing lamp posts.
	for pos in [Vector3(-5.13,0,1),Vector3(5.13,0,-12),Vector3(-5.13,0,-25),Vector3(5.13,0,-38)]:
		for i in 2:
			var p=pos+Vector3(.044*i,1.35+.37*i,.193)
			c.box(p,Vector3(.303,.44,.03),SILVER,0,.146-i*.25)
			c.box(p+Vector3(0,.146,.022),Vector3(.25,.06,.02),OXIDE,0,.146-i*.25)
			for j in 3:c.box(p+Vector3(0,-.067*j,.024),Vector3(.21,.024,.02),INK,0,.146-i*.25)

func umbrella(st,p,angle):
	var axis=Vector3(sin(angle),0,cos(angle))
	var side=Vector3(cos(angle),0,-sin(angle))
	var center=p+Vector3.UP*.358
	var tip=center-axis*.229
	var handle=center+axis*.57-Vector3.UP*.185
	c.line(tip,handle,.018,TIN)
	c.line(handle,handle+side*.095,.025,INK)
	c.line(handle+side*.095,handle+side*.095-axis*.064,.025,INK)
	for i in 10:
		if i==6:continue
		var t=TAU*i/10.
		var u=TAU*(i+1)/10.
		var outer=center+side*cos(t)*.432+Vector3.UP*sin(t)*.326
		var next=center+side*cos(u)*.432+Vector3.UP*sin(u)*.326
		var a=tip.lerp(outer,.67)-axis*.055
		var b=tip.lerp(next,.67)-axis*.055
		st.set_color([Color("832024"),Color("5b1d22"),Color("97312b")][i%3])
		for v in [tip,a,b,a,outer,next,a,next,b]:st.add_vertex(v)
		c.line(tip,a,.009,INK);c.line(a,outer,.009,INK)
