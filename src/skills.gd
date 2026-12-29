extends RefCounted

const KEYS = ["Q","СКМ","F"]
const KITS = [
 ["Турель","Импульс","Форсаж"],
 ["Цепь","Стазис","Резонанс"],
 ["Вихрь","Тень","Азарт"]]
const RESULTS = [
 ["Турель сама обстреливает врагов в радиусе 15 м.","Импульс прошёл от тебя и каждой турели.","Стреляй сейчас. Ты и турель стреляете быстрее."],
 ["Цепь поразила цель. Метки усиливают разряд.","Стазис действует на врагов в радиусе 6 м.","Заряд восстановлен. Удерживай ЛКМ для усиленной атаки."],
 ["Клинок прошёл по кругу. Отступи после удара.","Ненадолго ты неуязвима. Восстановлено до 30 сил.","Атакуй на ЛКМ. Серии ударов стали быстрее."]]

var learned = [false,false,false]
var previous = []
var role = 0
var result = -1
var feedback = 0.0
var selected = -1
var panel = false

func reset():
 learned = [false,false,false]
 previous = []
 feedback = 0.0
 selected = -1
 panel = false

func observe(g):
 role = 2 if g.model.rogue else (1 if g.model.mage else 0)
 # Each heroine uses the same three cooldown slots. A failed cast leaves
 # its slot at zero (notably Chain without a target and an interrupted Whirl).
 var live = [g.turret,g.emp,g.surge]
 if not previous.is_empty():
  for i in 3:
   if learned[i] or live[i]<=previous[i]+0.1: continue
   if i==0 and role==0 and g.gadgets.is_empty(): continue
   if i==2 and g.boost<=0: continue
   learned[i] = true
   result = i
   feedback = 2.4
 previous = live

func lesson(g,dt):
 panel = false
 if feedback>0:
  feedback = maxf(0,feedback-dt)
  panel = true
  selected = result
  var title = "%s   ·   Применено %d/3"%[KITS[role][result],learned.count(true)]
  return [title,RESULTS[role][result]]
 if not learned.has(false) or g.kills<1: return []
 var dist = INF
 var near_sentry = false
 var marked = false
 for e in g.enemies:
  if e.hp<=0 or e.rise>0.26 or e.big or e.elite or e.flooded: continue
  var pos = e.node.position
  var d = g.hero.position.distance_to(pos)
  if role==0:
   for device in g.gadgets:
    var src = device.node.position
    if src.distance_to(pos)<6 and g.city.clear(src,pos): near_sentry = true
  if d>15 or d>=dist: continue
  if not g.city.clear(g.hero.position+Vector3.UP,pos+Vector3.UP): continue
  dist = d
  marked = e.mark_time>0
 if dist>15 and not near_sentry: return []
 panel = true
 var order = [0,1,2]
 if role==0 and dist>=6 and not near_sentry: order = [0,2,1]
 if role==1 and dist<6 and not marked: order = [1,0,2]
 if role==2 and dist>2.6: order = [1,0,2] if g.energy<21 else [0,1,2]
 selected = -1
 for slot in order:
  if not learned[slot] and previous[slot]<=0:
   selected = slot
   break
 if selected==-1:
  selected = learned.find(false)
  return ["%s восстанавливается."%KITS[role][selected],"Держи дистанцию. Следи за временем на панели способностей."]
 match role:
  0:
   if selected==0: return ["Поставь турель рядом с собой. Она прикроет тебя на 9 секунд.","Q   Установить турель     Цель должна быть в пределах 15 м."]
   if selected==1:
    if dist>=6 and not near_sentry: return ["Импульс исходит и от тебя, и от турели.","Подпусти врага на 6 м к себе или к турели."]
    return ["Импульс оглушает врагов. В обеих зонах они получат двойной урон.","СКМ   Выпусти импульс сейчас, пока противник рядом."]
   return ["Форсаж ускоряет стрельбу героини и всех установленных турелей.","F   Включи форсаж и стреляй на ЛКМ."]
  1:
   if selected==0:
    if dist>14: return ["Для Цепи нужен противник не дальше 14 м.","Подойди ближе и попади по нему на ЛКМ, чтобы поставить метку."]
    return ["Цепь перескакивает между целями. Метка усилит разряд.","Q   Разряди Цепь по метке." if marked else "ЛКМ   Пометь врага попаданием. Затем нажми Q."]
   if selected==1:
    if dist>=6: return ["Стазис останавливает врагов в радиусе 6 м.","Подпусти врага ближе. Приготовься нажать СКМ."]
    return ["Противник в зоне стазиса. Останови его и отойди.","СКМ   Стазис     Атакуй неподвижную цель на ЛКМ."]
   return ["Резонанс вернёт до 30 ОЗ и полностью зарядит активное заклинание.","F   Резонанс     Удерживай ЛКМ, пока действует усиление."]
  2:
   if selected==0:
    if g.energy<21: return ["Для Вихря нужна 21 единица выносливости.","Отпусти Shift и восстанови силы." if learned[1] else "СКМ   Тень вернёт до 30 сил и защитит от удара."]
    if dist>2.6: return ["Вихрь бьёт по кругу на расстоянии клинка.","Подойди ближе к врагу. Приготовься нажать Q."]
    return ["Враг в пределах удара. Вихрь заденет и тех, кто стоит за спиной.","Q   Вихрь     Примени между ударами катаны."]
   if selected==1: return ["Тень защитит тебя на 0,85 секунды и вернёт до 30 сил.","СКМ   Включи Тень перед атакой врага и отойди."]
   return ["Азарт ускорит удары катаной. Используй его перед серией.","F   Азарт     Подойди и атакуй на ЛКМ."]
 return []

func draw(c):
 if not panel: return
 var ink = Color("09151ee8")
 var gold = Color("ffcb7b")
 var green = Color("82e4cd")
 c.draw_rect(Rect2(30,177,216,126),ink)
 c.draw_rect(Rect2(30,177,3,126),gold)
 c.line("СПОСОБНОСТИ    %d/3"%learned.count(true),40,200,194,15,gold)
 for i in 3:
  var y = 211+29*i
  var tint = green if learned[i] else (gold if i==selected else Color("afc1c8"))
  c.draw_rect(Rect2(45,y,24,22),tint)
  c.line(KEYS[i],45,y+16,24,10 if i==1 else 15,ink)
  c.line(KITS[role][i],71,y+16,103,15,tint)
  if learned[i]:
   c.draw_polyline(PackedVector2Array([Vector2(198,y+11),Vector2(203,y+16),Vector2(214,y+5)]),green,2.5,true)
  elif previous[i]>0:
   c.line("%d с"%ceili(previous[i]),176,y+16,49,14,tint)
  elif i==selected:
   c.line("Сейчас",175,y+16,52,13,tint)
