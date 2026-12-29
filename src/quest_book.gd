extends Control

const Ink = preload("res://ink34.gd")
const TITLES = ["Основное обучение","Сторона А","Чистая перевязка","Последний заказ"]
const PEOPLE = ["Рэн","Ая","Исао"]
const REQUESTS = [
 "На кассете голос моего брата. Передашь её Ае в больнице?",
 "В аптеке остались чистые бинты. Принесёшь упаковку в приёмный покой?",
 "Я оставил в раменной тетрадь с адресами. Поможешь её вернуть?"]
const PRIZES = ["Плеер   •   +5 ОЗ за перевязку","45 душ и аптечка","55 душ"]
const SHOPS = ["Аптека","Раменная"]
const CARGO = ["Бинты","Тетрадь"]
const GOLD = Color("ffd080")
const GREEN = Color("77e1ca")
const IVORY = Color("fff5df")
const MUTED = Color("aac1c8")
const BG = Color("0a151e")
var host
var g
var guide
var selected = 0
var errands = [0,0]
var parcels = []
var cursor = 0
var rows = []
var offer = -1
var last_mouse
var card_boxes = []
var new_quest = 0.0
var discovered = false

func _ready():
 process_mode = Node.PROCESS_MODE_WHEN_PAUSED
 mouse_filter = MOUSE_FILTER_IGNORE
 z_index = 21
 size = Vector2(1280,720)
 hide()

func progress(id):
 if id==1: return g.courier.step
 if id>=2: return errands[id-2]
 return 0

func available(i):
 return progress(i+1)==0

func completed(id):
 return (id==1 and progress(id)>=4) or (id>=2 and progress(id)>=3)

func unfinished():
 var list = [0]
 if g.courier.step>0 and g.courier.step<4: list.append(1)
 for i in 2:
  if errands[i]==1 or errands[i]==2: list.append(i+2)
 return list

func select_task(id):
 if not unfinished().has(id): id = 0
 selected = id
 host.jobs.tracked = -1
 g.courier.events.selected = -1
 guide.manual = false
 guide.hold = 0.0
 if not guide.running and FileAccess.file_exists(guide.FLAG):
  DirAccess.remove_absolute(ProjectSettings.globalize_path(guide.FLAG))
 guide.running = true
 guide.title = ""
 guide.current = objective(id)
 new_quest = 4.0 if id>0 else 0.0

func objective(id):
 if id==0: return guide.next_task(g)
 if id==1: return guide.cassette(g)
 var i = id-2
 var npc = i+1
 if errands[i]==1:
  var at = parcels[i].position
  var story = ["Ае нужны бинты для раненых. Ищи упаковку в аптеке.","Исао забыл тетрадь с адресами в раменной."][i]
  var hint = "Найди вход по метке.   E   Забрать предмет в помещении."
  if g.city.room_at(g.hero.position)==SHOPS[i]:
   hint = "E   Забери предмет с меткой «"+CARGO[i]+"» у входа."
  return guide.task("supply_run"+str(i),SHOPS[i],at,story,hint,"E   "+CARGO[i])
 var text = ["Вернись к Ае у приёмного покоя и передай ей бинты.","Отнеси тетрадь Исао на крытый рынок."][i]
 var action = "E   Передать предмет. Награда — "+PRIZES[npc]+"."
 if g.courier.unsafe(npc): action = "Сначала отгони нападающих. Затем подойди и нажми E."
 return guide.task("return"+str(npc),PEOPLE[npc],g.courier.people[npc].position,text,action,"E   Передать предмет")

func make_parcels():
 if not parcels.is_empty(): return
 for i in 2:
  var n = Node3D.new()
  g.add_child(n)
  for room in g.city.interiors:
   if room.title==SHOPS[i]:
    var v = room.area.get_center()
    n.position = Vector3(v.x-signf(v.x)*2.15,0,v.y)
  if i==0:
   g.block(n,Vector3(0,0.22,0),Vector3(0.52,0.4,0.38),IVORY)
   g.block(n,Vector3(0,0.43,0),Vector3(0.26,0.025,0.08),Color("c83a35"))
   g.block(n,Vector3(0,0.43,0),Vector3(0.08,0.025,0.26),Color("c83a35"))
  else:
   g.block(n,Vector3(0,0.07,0),Vector3(0.44,0.10,0.57),IVORY)
   g.block(n,Vector3(0,0.125,0),Vector3(0.46,0.025,0.59),Color("ce6941"))
   g.block(n,Vector3(-0.17,0.15,0),Vector3(0.035,0.015,0.59),BG)
  var tag = Label3D.new()
  n.add_child(tag)
  tag.text = "◆  "+CARGO[i]
  tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
  tag.position = Vector3.UP*0.83
  tag.font_size = 32
  tag.pixel_size = 0.004
  tag.modulate = GOLD
  tag.outline_size = 9
  tag.visibility_range_end = 9
  n.hide()
  parcels.append(n)

