extends MeshInstance3D
# All filaments, impact fragments and seals share a single additive surface.
const ICE=Color("4bdfff")
const CORE=Color("ddffff")
const SEAL=Color("ab75ff")
const HOT=Color("ff5736")
const GOLD=Color("ffd083")
const Y=Vector3.UP
var scene
var strokes=ImmediateMesh.new()
var paint=StandardMaterial3D.new()
var shots=[]
var time=0.
var opened=false
var right=Vector3.RIGHT
var up=Y
var forward=Vector3.FORWARD

func setup(g):
	scene=g
	mesh=strokes
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	paint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
	paint.vertex_color_use_as_albedo=true
	paint.cull_mode=BaseMaterial3D.CULL_DISABLED
	paint.disable_fog=true
	paint.render_priority=3
	custom_aabb=AABB(Vector3(-60,-8,-84),Vector3(175,32,144))

func reset():
	strokes.clear_surfaces()
	shots.clear()

func emit_spell(kind,points):
	if shots.size()>=16:shots.pop_front()
	shots.append({"kind":kind,"age":0.,"pts":points,"life":[.21,.51,.64,.67,.29][kind]})

func quad(a,b,c,d,col,alpha):
	if alpha<=.006:return
	if not opened:
		strokes.surface_begin(Mesh.PRIMITIVE_TRIANGLES,paint)
		opened=true
	strokes.surface_set_color(Color(col,alpha))
	strokes.surface_add_vertex(a);strokes.surface_add_vertex(b);strokes.surface_add_vertex(c)
	strokes.surface_add_vertex(c);strokes.surface_add_vertex(d);strokes.surface_add_vertex(a)

func line(a,b,width,c,alpha):
	var axis=(b-a).cross(forward)
	if axis.length_squared()<.00000001:axis=right
	var v=axis.normalized()*width*.5
	quad(a-v,a+v,b+v,b-v,c,alpha)

func light(a,b,w,c,alpha):
	line(a,b,w*5.,c,.12*alpha)
	line(a,b,w*2.,c,.46*alpha)
	line(a,b,w,CORE,alpha)

func shard(p,size,c,a):
	var v=right*size
	var h=up*size
	quad(p+v,p+h,p-v,p-h,c,a)

func ring(p,r,w,c,a,phase,count=32,gap=0.,vertical=false):
	var v=right if vertical else Vector3.RIGHT
	var h=up if vertical else Vector3.BACK
	for i in count:
		var t=phase+i*TAU/count
		var e=t+(1.-gap)*TAU/count
		var b=v*cos(t)+h*sin(t)
		var d=v*cos(e)+h*sin(e)
		quad(p+b*r,p+b*(r+w),p+d*(r+w),p+d*r,c,a)

func flash(p,k,c,scale_by=1.):
	var a=1.-k
	var size=a*scale_by
	light(p-right*.37*size,p+right*.37*size,.023*size,c,a)
	light(p-up*.13*size,p+up*.13*size,.019*size,c,a)
	for i in 9:
		var t=i*2.39
		var d=right*cos(t)+up*sin(t)
		var b=p+d*(.06+sqrt(k)*(.25+.094*(i%4)))*scale_by-up*k*k*.27
		line(b,b+d*size*.086,.019*size,c,a)

func bolt(p,q,c,k,seed_id,strong):
	var axis=q-p
	var n=clampi(ceili(axis.length()*2.2),5,30)
	var r=axis.normalized().cross(Y).normalized()
	var amp=minf(.25,axis.length()*.065)*(.9 if strong else .52)
	var a=1.-k*k
	var prev=p
	var w=(.057 if strong else .021)*(1.-.6*k)
	for i in range(1,n+1):
		var t=float(i)/n
		var seed_phase=i*37.31+seed_id*2.17+floor(k*5.)*71.71
		var side=r*sin(seed_phase*.762)+Y*sin(seed_phase)
		var b=p+axis*t+side*amp*sin(PI*t)
		if strong:b+=Y*.52*sin(PI*t)
		light(prev,b,w,c,a)
		if strong and i%4==2:
			var end=b+side*.27+axis*.041
			line(b,end,.016,c,a*.83)
			line(end,end+axis*.034-side*.08,.009,c,a*.61)
		prev=b

