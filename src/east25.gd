extends RefCounted

# East spillway / 水門. World-space landmarks shared with the map and combat director.
const CENTER=Vector3(76,0,-68)
const ARENA=Rect2(64,-80,24,24)
const LOOT=[Vector3(55,.4,-25),Vector3(76,.4,-47),Vector3(54,.4,-76),Vector3(88,.4,-31)]
const INK=Color("181e27")
const GREEN=Color("306560")
const WHITE=Color("dfd6b8")
const MAROON=Color("8c372b")
const SAND=Color("b89569")
const GOLD=Color("ffb64f")
const ICE=Color("89e4de")
const RED=Color("f23e23")
const CEMENT=Color("7c7b76")
const SLATE=Color("374451")
const WOOD=Color("604134")
const PALE=Color("9aa49a")
const TIDE=Color("1c383f")
var c
var r=RandomNumberGenerator.new()

func build(city):
	c=city
	r.seed=250317
	# All thresholds flush. The two roads on the west side line up with the hospital gates.
	c.box(Vector3(69,-.149,-51),Vector3(44,.31,70),Color("545a58"))
	perimeter()
	canal()
	floodgate()
	auction()
	kiosk(55.,-25.,0)
	kiosk(76.,-47.,1)
	kiosk(54.,-76.,2)
	for p in [Vector2(53,-38.7),Vector2(58,-38.7),Vector2(54,-51),Vector2(73,-36.8),Vector2(83,-36.8)]:
		stall(p.x,p.y,int(p.x)%3)
	ice_plant()
	skyline()
	delivery(85.45,-44.12)
	markings()
	evacuation()
	for z in [-43.,-34.5]:
		for i in 12:
			if i in [3,9]:continue
			c.box(Vector3(48.4+i*.52,.015,z),Vector3(.228,.012,2.4),CEMENT)
		for s in [-1,1]:
			c.box(Vector3(54.5,.012,z+s*1.72),Vector3(14.1,.009,.092),SAND)
		c.box(Vector3(47.06,3.54,z),Vector3(.15,.83,4.6),GREEN)
		c.sign3("救急口    ◀    西",Vector3(47.16,3.54,z),WHITE,.47,PI*.5)
	for p in [Vector2(49.4,-20),Vector2(60.2,-28),Vector2(60.2,-49),Vector2(49.4,-64),Vector2(60.2,-72),Vector2(87,-53),Vector2(87,-36),Vector2(72,-20)]:
		lamp(p.x,p.y)
	for i in 160:
		var x=r.randf_range(48,90)
		var z=r.randf_range(-84.,-17.)
		if ARENA.has_point(Vector2(x,z)):continue
		c.box(Vector3(x,.022,z),Vector3(.12,.008,r.randf_range(.15,.46)),[PALE,WOOD,SLATE][i%3],r.randf_range(-3.,3.))
	for k in 3:
		var z=-23.3-15.*k
		wire(Vector3(47.1,7.8,z),Vector3(90.,6.4,z-3.1),1.87)
		wire(Vector3(47.1,7.9,z+.29),Vector3(90.,6.58,z-3.),1.61)

func wire(a,b,dip):
	var v=a
	for j in range(1,13):
		var next=a.lerp(b,j/12.)-Vector3.UP*dip*sin(PI*j/12.)
		c.line(v,next,.029,INK)
		v=next

func lamp(x,z):
	c.solid(x,z,.27,.27,4.47,SLATE)
	c.box(Vector3(x,4.45,z),Vector3(.76,.19,.68),INK)
	c.box(Vector3(x,4.22,z),Vector3(.53,.32,.49),GOLD)
	c.box(Vector3(x,4.03,z),Vector3(.58,.095,.54),SLATE)
	for j in 4:c.box(Vector3(x,.33+j*.23,z),Vector3(.29,.084,.29),SAND)

