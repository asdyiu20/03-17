extends RefCounted
const TITLES=["Игровой зал","Ветклиника","Винил «Эхо»","Прачечная","Фотолаборатория","Раменная"]
const TAG=["ИГРЫ","ВЕТ","ВИНИЛ","СТИР.","ФОТО","РАМЭН"]
const JP=["ゲーム  ７７","動物病院","レコード・エコー","コインランドリー","光 写真館","夜鳴きそば"]
const POS=[Vector3(-11,0,13),Vector3(11,0,13),Vector3(-11,0,4),Vector3(11,0,4),Vector3(-11,0,-14),Vector3(11,0,-14)]
const TINT=[Color("644470"),Color("427a68"),Color("933e38"),Color("38617c"),Color("6d3437"),Color("a44b2e")]
const LIGHT=[Color("db88ff"),Color("8ce2b5"),Color("ffba63"),Color("98e7f7"),Color("ff5948"),Color("ffc274")]
const BLACK=Color("181921")
const TAN=Color("d9caac")
const INOX=Color("798689")
const WOOD=Color("714636")
const RED=Color("b33732")
const TEAL=Color("286866")
const HIDE=[Vector3(-2.44,1.08,-3.22),Vector3(2.42,.97,3.22),Vector3(2.4,.95,-3.22),Vector3(-2.42,1.03,3.22),Vector3(-2.44,1.04,-3.22),Vector3(2.42,1.03,3.22)]
const LETTER=[Vector3(.32,1.02,-3.10),Vector3(-.32,1.02,3.21)]
var c
var p
var tint
var light
func b(x,y,z,w,h,d,col,turn=0.,roll=0.):
	c.box(p+Vector3(x,y,z),Vector3(w,h,d),col,turn,roll)
func disc(x,y,z,r,col):
	for j in range(-4,5):
		b(x,y+j*r*.21,z,2.*r*sqrt(1.-pow(j*.21,2.)),r*.216,.023,col)
func sign_at(t,x,y,z,size,col):
	c.sign3(t,p+Vector3(x,y,z),col,size,PI if z>0 else 0.)
static func desk(i):
	return Vector3([-2.36,-2.52,1.98,2.76,.04,-1.92][i],.816,1.97)
const H=3.36
const UPPER=["Ремонтная","Изолятор","Студия","Сушильная","Тёмная комната","Кухня"]
static func tier(pos):
	if pos.x< -15. or pos.x> -7.:return -1
	for i in [0,2,4]:
		if absf(pos.z-POS[i].z)<4.5:return i
	return -1
static func rise(i):return -1. if i==2 else 1.
static func surface(pos):
	var i=tier(pos)
	if i<0:return 0.
	var a=pos-POS[i]
	if a.z>2.43:return H*clampf((a.x*rise(i)+2.17)/4.34,0.,1.)
	return H if pos.y>2.8 else 0.
static func spot(i,j):
	if j==0:return POS[i]+LETTER[0]
	var upper=i%2==0
	var loc=desk(i)+Vector3.FORWARD*.59 if j==1 else HIDE[i]
	if not upper and j==1:loc=desk(i)+Vector3.RIGHT*(.75 if i!=3 else -.75)
	if upper:loc.y+=H
	return POS[i]+loc
func volume(x,y,z,w,h,d):
	c.walls.append(AABB(p+Vector3(x-w*.5,y,z-d*.5),Vector3(w,h,d)))
func panel_wall(x,z,w,d,y,h,color):
	b(x,y+h*.5,z,w,h,d,color)
	volume(x,y,z,w,h,d)
	b(x,y+.13,z,w+.023,.23,d+.024,BLACK)
	b(x,y+h-.14,z,w+.04,.13,d+.042,tint)
