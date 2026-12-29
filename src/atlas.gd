extends Control
const Ink = preload("res://ink34.gd")
const Venues = preload("res://venues.gd")
const BASE = Color("0b1720")
const CYAN = Color("65f9ed")
const GOLD = Color("ffd07a")
const RED = Color("ff735e")
const MINT = Color("65d7ae")
const WHITE = Color("fff6df")
const BLUE = Color("99caff")
const VIOLET = Color("d7b4ff")
var host
var small = false
var middle = Vector2.ZERO
var unit = 4.45
var busy = []
var g
var hero
var dest
var frame
var overview
var next_turn
var selected_room
var signs = []
var pharmacy

func setup(owner_map,rect,mini_map):
 host = owner_map
 g = host.scene
 small = mini_map
 position = rect.position
 size = rect.size
 clip_contents = true
 mouse_filter = MOUSE_FILTER_IGNORE
 frame = Rect2(Vector2.ZERO,size)

func refresh(at,zoom):
 middle = at
 unit = zoom
 queue_redraw()

func xy(p):
 return size*0.5+(p-middle)*unit

func pt(p):
 return xy(Vector2(p.x,p.z))

func block(x,z,w,h,tone):
 var r = Rect2(xy(Vector2(x,z)),Vector2(w,h)*unit)
 if frame.intersects(r): draw_rect(r,tone)

func terrain():
 draw_rect(frame,Color("101e27ed") if small else Color("101e27"))
 block(-86,-54.5,40,88.5,Color("33403f"))
 block(-46,-54.5,93,88.5,Color("30434e"))
 block(47,-86,44,70,Color("2b424b"))
 block(-6.6,-62,13.2,9,Color("39535b"))
 block(-6.8,-55,13.6,79,Color("425964"))
 block(-46,-6,92,12,Color("405662"))
 for z in [-44,-28,-12]: block(-44,z-2,90,4,Color("405662"))
 block(-45,-52,20,45,Color("4c4b42"))
 block(25,-52,20,45,Color("40495a"))
 block(-20,18,40,15,Color("424853"))
 block(62,-55,6,39,Color("126077"))
 for z in [-45.42,-36.87,-24.92]: block(61,z-1.7,8,3.4,Color("657676"))
 if not small:
  for i in range(-90,101,10):
   var a = xy(Vector2(i,i))
   draw_line(Vector2(a.x,0),Vector2(a.x,size.y),Color("9dcada16"))
   draw_line(Vector2(0,a.y),Vector2(size.x,a.y),Color("9dcada16"))
 for wall in g.city.walls:
  var v = wall.position
  if v.x>50 and v.z> -16: continue
  var dims = Vector2(wall.size.x,wall.size.z)
  if dims.length()*unit<4: continue
  var r = Rect2(pt(v), (dims*unit).max(Vector2(1.6,1.6)))
  if not frame.intersects(r): continue
  draw_rect(r,Color("1b2934") if dims.x*dims.y>6 else Color("172732"))
  if minf(r.size.x,r.size.y)>6: draw_rect(r,Color("637681"),false,1)
 signs.clear()
 pharmacy = null
 for room in g.city.interiors:
  var r = Rect2(xy(room.area.position),room.area.size*unit).grow(-1.5)
  if not frame.intersects(r): continue
  var active = selected_room!=null and selected_room.title==room.title
  var green = room.title=="Аптека"
  var shade = Venues.tint(room.title)
  draw_rect(r,Color("10493b") if green else Color("182734").lerp(shade,0.19))
  draw_rect(r,GOLD if active else shade,false,2.6 if active else 1.0)
  if green:
   pharmacy = r
   if overview:
    for offset in [37,56,75,94]:
     var center = r.get_center()-Vector2(offset,0)
     busy.append(Vector3(center.x,center.y,11))
  # Both shop doors face the street, opposite each other.
  for x in [r.position.x,r.end.x]:
   var at = Vector2(x,r.get_center().y)
   draw_line(at-Vector2(0,unit),at+Vector2(0,unit),Color("485d64"),4)
  var id = g.stories.S.TITLES.find(room.title)
  var done = id>=0 and g.stories.owns(id)
  var p = r.get_center()
  if overview or small:
   p.y += 5 if not green or not small else 0
   if room.area.position.y< -20: p.x += 3 if room.area.position.x<0 else -3
  var factor = 0.86 if overview else (0.9 if small else 1.12)
  if p.distance_to(hero)>24 or not small:
   signs.append([p,room.title,factor,done])
   busy.append(Vector3(p.x,p.y,11*factor))
  if small and green:
   host.write(self,r.position.x,r.end.y-3,"Аптека",11,Venues.GREEN,r.size.x,HORIZONTAL_ALIGNMENT_CENTER)
  if not small and not overview:
   var short_names = {"Фотолаборатория":"Фото","Автомастерская":"СТО","Игровой зал":"Аркады","Бюро станции":"Бюро","Винил «Эхо»":"Эхо","Ветклиника":"Вет.","Прачечная":"Стирка"}
   var title = short_names.get(room.title,room.title) if unit<10 else ("Фотолаб." if room.title=="Фотолаборатория" else room.title)
   host.write(self,r.position.x,r.end.y-6,title,13,Venues.GREEN if green else WHITE,r.size.x,HORIZONTAL_ALIGNMENT_CENTER)
 if small: return
 for z in [-43,-11,20]: passage(-46,z)
 for z in [-43,-34.5,-25]: passage(46,z)
 if overview:
  for line in [[-65,-60,"ЗАПАДНЫЙ ПОРТ"],[-35,-60,"РЫНОК"],[34,-60,"БОЛЬНИЦА"],[0,-69,"СТАНЦИЯ 03"],[68,-10,"ВОСТОЧНЫЙ КАНАЛ"],[0,36,"ЮЖНЫЙ ХРАМ"]]:
   var p = xy(Vector2(line[0],line[1]))
   host.write(self,p.x-86,p.y+4,line[2],14,Color("c4d6dc"),172,HORIZONTAL_ALIGNMENT_CENTER)