func perimeter():
	# Closed back lots. East facade steps up around the pump hall.
	c.solid(47.,-70.05,1.,31.9,8.2,SLATE)
	c.solid(69.,-85.5,44.,1.,8.34,CEMENT)
	c.solid(68.5,-16.5,45.,1.,10.4,SLATE)
	c.solid(90.5,-51.,1.,70.,7.4,SLATE)
	for i in 8:
		var z=-21.5-8.42*i
		var h=r.randf_range(7.6,17.)
		c.box(Vector3(90.75,h*.5,z),Vector3(1.,h,8.22),CEMENT)
		for j in 5:
			var y=1.6+j*2.7
			if y+1.>h:break
			c.box(Vector3(89.91,y+.9,z),Vector3(.24,.13,8.2),INK)
			for k in 4:
				var p=Vector3(89.93,y,z+1.89*k-2.85)
				c.box(p,Vector3(.18,1.42,1.67),INK)
				c.box(p-Vector3.RIGHT*.11,Vector3(.06,1.21,1.46),SAND if r.randf()<.042 else TIDE)
				c.box(p-Vector3.RIGHT*.16,Vector3(.04,1.22,.06),INK)
		for j in 3:
			c.box(Vector3(90.25,h+.2+j*.24,z),Vector3(.16,.095,8.27),INK)
		c.box(Vector3(89.83,h*.5,z-4.1),Vector3(.26,h,.22),MAROON)
	for i in 5:
		for j in 3:
			var p=Vector3(47.56,1.71+j*2.5,-57.6-i*6.05)
			c.box(p,Vector3(.16,1.37,5.21),INK)
			for k in 5:
				c.box(p+Vector3(.09,0,1.025*k-2.05),Vector3(.06,1.14,.91),TIDE if r.randf()<.91 else SAND)
	for i in 6:
		var x=50.9+i*6.49
		c.box(Vector3(x,1.66,-17.05),Vector3(5.88,3.32,.15),INK)
		for j in 10:c.box(Vector3(x,.19+j*.318,-17.14),Vector3(5.57,.289,.055),CEMENT if j%5 else MAROON)
		c.box(Vector3(x,4.16,-17.49),Vector3(6.48,.22,1.4),WOOD)
		for j in 3:c.box(Vector3(x,5.4+j*1.51,-17.05),Vector3(5.84,1.1,.1),TIDE)


func canal():
	# One continuous collider for each stretch of fenced water; both approaches stay clear.
	for span in [[-55.,-45.5],[-40.5,-36.95],[-32.,-25.],[-21.,-17.]]:
		var a=span[0];var b=span[1]
		var depth=b-a
		var mid=(a+b)*.5
		c.wall(65.,mid,6.12,depth,1.08)
		c.box(Vector3(65.,.011,mid),Vector3(6.,.009,depth),TIDE)
		for j in int(depth*7.):
			var p=Vector3(r.randf_range(62.52,67.48),.02,r.randf_range(a+.12,b-.12))
			c.box(p,Vector3(r.randf_range(.15,.83),.008,.038),[SLATE,GREEN,CEMENT][j%3],.09)
		for side in [-1,1]:
			var x=65.+side*2.9
			c.box(Vector3(x,.13,mid),Vector3(.32,.26,depth),CEMENT)
			for k in range(ceili(depth/1.53)+1):
				var z=lerpf(a+.09,b-.09,k/ceilf(depth/1.53))
				c.box(Vector3(x,.59,z),Vector3(.121,1.17,.131),SLATE)
				c.box(Vector3(x,1.17,z),Vector3(.139,.086,.146),SAND)
			for y in [.49,.74,1.04]:c.box(Vector3(x,y,mid),Vector3(.067,.068,depth),INK)
		for z in [a,b]:
			c.box(Vector3(65.,.13,z),Vector3(6.11,.26,.23),CEMENT)
			for i in 12:c.box(Vector3(62.25+i*.5,.663,z),Vector3(.065,.876,.068),SLATE)
			for y in [.51,1.07]:
				c.box(Vector3(65.,y,z),Vector3(5.95,.075,.088),SAND if y>1. else INK)
	for z in [-43.,-34.5,-23.]:
		var d=3.72 if z== -23. else 4.63
		c.box(Vector3(65,.012,z),Vector3(6.45,.012,d),WOOD)
		for i in 24:c.box(Vector3(61.94+i*.266,.021,z),Vector3(.245,.007,d),SLATE if i%7 else GREEN)
		for x in [61.97,68.03]:
			c.box(Vector3(x,.03,z),Vector3(.122,.013,d),SAND)
	# Capsized timber punt and a net draped onto the railing.
	for z in [-50.2,-28.4]:
		var x=64.7 if z< -40 else 66.3
		c.box(Vector3(x,.183,z),Vector3(1.43,.31,4.07),WOOD,-.2,.17)
		for k in [-1,1]:
			c.box(Vector3(x+k*.66,.41+k*.11,z+k*.13),Vector3(.105,.181,4.06),SAND,-.2,.17)
		for n in 5:c.box(Vector3(x+.148*n-.3,.38,z-.71*n+1.42),Vector3(1.41,.092,.147),SLATE,-.2,.17)
		c.line(Vector3(x,.48,z+1.6),Vector3(62.,1.04,z+2.17),.043,SAND)
	for row in 2:
		var x=62.+row*6.
		c.box(Vector3(x,1.55,-54.78),Vector3(.3,3.1,.3),INK)
		c.box(Vector3(x,3.21,-54.78),Vector3(.38,.31,.38),RED)
	c.box(Vector3(65,2.4,-54.78),Vector3(5.96,.68,.14),MAROON)
	c.sign3("増 水 中     /     危 険",Vector3(65,2.4,-54.69),WHITE,.47)

