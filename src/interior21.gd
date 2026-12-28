extends RefCounted

# Room-relative coordinates. The two entrances, central corridor and loot points stay open.
const INK=Color("202329")
const BONE=Color("c4bca1")
const ASH=Color("949285")
const WOOD=Color("694435")
const STEEL=Color("49463e")
const OXIDE=Color("824535")
const MOSS=Color("537c72")
const TEA=Color("b78c52")
const NAVY=Color("435567")
const RED=Color("c13b34")

var c
var center:Vector3

func build(city):
	c=city
	for room in c.interiors:
		var p=room.area.get_center()
		center=Vector3(p.x,0,p.y)
		_trim()
		match room.title:
			"Аптека":_dispensary()
			"Автомастерская":_garage()
			"Кофейня":_cafe()
			"Бюро станции":_station()

func b(x,y,z,w,h,d,col,turn=0.,roll=0.):
	c.box(center+Vector3(x,y,z),Vector3(w,h,d),col,turn,roll)
	if h>.08 and y+h*.5>.4 and maxf(w,d)>.18:
		var size=Vector3(w,h,d)
		c.camera_props.append(AABB(center+Vector3(x,y,z)-size*.5,size))

func wire(a,d,w,col):
	c.line(center+a,center+d,w,col)

func sign_on(t,x,y,z,col,size,back=false):
	c.sign3(t,center+Vector3(x,y,z),col,size,PI if back else 0.)

func _trim():
	for side in [-1,1]:
		b(0,3.126,side*3.3,7.77,.145,.22,STEEL)
		b(0,2.52,side*3.93,7.52,.092,.66,INK)
		for s in [-1,1]:
			b(side*3.795,.137,s*2.74,.073,.206,3.12,STEEL)
			b(side*3.79,.991,s*2.74,.078,.079,3.12,INK)
			b(side*3.79,2.536,s*2.74,.078,.091,3.12,INK)
			b(side*3.792,1.732,s*2.74,.062,.047,3.12,STEEL)
		b(side*3.46,.047,0,.68,.019,1.87,INK)
		for i in 5:b(side*3.46,.061,(i-2)*.33,.64,.009,.029,STEEL)
		b(side*1.94,3.182,0,.51,.035,2.22,INK)
	# Displaced documents, clear of the cache.
	for j in 6:
		var x=sin(j*3.51+center.x)*1.44
		var z=cos(j*8.01+center.z)*1.16+.42
		b(x,.044+j*.001,z,.218,.008,.309,ASH if j%2 else BONE,j*.73)
		b(x+.091*sin(j*.73),.05+j*.001,z+.091*cos(j*.73),.158,.006,.034,OXIDE if j==2 else STEEL,j*.73)

func _crt():
	# CRT set on existing counter. The nationwide warning is frozen on the screen.
	b(0,1.365,1.933,.432,.282,.018,NAVY)
	for k in 5:b(-.04,1.26+k*.046,1.919,.244 if k%2 else .294,.013,.012,ASH)
	b(0,1.438,1.906,.418,.061,.018,RED)
	b(0,1.153,1.608,.58,.063,.223,STEEL)
	for j in 3:b(-.021,1.191,1.565+j*.055,.482,.017,.031,ASH)
	b(.476,1.139,1.954,.28,.029,.258,INK)
	b(.48,1.19,1.946,.092,.075,.141,ASH)
	wire(Vector3(.487,1.176,2.023),Vector3(.188,1.169,2.11),.014,INK)
	for i in [-1,1]:
		b(i*1.83,.56,1.763,.91,.68,.038,STEEL)
		for j in 6:b(i*1.83,.348+j*.083,1.736,.747,.03,.021,INK)

func _bottle(x,y,z,col):
	b(x,y+.086,z,.115,.172,.115,col)
	b(x,y+.19,z,.069,.056,.069,INK)
	b(x,y+.094,z,.118,.074,.12,BONE)
	b(x,y+.104,z,.121,.023,.123,OXIDE)