func doorway(i):
	var gate=[0.,-1.6,0.,1.5,0.,.04][i]
	var cut=[0.,1.18,0.,1.36,0.,1.08][i]
	for s in [-1,1]:
		var edge=gate+s*.91
		var size=absf(s*3.86-edge)
		var xx=(edge+s*3.86)*.5
		panel_wall(xx,cut,size,.136,0.,3.18,tint.darkened(.42))
		b(xx,1.34,cut,size,.12,.17,tint)
		b(edge,1.22,cut,.1,2.44,.233,INOX)
		if size>2.4:
			b(xx,1.96,cut,2.02,.92,.19,BLACK)
			for k in 5:b(xx+(k-2)*.38,1.96,cut,.342,.82,.22,Color("3a4847"))
			for k in 6:b(xx,1.6+k*.129,cut,1.99,.024,.24,INOX)
	b(gate,2.79,cut,1.86,.8,.17,tint)
	b(gate,2.39,cut,1.97,.047,.29,light)
	sign_at(["","隔離室","","乾燥室","","厨房"][i],gate,2.78,cut-.103,.236,TAN)
	if i==5:
		for j in 6:b(gate+(j-2.5)*.284,2.152,cut,.264,.441,.047,RED if j%2 else WOOD)
		for x in [-2.26,2.26]:
			c.wall(p.x+x,p.z-1.79,1.38,.73,.86)
			b(x,.78,-1.79,1.38,.15,.73,WOOD)
			b(x,.38,-1.79,.16,.76,.16,BLACK)
			for dx in [-.42,.42]:
				b(x+dx,.92,-1.79,.24,.14,.24,TAN)
				b(x+dx,.993,-1.79,.174,.008,.174,WOOD)
	elif i==1:
		panel_wall(1.05,-2.62,.12,1.43,0.,2.15,TEAL)
		for x in [-2.35,-1.48,-.61]:
			c.wall(p.x+x,p.z-1.94,.76,.64,.78)
			b(x,.47,-1.94,.77,.13,.64,TEAL)
			b(x,.78,-2.25,.78,.62,.082,INOX)
			for dx in [-.28,.28]:b(x+dx,.24,-1.94,.053,.5,.5,BLACK)
	else:
		for x in [-2.48,.08]:
			c.wall(p.x+x,p.z-1.96,1.16,.85,.82)
			b(x,.43,-1.96,1.16,.78,.85,INOX)
			for j in 5:b(x,.21+j*.12,-1.532,1.04,.057,.024,BLACK)
			for j in 3:b(x,.85+j*.075,-1.96,.82,.074,.55,TAN if j==1 else TEAL,.16*j)