func floodgate():
	# Radial spillway flywheel is visible above the roofs from both approaches.
	var hub=Vector3(76.,6.57,-82.49)
	c.solid(76.,-83.89,17.4,2.37,11.44,TIDE)
	for i in 15:
		c.box(Vector3(68.32+i*1.1,5.38,-82.63),Vector3(.97,10.72,.1),SLATE if i%3 else CEMENT)
	for i in 5:
		c.box(Vector3(76.,1.36+i*2.13,-82.46),Vector3(16.83,.23,.23),INK)
	# Capsule around the protruding axle; its front face has a visible grate.
	c.wall(76.,-82.38,11.28,1.12,5.)
	for i in 14:
		c.box(Vector3(70.77+i*.806,.592,-81.97),Vector3(.753,1.18,.27),SLATE if i%2 else MAROON)
		c.box(Vector3(70.77+i*.806,.847,-81.82),Vector3(.275,.52,.06),SAND,0,-.52)
	for i in 36:
		var theta=TAU*i/36.
		var dir=Vector3(sin(theta),cos(theta),0.)
		c.box(hub+dir*4.32+Vector3.BACK*.34,Vector3(.804,.33,.366),MAROON,0,-theta)
		c.box(hub+dir*4.55+Vector3.BACK*.37,Vector3(.824,.112,.39),SAND if i%3 else WOOD,0,-theta)
		if i%3==0:
			c.box(hub+dir*2.38+Vector3.BACK*.34,Vector3(.228,3.63,.18),MAROON,0,-theta)
			c.box(hub+dir*4.32+Vector3.BACK*.573,Vector3(.128,.128,.09),INK,0,-theta)
		c.box(hub+dir*.71+Vector3.BACK*.37,Vector3(.14,.43,.48),MAROON,0,-theta)
	c.box(hub+Vector3.BACK*.43,Vector3(1.15,1.15,.42),INK,0,.785)
	c.box(hub+Vector3.BACK*.692,Vector3(.49,.49,.108),RED,0,.785)
	for s in [-1,1]:
		var x=76.+s*8.46
		c.solid(x,-83.66,2.15,3.73,15.,CEMENT)
		c.box(Vector3(x,13.47,-81.75),Vector3(1.52,2.16,.19),MAROON)
		c.sign3("東" if s<0 else "四",Vector3(x,13.47,-81.63),WHITE,1.16)
		c.box(Vector3(x,15.31,-83.42),Vector3(.43,.58,.47),RED)
		for j in 17:
			c.box(Vector3(x,1.08+j*.647,-81.728),Vector3(1.31,.27,.15),SLATE if j%5 else SAND)
		for j in 4:
			c.box(Vector3(x+.03,3.6+j*2.4,-81.584),Vector3(.37,.154,.23),GOLD if j==0 else INK)
	c.box(Vector3(76.,12.32,-83.23),Vector3(17.,1.27,2.68),INK)
	c.box(Vector3(76.,13.39,-82.23),Vector3(16.31,.101,.1),SLATE)
	for j in 26:c.box(Vector3(68.46+j*.61,13.1,-82.23),Vector3(.065,.68,.1),MAROON)
	c.sign3("如 月 第 四 排 水 機 場",Vector3(76.,12.32,-81.84),WHITE,.79)
	for j in 40:
		var angle=TAU*j/40.
		var p=CENTER+Vector3(7.6*sin(angle),.019,7.6*cos(angle))
		c.box(p,Vector3(1.1,.01,.095),SAND if j%5 else WHITE,angle)
	for s in [-1,1]:
		for i in 12:
			c.box(Vector3(76.+9.7*s,.016,-79.+i*2.04),Vector3(.376,.012,1.46),INK)
			for j in 5:c.box(Vector3(76.+9.7*s,.026,-79.52+i*2.04+j*.26),Vector3(.36,.009,.048),CEMENT)
	for i in 80:
		var x=r.randf_range(67.,85.)
		var z=r.randf_range(-80.,-56.)
		c.box(Vector3(x,.012,z),Vector3(r.randf_range(.19,1.07),.01,.058),GREEN if i%3 else SLATE,r.randf_range(-.07,.07))


