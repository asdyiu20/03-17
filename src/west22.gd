extends RefCounted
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
var c
var r=RandomNumberGenerator.new()
func build(city):
	c=city;r.seed=170419
	c.solid(-86,-10.25,.84,89.5,1.26,SLATE)
	c.solid(-65.5,-54.5,42.,1.,11.,CEMENT)
	c.solid(-65.5,34.,42.,1.,8.,SLATE)
	for z in [-43.,-11.,20.]:
		gateway(z)
	# Four blocks leave an outer promenade and a wide central plaza.
	for a in [[-55,-31,10,12,8,0],[-73,-33,12,10,11,1],[-56,7,10,12,7,2],[-74,6,9,13,9,3]]:
		frontage(a)
	for i in 25:
		var z=31.-i*3.47
		c.box(Vector3(-85.8,1.56,z),Vector3(.19,1.22,.19),INK)
		c.box(Vector3(-85.79,1.94,z),Vector3(.18,.09,3.54),GREEN)
		if i%3==0:
			c.box(Vector3(-85.79,2.32,z),Vector3(.32,.43,.32),GOLD)
			c.box(Vector3(-85.79,2.59,z),Vector3(.49,.12,.49),INK)
		c.box(Vector3(-84.7,.009,z),Vector3(.17,.016,2.96),SAND)
	# Canal, breakwater, silhouettes of container cranes.
	c.box(Vector3(-100,-.36,-11),Vector3(26,.24,94),INK)
	for i in 15:
		var z=-53.+i*6.
		var h=r.randf_range(4.,17.)
		c.box(Vector3(-115,h*.5,z),Vector3(6,h,5.97),SLATE)
		for k in 6:
			c.box(Vector3(-111.92,2.3+k*1.78,z),Vector3(.13,.74,4.7),SAND if k<i%5 and (k+i)%4==0 else INK)
		for k in 19:
			c.box(Vector3(r.randf_range(-110,-89),-.225,z+r.randf()*6.),Vector3(.13,.018,r.randf_range(.8,2.7)),GREEN if k%4 else CEMENT)
	for z in [-43,-10,23]:
		for s in [-1,1]:
			c.line(Vector3(-96,-.24,z+s*4.),Vector3(-96,12,z+s),.62,MAROON)
			c.line(Vector3(-96,11,z+s),Vector3(-96,16,z),.22,GOLD)
			c.line(Vector3(-96,16,z),Vector3(-96,12,z+11*s),.081,INK)
		c.box(Vector3(-96,11.8,z),Vector3(1.,.72,24.),MAROON)
		c.box(Vector3(-96,16.2,z),Vector3(.52,.38,.42),RED)
		c.box(Vector3(-95,10.6,z-1),Vector3(1.7,1.91,2.12),SAND)
		for a in [-1,1]:c.line(Vector3(-96,11.5,z+8+a),Vector3(-96,5.2,z+8+a),.062,INK)
		c.box(Vector3(-96,4.02,z+8),Vector3(2.5,2.36,5.6),GREEN)
	for z in [-51.,29.]:
		for i in 6:
			var x=-81.+i*5.96
			var paint=[Color("994530"),Color("297474"),Color("b07838"),Color("365376"),Color("764146"),Color("50663d")][(i+int(z>0)*3)%6]
			c.solid(x,z,5.89,3.21,3.2,paint)
			var side=1 if z<0 else -1
			for k in 13:c.box(Vector3(x-2.7+k*.45,1.6,z+side*1.62),Vector3(.167,3.19,.12),paint.darkened(.22))
			c.box(Vector3(x,3.23,z),Vector3(5.96,.14,3.4),INK)
			for offset in [-2.64,2.64]:
				c.box(Vector3(x+offset,1.61,z+side*1.72),Vector3(.075,3.1,.08),SAND)
			c.sign3("港   0"+str(i+1),Vector3(x,2.24,z+side*1.71),WHITE,.51,0 if side>0 else PI)
	yard()
	wharf()
	for i in 220:
		var p=Vector3(r.randf_range(-85.,-47.),.021,r.randf_range(-49.,30.))
		c.box(p,Vector3(.17,.011,.24),[SAND,CEMENT,SLATE][i%3],r.randf()*3.)
	for p in [Vector3(-49.,0,-18.),Vector3(-78,0,21.),Vector3(-70.,0,-46.)]:
		c.park(p,false,.18 if p.x< -71 else -.22)
	for p in preload("res://circuit22.gd").STOPS:
		var id=preload("res://circuit22.gd").STOPS.find(p)
		kiosk(p,id)

