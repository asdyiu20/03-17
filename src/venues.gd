extends RefCounted
const NAMES = ["Аптека","Автомастерская","Кофейня","Бюро станции","Фотолаборатория","Раменная","Винил «Эхо»","Прачечная","Игровой зал","Ветклиника"]
const GREEN = Color("55f5ac")
const NAVY = Color("0a1922")
const PAPER = Color("fff8eb")
const COLORS = ["55f5ac","ffbc6b","f9ca92","83d5ff","d8b0ff","ff9876","fc9ed4","80e7ee","c2aeff","a6e3bc"]

static func tint(title):
 var i = NAMES.find(title)
 return Color(COLORS[i]) if i>=0 else PAPER

static func icon(c,p,title,scale_factor=1.0):
 var col = tint(title)
 c.draw_set_transform(p.round(),0,Vector2.ONE*scale_factor)
 if title=="Аптека":
  c.draw_rect(Rect2(-12,-12,24,24),NAVY)
  c.draw_rect(Rect2(-11,-11,22,22),Color("008750"))
  c.draw_rect(Rect2(-11,-11,22,22),GREEN,false,1.5)
  c.draw_rect(Rect2(-8,-2.5,16,5),Color.WHITE)
  c.draw_rect(Rect2(-2.5,-8,5,16),Color.WHITE)
 else:
  c.draw_circle(Vector2.ZERO,12,NAVY,true,-1,true)
 match title:
  "Автомастерская":
   c.draw_line(Vector2(-6,6),Vector2(4,-4),col,4,true)
   c.draw_circle(Vector2(-5,5),3,col,true,-1,true)
   c.draw_circle(Vector2(-5,5),1,NAVY,true,-1,true)
   c.draw_circle(Vector2(3,-3),5,col,true,-1,true)
   c.draw_line(Vector2(3,-3),Vector2(8,-8),NAVY,4,true)
  "Кофейня":
   c.draw_arc(Vector2(4,0),3,-PI/2,PI/2,10,col,2,true)
   c.draw_rect(Rect2(-7,-3,11,6),col)
   c.draw_line(Vector2(-5,3),Vector2(2,3),col,2)
   c.draw_line(Vector2(-7,6),Vector2(7,6),col,1.7)
   for x in [-3,1]: c.draw_line(Vector2(x,-5),Vector2(x+1,-8),col,1.4,true)
  "Бюро станции":
   c.draw_rect(Rect2(-7,-8,14,13),col)
   c.draw_rect(Rect2(-5,-6,10,5),NAVY)
   for x in [-4,4]:
    c.draw_circle(Vector2(x,2),1.4,NAVY)
    c.draw_line(Vector2(x,5),Vector2(x*1.6,8),col,2,true)
  "Фотолаборатория":
   c.draw_rect(Rect2(-8,-5,16,12),col)
   c.draw_rect(Rect2(-4,-7,7,3),col)
   c.draw_circle(Vector2(0,1),4.6,NAVY,true,-1,true)
   c.draw_circle(Vector2(0,1),2.5,col,true,-1,true)
  "Раменная":
   c.draw_colored_polygon(PackedVector2Array([Vector2(-8,0),Vector2(8,0),Vector2(4,6),Vector2(-4,6)]),col)
   c.draw_line(Vector2(-8,-2),Vector2(8,-2),col,1.6)
   for x in [-3,2]: c.draw_line(Vector2(x,-3),Vector2(x+5,-8),col,1.6,true)
  "Винил «Эхо»":
   c.draw_circle(Vector2.ZERO,8,col,false,1.8,true)
   c.draw_circle(Vector2.ZERO,3.8,col,true,-1,true)
   c.draw_circle(Vector2.ZERO,1.3,NAVY)
   for a in [0,PI]: c.draw_arc(Vector2.ZERO,5.6,a,a+0.95,8,col,1.4,true)
  "Прачечная":
   c.draw_rect(Rect2(-7,-8,14,16),col)
   c.draw_circle(Vector2(0,2),5,NAVY,true,-1,true)
   c.draw_arc(Vector2(0,2),3,0,PI,12,col,1.4,true)
   c.draw_line(Vector2(-5,-5),Vector2(-1,-5),NAVY,2)
   c.draw_circle(Vector2(4,-5),1,NAVY)
  "Игровой зал":
   c.draw_rect(Rect2(-6,-5,12,9),col)
   for x in [-6,6]: c.draw_line(Vector2(x,-4),Vector2(x*1.2,6),col,4,true)
   c.draw_line(Vector2(-6,0),Vector2(-1,0),NAVY,1.8)
   c.draw_line(Vector2(-3.5,-2.5),Vector2(-3.5,2.5),NAVY,1.8)
   for v in [Vector2(3,1),Vector2(6,-2)]: c.draw_circle(v,1.3,NAVY,true,-1,true)
  "Ветклиника":
   for x in [-7,-2.5,2.5,7]: c.draw_circle(Vector2(x,-6 if absf(x)<4 else -2),2.1,col,true,-1,true)
   c.draw_circle(Vector2(0,3),4.5,col,true,-1,true)
   for x in [-3,3]: c.draw_circle(Vector2(x,5),3,col,true,-1,true)
 c.draw_set_transform(Vector2.ZERO)

static func selected(g,goal):
 if goal!=null:
  var pos = Vector2(goal.x,goal.z)
  for room in g.city.interiors:
   if room.area.has_point(pos): return room
 return null

static func entrance(room,player):
 var r = room.area
 var x = r.position.x+0.08 if player.x<r.get_center().x else r.end.x-0.08
 return Vector3(x,0,r.get_center().y)
