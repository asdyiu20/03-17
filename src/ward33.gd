extends RefCounted
const TILE=Color("969a8d")
const SEA=Color("285859")
const INK=Color("17212a")
const WHITE=Color("eae4cb")
const LAMP=Color("ffcc80")
const RED=Color("b83f32")
func build(c):
	# A raised inpatient block, with two recessed stair towers at the ends.
	c.box(Vector3(46,12,-25),Vector3(2,18,4.92),c.stone)
	c.box(Vector3(46.75,9.97,-25),Vector3(10.9,13.54,14.2),TILE)
	for side in [-1,1]:
		c.solid(48.75,-25+side*4.77,3.5,4.64,3.36,SEA)
		c.box(Vector3(46.75,11.38,-25+side*6.14),Vector3(11.45,16.3,1.98),c.stone)
		for f in 5:
			var y=4.96+3.06*f
			c.box(Vector3(46.75,y,-25+side*7.16),Vector3(9.86,1.52,.13),INK)
			for k in 6:c.box(Vector3(42.4+k*1.72,y,-25+side*7.26),Vector3(.1,1.62,.12),TILE)
		for f in 4:
			var y=5.1+3.05*f
			var x=46.75+side*5.48
			c.box(Vector3(x,y-1.11,-25),Vector3(.53,.23,13.99),SEA)
			for j in 6:
				if side<0 and j in [2,3] and f<2:continue
				var p=Vector3(x,y,-29.3+1.72*j)
				c.box(p,Vector3(.14,1.84,1.59),INK)
				c.box(p+Vector3.RIGHT*side*.084,Vector3(.04,1.57,1.39),LAMP if (f*5+j+side)%11==0 else c.pane)
				c.box(p+Vector3.RIGHT*side*.128,Vector3(.08,1.67,.07),SEA)
		if side==1:c.box(Vector3(46.75,16.76,-25),Vector3(11.67,.33,14.3),c.steel)
		# Tiled triage hall with bench on one side and admissions window opposite.
		var z=-25+side*2.39
		c.box(Vector3(47.51,1.55,z),Vector3(6,3.1,.14),TILE)
		c.box(Vector3(47.51,.59,z-side*.09),Vector3(6,1.18,.08),SEA)
		c.box(Vector3(47.51,1.31,z-side*.09),Vector3(6,.06,.08),RED)
		for x in [44.59,50.43]:
			c.solid(x,-25+side*2.08,.29,.67,3.2,c.steel)
			c.box(Vector3(x,1.46,-25+side*1.72),Vector3(.32,.23,.05),RED)
		for x in [45.4,47.5,49.6]:
			c.box(Vector3(x,2.95,-25+side*1.24),Vector3(1.46,.06,.19),WHITE)
		c.box(Vector3(47.52,.041,-25+side*1.06),Vector3(8.3,.012,.09),SEA)
		c.box(Vector3(50.57,1.6,-25+side*4.81),Vector3(.17,2.53,3.26),INK)
		for k in 11:c.box(Vector3(50.69,.55+.19*k,-25+side*4.81),Vector3(.1,.153,3.04),c.steel)
	c.box(Vector3(47.54,3.11,-25),Vector3(6.48,.21,5.1),INK)
	c.box(Vector3(47.55,.014,-25),Vector3(6.3,.036,4.64),TILE)
	for i in 4:
		var x=46.13+.84*i
		c.box(Vector3(x,.46,-26.91),Vector3(.77,.15,.54),SEA)
		c.box(Vector3(x,.79,-27.14),Vector3(.77,.61,.11),SEA)
		c.box(Vector3(x,.22,-26.91),Vector3(.12,.45,.44),INK)
	c.wall(47.4,-26.94,3.36,.63,1.)
	c.box(Vector3(47.5,1.78,-22.84),Vector3(3.43,1.5,.1),INK)
	c.solid(47.5,-23,3.63,.67,1.07,c.steel)
	c.box(Vector3(47.5,1.11,-23),Vector3(3.81,.1,.76),WHITE)
	c.sign3("受 付    /    01",Vector3(47.5,2.23,-22.94),WHITE,.27,PI)
	for x in [44.38,50.62]:
		c.box(Vector3(x,2.77,-25),Vector3(.19,.59,4.27),SEA)
		c.sign3("救 急    +    ER",Vector3(x+(.13 if x>47 else -.13),2.77,-25),WHITE,.38,PI*.5 if x>47 else -PI*.5)
	# Service road under the ward, east access from the canal.
	c.box(Vector3(48.9,5.49,-34.5),Vector3(3.8,2.6,4.8),c.stone)
	c.box(Vector3(50.89,5.55,-34.5),Vector3(.18,1.33,4.31),INK)
	for k in 5:c.box(Vector3(51.,5.55,-36.5+k),Vector3(.1,1.45,.09),SEA)
	for side in [-1,1]:
		var z=-34.5+2.18*side
		c.box(Vector3(47.8,3.91,z-side*.41),Vector3(6.23,.14,.14),RED)
		c.box(Vector3(48.3,.032,z-side*.74),Vector3(8.23,.022,.09),LAMP)
	for x in [45.4,47.6,49.8]:
		c.box(Vector3(x,4.07,-34.5),Vector3(.24,.09,1.68),WHITE)
	for j in range(5):
		for z in [-49.9,-38.7,-13.6,-5.7]:
			c.box(Vector3(47.06,5.64+j*3,z),Vector3(.18,1.63,3.34),INK)
			c.box(Vector3(47.2,5.64+j*3,z),Vector3(.11,1.77,.11),c.steel)
			c.box(Vector3(47.18,4.78+j*3,z),Vector3(.47,.13,3.68),SEA)