func loft(i):
	var r=rise(i)
	# The landing has a low entrance at one end and a high exit at the other.
	for s in [-1,1]:
		panel_wall(3.92*s,0,.16,8.8,3.18,3.22,Color("34353c"))
		panel_wall(0,4.4*s,8.,.2,3.18,3.22,tint.darkened(.48))
		for k in [-1,0,1]:
			b(3.824*s,4.84,k*2.13,.052,1.61,1.79,BLACK)
			for j in [-1,1]:b(3.778*s,4.84,k*2.13+j*.423,.045,1.43,.79,Color("48545a"))
			for j in 7:b(3.739*s,5.51-j*.125,k*2.13,.086,.041,1.78,INOX)
	b(0,6.52,0,8.,.26,8.83,BLACK)
	b(0,H-.11,-1.,7.86,.22,6.86,WOOD)
	volume(0,H-.22,-1.,7.86,.22,6.86)
	for j in 17:b(0,H+.005,-4.16+j*.388,7.66,.008,.014,BLACK)
	for j in 17:
		var h=(j+1)*H/17.
		var x=(-2.17+(j+.5)*4.34/17.)*r
		b(x,h*.5,3.366,.258,h,1.846,tint.darkened(.5))
		b(x,h,3.366,.26,.023,1.84,WOOD if i==2 else INOX)
		b(x-.114*r,h+.014,3.366,.025,.02,1.84,light if j%4==0 else BLACK)
	b(2.98*r,H*.5,3.366,1.62,H,1.844,WOOD)
	panel_wall(0,2.43,4.41,.138,0,3.28,tint.darkened(.38))
	volume(2.98*r,0.,2.43,1.62,H,.14)
	b(2.98*r,1.6,2.43,1.62,3.2,.14,tint.darkened(.48))
	b(-2.97*r,2.86,2.43,1.68,.64,.16,tint)
	sign_at("2F   ▲",-2.97*r,2.846,2.319,.277,light)
	b(-2.97*r,2.505,2.43,1.66,.049,.26,light)
	sign_at(["修理室","","録音室","","暗室",""][i],0,1.79,2.334,.35,TAN)
	for j in 3:b((j-1)*.41,1.24,2.34,.27,.058,.094,light)
	volume(-.83*r,H,2.43,6.09,2.4,.15)
	for j in 15:b((-3.71+j*.405)*r,H+.51,2.43,.047,1.02,.076,INOX)
	b(-.85*r,H+1.02,2.43,6.06,.08,.105,WOOD)
	for a in [0.,.89]:
		c.line(p+Vector3(-2.17*r,a,4.14),p+Vector3(2.17*r,a+H,4.14),.074,INOX)
	for x in [-2.47,0,2.47]:
		b(x,6.23,-.33,.68,.19,2.88,BLACK)
		b(x,6.122,-.33,.42,.045,2.6,light)
	for j in 3:
		var xx=(j-1)*2.12
		b(xx,3.372,-.53,2.04,.011,4.16,tint.darkened(.53))
	if i==0:
		for x in [-1.76,1.76]:
			volume(x,H,-.66,1.12,1.93,1.04)
			b(x,H+.84,-.66,1.1,1.68,1.,BLACK)
			b(x,H+1.65,-.66,1.,.55,.97,tint)
			b(x,H+1.34,-.131,.78,.483,.06,Color("1a2331"))
			for k in 4:b(x-.26+.181*k,H+1.4,-.085,.102,.072,.036,light)
			b(x,H+1.01,-.103,1.09,.088,.26,RED)
	elif i==2:
		panel_wall(-1.09,-.52,5.42,.12,H,2.95,BLACK)
		for j in 9:
			b(-3.48+.59*j,4.93,-.52,.535,1.49,.138,Color("526068"))
			b(-3.48+.59*j,4.24,-.52,.53,.064,.175,INOX)
		b(2.68,5.96,-.52,2.22,.13,.21,light)
		b(-.63,4.17,-.354,3.98,.11,.21,WOOD)
		for j in 8:
			var u=-2.21+j*.448
			b(u,4.235,-.336,.369,.035,.167,INOX)
			for k in 4:b(u-.12+k*.074,4.277,-.33,.034,.054,.047,RED if k==1 else BLACK)
		for x in [-3.24,1.25]:
			b(x,4.88,-.36,.584,1.24,.23,BLACK)
			for y in [4.57,5.15]:
				disc(x,y,-.211,.219,INOX)
				disc(x,y,-.18,.18,BLACK)
				disc(x,y,-.15,.048,TAN)
	else:
		panel_wall(1.14,-1.11,5.36,.138,H,2.97,Color("332631"))
		panel_wall(-1.47,-.32,.154,1.49,H,2.97,Color("382531"))
		for j in 5:
			b(-.88+j*.89,5.16,-1.,.679,1.11,.07,BLACK)
			b(-.88+j*.89,5.16,-.95,.591,1.01,.04,INOX)
			b(-.88+j*.89,5.19,-.919,.551,.85,.03,tint)
			b(-.88+j*.89,5.23,-.89,.22,.38,.012,BLACK)