func passage(x,z):
 var p = xy(Vector2(x,z))
 if not frame.has_point(p): return
 for s in [-1,1]:
  draw_polyline(PackedVector2Array([p+Vector2(2*s,-4),p+Vector2(7*s,0),p+Vector2(2*s,4)]),GOLD,1.8,true)

static func diamond(p,r):
 return PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r,p+Vector2.UP*r])

static func arrow(c,p,s,angle):
 var shape = PackedVector2Array()
 for v in [Vector2(0,-15),Vector2(10,10),Vector2(0,5),Vector2(-10,10),Vector2(0,-15)]:
  shape.append(p+v.rotated(angle)*s)
 c.draw_polyline(shape,BASE,5*s,true)
 c.draw_colored_polygon(shape,CYAN)
 c.draw_polyline(shape,Color.WHITE,1.3*s,true)

static func symbol(c,p,k,s=1.0,done=false):
 var tint = MINT if done else GOLD
 if k=="player":
  arrow(c,p,s*0.83,0)
  return
 if k=="goal":
  c.draw_polyline(diamond(p,12*s),GOLD,2.6,true)
  return
 if k=="box":
  c.draw_rect(Rect2(p-Vector2(5,4)*s,Vector2(10,8)*s),BASE)
  c.draw_rect(Rect2(p-Vector2(4,3)*s,Vector2(8,6)*s),GOLD)
  c.draw_line(p-Vector2(4,0)*s,p+Vector2(4,0)*s,BASE,1)
  return
 if k=="shop":
  Venues.icon(c,p,"Аптека",s*0.87)
  return
 if k=="relay":
  c.draw_colored_polygon(diamond(p,8*s),BASE)
  c.draw_polyline(diamond(p,7*s),tint,2,true)
  c.draw_circle(p,2*s,tint)
  return
 if k=="cam":
  c.draw_rect(Rect2(p-Vector2(8,6)*s,Vector2(16,12)*s),BASE)
  c.draw_rect(Rect2(p-Vector2(8,6)*s,Vector2(16,12)*s),VIOLET,false,1.6)
  c.draw_circle(p,3.3*s,VIOLET,false,1.4,true)
  return
 if k=="mail":
  c.draw_rect(Rect2(p-Vector2(9,7)*s,Vector2(18,14)*s),BASE)
  c.draw_rect(Rect2(p-Vector2(8,6)*s,Vector2(16,12)*s),WHITE)
  c.draw_polyline(PackedVector2Array([p+Vector2(-8,-5)*s,p+Vector2(0,1)*s,p+Vector2(8,-5)*s]),BASE,1.5,true)
  return
 if k in ["med","sos","call"]:
  var col = RED if k=="sos" else (BLUE if k=="call" else MINT)
  c.draw_circle(p,9*s,BASE,true,-1,true)
  if k=="call":
   c.draw_arc(p,6*s,PI*0.58,PI*0.99,12,col,3*s,true)
   c.draw_circle(p+Vector2(-5,-1)*s,2.5*s,col)
   c.draw_circle(p+Vector2(0,5)*s,2.5*s,col)
   c.draw_arc(p+Vector2(-1,1)*s,6*s,-PI*0.5,0,8,col,1.4,true)
  else:
   if k=="sos": c.draw_circle(p,10*s,RED,false,2,true)
   for v in [Vector2.RIGHT,Vector2.UP]: c.draw_line(p-v*6*s,p+v*6*s,col,3.2*s)
  return
 if k=="!": tint = RED
 if k=="?": tint = Color("c4a4ff")
 if k in ["Р","А","И"]: tint = BLUE
 if k=="12": tint = WHITE if not done else MINT
 if k=="03" and not done: tint = Color("c4cbd2")
 var square = k.length()==2
 if square:
  var rect = Rect2(p-Vector2(12,10)*s,Vector2(24,20)*s)
  c.draw_rect(rect.grow(2),BASE)
  c.draw_rect(rect,tint)
 else:
  c.draw_circle(p,12*s,BASE,true,-1,true)
  c.draw_circle(p,10*s,tint,true,-1,true)
 var fs = maxi(10,roundi((13 if square else 15)*s))
 c.draw_string(Ink.typeface(),p+Vector2(-15,fs*0.34),k,HORIZONTAL_ALIGNMENT_CENTER,30,fs,BASE)

