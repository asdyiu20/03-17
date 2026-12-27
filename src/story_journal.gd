extends "res://journal35.gd"

func entry(g,i):
 if i==0 and g.map_view and not g.linked:
  var guide = g.map_view.guide
  if guide.running and not guide.core.is_empty():
   var step = guide.core
   var room = g.map_view.Venues.selected(g,step.point)
   if room!=null and not room.area.has_point(g.map_view.player()):
    return ["Войди в здание   /   "+room.title,g.map_view.Venues.entrance(room,g.hero.position),false]
   return [step.summary+"   /   "+step.name,step.point,false]
 return super.entry(g,i)

func draw(m):
 super.draw(m)
 if m.guide.running and not m.guide.core.is_empty():
  m.draw_rect(Rect2(347,65,562,56),Color("0a1119"))
  m.label_at(Vector2(630,94),"Текущая цель   /   "+m.guide.core.name,Ink.GOLD,19,538)
  if m.guide.core.point==null:
   m.draw_rect(Rect2(427,153,185,35),Color("1a333a") if tracked==0 else Color("14202a"))
   m.write(m,427,176,"В городе",16,Ink.GOLD,180,HORIZONTAL_ALIGNMENT_RIGHT)

func select(g,i):
 if i==0 and g.map_view.guide.running and g.map_view.guide.book.selected!=0:
  g.map_view.guide.book.select_task(0)
  return
 super.select(g,i)