func table(i):
	var a=desk(i)
	var x=a.x;var z=a.z
	volume(x,0.,z,1.29,1.1,.83)
	var shade=WOOD if i in [2,5] else INOX
	b(x,.736,z,1.29,.094,.83,shade)
	b(x,.112,z,1.15,.095,.71,BLACK)
	for u in [-1,1]:
		for v in [-1,1]:b(x+u*.53,.413,z+v*.31,.071,.654,.07,shade)
	b(x,.797,z-.27,.427,.02,.338,TAN,-.21)
	for k in 5:b(x,.81,z-.38+.044*k,.29,.007,.015,BLACK,-.21)
	b(x,.73,z-.42,.62,.034,.02,light)
	var h=1. if x>0. else -1.
	var px=x+.415*h
	match i:
		0:
			for k in 5:b(px,.826+k*.074,z,.32,.067,.2,RED if k==1 else BLACK,.19*k)
			for k in 4:b(x-.417*h,.81,z-.23+.115*k,.089,.035,.086,light)
		1:
			b(px,.85,z,.31,.162,.52,TEAL)
			b(px,.944,z,.26,.057,.45,TAN)
			for k in 3:
				var pos=Vector3(x-.8*h+k*.347*h,.052,z-.64-k*.148)
				for s in [-1,1]:b(pos.x+s*.062,pos.y,pos.z,.094,.01,.106,WOOD,.19)
				b(pos.x,pos.y,pos.z-.114,.061,.012,.09,WOOD)
		2:
			for k in 6:b(px,.872,z+.036*k,.413,.48,.033,[TEAL,RED,BLACK][k%3],.09*k)
			b(px,.86,z,.46,.17,.51,WOOD)
			b(px,.92,z-.258,.256,.078,.018,TAN)
		3:
			for k in 4:b(px,.84+k*.092,z,.41,.091,.53,TEAL if k%2 else INOX,.093*k)
		4:
			b(px,.926,z,.39,.266,.21,BLACK)
			b(px,.99,z,.401,.061,.22,INOX)
			disc(px,.928,z-.14,.107,INOX)
			disc(px,.928,z-.169,.076,BLACK)
			for k in 5:
				b(x-.47,.793,z-.185+.09*k,.172,.011,.133,TAN,.06*k)
				b(x-.47,.802,z-.185+.09*k,.147,.009,.101,BLACK,.06*k)
		5:
			b(px,.944,z,.237,.339,.243,RED)
			for k in 7:b(px+.072*sin(k),1.186,z+.055*cos(k),.017,.366,.017,TAN,0,.074*k-.22)
			b(x-.445,.873,z,.204,.172,.213,TEAL)
func build(city,id):
	c=city;p=POS[id];tint=TINT[id];light=LIGHT[id]
	var tall=id%2==0
	if tall:loft(id)
	else:
		doorway(id)
		table(id)
	for s in [-1,1]:
		for j in range(1,4):
			var z=2.17*j-4.34
			b(3.99*s,4.87,z,.07,1.6,1.94,BLACK)
			b(4.04*s,4.87,z,.08,1.46,1.79,Color("303840"))
			b(4.09*s,4.87,z,.07,1.49,.044,INOX)
			b(4.12*s,4.09,z,.32,.11,2.02,INOX)
		b(4.32*s,2.84,0,.8,.125,3.81,tint)
		b(4.7*s,2.79,0,.04,.05,3.77,light)
		b(4.12*s,1.5,-1.62,.29,.69,.36,BLACK)
		b(4.12*s,1.52,-1.62,.31,.49,.38,light)
		if tall and s>0:continue
		if tall:
			b(0,.46,-3.8,6.39,.86,1.,tint.darkened(.46))
			b(0,.919,-3.79,6.46,.096,1.08,WOOD)
			volume(0,0.,-3.79,6.42,1.03,1.03)
			workshop(id,-1)
			b(.32,.979,-3.47,.47,.02,.322,TAN,.16)
			p.y=H
			table(id)
		volume(0,0.,s*3.79,6.42,1.48,1.03)
		b(0,.46,s*3.8,6.39,.86,1.,tint.darkened(.46))
		b(0,.919,s*3.79,6.46,.096,1.08,INOX if id in [1,3] else WOOD)
		b(0,.84,s*3.28,6.36,.039,.037,light)
		for j in 7:
			b((j-3)*.89,.44,s*3.287,.82,.657,.035,tint)
			b((j-3)*.89,.705,s*3.26,.24,.046,.039,BLACK)
		b(0,2.91,s*3.58,5.84,.15,.25,BLACK)
		b(0,2.818,s*3.58,4.29,.061,.17,light)
		b(0,2.44,s*4.18,6.44,.41,.09,BLACK)
		sign_at(JP[id],0,2.44,s*4.119,.278,light)
		for j in 3:
			var x=(j-1)*2.34
			b(x,.043,s*2.88,2.16,.009,.29,tint.darkened(.2))
		var at=LETTER[0]
		if s<0 and not tall:b(at.x,.98,s*3.47,.47,.02,.322,TAN,.16)
		if s<0 and not tall:
			for j in 4:b(at.x,.995,s*(3.38+j*.046),.29-j*.02,.008,.012,BLACK,.16)
		if (s>0)==(id in [0,2,4]):
			workshop(id,s)
			continue
		match id:
			0:arcade(s)
			1:vet(s)
			2:records(s)
			3:wash(s)
			4:photo(s)
			5:ramen(s)
		p.y=0.
