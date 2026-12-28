extends RefCounted
const INK=Color("202329")
const IRON=Color("525961")
const ASH=Color("88827a")
const PALE=Color("beb39a")
const RED=Color("ac3828")
const WOOD=Color("78503d")
const GOLD=Color("eca53c")
const LIGHT=Color("ff732a")
const TEAL=Color("33635c")
const FLOOR=Color("454441")
const BAGS=[Vector2(3.43,-12.),Vector2(-3.38,-23.9),Vector2(3.54,-45.1),Vector2(-16.24,-34.),Vector2(19.46,-7.),Vector2(30.,18.7),Vector2(-29.,19.38),Vector2(56.,-32.)]
var c
var r=RandomNumberGenerator.new()
func b(x,y,z,w,h,d,col,a=0.,t=0.):
	c.box(Vector3(x,y,z),Vector3(w,h,d),col,a,t)
func line(a,d,w,col):c.line(a,d,w,col)
func land(x1,x2,z1,z2):
	b((x1+x2)*.5,-.17,(z1+z2)*.5,x2-x1,.34,z2-z1,FLOOR)
func build(city):
	c=city;r.seed=3028
	# Split the existing road slab around an open trench.
	land(-87.5,49.5,-80.,-37.)
	land(-87.5,49.5,-30.,36.)
	land(-87.5,-2.62,-37.,-30.)
	land(2.62,49.5,-37.,-30.)
	b(0,-3.18,-33.5,5.6,.18,7.3,Color("11181c"))
	for s in [-1,1]:
		var z=-33.5+s*3.5
		b(0,-1.7,z,5.4,2.77,.16,INK)
		b(2.64*s,-1.7,-33.5,.16,2.77,7.,INK)
		# Low edge collision keeps the player on the road but passes shots and camera rays.
		for ends in [[-36.98,-32.72],[-31.32,-30.02]]:
			c.height_map[c.walls.size()]=.09
			c.walls.append(AABB(Vector3(.666 if s>0 else -2.59,-1,ends[0]),Vector3(1.924,2.25,ends[1]-ends[0])))
		for j in 7:
			b(s*(.827+j*.301),.024,-32.02,.292,.091,1.43,WOOD if j%2 else ASH)
			for k in [-1,1]:b(s*(.827+j*.301),.074,-32.02+k*.56,.048,.014,.053,IRON)
		for j in 17:
			var zz=-36.8+j*.41
			var x=s*r.randf_range(2.47,2.69)
			b(x,-.25,zz,.52,.52,.55,ASH if j%3 else IRON,.22*j,s*.29)
			b(x+s*.11,-.058,zz,.46,.146,.414,FLOOR,.17*j,.24*s)
			if j%2==0:
				line(Vector3(x,-.24,zz),Vector3(x-.62*s,-.41,zz+.05),.033,WOOD)
			if j%4==0:crack(Vector3(x,.026,zz),Vector3(s,0,0))
		for j in 14:
			var x=-2.49+j*.38
			b(x,-.26,z,.47,.485,r.randf_range(.27,.98),IRON,.25*j,.18)
			if j%3==0:crack(Vector3(x,.026,z),Vector3(0,0,s))
		line(Vector3(-2.87,-1.16,-33.5+1.61*s),Vector3(2.87,-1.24,-33.5+1.61*s),.285,TEAL)
		for j in 7:
			b(-2.1+j*.71,-1.21,-33.5+1.61*s,.077,.37,.38,IRON)
		b(s*.605,-.071,-33.5,.118,.181,7.92,IRON)
		for j in 5:
			var zz=[-37.,-35.,-32.82,-31.22,-30.][j]
			b(s*.667,.458,zz,.059,.91,.063,WOOD)
			b(s*.667,.832,zz,.076,.097,.083,GOLD)
			if j>0 and j!=3:
				var length=zz-[-37.,-35.,-32.82,-31.22,-30.][j-1]
				var p=Vector3(s*.667,.795,zz)
				line(p,p+Vector3(0,-.17,-.5*length),.032,PALE)
				line(p+Vector3(0,-.17,-.5*length),p+Vector3(0,0,-length),.032,PALE)
		for side in [-1,1]:barricade(1.7*side,z+.16*s,s)
	for j in 25:
		var z=-37.25+j*.313
		b(0,.034,z,1.37,.083,.301,[WOOD,Color("896646"),Color("654635")][j%3],.014*sin(j))
		for s in [-1,1]:b(s*.512,.079,z,.051,.014,.052,IRON)
	for j in 76:
		var p=Vector3((1 if j%2 else -1)*r.randf_range(.8,2.44),-2.85,-36.6+r.randf()*6.2)
		c.box(p,Vector3(.61,.73,.92),IRON if j%4 else ASH,j*1.3,j*.23)
	for s in [-1,1]:
		for j in 30:
			var x=s*r.randf_range(2.79,4.11)
			var z=r.randf_range(-37.8,-29.4)
			var size=r.randf_range(.047,.23)
			b(x,.019,z,size,size*.46,size*.89,ASH if j%2 else IRON,j*.334,.28*j)
	for point in BAGS:
		luggage(point.x,point.y)
	for point in [Vector2(-3.3,-8.16),Vector2(3.4,-26.),Vector2(-3.38,-48.5),Vector2(16.32,-29.),Vector2(-16.18,-2.),Vector2(27.5,-36.),Vector2(-26.5,16.9),Vector2(72.68,-41.41)]:
		cart(point.x,point.y)
	for point in [Vector2(-2.9,-51.),Vector2(2.7,-21.),Vector2(-17.,-19.),Vector2(16.31,-52.),Vector2(32.,-11.),Vector2(51.,-44.)]:
		for j in 3:crack(Vector3(point.x,.021,point.y),Vector3(sin(2.08*j),0,cos(2.08*j)))