func kiosk(x,z,id):
	var shell=[WOOD,GREEN,SLATE][id]
	var words=["市場食堂","仲卸  二番","水門管理室"]
	# Cross-plan rooms; doors on all four sides stay at least 3.2 m wide.
	c.box(Vector3(x,.011,z),Vector3(8.56,.009,7.44),WOOD if id==0 else SLATE)
	for s in [-1,1]:
		for t in [-1,1]:
			c.solid(x+4.19*s,z+2.665*t,.18,2.13,4.14,shell)
			c.solid(x+2.93*s,z+3.628*t,2.57,.204,4.14,shell)
			var panel=Vector3(x+2.925*s,1.851,z+3.76*t)
			c.box(panel,Vector3(2.19,1.4,.073),INK)
			for k in 3:
				c.box(panel+Vector3((k-1)*.674,0,.052*t),Vector3(.611,1.23,.052),TIDE if k!=id else CEMENT)
			var leg=Vector3(x+4.3*s,1.83,z+2.71*t)
			c.box(leg,Vector3(.074,1.38,1.75),INK)
			for k in [-1,1]:c.box(leg+Vector3(.048*s,0,.402*k),Vector3(.055,1.19,.727),TIDE)
			c.box(Vector3(x+4.28*s,2.81,z+3.66*t),Vector3(.19,2.58,.2),INK)
		c.box(Vector3(x,3.55,z+3.63*s),Vector3(3.35,1.16,.22),shell)
		c.box(Vector3(x+4.2*s,3.55,z),Vector3(.22,1.16,3.31),shell)
		c.box(Vector3(x,3.54,z+3.78*s),Vector3(5.33,.79,.146),INK)
		c.sign3(words[id],Vector3(x,3.54,z+3.87*s),GOLD if id==0 else WHITE,.535,PI if s<0 else 0.)
		c.box(Vector3(x+4.29*s,3.575,z),Vector3(.19,.864,3.13),MAROON)
		c.sign3("０"+str(id+1),Vector3(x+4.41*s,3.575,z),WHITE,.51,s*PI*.5)
		for j in 3:
			var p=Vector3(x+1.08*(j-1),2.85,z+3.87*s)
			c.box(p,Vector3(1.039,.437+j*.034,.046),MAROON if id!=1 else GREEN)
		# Interior equipment stays in the corners, not on the four sight lines.
		c.solid(x+s*2.965,z-s*3.085,2.23,.887,1.08,WOOD)
		c.box(Vector3(x+s*2.965,1.12,z-s*3.085),Vector3(2.25,.086,.89),PALE)
		for q in [-1,1]:
			var p=Vector3(x+s*2.965+.447*q,1.281,z-s*3.152)
			if id==2:
				c.box(p+Vector3.UP*.23,Vector3(.729,.699,.56),INK)
				c.box(p+Vector3(0,.224,s*.29),Vector3(.59,.487,.047),ICE if q<0 and s>0 else TIDE)
			else:
				c.box(p,Vector3(.725,.24,.498),SAND)
				for k in 4:c.box(p+Vector3(-.26+.171*k,.148,.021),Vector3(.107,.098,.369),PALE if k!=1 else MAROON,.21)
	c.box(Vector3(x,4.21,z),Vector3(8.98,.271,8.07),INK)
	for s in [-1,1]:
		c.box(Vector3(x+2.29*s,4.82,z),Vector3(4.79,.139,8.16),shell,0,-s*.198)
		c.box(Vector3(x+s*2.,4.025,z),Vector3(.28,.11,2.18),WHITE if s== -1 else SLATE)
		c.box(Vector3(x+s*4.48,4.27,z),Vector3(.14,.16,8.27),MAROON)
	c.box(Vector3(x,5.32,z),Vector3(.199,.165,8.27),SLATE)
	for i in 12:c.box(Vector3(x,4.37,z+i*.62-3.43),Vector3(8.92,.09,.05),WOOD)