func sync():
 if g.start or g.linked or g.boss or g.won or g.hp<=0:
  for n in parcels: n.hide()
  return
 make_parcels()
 for i in 2: parcels[i].visible = errands[i]==1
 if not unfinished().has(selected):
  selected = 0
  new_quest = 0
 if g.paused or host.visible: return
 var c = g.courier
 for i in 3:
  if available(i) and not c.pending[i] and not c.unsafe(i):
   c.pins[i].text = "?   "+PEOPLE[i]
 var npc = c.near()
 if npc<0 or c.time>0 or c.pending[npc] or c.unsafe(npc): return
 if selected==npc+1 and npc>0 and errands[npc-1]==2:
  c.title.text = TITLES[npc+1]
  c.body.text = "E    Передать предмет"
 elif c.step>0 and c.step<4 and c.ROUTE[c.step]==npc:
  c.body.text = "E    Продолжить «Сторону А»"
 elif available(npc):
  c.title.text = PEOPLE[npc]+"    /    Есть поручение"
  c.body.text = "E    Спросить о задании «"+TITLES[npc+1]+"»"
 elif npc>0 and errands[npc-1]==2:
  c.title.text = TITLES[npc+1]
  c.body.text = "E    Передать предмет"
 elif npc>0 and errands[npc-1]==1:
  c.title.text = TITLES[npc+1]
  c.body.text = REQUESTS[npc]+"   U   Задания"
 elif npc>0 and errands[npc-1]==3:
  c.title.text = PEOPLE[npc]
  c.body.text = ["Спасибо. Этой упаковки хватит до утра.","Я думал, эти адреса уже не вернуть. Спасибо."][npc-1]

func interact():
 var c = g.courier
 var npc = c.near()
 if npc>=0:
  if c.unsafe(npc): return false
  if c.pending[npc]:
   if npc!=0 or c.step!=0: return false
   # The original rescue handler also accepts the cassette. Keep those decisions separate.
   c.pending[npc] = false
   c.paid[npc] = true
   g.souls += 35
   g.energy = g.endurance()
   g.notify("Рэн спасён   /   +35 душ     E   Узнать о поручении")
   return true
  var tape = c.step>0 and c.step<4 and c.ROUTE[c.step]==npc
  if npc>0 and errands[npc-1]==2 and (selected==npc+1 or not tape):
   errands[npc-1] = 3
   g.souls += 45 if npc==1 else 55
   if npc==1: g.kits+=1
   if selected==npc+1: select_task(0)
   g.notify("Выполнено   /   "+TITLES[npc+1]+"   •   "+PRIZES[npc])
   return true
  if tape: return false
  if available(npc):
   open(npc)
   return true
  return false
 return false

func npc_action(i):
 var c=g.courier
 if c.pending[i]:return "Помочь подняться   /   +35 душ"
 var tape=c.step>0 and c.step<4 and c.ROUTE[c.step]==i
 if i>0 and errands[i-1]==2 and (selected==i+1 or not tape):return "Передать предмет"
 if tape:return "Передать кассету"
 if available(i):return "Спросить о поручении"
 return ""

func take_parcel(i):
 errands[i] = 2
 parcels[i].hide()
 g.notify(CARGO[i]+"   /   Предмет получен")

func open(npc=-1):
 if visible or get_tree().paused or guide.contact.active: return
 make_parcels()
 offer = npc
 rows = unfinished()
 for id in range(1,4):
  if completed(id): rows.append(id)
 cursor = maxi(0,rows.find(selected))
 last_mouse = Input.mouse_mode
 g.queued_shot = false
 Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
 host.overlay.show()
 show()
 queue_redraw()
 get_tree().paused = true

func close():
 hide()
 get_tree().paused = false
 Input.mouse_mode = last_mouse

func accept():
 if offer<0:
  if completed(rows[cursor]): return
  select_task(rows[cursor])
  close()
  return
 var npc = offer
 close()
 if npc==0:
  var key = InputEventKey.new()
  key.physical_keycode = KEY_E
  key.pressed = true
  g.courier.handle(key)
  if g.courier.step!=1: return
 else:
  errands[npc-1] = 1
  parcels[npc-1].show()
 select_task(npc+1)
 discovered = true
 g.soundbank.sound("click",-12,1.08)
 g.notify("Принято   /   "+TITLES[npc+1]+"     U   Мои задания")