func mark(raw,k,done=false):
 var p = pt(raw)
 if not frame.grow(-5).has_point(p): return
 var s = 0.8 if small else 1.0
 var radius = (6 if k=="box" else (9 if k in ["med","cam","mail","call","relay"] else 12))*s
 var best = p
 var found = false
 for radius_step in [0,14,24,34]:
  for j in (1 if radius_step==0 else 10):
   var a = p+Vector2.RIGHT.rotated(j*TAU/10)*radius_step*s
   if not frame.grow(-radius).has_point(a): continue
   var free = true
   for b in busy:
    if a.distance_squared_to(Vector2(b.x,b.y)) < pow(b.z+radius+1,2):
     free = false
     break
   if free:
    best = a
    found = true
    break
  if found: break
 if not found and k=="box": return
 busy.append(Vector3(best.x,best.y,radius))
 if best!=p:
  draw_line(p,best,BASE,3,true)
  draw_line(p,best,Color("d4e2e5"),1,true)
  draw_circle(p,2,WHITE)
 symbol(self,best,k,s,done)

func contact_marks():
 # Short range only. Walls and closed rooms block a contact.
 for e in g.enemies:
  var offset=e.node.position-g.hero.position
  if e.hp<=0 or offset.length_squared()>100. or absf(offset.y)>2.25: continue
  if not g.city.clear(g.hero.position,e.node.position): continue
  var v=Vector2(offset.x,offset.z)
  if v.length_squared()<.0001:continue
  var pos=hero+v.normalized()*maxf(17.,v.length()*unit)
  draw_circle(pos,5.5,BASE,true,-1,true)
  draw_circle(pos,3.8,Color("ff745c") if not e.big else GOLD,true,-1,true)
  if e.big:draw_arc(pos,6.8,0,TAU,18,GOLD,1.3,true)

func markers():
 var q = g.circuit
 var ev = g.courier.events
 for i in 2: mark(q.STOPS[i],"0"+str(i+1),bool(q.flags&(1<<i)))
 mark(g.GATE,"03",q.complete() and g.kills>=6)
 if q.flags&3: mark(q.STOPS[2],"12",q.claim)
 if (q.flags&3)==3 and not (q.flags&4): mark(host.jobs.entry(g,0)[1],"!")
 if not g.trials.drowned: mark(host.jobs.entry(g,5)[1],"!")
 for i in ev.list.size():
  if not ev.list[i].done: mark(ev.point(ev.list[i]),str(i+1))
 for i in 3:
  var key = "?" if host.guide.book.available(i) else g.courier.NAMES[i].left(1)
  mark(g.courier.people[i].position,"sos" if g.courier.pending[i] else key)
  if g.calls.ready_at(i): mark(g.calls.PLACES[i],"call")
  if g.film.album[i]==null: mark(g.film.SPOTS[i],"cam")
  mark(g.paper.RELAYS[i],"relay",bool(g.paper.locks&(1<<i)))
 for i in 4:
  if g.paper.available(i): mark(g.paper.P[i],"mail")
 if g.paper.has(3) and not g.paper.farewell: mark(g.paper.CROSSING,"mail")
 var a = g.alarms
 for i in a.cars.size():
  if a.medical(i) and not (a.taken&(1<<i)): mark(a.cars[i].position,"med")
 if small: return
 for item in g.cases:
  if item.visible: mark(item.position,"box")

func draw_route():
 next_turn = null
 var path = host.route.find_route(g.city,host.player(),dest)
 if path.size()<2: return
 var a = hero
 var gap = 0.0
 for i in range(1,path.size()):
  var b = xy(path[i])
  var length = a.distance_to(b)
  if small and next_turn==null and not frame.grow(-11).has_point(b): next_turn = b
  if length>0.01:
   while gap<length:
    var at = a.lerp(b,gap/length)
    if frame.has_point(at):
     draw_circle(at,2.6,Color("111d22b0"),true,-1,true)
     draw_circle(at,1.65,GOLD,true,-1,true)
    gap+=8
   gap-=length
  a = b
  if small and next_turn!=null: break