func stall(x,z,id):
	var dye=[MAROON,GREEN,SLATE][id]
	c.solid(x,z,3.55,1.47,.878,WOOD)
	c.box(Vector3(x,.899,z),Vector3(3.626,.097,1.54),PALE)
	for s in [-1,1]:
		for t in [-1,1]:
			c.box(Vector3(x+s*1.68,1.888,z+t*.612),Vector3(.108,2.136,.122),INK)
		c.box(Vector3(x,2.635,z+s*.82),Vector3(3.88,.411,.061),dye)
		for j in 11:
			c.box(Vector3(x-1.719+j*.344,2.46,z+s*.826),Vector3(.166,.084,.063),SAND)
	c.box(Vector3(x,2.914,z),Vector3(3.94,.164,1.85),dye)
	for s in [-1,1]:
		var tag=Vector3(x-1.11*s,2.179,z+s*.838)
		c.box(tag,Vector3(.319,.697,.043),WHITE if id==2 else SAND,0,.071*s)
		for j in 3:c.box(tag+Vector3(.013*j,.174-.171*j,.034*s),Vector3(.169,.071,.028),MAROON,0,.27*(1-j))
	c.box(Vector3(x,2.762,z),Vector3(2.611,.067,.117),WHITE if id==1 else PALE)
	for j in 4:
		var col=CEMENT if j%2==0 else SAND
		var p=Vector3(x+.817*j-1.223,1.03,z)
		c.box(p,Vector3(.77,.177,1.3),col)
		c.box(p+Vector3.UP*.094,Vector3(.699,.055,1.232),TIDE)
		for i in range(2+id%2):
			var q=p+Vector3(-.161+.234*i,.17,.13 if i==1 else -.117)
			c.box(q,Vector3(.124,.107,.628),CEMENT if i==1 else PALE,.095)
			c.box(q+Vector3(.042,0,.325),Vector3(.173,.072,.118),SLATE,.41)
			c.box(q-Vector3(.028,-.051,.235),Vector3(.042,.029,.041),INK)
	c.box(Vector3(x+1.1,2.254,z+.453),Vector3(.242,.496,.24),GOLD if id!=0 else SAND)

func auction():
	# Two rows of stalls, with a central aisle and a pair of steel trusses.
	for z in [-24.25,-30.32]:
		for i in 3:stall(73.77+5.33*i,z,i)
	for x in [71.09,86.84]:
		for z in [-22.16,-32.46]:
			c.solid(x,z,.384,.39,5.47,SLATE)
			for n in 4:c.box(Vector3(x,.389+.313*n,z),Vector3(.409,.128,.42),SAND)
		c.box(Vector3(x,5.51,-27.31),Vector3(.299,.253,11.05),SLATE)
		c.line(Vector3(x,5.54,-32.65),Vector3(x,7.22,-27.31),.279,SLATE)
		c.line(Vector3(x,5.54,-21.97),Vector3(x,7.22,-27.31),.279,SLATE)
		for s in [-1,1]:
			c.line(Vector3(x,5.54,-27.31),Vector3(x,6.451,-27.31+s*2.53),.134,MAROON)
	for i in 14:
		var x=70.99+i*1.227
		for s in [-1,1]:
			c.line(Vector3(x,5.56,-27.31+s*5.45),Vector3(x,7.18,-27.31),1.13,TIDE if i%4 else SLATE)
	for z in [-22.16,-32.46]:
		c.box(Vector3(79.,5.53,z),Vector3(16.88,.358,.42),INK)
		c.box(Vector3(79.,4.62,z),Vector3(11.9,1.49,.317),GREEN)
		c.sign3("如 月  魚 市 場    /    競 り 場",Vector3(79.,4.62,z+(.18 if z> -25 else -.18)),WHITE,.68,0. if z> -25 else PI)
		for s in [-1,1]:c.box(Vector3(79.+s*5.71,4.623,z),Vector3(.138,1.49,.33),GOLD)
	for i in 8:
		var x=71.88+i*2.04
		c.box(Vector3(x,5.38,-27.31),Vector3(.147,.224,10.48),SLATE)
		c.box(Vector3(x,5.096,-27.31),Vector3(.297,.197,3.29),WHITE if i%3==0 else INK)
	# Ribbed suspended tuna shop sign over the western entrance.
	var base=Vector3(70.69,4.21,-27.31)
	for i in 14:
		var t=(i+.5)/14.
		var h=sin(PI*t)*1.13+.2
		var p=base+Vector3(0,0,(t-.5)*4.29)
		c.box(p,Vector3(.36,h,.325),CEMENT)
		c.box(p+Vector3(-.031,-h*.23,0),Vector3(.399,h*.46,.328),WHITE)
	for s in [-1,1]:c.box(base+Vector3(0,.373*s,2.273),Vector3(.254,.902,.411),MAROON,0,.11*s)
	c.box(base+Vector3(-.213,.118,-1.337),Vector3(.052,.198,.194),RED,0,.34)
	for z in [-25.94,-28.64]:c.box(Vector3(70.69,5.22,z),Vector3(.076,1.33,.069),INK)