func gateway(z):
	for side in [-1,1]:
		var p=Vector3(-46,0,z+side*3.32)
		c.solid(p.x,p.z,.47,.35,4.6,SLATE)
		for i in 8:c.box(p+Vector3.UP*(.33+i*.32),Vector3(.52,.129,.4),GOLD)
		c.lantern(p+Vector3(1.,2.83,-.4*side))
		for k in 8:c.box(Vector3(-42.-k, .011,z+2.55*side),Vector3(.76,.013,.126),GOLD)
	c.box(Vector3(-46,4.,z),Vector3(2.61,1.1,7.1),GREEN)
	for s in [-1,1]:
		var p=Vector3(-46+s*1.32,4.,z)
		c.sign3("西 埠 頭   /   変 電 所   →" if s>0 else "市 街 地    /    如 月 駅",p,WHITE,.415,s*PI/2)
		c.box(p-Vector3.UP*.43,Vector3(.096,.05,6.81),ICE)
	for i in 7:c.box(Vector3(-47.5+i*.47,.019,z),Vector3(.21,.02,3.53),WHITE)

func frontage(a):
	var x=a[0];var z=a[1];var w=a[2];var d=a[3];var h=a[4];var id=a[5]
	var tone=[GREEN,MAROON,SLATE,SAND][id]
	c.solid(x,z,w,d,h,CEMENT)
	c.box(Vector3(x,h,z),Vector3(w+.46,.27,d+.55),INK)
	for s in [-1,1]:
		var face=z+s*d*.5
		c.box(Vector3(x,1.94,face),Vector3(w,3.88,.11),tone)
		for i in 3:
			var px=x+(i-1)*w*.301
			c.box(Vector3(px,1.51,face+s*.08),Vector3(w*.267,2.99,.1),SLATE)
			for k in 14:
				c.box(Vector3(px,.117+k*.204,face+s*.14),Vector3(w*.265,.037,.045),INK)
			for k in 3:
				c.box(Vector3(px,5.22+1.96*k,face+s*.07),Vector3(w*.24,1.12,.11),SAND if k==0 and i==id else INK)
				c.box(Vector3(px,5.22+1.96*k,face+s*.14),Vector3(.07,1.15,.048),SLATE)
		c.box(Vector3(x,3.35,face),Vector3(w+.26,.16,1.58),INK)
		c.box(Vector3(x,3.86,face+s*.36),Vector3(w,.91,.29),tone)
		c.sign3(["第一変電所    01","魚 市 場   /   氷","如月写真館","倉 庫   04"][id],Vector3(x,3.84,face+s*.534),WHITE,.53,PI if s<0 else 0.)
		for q in [-1,1]:
			c.box(Vector3(x+q*w*.34,3.22,face+s*.56),Vector3(1.89,.064,.11),ICE if id%2==0 else GOLD)
			c.box(Vector3(x+s*(w*.5+.057),3.35,z+q*d*.38),Vector3(.216,6.67,.22),tone)
			for i in 5:
				c.box(Vector3(x+s*(w*.5+.057),1.71+i*.89,z+q*d*.38),Vector3(.25,.099,.25),INK)
		for i in 5:
			var p=Vector3(x+s*w*.5,2.24,z+(i-2)*1.69)
			c.box(p,Vector3(.11,1.84,1.59),INK)
			for k in 6:c.box(p+Vector3(s*.062,-.79+k*.302,0),Vector3(.04,.054,1.6),tone)
	# Rooftop tanks and extractors.
	for i in 6:c.box(Vector3(x,h+1.6,z),Vector3(1.03,3.,3.7),tone,PI*i/6.)
	for y in [.31,2.64]:
		for i in 6:c.box(Vector3(x,h+y,z),Vector3(1.06,.107,3.82),INK,PI*i/6.)