func venue_signs():
 for sign in signs:
  var p = sign[0]
  Venues.icon(self,p,sign[1],sign[2])
  if sign[3]:
   draw_circle(p+Vector2(9,8),4,BASE)
   draw_circle(p+Vector2(9,8),3,MINT)
 if overview and pharmacy!=null:
  var at = pharmacy.get_center()
  var pill = Rect2(at-Vector2(102,12),Vector2(74,24))
  draw_line(pill.get_center(),at-Vector2(14,0),Venues.GREEN,1.8,true)
  draw_rect(pill,Color("092921"))
  draw_rect(pill,Venues.GREEN,false,1)
  host.write(self,pill.position.x,at.y+5,"АПТЕКА",14,Venues.GREEN,74,HORIZONTAL_ALIGNMENT_CENTER)

func target():
 if dest==null: return
 var p = pt(dest)
 if selected_room!=null and frame.grow(-10).has_point(p) and not selected_room.area.has_point(host.player()):
  var door = pt(Venues.entrance(selected_room,g.hero.position))
  var d = signf(xy(selected_room.area.get_center()).x-door.x)
  var f = 1 if small or overview else 1.55
  draw_colored_polygon(PackedVector2Array([door+Vector2(4*d,0)*f,door+Vector2(-6*d,5)*f,door+Vector2(-6*d,-5)*f]),GOLD)
  return
 if frame.grow(-18).has_point(p):
  draw_polyline(diamond(p,16 if small else 21),BASE,5,true)
  draw_polyline(diamond(p,16 if small else 21),GOLD,2.5,true)
 else:
  var v = (next_turn if small and next_turn!=null else p)-size*0.5
  var r = size*0.5-Vector2(11,11)
  var edge = size*0.5+v/maxf(absf(v.x)/r.x,absf(v.y)/r.y)
  var d = v.normalized()
  var side = d.orthogonal()*6
  draw_circle(edge,10,BASE,true,-1,true)
  draw_colored_polygon(PackedVector2Array([edge+d*8,edge-d*4+side,edge-d*4-side]),GOLD)

func _draw():
 if not g: return
 overview = unit<5
 hero = pt(g.hero.position)
 dest = host.destination()[0]
 selected_room = Venues.selected(g,dest)
 if not g.grid_run.active and host.guide.running and not host.guide.manual and not host.guide.current.is_empty():
  selected_room = Venues.selected(g,host.guide.current.point)
 if small and not g.grid_run.active and host.guide.running and host.guide.current.get("id","").begins_with("cache") and host.jobs.tracked<=0:
  dest = null
  selected_room = null
 busy = [Vector3(hero.x,hero.y,12 if small else 16)]
 terrain()
 for i in g.alarms.active:
  draw_circle(pt(g.alarms.cars[i].position),unit*12,Color("ffad5022"))
  draw_circle(pt(g.alarms.cars[i].position),unit*12,GOLD,false,1.4,true)
 if g.calls.ping_left>0: draw_circle(pt(g.calls.ping_point),11,RED,false,2,true)
 var angle = -g.yaw
 var cone = PackedVector2Array([hero])
 for j in 17: cone.append(hero+Vector2.UP.rotated(angle-0.53+j*0.06625)*(38 if small else 54))
 draw_colored_polygon(cone,Color("71fff940"))
 if dest!=null: draw_route()
 else: next_turn = null
 if small and g.quiet.focus:
  # Active objective, rescues and nearby medicine stay visible during combat.
  for i in 3:
   if g.courier.pending[i]:mark(g.courier.people[i].position,"sos")
  for i in g.alarms.cars.size():
   if g.alarms.medical(i) and not (g.alarms.taken&(1<<i)):mark(g.alarms.cars[i].position,"med")
 else:
  venue_signs()
  markers()
 target()
 if small and g.quiet.focus:contact_marks()
 draw_circle(hero,11 if small else 15,BASE,true,-1,true)
 draw_circle(hero,12 if small else 16,CYAN,false,1.6,true)
 arrow(self,hero,0.78 if small else 1.07,angle)
 if not small:
  draw_rect(frame,RULE_COLOR,false,1.5)
  var meters = 10 if unit<10 else 5
  var p = Vector2(21,size.y-19)
  draw_line(p,p+Vector2(meters*unit,0),WHITE,2)
  host.write(self,21,size.y-26,str(meters)+" м",13,WHITE,65)
  if overview: host.write(self,18,26,"СЕВЕР   ↑",14,CYAN,115)
 else:
  draw_rect(Rect2(3,3,17,17),BASE)
  host.write(self,7,16,"С",12,WHITE,14)
const RULE_COLOR = Color("445b65")