func ice_plant():
	# Closed refrigeration block, with ducting above a clear service alley.
	c.solid(54.7,-59.2,8.94,8.23,9.52,CEMENT)
	for side in [-1,1]:
		var z=-59.2+side*4.196
		c.box(Vector3(54.7,1.71,z),Vector3(7.86,3.41,.148),INK)
		for j in 17:c.box(Vector3(54.7,.173+j*.187,z+.087*side),Vector3(7.496,.165,.058),SLATE if j!=10 else MAROON)
		c.box(Vector3(54.7,3.826,z),Vector3(8.43,.34,1.16),SLATE)
		c.box(Vector3(54.7,5.041,z),Vector3(7.83,1.794,.108),TIDE)
		c.sign3("丸 山 製 氷",Vector3(54.7,5.041,z+.08*side),WHITE,.889,0. if side>0 else PI)
		for j in 6:
			c.box(Vector3(51.17+1.39*j,7.18,z),Vector3(1.13,1.77,.149),INK)
			c.box(Vector3(51.17+1.39*j,7.18,z+.08*side),Vector3(.961,1.53,.047),TIDE if j!=3 else SAND)
		for n in 3:
			var x=54.7+side*4.542
			var az=-62.1+n*2.83
			c.box(Vector3(x,4.2,az),Vector3(.619,1.895,2.231),SLATE)
			c.box(Vector3(x+.327*side,4.2,az),Vector3(.19,1.45,1.427),INK)
			for k in 6:c.box(Vector3(x+.442*side,3.614+k*.227,az),Vector3(.063,.075,1.43),CEMENT)
			c.box(Vector3(x,7.07,az+.88),Vector3(.226,4.892,.24),MAROON)
	for j in 2:
		var x=53.28+j*3.03
		c.box(Vector3(x,10.59,-59.2),Vector3(2.62,2.14,3.33),SLATE)
		for i in 7:c.box(Vector3(x,9.84+i*.223,-57.48),Vector3(2.41,.131,.083),INK)
	for i in 5:
		var p=Vector3(49.27+i*2.96,0,-66.8)
		if i in [1,3]:continue
		c.solid(p.x,p.z,1.41,1.17,1.56,WOOD)
		for j in 4:
			c.box(p+Vector3(0,.15+j*.38,0),Vector3(1.447,.31,1.213),GREEN if i==0 else SAND)
			c.box(p+Vector3(0,.167+j*.38,.622),Vector3(.5,.113,.035),INK)


# Refrigerated kei truck. It shares the low roof collision profile across the full bed;
# no climbable surface here, since the cooling unit occupies the roof.
func delivery(x,z):
	c.wall(x,z,1.854,4.116,2.4)
	var p=Vector3(x,0,z)
	c.box(p+Vector3.UP*.46,Vector3(1.69,.294,4.01),INK)
	c.box(p+Vector3(0,1.506,-.719),Vector3(1.827,1.82,2.621),PALE)
	c.box(p+Vector3(0,.866,1.316),Vector3(1.748,.845,1.432),CEMENT)
	c.box(p+Vector3(0,1.619,1.282),Vector3(1.677,.718,1.312),TIDE)
	c.box(p+Vector3(0,2.004,1.259),Vector3(1.78,.108,1.421),PALE)
	c.box(p+Vector3(0,.469,2.034),Vector3(1.777,.158,.067),SLATE)
	c.box(p+Vector3(0,.617,2.067),Vector3(.456,.157,.046),SAND)
	c.box(p+Vector3(0,2.311,.874),Vector3(1.311,.414,.551),CEMENT)
	for i in 4:
		c.box(p+Vector3(0,2.183+.071*i,1.167),Vector3(1.188,.042,.047),INK)
		c.box(p+Vector3(0,.759+i*.081,2.047),Vector3(.791,.042,.043),INK)
	c.line(p+Vector3(-.69,1.392,1.958),p+Vector3(.674,1.837,1.958),.041,PALE)
	c.line(p+Vector3(.058,1.659,1.958),p+Vector3(-.177,1.939,1.958),.012,CEMENT)
	for s in [-1,1]:
		c.box(p+Vector3(.824*s,1.618,1.894),Vector3(.076,.742,.106),CEMENT)
		c.box(p+Vector3(.848*s,1.618,.711),Vector3(.063,.742,.213),CEMENT)
		c.box(p+Vector3(.61*s,.942,2.044),Vector3(.387,.18,.061),PALE if s<0 else INK)
		c.box(p+Vector3(s*.771,.767,2.044),Vector3(.138,.097,.06),MAROON)
		c.box(p+Vector3(.921*s,.93,-.713),Vector3(.041,.21,2.661),GREEN)
		c.box(p+Vector3(.907*s,1.653,-.707),Vector3(.069,.891,2.233),SLATE)
		c.sign3("丸 山 水 産",p+Vector3(.952*s,1.683,-.71),WHITE,.352,s*PI*.5)
		c.box(p+Vector3(s*.446,1.521,-2.047),Vector3(.865,1.629,.032),CEMENT)
		c.box(p+Vector3(.622*s,1.521,-2.077),Vector3(.053,1.607,.034),INK)
		for a in [-1,1]:
			var hub=p+Vector3(.841*s,.339,1.368*a)
			for i in 10:
				var t=TAU*i/10.
				var d=Vector3(0,sin(t),cos(t))
				var e=Vector3(0,sin(t+.62832),cos(t+.62832))
				c.line(hub+.258*d,hub+.258*e,.176,INK)
				c.line(hub+.149*d,hub+.149*e,.152,CEMENT)
			c.box(hub,Vector3(.163,.19,.19),SLATE)
	for j in 7:c.box(p+Vector3(.014,.751+j*.24,-2.083),Vector3(1.78,.016,.026),SLATE)