func workshop(i,s):
	# A second work area behind each counter, facing into the room.
	var z=s*3.94
	match i:
		0:
			for x in [-2.32,2.32]:
				b(x,1.58,z,.98,1.21,.49,BLACK)
				for k in 5:
					b(x,1.13+.21*k,z-s*.28,.87,.18,.12,INOX)
					b(x,1.13+.21*k,z-s*.35,.27,.055,.05,BLACK)
			b(0,1.68,z,2.76,.94,.18,BLACK)
			for j in 3:
				sign_at(["01   REN    92000","02   YUU    91050","03   REN    90999"][j],0,1.947-.26*j,z-s*.111,.168,light if j==0 else TAN)
			c.line(p+Vector3(.78,1.02,s*3.5),p+Vector3(1.97,1.68,s*3.36),.065,INOX)
			c.line(p+Vector3(1.97,1.68,s*3.36),p+Vector3(2.13,1.65,s*3.36),.064,INOX)
		1:
			for x in [-2.2,2.2]:
				b(x,1.62,z,1.32,1.28,.45,INOX)
				for k in 3:
					b(x,1.18+k*.36,z-s*.23,1.24,.056,.39,BLACK)
					for j in 6:
						b(x-.5+j*.2,1.307+k*.36,z-s*.29,.14,.204,.149,[TAN,TEAL,WOOD][(j+k)%3])
						b(x-.5+j*.2,1.433+k*.36,z-s*.29,.072,.054,.072,TAN)
			b(0,1.7,z,1.43,.93,.14,BLACK)
			b(0,1.7,z-s*.09,1.28,.79,.048,Color("28434b"))
			for k in 9:
				c.line(p+Vector3(-.44+k*.096,1.84-.04*cos(k),z-s*.13),p+Vector3(-.49+k*.096,1.55+.05*sin(k),z-s*.13),.025,INOX)
			for x in [-1.,1.]:b(x,1.095,s*3.63,.66,.23,.47,TEAL)
		2:
			for x in [-2.43,2.43]:
				b(x,1.57,z,1.09,1.23,.57,BLACK)
				for h in [1.32,1.86]:
					disc(x,h,z-s*.31,.243,INOX)
					disc(x,h,z-s*.34,.203,BLACK)
					disc(x,h,z-s*.37,.075,WOOD)
			b(0,1.33,z,1.98,.66,.54,INOX)
			for x in [-.46,.46]:
				disc(x,1.33,z-s*.3,.278,BLACK)
				disc(x,1.33,z-s*.33,.106,TAN)
			for x in [-1.36,1.36]:
				disc(x,1.269,z-s*.27,.29,RED)
				disc(x,1.51,z-s*.27,.20,RED)
				b(x,1.887,z-s*.31,.092,.872,.066,WOOD)
				b(x,2.223,z-s*.32,.15,.23,.087,TAN)
				b(x,1.348,z-s*.35,.124,.092,.043,BLACK)
		3:
			c.line(p+Vector3(-3.,2.25,z),p+Vector3(3.,2.25,z),.026,INOX)
			for k in 7:
				var x=(k-3)*.755
				var shade=[INOX,TAN,TEAL,WOOD][k%4]
				var h=.62+.21*(k%3)
				b(x,2.24-h*.5,z,.62,h,.07,shade)
				b(x,2.36-h,z-s*.05,.62,.042,.024,BLACK)
				for dx in [-.24,.24]:b(x+dx,2.24,z,.05,.156,.118,WOOD)
			for j in 6:b(1.79,1.03+.097*j,s*3.55,1.16,.09,.43,TAN if j%2 else TEAL,.06*j)
		4:
			for x in [-2.3,-.93,.93,2.3]:
				b(x,1.03,z-s*.22,.92,.11,.73,BLACK)
				b(x,1.56,z,.077,1.09,.084,INOX)
				b(x,2.04,z-s*.18,.42,.29,.45,BLACK)
				b(x,1.81,z-s*.23,.176,.29,.17,INOX)
				b(x,1.65,z-s*.23,.12,.064,.11,RED)
				b(x,1.09,z-s*.22,.52,.025,.42,light.darkened(.24))
		5:
			b(0,2.07,z,3.8,.29,.51,INOX)
			for j in 3:
				var x=(j-1)*1.12
				b(x,1.24,z-s*.23,.77,.48,.62,INOX)
				b(x,1.48,z-s*.23,.81,.062,.66,BLACK)
				b(x,1.54,z-s*.23,.17,.082,.14,WOOD)
				for dx in [-.46,.46]:b(x+dx,1.32,z-s*.23,.175,.064,.095,BLACK)
			for x in [-2.5,2.5]:
				for j in 8:b(x,1.+j*.103,z-s*.17,.62,.091,.53,TAN if j%2 else tint)

