extends RefCounted

# A single seeded sheet shared by the station files and the two HUD scraps.
static var stock
static var pen
static var rims={}

static func prepare():
	if stock:return
	var rng=RandomNumberGenerator.new()
	rng.seed=317
	var img=Image.create(384,256,false,Image.FORMAT_RGBA8)
	for y in 256:
		for x in 384:
			var edge=minf(mini(x,383-x)*.66,mini(y,255-y))
			var stain=sin(x*.039+y*.017)*sin(y*.09)*.023+.016*cos(y*.36+x*.035)
			var value=.93+rng.randf_range(-.062,.062)+stain-.18*exp(-edge*.13)
			if absf(Vector2(x-312,y-73).length()-55.)<1.6:value-=rng.randf_range(.02,.13)
			if x==185 or y==121:value-=.11
			if x==186 or y==122:value+=.1
			if y%17==0:value-=.065
			img.set_pixel(x,y,Color(value,value*.901,value*.72))
	stock=ImageTexture.create_from_image(img)
	pen=SystemFont.new()
	pen.font_names=PackedStringArray(["Segoe Print","Comic Sans MS","Arial"])

static func scrap(c,x,y,w,h,tint,angle=0.):
	prepare()
	var id=Vector2(w,h)
	if not rims.has(id):
		var rng=RandomNumberGenerator.new()
		rng.seed=int(w*h)
		var outline=PackedVector2Array()
		var uv=PackedVector2Array()
		for edge in 4:
			var a=[Vector2.ZERO,Vector2(w,0),id,Vector2(0,h)][edge]
			var dir=[Vector2(w,0),Vector2(0,h),Vector2(-w,0),Vector2(0,-h)][edge]
			var n=clampi(int(dir.length()/11.),5,56)
			for i in n:
				var p=a+dir*float(i)/n
				if i>0:p+=dir.normalized().rotated(PI*.5)*rng.randf_range(.2,minf(5.,h*.05))*(1.9 if i%13==3 else 1.)
				outline.append(p)
				uv.append(p/id)
		rims[id]=[outline,uv]
	var rim=rims[id]
	var base=Vector2(x,y)
	c.draw_set_transform(base+Vector2(2,5),angle)
	c.draw_colored_polygon(rim[0],Color(0,0,0,.4*tint.a))
	c.draw_set_transform(base,angle)
	c.draw_colored_polygon(rim[0],tint,rim[1],stock)
	c.draw_set_transform(Vector2.ZERO)

static func dossier(c):
	scrap(c,40,44,1190,652,Color("65584b"),-.019)
	scrap(c,64,15,1165,668,Color("c2b9a2"),.018)
	for j in 17:
		c.draw_circle(Vector2(76,60+j*36),5,Color("302c29"))
	c.draw_set_transform(Vector2(992,685),-.032)
	c.draw_string(pen,Vector2.ZERO,"Не садись в последний поезд.",HORIZONTAL_ALIGNMENT_LEFT,267,13,Color("482624"))
	c.draw_set_transform(Vector2.ZERO)

static func file(c):
	scrap(c,38,53,563,602,Color("756854"),-.044)
	scrap(c,57,20,573,629,Color.WHITE,.021)
	for i in 12:c.draw_circle(Vector2(66,60+46*i),4,Color("4a372a"))
	c.draw_set_transform(Vector2(379,62),-.069)
	c.draw_rect(Rect2(-51,-12,104,27),Color("9e382acc"),false,2.)
	c.draw_string(pen,Vector2(-44,7),"АРХИВ  03",HORIZONTAL_ALIGNMENT_LEFT,95,16,Color("9e382a"))
	c.draw_set_transform(Vector2.ZERO)
	c.draw_set_transform(Vector2(163,20),-.09)
	c.draw_rect(Rect2(-54,-8,108,23),Color("b49e72a0"))
	c.draw_set_transform(Vector2.ZERO)