func skyline():
	# Dark utility roofs interrupt the silhouette behind the floodgate.
	for j in 7:
		var x=48.9+j*2.85
		var h=[12.1,14.2,12.1,12.1,9.3,9.3,10.6][j]
		c.box(Vector3(x,h*.5,-85.38),Vector3(2.81,h,.93),CEMENT if j%3 else SLATE)
		c.box(Vector3(x,h,-85.34),Vector3(2.83,.18,1.19),INK)
		for k in 4:
			c.box(Vector3(x,1.83+2.37*k,-84.864),Vector3(2.58,1.16,.121),INK)
			for s in [-1,1]:
				c.box(Vector3(x+.566*s,1.83+2.37*k,-84.788),Vector3(1.036,.947,.043),SAND if k==2 and j==2 else TIDE)
	for x in [54.,58.]:
		for i in 7:
			c.box(Vector3(x,10.9+i*2.31,-85.5),Vector3(1.07-.047*i,2.312,.77),PALE if i%2 else MAROON)
		c.box(Vector3(x,26.045,-85.5),Vector3(.76,.19,.81),INK)
		c.box(Vector3(x,26.34,-85.5),Vector3(.174,.388,.176),RED)
	for i in 3:
		var x=51.27+i*5.87
		c.box(Vector3(x,4.75,-84.819),Vector3(.166,9.5,.341),MAROON)
		for k in 7:c.box(Vector3(x,.41+1.236*k,-84.768),Vector3(.211,.108,.41),INK)
	# Serrated utility trusses with wire runs. Their feet are inside the closed pump towers.
	for s in [-1,1]:
		var origin=Vector3(76.+s*8.46,15.,-83.46)
		for k in 6:
			var v=origin+Vector3.UP*1.35*k
			var w=.738-k*.081
			for i in [-1,1]:
				c.line(v+Vector3(i*w,0,0),v+Vector3(i*(w-.081),1.35,0),.107,MAROON)
				c.line(v+Vector3(i*w,0,0),v+Vector3(-i*(w-.081),1.35,0),.047,CEMENT)
			c.box(v,Vector3(2*w+.21,.126,.26),INK)
		c.box(origin+Vector3.UP*8.22,Vector3(.226,.365,.201),RED)
		for j in 2:
			var v=origin+Vector3.UP*(7.5-2.71*j)
			c.box(v,Vector3(4.58,.116,.147),SLATE)
			for k in [-1,1]:
				var p=v+Vector3(2.15*k,0,0)
				c.box(p+Vector3.UP*.193,Vector3(.183,.354,.17),CEMENT)
				wire(p,Vector3(90.,11.4+j,-36.+1.2*k),2.82)
	for j in 5:
		var x=69.+j*3.48
		c.line(Vector3(x,12.77,-81.44),Vector3(x+1.51,13.33,-81.44),.093,SLATE)
		c.line(Vector3(x-1.51,13.33,-81.44),Vector3(x,12.77,-81.44),.093,SLATE)