func arcade(s):
	for j in 5:
		var x=(j-2)*1.24
		b(x,1.59,3.91*s,1.13,1.22,.65,BLACK)
		b(x,1.62,3.566*s,.93,.8,.072,tint)
		b(x,1.62,3.52*s,.81,.69,.031,Color("142134"))
		b(x,2.138,3.5*s,1.07,.138,.26,light if j%2 or j==0 else RED)
		for k in 6:
			b(x+(k-2.5)*.11,1.78+.07*(k%2),3.49*s,.076,.058,.015,light if j%2 else INOX)
		b(x,1.37,3.49*s,.23,.035,.019,TAN)
		b(x-.2,1.074,3.46*s,.04,.21,.04,BLACK)
		b(x-.2,1.18,3.46*s,.081,.075,.08,RED)
		for k in 2:b(x+.14+.12*k,1.014,s*3.42,.081,.056,.076,TEAL if k else RED)
func vet(s):
	for j in 4:
		var x=(j-1.5)*1.48
		b(x,1.57,3.99*s,1.41,1.16,.42,INOX)
		b(x,1.57,3.76*s,1.31,1.04,.08,BLACK)
		b(x,1.21,3.58*s,1.17,.235,.36,tint if j!=2 else WOOD)
		for k in 9:b(x-.56+k*.14,1.57,3.69*s,.018,1.01,.05,INOX)
		b(x+.37,1.71,3.645*s,.35,.19,.031,TAN)
		b(x+.26,1.71,3.626*s,.04,.138,.015,RED)
		b(x+.26,1.71,3.626*s,.126,.041,.015,RED)
		for k in 3:
			b(x-.49+.135*k,1.05,3.48*s,.098,.17,.1,TAN)
			b(x-.49+.135*k,1.16,3.48*s,.068,.054,.072,RED)