func yard():
	var p=Vector3(-66,0,-12)
	for j in 52:
		var t=TAU*j/52.
		c.box(p+Vector3(sin(t)*9.,.02,cos(t)*9.),Vector3(.844,.015,.193),SAND,t)
	for x in [-82.,-50.]:
		for z in [-22.,-2.]:
			c.solid(x,z,.55,.55,8.6,MAROON)
			for k in 8:c.box(Vector3(x,.3+k*.236,z),Vector3(.57,.094,.57),GOLD)
			c.box(Vector3(x,7.33,z),Vector3(1.61,.91,.94),INK)
			c.box(Vector3(x,6.83,z),Vector3(1.46,.12,.87),WHITE)
			for q in [-1,1]:
				c.line(Vector3(x,5.63,z),Vector3(x+q*2.7,8.,z),.18,MAROON)
	for z in [-22,-2]:
		for y in [8.,9.1]:
			c.box(Vector3(-66.,y,z),Vector3(33.,.27,.41),MAROON)
		for i in 16:c.line(Vector3(-82.+i*2,8.,z),Vector3(-80.+i*2,9.1,z),.154,SAND)
		c.box(Vector3(-66,7.19,z),Vector3(8.15,1.43,.31),INK)
		for s in [-1,1]:c.sign3("中 央 配 電 所    /    03",Vector3(-66.,7.22,z+.181*s),GOLD,.614,0 if s>0 else PI)
	for x in [-82.,-50.]:
		c.box(Vector3(x,8.41,-12),Vector3(.59,.91,20.44),MAROON)
		for j in 4:
			c.box(Vector3(x,4.52,-20.3+j*5.4),Vector3(.08,.09,4.9),INK)
	for z in [-38.,15.]:
		for i in 3:
			var a=Vector3(-83,5.4,z+.4*i)
			for k in range(1,21):
				var b=Vector3(-83+1.79*k,5.4-1.11*sin(PI*k/20.),z+.4*i)
				c.line(a,b,.041,INK)
				if i==1 and k%3==0:c.lantern(a-Vector3.UP*.74)
				a=b

func kiosk(p,id):
	var shell=GREEN if id<2 else MAROON
	c.solid(p.x,p.z,1.86,.95,2.38,shell)
	c.box(p+Vector3.UP*2.43,Vector3(2.15,.161,1.49),INK)
	for s in [-1,1]:
		var f=p+Vector3(0,0,.49*s)
		c.box(f+Vector3.UP*1.1,Vector3(1.66,1.92,.093),INK)
		c.sign3(["01    北","02    南","遺 失 物"][id],f+Vector3(0,2.18,s*.069),WHITE,.344,PI if s<0 else 0.)
		for i in 5:
			for j in 3:
				var pos=f+Vector3(-.62+j*.62,.396+i*.307,s*.084)
				c.box(pos,Vector3(.499,.247,.08),CEMENT if id<2 else SAND)
				c.box(pos+Vector3(.073,.021,s*.05),Vector3(.19,.049,.04),INK)
		for k in 6:c.box(f+Vector3(-.66+k*.264,.111,s*.075),Vector3(.133,.147,.05),GOLD,0,-.39)
	for i in 18:
		var a=TAU*i/18.
		c.box(p+Vector3(1.61*sin(a),.019,1.61*cos(a)),Vector3(.392,.018,.062),GOLD,a)