func _dispensary():
	_crt()
	# Traditional dispensary drawers and separated prescription windows.
	b(0,1.325,-3.503,5.93,2.36,.138,INK)
	for j in 4:
		for i in 9:
			var x=(i-4)*.64
			var y=.395+j*.445
			var z=-3.409+(.104 if i==2 and j==2 else 0.)
			b(x,y,z,.61,.41,.136,MOSS if (j+i)%4 else NAVY)
			b(x,y+.059,z+.075,.249,.103,.022,BONE)
			b(x,y-.062,z+.088,.201,.039,.068,STEEL)
	b(0,2.216,-3.401,5.93,.48,.18,BONE)
	sign_on("処 方 せ ん   ・   受 付",0,2.225,-3.29,MOSS,.304)
	for s in [-1,1]:
		b(s*2.53,2.22,-3.28,.302,.093,.028,OXIDE)
		b(s*2.53,2.22,-3.263,.093,.302,.028,OXIDE)
		b(s*1.314,1.56,2.359,.068,.88,.071,STEEL)
		b(s*1.314,2.017,2.359,1.09,.324,.083,BONE)
		sign_on("受付" if s==1 else "お薬",s*1.314,2.025,2.302,INK,.203,true)
	for j in 4:_bottle(-1.92+j*.23,1.12,1.924+.085*(j%2),TEA if j%2 else MOSS)
	b(1.34,1.289,1.901,.555,.33,.362,BONE)
	b(1.34,1.29,1.712,.206,.067,.017,RED)
	b(1.34,1.29,1.702,.067,.206,.017,RED)
	b(1.34,1.467,1.902,.189,.028,.064,STEEL)
	for j in 4:b(1.6-.206*j,.074,1.328-.05*j,.165,.075,.085,TEA if j%2 else ASH,j*1.13)

func _garage():
	# A missing vehicle between the old lift posts, two fresh tracks to the rear shutters.
	for s in [-1,1]:
		var x=s*.743
		for i in 12:
			b(x,.046,3.256-i*.33,.263,.01,.276,STEEL,.015*s)
			b(x+.046*s,.054,3.256-i*.33,.039,.009,.276,INK)
		b(s*1.38,1.414,2.154,.285,2.48,.069,STEEL)
		for i in 5:b(s*1.38,1.624+i*.185,2.11,.322,.082,.022,TEA,0,.32)
	b(1.579,1.474,-4.146,3.515,2.805,.158,STEEL)
	for j in 14:b(1.579,.227+j*.193,-4.047,3.427,.155,.066,ASH if j%5 else NAVY)
	b(1.579,1.688,-3.985,2.383,.545,.064,OXIDE)
	sign_on("立 入 禁 止",1.58,1.7,-3.931,BONE,.343)
	b(-1.596,1.881,-4.015,3.045,1.6,.182,NAVY)
	for j in 7:
		var x=-2.829+j*.211
		var y=2.374-.03*j
		var base=1.49+.074*j
		b(x,(y+base)*.5,-3.884,.054,y-base,.052,ASH)
		for s in [-1,1]:b(x+.047*s,y,-3.876,.05,.108,.053,BONE,0,-.31*s)
		b(x,base,-3.861,.091,.171,.071,OXIDE)
	# Spare wheel bolted to the pegboard.
	var hub=Vector3(-.704,1.895,-3.799)
	for i in 16:
		var angle=TAU*i/16.
		var a=Vector3(sin(angle),cos(angle),0)
		var d=Vector3(sin(angle+TAU/16.),cos(angle+TAU/16.),0)
		wire(hub+.388*a,hub+.388*d,.196,INK)
		wire(hub+.272*a,hub+.272*d,.071,ASH)
		if i%2==0:wire(hub,hub+.261*a,.058,STEEL)
	for j in 3:_bottle(-2.688+.252*j,1.,-3.229,OXIDE)
	b(-1.035,1.1,-3.356,.96,.2,.497,INK)
	b(-1.035,1.166,-3.356,.946,.08,.512,OXIDE)
	wire(Vector3(-2.813,2.603,-3.813),Vector3(-3.137,.342,-3.686),.027,INK)
	wire(Vector3(-3.137,.342,-3.686),Vector3(-2.937,.058,-2.131),.027,INK)