func records(s):
	b(0,1.28,4.02*s,6.36,.62,.34,BLACK)
	for j in 73:
		b((j-36)*.084,1.27,3.81*s,.07,.45+.09*sin(2.4*j),.18,[INOX,BLACK,WOOD,TAN,tint,TEAL][(j*7+floori(j/9.))%6])
	b(0,1.566,3.84*s,6.17,.064,.66,WOOD)
	for j in 7:
		var x=(j-3)*.854
		b(x,1.943,3.87*s,.678,.672,.084,[TEAL,RED,INOX,TAN][j%4])
		disc(x,1.948,3.81*s,.285,BLACK)
		disc(x,1.948,3.78*s,.082,light if j%2 or j==0 else RED)
	for x in [-2.4,2.4]:
		b(x,1.012,3.49*s,.745,.083,.46,BLACK)
		b(x,1.066,3.49*s,.465,.025,.402,INOX)
		b(x+.179,1.098,3.46*s,.024,.044,.318,TAN,.47)
func wash(s):
	for j in 5:
		var x=(j-2)*1.23
		b(x,1.58,3.94*s,1.18,1.23,.64,Color("969d97"))
		b(x,2.05,3.594*s,1.13,.18,.065,INOX)
		b(x+.28,2.05,3.54*s,.26,.115,.056,BLACK)
		b(x+.28,2.05,3.5*s,.132,.047,.018,light if j==0 else TEAL)
		disc(x,1.49,3.57*s,.445,BLACK)
		disc(x,1.49,3.54*s,.379,INOX)
		disc(x,1.49,3.51*s,.321,Color("223341"))
		b(x+.058,1.35,3.478*s,.398,.129,.03,RED if j==0 else tint,0,.22)
		b(x-.09,1.61,3.47*s,.27,.045,.02,INOX,0,.24)
func photo(s):
	for j in 2:
		var z=s*(3.81+j*.21)
		c.line(p+Vector3(-3.2,2.22,z),p+Vector3(3.2,2.22,z),.014,BLACK)
		for k in 11:
			var x=(k-5)*.55
			b(x,1.94,z,.416,.52,.021,TAN,0,.05*sin(k*7.))
			b(x,1.97,z-.023*s,.358,.39,.02,Color("34232c"))
			b(x,1.87,z-.041*s,.14,.172,.016,INOX)
			disc(x,2.014,z-.067*s,.07,INOX)
			b(x,2.214,z,.045,.103,.08,WOOD)
	for j in 4:
		b((j-1.5)*1.5,1.03,3.65*s,.94,.13,.61,INOX)
		b((j-1.5)*1.5,1.1,3.65*s,.87,.02,.541,BLACK)
func ramen(s):
	for j in 7:
		var x=(j-3)*.8
		b(x,1.85,s*4.14,.42,.71,.036,Color("b59974"))
		sign_at(["塩","味噌","醤油"][j%3],x,1.91,s*4.1,.145,BLACK)
		b(x,1.61,s*4.1,.22,.04,.024,RED)
		b(x,1.014,3.65*s,.26,.088,.26,BLACK)
		b(x,1.117,3.65*s,.38,.146,.38,TAN)
		b(x,1.195,3.65*s,.308,.011,.308,WOOD)
		for k in 2:b(x+.053*k,1.232,3.65*s,.021,.022,.54,BLACK,.67)
	for x in [-2.79,2.79]:
		b(x,2.19,3.56*s,.44,.69,.44,RED)
		for k in 8:b(x,1.91+.079*k,3.56*s,.46,.017,.46,WOOD)
		b(x,2.61,3.56*s,.18,.46,.18,BLACK)