func crack(p,dir):
	for j in 5:
		var q=p+dir*r.randf_range(.12,.48)+dir.cross(Vector3.UP)*r.randf_range(-.17,.17)
		line(p,q,.038-.006*j,INK)
		p=q
func barricade(x,z,s):
	for t in [-1,1]:
		b(x+t*.626,.473,z,.078,.93,.091,IRON)
		b(x+t*.626,.074,z,.17,.138,.72,INK)
	b(x,.645,z,1.71,.314,.11,PALE)
	for j in 5:b(x-.653+j*.33,.645,z,.155,.325,.135,RED,0,-.46)
	b(x,.921,z,.204,.137,.199,INK)
	b(x,1.064,z,.145,.16,.152,LIGHT)
	b(x,1.16,z,.1,.041,.105,GOLD)
	b(x,.298,z,1.36,.24,.082,INK)
	c.sign3("危険",Vector3(x,.31,z+s*.054),GOLD,.142,0 if s>0 else PI)
func luggage(x,z):
	c.solid(x,z,1.05,.69,.36,WOOD)
	for j in [-1,1]:
		b(x+j*.33,.2,z,.085,.38,.706,INK)
		b(x+j*.33,.263,z+.36,.099,.085,.039,PALE)
	b(x,.398,z,.339,.071,.074,INK)
	b(x+.163,.518,z,.61,.233,.51,TEAL,.25)
	b(x+.163,.553,z,.627,.032,.526,ASH,.25)
	for k in 13:
		var pos=Vector3(x+r.randf_range(-.5,.5),.03,z+r.randf_range(.44,2.14))
		var a=r.randf_range(-2.,2.)
		c.box(pos,Vector3(.17,.012,.232),PALE if k%4 else WOOD,a)
		for j in 3:c.box(pos+Vector3(0,.01,.037*j).rotated(Vector3.UP,a),Vector3(.122,.006,.013),IRON,a)
func cart(x,z):
	c.wall(x,z,.85,1.32,1.05)
	for s in [-1,1]:
		for t in [-1,1]:
			b(x+.317*s,.15,z+.448*t,.123,.241,.205,INK)
			b(x+.317*s,.295,z+.448*t,.047,.21,.081,IRON)
		line(Vector3(x+.32*s,.29,z+.412),Vector3(x+.32*s,1.14,z+.653),.05,ASH)
		for j in 9:b(x+.36*s,.664,z-.531+.125*j,.025,.434,.026,IRON)
		for j in 4:b(x+.36*s,.47+j*.14,z,.031,.034,1.17,ASH)
		for j in 7:b(x-.319+.106*j,.669,z+.561*s,.023,.457,.031,IRON)
	b(x,.424,z,.756,.072,1.19,IRON)
	b(x,1.15,z+.65,.883,.076,.083,RED)
	b(x,.66,z-.044,.55,.49,.79,WOOD,.092)
	b(x,.936,z-.015,.49,.078,.59,ASH,.125)