func _input(e):
 if not visible: return
 get_viewport().set_input_as_handled()
 if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
  for i in card_boxes.size():
   if card_boxes[i].has_point(e.position):
    cursor=i
    accept()
    return
  if Rect2(928,94,48,44).has_point(e.position) or (offer>=0 and Rect2(677,331,225,53).has_point(e.position)): close()
  return
 if not (e is InputEventKey and e.pressed and not e.echo): return
 var k = e.physical_keycode
 if k in [KEY_ESCAPE,KEY_U]:
  close()
 elif k in [KEY_E,KEY_ENTER,KEY_KP_ENTER]:
  accept()
 elif offer<0:
  if k in [KEY_UP,KEY_DOWN]:
   cursor = posmod(cursor+(1 if k==KEY_DOWN else -1),rows.size())
   queue_redraw()
  elif k>=KEY_1 and k<KEY_1+rows.size():
   cursor = k-KEY_1
   accept()

func txt(x,y,t,sz,col,w=590):
 host.write(self,x,y,t,sz,col,w)

func _draw():
 if not visible: return
 card_boxes.clear()
 draw_rect(Rect2(0,0,1280,720),Color("040b14bb"))
 var bottom = 392 if rows.size()==1 else 205+rows.size()*92
 Ink.ticket(self,302,87,676,bottom-17 if offer<0 else 332,BG,GOLD,27)
 txt(330,121,"КИСАРАГИ     /     "+("В ПРОЦЕССЕ" if offer<0 else "ПОРУЧЕНИЕ   •   "+PEOPLE[offer]),15,GREEN)
 txt(943,123,"×",25,IVORY,28)
 if offer>=0:
  txt(330,174,TITLES[offer+1],29,IVORY)
  txt(330,221,REQUESTS[offer],19,IVORY,617)
  txt(330,271,"Награда   /   "+PRIZES[offer],17,GOLD)
  var button = Rect2(330,331,284,53)
  card_boxes.append(button)
  draw_rect(button,GOLD)
  txt(352,365,"E    Взять задание",19,BG,248)
  txt(710,365,"Esc    Не сейчас",18,MUTED,210)
  return
 txt(330,164,"Мои задания",29,IVORY)
 txt(720,159,"На паузе    /    "+str(rows.size())+" в списке",16,MUTED,218)
 for i in rows.size():
  var id = rows[i]
  var row = {} if completed(id) else objective(id)
  var y = 188+i*92
  var rect = Rect2(330,y,620,82)
  card_boxes.append(rect)
  draw_rect(rect,Color("203d42") if i==cursor else Color("142430"))
  draw_rect(Rect2(330,y,4,82),GREEN if i==cursor else Color("314653"))
  txt(348,y+34,str(i+1),21,GOLD,30)
  txt(383,y+32,TITLES[id],20,IVORY,297)
  if completed(id):
   draw_polyline(PackedVector2Array([Vector2(790,y+30),Vector2(796,y+36),Vector2(808,y+22)]),GREEN,3,true)
   txt(820,y+34,"Выполнено",16,GREEN,112)
   txt(383,y+61,"Получено   /   "+PRIZES[id-1],16,MUTED,540)
   continue
  var stage = "" if id==0 else str(progress(id))+"/"+("4" if id==1 else "3")
  var tag = "На карте" if selected==id and guide.running and not guide.manual else ""
  host.write(self,678,y+31,stage+"    "+tag,15,GREEN,249,HORIZONTAL_ALIGNMENT_RIGHT)
  txt(383,y+61,row.name+"   /   "+row.summary,16,MUTED,540)
 if rows.size()==1:
  var names = []
  for i in 3:
   if available(i): names.append(PEOPLE[i])
  if names.is_empty():
   txt(346,331,"Все поручения жителей выполнены.",18,IVORY)
   txt(346,367,"E   Продолжить основное обучение",16,GOLD)
  else:
   txt(346,331,"Ищи «?» на карте. Поручения предлагают   /   "+", ".join(names),18,IVORY)
   txt(346,367,"E   Поговорить и взять задание",16,GOLD)
 txt(330,bottom+34,"Цифры   Выбрать     ↑ ↓   Перейти     E   Отслеживать     U / Esc   Закрыть",16,MUTED,621)