func markings():
	# Drains beside the walkways and traces of the last auction.
	for x in [49.,60.82,69.26,88.62]:
		for j in 8:
			var z=-20.17-j*4.86
			c.box(Vector3(x,.013,z),Vector3(.318,.01,1.136),INK)
			for i in 7:c.box(Vector3(x,.021,z-.45+i*.151),Vector3(.273,.007,.048),SLATE)
	for x in [75.71,80.99]:
		for j in 3:
			c.box(Vector3(x,.017,-28.68+j*1.31),Vector3(.087,.009,.763),SAND)
	for i in 8:
		c.box(Vector3(71.11+i*2.09,.013,-27.33),Vector3(1.643,.009,.081),PALE)
	# Steel signs on the south face of the gate. Face the approach from the market.
	for side in [-1,1]:
		var p=Vector3(76.+side*5.01,2.2,-82.08)
		c.box(p,Vector3(1.12,1.16,.15),GREEN)
		c.sign3("禁" if side<0 else "止",p+Vector3.BACK*.102,WHITE,.764)
		c.box(p+Vector3(0,.78,.36),Vector3(1.21,.13,.733),INK)
		c.box(p+Vector3(0,.655,.512),Vector3(.761,.091,.156),GOLD)


func evacuation():
	# Faded yellow route from the emergency entrance up to the massive flywheel.
	for p in [Vector2(59.59,-47.48),Vector2(60.32,-57.42),Vector2(60.53,-65.04),Vector2(82.57,-41.83),Vector2(82.47,-52.7)]:
		for i in 2:
			var a=Vector3(p.x,.032,p.y+i*.73)
			for s in [-1,1]:
				c.box(a+Vector3(s*.344,0,0),Vector3(.144,.012,.906),SAND,.901*s)
		for j in 3:c.box(Vector3(p.x,.032,p.y+1.56+j*.747),Vector3(.142,.012,.448),SAND)
	# Timetable, lost-and-found drawer and a map of the tunnels at the maintenance hut.
	for i in 3:
		var x=[55.,76.,54.][i]
		var z=[-25.,-47.,-76.][i]
		var p=Vector3(x-2.886,2.088,z+3.478)
		c.box(p,Vector3(1.947,1.181,.062),INK)
		c.box(p-Vector3.BACK*.041,Vector3(1.824,1.048,.033),WOOD)
		for j in 5:
			var page=p+Vector3(-.669+.342*j,.079*((j*3)%4)-.08,-.071)
			var a=(j-2)*.077
			c.box(page,Vector3(.302,.697,.023),SAND if j==2 else PALE,0,a)
			for k in 6:
				c.box(page+Vector3((k-2)*.069*sin(a),.183-.069*k,-.015),Vector3(.143 if k==5 else .205,.032,.011),MAROON if k==0 else SLATE,0,a)
		for s in [-1,1]:
			var q=Vector3(x+3.915*s,2.532,z+2.931*s)
			c.box(q,Vector3(.462,.857,.587),INK)
			c.box(q+Vector3(-s*.024,.037,.302*s),Vector3(.366,.258,.049),TIDE)
			c.box(q+Vector3(-s*.027,-.241,.302*s),Vector3(.242,.041,.045),GOLD if i==2 else SLATE)
		c.box(Vector3(x,4.031,z),Vector3(2.84,.182,.44),SLATE)
		c.box(Vector3(x,3.911,z),Vector3(2.668,.093,.238),WHITE)
		for j in 13:
			var scrap=Vector3(x+sin(float(j)*1.7)*1.92,.025,z+cos(float(j)*1.86)*2.12)
			c.box(scrap,Vector3(.159,.009,.256),PALE if j%2 else WOOD,.67*j)
	# Cracked blinds, an old cleaning roster and numbered check lanes in the hall.
	for i in 3:
		var x=73.77+i*5.33
		c.box(Vector3(x,4.26,-27.31),Vector3(1.91,.73,.11),MAROON if i==0 else GREEN)
		for k in [-1,1]:
			c.box(Vector3(x+k*.752,4.82,-27.31),Vector3(.041,1.13,.061),INK)
			c.sign3("A - 0"+str(i+1),Vector3(x,4.26,-27.31+.078*k),WHITE,.418,PI if k<0 else 0.)
	for s in [-1,1]:
		var origin=Vector3(47.14,1.778,-38.7+1.17*s)
		c.box(origin,Vector3(.114,2.231,.773),INK)
		c.box(origin+Vector3(.083,.138,0.),Vector3(.067,1.793,.593),MAROON)
		c.sign3("消\n火\n栓",origin+Vector3(.127,.174,0.),WHITE,.328,PI*.5)