func _cafe():
	# Dark wood bar, split indigo curtains and coffee siphon.
	b(0,1.323,3.519,6.113,2.473,.094,WOOD)
	b(0,1.145,3.392,6.151,.116,.382,STEEL)
	for j in 17:b(-2.903+j*.363,.57,3.454,.302,.984,.058,OXIDE)
	for i in 10:
		var x=-2.622+i*.585
		var h=.844+.039*cos(i*3.)
		b(x,2.5-h*.5,3.334,.561,h,.053,NAVY)
		b(x,2.55-h,3.292,.545,.031,.023,ASH)
	sign_on("珈   琲   ・   夜",0,2.109,3.287,BONE,.432,true)
	for j in 5:_bottle(-2.614+.227*j,1.204,3.365,TEA if j%2 else MOSS)
	b(.18,1.356,3.383,1.089,.288,.318,ASH)
	for j in 5:b(-.181+j*.155,1.381,3.216,.081,.087,.028,STEEL)
	b(.182,1.57,3.367,.854,.107,.232,INK)
	for q in [-1,1]:
		for k in [-1,1]:
			if k<0 and q<0:continue
			var x=q*1.91
			var z=k*2.52
			# Deep upholstered banquette and stitched panels.
			for i in 4:
				b(x-.656+.437*i,.726,z+1.073*k,.409,.591,.154,WOOD)
				b(x-.656+.437*i,.449,z+.793*k,.409,.139,.32,OXIDE)
			b(x,.832,z,.23,.015,.19,BONE)
			b(x+.391,.833,z+.194*k,.26,.014,.357,BONE,-.23)
			b(x+.391,.844,z+.194*k,.175,.01,.231,STEEL,-.23)
			b(x,.977,z,.144,.012,.135,INK)
			b(x+.084,.917,z,.069,.061,.033,BONE)
			b(x-.483,.984,z-.23,.139,.306,.16,STEEL)
			b(x-.483,1.08,z-.228,.162,.126,.177,TEA)
	# Newspaper and an overturned cup below the empty place.
	b(-1.793,.046,1.322,.484,.009,.32,BONE,.23)
	for i in 4:b(-1.792,.054,1.22+i*.056,.342,.008,.024,STEEL,.23)
	b(-1.299,.105,1.203,.213,.129,.124,ASH,.38)

func _station():
	_crt()
	# Route diagram of the closed local line. Its final link was struck out by hand.
	b(0,1.378,-3.488,6.051,2.225,.118,INK)
	b(0,1.342,-3.412,5.903,1.494,.052,BONE)
	sign_on("如 月 駅     /     路 線 図",-1.316,2.298,-3.387,BONE,.266)
	b(-.132,1.378,-3.364,5.343,.083,.045,NAVY)
	wire(Vector3(-2.54,.851,-3.358),Vector3(-1.439,1.378,-3.358),.082,MOSS)
	wire(Vector3(.542,1.378,-3.358),Vector3(1.295,1.836,-3.358),.082,MOSS)
	b(1.862,1.84,-3.354,1.18,.082,.046,MOSS)
	for j in 9:
		var x=-2.749+j*.662
		b(x,1.378,-3.322,.17,.184,.042,OXIDE if j==4 else INK)
		b(x,1.378,-3.291,.095,.105,.034,BONE)
		b(x,1.018 if j%2 else 1.633,-3.337,.349,.052,.04,STEEL)
	for s in [-1,1]:b(1.604,1.346,-3.257,.113,.889,.049,RED,0,.795*s)
	b(1.842,2.289,-3.363,1.592,.339,.067,OXIDE)
	sign_on("運転見合せ",1.843,2.28,-3.313,BONE,.215)
	# Station clock stopped at 03:17.
	var face=Vector3(-1.53,2.035,3.261)
	b(-1.53,2.035,3.389,1.247,1.247,.182,INK)
	b(-1.53,2.035,3.287,1.14,1.14,.026,BONE)
	for i in 12:
		var angle=TAU*i/12.
		var dir=Vector3(-sin(angle),cos(angle),0)
		wire(face+.405*dir,face+.509*dir,.043,STEEL)
	wire(face,face+Vector3(-.257,-.041,-.015),.048,INK)
	wire(face,face+Vector3(-.39,-.083,-.033),.031,RED)
	b(1.268,1.956,3.42,3.314,1.152,.14,NAVY)
	sign_on("03 : 17     急行      運休",1.23,2.18,3.332,BONE,.242,true)
	sign_on("03 : 43     普通      運休",1.23,1.742,3.332,BONE,.242,true)
	for s in [-1,1]:
		var x=s*1.351
		b(x,1.299,2.13,.669,.36,.509,NAVY)
		b(x,1.335,1.851,.494,.071,.061,INK)
		b(x,1.311,1.786,.272,.038,.129,BONE)
		for j in 4:b(x+.114*j-.216,1.495,2.091,.074,.047,.061,RED if j==2 else ASH)