func wharf():
	for z in [-32.,2.,25.]:
		var p=Vector3(-90.4,0,z)
		var hull=MAROON if z<0 else GREEN
		# Moored trawlers with stepped bows, tire fenders and wheelhouses.
		for j in 6:
			c.box(p+Vector3(0,.134*j,.157*j),Vector3(3.47+j*.156,.16,9.52+.32*j),hull)
		for j in 4:
			c.box(p+Vector3(0,.445,6.43+.56*j),Vector3(4.17-.87*j,.77,.64),hull)
		c.box(p+Vector3(0,.872,.72),Vector3(4.42,.09,11.31),SAND)
		for s in [-1,1]:
			for k in 6:
				c.box(p+Vector3(s*2.08,1.25,-4.76+k*2.16),Vector3(.058,.71,.054),WHITE)
				if k%2==0:
					for j in 6:c.box(p+Vector3(s*2.26,.68,-4.76+k*2.16),Vector3(.18,.47,.216),INK,0,PI*j/6.)
			c.box(p+Vector3(s*2.08,1.62,.64),Vector3(.067,.068,10.96),WHITE)
			c.line(p+Vector3(s*2.08,1.62,6.),p+Vector3(0,1.62,8.4),.072,WHITE)
			c.line(p+Vector3(2.,.92,4.2*s),p+Vector3(4.74,1.46,6.*s),.064,SAND)
		c.box(p+Vector3(0,1.95,1.46),Vector3(3.31,2.13,3.98),WHITE)
		c.box(p+Vector3(0,3.05,1.46),Vector3(3.64,.187,4.35),hull)
		for k in 4:
			c.box(p+Vector3(1.67,2.45,.09+k*.92),Vector3(.085,.78,.797),GOLD if k==1 else SLATE)
		c.sign3("第 七 丸",p+Vector3(1.69,1.54,1.42),INK,.364,PI/2)
		c.box(p+Vector3(0,3.34,-1.69),Vector3(.126,5.36,.137),SAND)
		c.box(p+Vector3(0,5.65,-1.69),Vector3(.152,.091,3.66),SAND)
		c.box(p+Vector3(0,6.11,-1.69),Vector3(.21,.174,.198),RED)
		for k in [-1,1]:
			c.line(p+Vector3(0,5.64,-1.69+k*1.78),p+Vector3(k*1.77,1.13,4.6*k),.029,INK)
	# Weathervanes, signal boards and low floor guides.
	for z in [-43.,-11.,20.]:
		c.box(Vector3(-48.1,3.74,z),Vector3(.18,.94,5.34),INK)
		c.sign3("北   01   ←      →   02   南",Vector3(-48.,3.77,z),GOLD,.35,PI/2)
		for side in [-1,1]:
			c.line(Vector3(-48.1,4.1,z+2.42*side),Vector3(-46.12,4.41,z+2.42*side),.093,INK)
			for k in 3:
				c.box(Vector3(-49.3-k*.913,.043,z+side*.21),Vector3(.16,.016,.62),GOLD,side*.73)
	for x in [-82.,-50.]:
		for z in [-22.,-2.]:
			var p=Vector3(x,0,z)
			for j in 3:
				var lamp=p+Vector3((j-1)*.52,7.37,.51 if z< -12 else -.51)
				c.box(lamp,Vector3(.44,.67,.11),WHITE)
			for j in 13:c.box(p+Vector3(.336,1.96+j*.38,0),Vector3(.177,.05,.43),INK)
	for i in 12:
		var t=TAU*i/12.
		for j in 3:
			c.box(Vector3(-66+sin(t)*(9.52+.22*j),.02,-12+cos(t)*(9.52+.22*j)),Vector3(.68,.021,.12),MAROON if j==2 else SAND,t)
	for x in [-62.6,-68.5]:
		for z in [-42.,19.]:
			var dir=1 if z<0 else -1
			for i in 17:
				c.box(Vector3(x,.026,z+dir*i*1.13),Vector3(.106,.021,.89),SAND)
	# Hand-painted banners along the empty siding.
	for z in [-38.,15.]:
		for k in 14:
			var x=-81.+k*2.38
			var h=5.39-1.11*sin(PI*(x+83.)/35.8)
			var a=Vector3(x,h,z)
			var b=a+Vector3(.33,-.77,.16)
			for j in 5:c.box(a.lerp(b,j*.206),Vector3(.69-.12*j,.184,.04),[GREEN,WHITE,MAROON][k%3],.3,.16)