func cage(p,remaining,big):
	var r=.69 if big else .49
	var a=minf(1.,remaining*3.5)
	var height=2.42 if big else 1.94
	var t=time*.7
	ring(p+Y*.072,r,.05,SEAL,.9*a,t,16,.14)
	ring(p+Y*(height*.65+.12*sin(4*time)),r,.022,SEAL,.95*a,-t,12,.27)
	for i in 6:
		var angle=t+i*TAU/6.
		var d=Vector3(cos(angle),0,sin(angle))*r
		var b=p+d
		line(b+Y*.08,b+Y*height,.022,SEAL,.74*a)
		var m=b+Y*height*fposmod(time*.39+.36*i,1.)
		shard(m,.046,CORE,a)
		line(m,m+Y*.2,.041,SEAL,a*.75)

func aura(p,remain):
	var a=minf(1.,remain*2.)
	ring(p+Y*.078,.58,.046,HOT,a,time*2.,12,.23)
	for i in 3:
		var prev=p
		for j in 12:
			var t=j/11.
			var angle=time*4.8+i*TAU/3.+t*1.76
			var b=p+Vector3(cos(angle)*.48,.15+.98*t+.077*sin(time*5+i),sin(angle)*.48)
			if j:line(prev,b,.043,HOT,t*a*.94)
			prev=b
		shard(prev,.05,GOLD,a)

func draw_fx(f):
	var k=f.age/f.life
	var a=1.-k
	var p=f.pts[0]
	match f.kind:
		0,1,4:
			var power=f.kind==1
			var c=SEAL if f.kind==4 else ICE
			for i in range(0,f.pts.size(),2):
				var u=k if not power else (f.age-.063*(i/2))/.318
				if u<0 or u>=1:continue
				var begin=f.pts[i]
				var end=f.pts[i+1]
				bolt(begin,end,c,u,i,power)
				flash(end,u,c,1.26 if power else .65)
				if power:ring(end,.14+.48*sqrt(u),.035,c,1.-u,time*3.,12,.15,true)
			if f.kind==4:
				ring(p,.13+.38*k,.049,SEAL,a,time*2.,12,.22,true)
		2:
			var r=6.*(1.-pow(1.-k,3))
			ring(p,r,.078,SEAL,a,0.,64)
			ring(p,r*.91,.048,ICE,a,time*.6,36,.12)
			for i in 32:
				var t=i*TAU/32.
				var d=Vector3(cos(t),0,sin(t))
				var edge=p+r*d
				line(edge,edge+Y*(.14+.68*(i%3)*a),.044,SEAL,a*.88)
				line(edge,edge-d*.34,.04,SEAL,a)
		3:
			for i in 3:ring(p+Y*(k*1.65+.19*i),.27+sin(PI*k)*.52,.045,GOLD if i==1 else HOT,a,2*k+i,16,.17)
			flash(p+Y*1.16,k,GOLD)

func focus(weapon,boost):
	if not weapon.focus_node or not weapon.focus_node.is_visible_in_tree():return
	var p=weapon.muzzle()
	var color=GOLD if boost>0 else (SEAL if weapon.short else ICE)
	for j in 3:
		var t=time*3.+TAU*j/3.
		var q=p+right*(.118*cos(t))+up*(.135*sin(t))
		shard(q,.016,color,.94)
		line(q,q+up*.055,.008,color,.65)
	shard(p,.061+.016*sin(time*6.),color,.31)
	if weapon.reload_phase>.04:
		ring(p,.11+.073*weapon.reload_phase,.01,color,.88,time*3.,10,.26,true)

func tick(dt):
	time+=dt
	right=scene.cam.global_basis.x
	up=scene.cam.global_basis.y
	forward=-scene.cam.global_basis.z
	strokes.clear_surfaces()
	opened=false
	for i in range(shots.size()-1,-1,-1):
		var f=shots[i]
		f.age+=dt
		if f.age>=f.life:shots.remove_at(i)
		else:draw_fx(f)
	for e in scene.enemies:
		var p=e.node.position
		if e.bind_time>0:cage(p,e.bind_time,e.big)
		if e.mark_time>0:
			var m=p+Y*(2.84 if e.big else 2.48)
			var a=minf(1.,e.mark_time*2.)
			for s in [-1,1]:
				var v=(right+up*s)*.095
				light(m-v,m+v,.022,HOT,a)
			ring(m,.16,.018,HOT,a,time*1.5,12,.22,true)
	if scene.model.mage:focus(scene.gun,scene.boost)
	if scene.linked and scene.mate_model.mage:focus(scene.mate_gun,scene.mate_boost)
	if scene.model.mage and scene.boost>0 and scene.hp>0:aura(scene.hero.position,scene.boost)
	if scene.linked and scene.mate_model.mage and scene.mate_boost>0 and scene.mate_hp>0:aura(scene.partner.position,scene.mate_boost)
	if opened:strokes.surface_end()
