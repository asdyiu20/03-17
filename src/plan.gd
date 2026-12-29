extends Control
const Ink = preload("res://ink34.gd")
const Atlas = preload("res://atlas.gd")
const Venues = preload("res://venues.gd")
const Guide = preload("res://guide.gd")
const WHITE = Color("f6f2e6")
const TEAL = Color("6ce6cf")
const MUTED = Color("acbfc3")
const GOLD = Color("ffcb7b")
const DARK = Color("0a131b")
const RULE = Color("30444d")
const PANEL = Color("131f29")
var scene
var journal = false
var jobs = preload("res://story_journal.gd").new()
var route = preload("res://route.gd").new()
var chart = Atlas.new()
var radar = Atlas.new()
var overlay = Control.new()
var guide = Guide.new()
var mini_on = true
var scale_id = 0
var center = Vector2.ZERO
var elapsed = 0.0

func _ready():
 mouse_filter = MOUSE_FILTER_IGNORE
 size = Vector2(1280,720)
 chart.setup(self,Rect2(222,70,836,580),false)
 overlay.mouse_filter = MOUSE_FILTER_IGNORE
 overlay.size = size
 overlay.z_index = 1
 overlay.hide()
 overlay.draw.connect(draw_hud)
 radar.setup(self,Rect2(1076,89,174,148),true)
 overlay.add_child(radar)
 overlay.add_child(guide)
 guide.contact.guide = guide
 overlay.add_child(guide.contact)
 guide.book.host = self
 guide.book.g = scene
 guide.book.guide = guide
 overlay.add_child(guide.book)
 add_child(chart)
 get_parent().add_child.call_deferred(overlay)
 

func field():
 var g = scene
 return not (g.start or g.linked or g.boss or g.paused or g.won or g.hp <= 0 or g.sheet.page or g.stories.opened or g.film.held or g.mixer.visible)

func _input(e):
 if not scene or not scene.map_view or not field(): return
 if visible:
  if journal: return
  var step = 0
  if e is InputEventMouseButton and e.pressed:
   if e.button_index == MOUSE_BUTTON_WHEEL_UP: step = 1
   if e.button_index == MOUSE_BUTTON_WHEEL_DOWN: step = -1
  if e is InputEventKey and e.pressed and not e.echo:
   if e.physical_keycode in [KEY_EQUAL, KEY_KP_ADD]: step = 1
   if e.physical_keycode in [KEY_MINUS, KEY_KP_SUBTRACT]: step = -1
   if e.physical_keycode == KEY_SPACE: center = player()
   if e.physical_keycode == KEY_Y: guide.key(KEY_Y)
   if e.physical_keycode == KEY_F4: mini_on = not mini_on
  if step:
   if scale_id == 0: center = player()
   scale_id = clampi(scale_id+step,0,2)
  return
 if e is InputEventKey and e.pressed and not e.echo:
  if e.physical_keycode==KEY_U and not scene.guidance.visible:
   get_viewport().set_input_as_handled()
   guide.book.open()
   return
  if e.physical_keycode==KEY_J and not scene.guidance.visible and guide.book.interact():
   get_viewport().set_input_as_handled()
   return
  if e.physical_keycode == KEY_F4: mini_on = not mini_on
  if not scene.guidance.visible: guide.key(e.physical_keycode)

func player():
 var p = scene.hero.position
 return Vector2(p.x,p.z)

func _process(dt):
 if not scene or not scene.map_view: return
 guide.observe(scene)
 chart.visible = visible and not journal
 var live = not visible and field() and not scene.guidance.visible
 overlay.visible = live
 if not scene.start and not scene.linked and scene.courier.events.info:
  scene.courier.events.info.position.x = 738 if live and mini_on else 924
 if chart.visible:
  if scale_id > 0:
   var dir = Vector2(int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A)),int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W)))
   var margin = Vector2(418,290)/[4.45,8.0,13.0][scale_id]
   center = (center + dir.normalized()*dt*54).clamp(Vector2(-86,-86)+margin,Vector2(91,34)-margin)
  chart.refresh(Vector2(2,-26) if scale_id==0 else center,[4.45,8.0,13.0][scale_id])
 if not visible: scale_id = 0
 if not live: return
 scene.quiet.intro = 0.0
 guide.tick(scene,minf(dt,0.08))
 guide.contact.scan(scene)
 var was_on = radar.visible
 radar.visible = mini_on
 elapsed += dt
 if elapsed >= 0.033 or radar.visible != was_on or (mini_on and radar.unit!=5.3):
  elapsed = 0.0
  overlay.queue_redraw()
  if mini_on: radar.refresh(player(),5.3)

func area():
 var p = scene.hero.position
 var room = scene.city.room_at(p)
 if room != "": return room
 if p.x < -46: return "Западный порт"
 if p.x > 46: return "Восточный канал"
 if p.z > 18: return "Южный храм"
 if p.z < -52: return "Станция 03"
 if p.x < -23: return "Рынок" if p.z < -6 else "У рынка"
 if p.x > 23: return "Больница" if p.z < -6 else "У больницы"
 if absf(p.z) < 7: return "Перекрёсток"
 return "Главная улица"

func destination():
 if scene.grid_run.active:return [scene.grid_run.SITES[scene.grid_run.choice],scene.grid_run.NAMES[scene.grid_run.choice]]
 var ev = scene.courier.events
 if ev.selected >= 0 and ev.selected < ev.list.size():
  var item = ev.list[ev.selected]
  if not item.done: return [ev.point(item),"Сигнал "+str(ev.selected+1)]
 if guide.running and not guide.current.is_empty() and jobs.tracked<=0:
  var room = Venues.selected(scene,guide.current.point)
  if room!=null and not room.area.has_point(player()):
   return [Venues.entrance(room,scene.hero.position),room.title]
  if room!=null and guide.current.id.begins_with("cache"):
   return [guide.current.point,"Тайник"]
  return [guide.current.point,guide.current.name]
 var pin = jobs.target(scene)
 if jobs.tracked >= 0: return [pin,jobs.NAMES[jobs.tracked]]
 var q = scene.circuit
 var dst = jobs.entry(scene,0)[1]
 if dst == null: return [null,"Враги %d/6" % scene.kills]
 if (q.flags & 3)!=3: return [dst,"Узел 01" if dst==q.STOPS[0] else "Узел 02"]
 return [dst,"Смотритель" if not (q.flags & 4) else "Депо 03"]

func caption():
 var dest = destination()
 if dest[0] == null: return dest[1]
 return "%s   ·   %d м" % [dest[1],ceili(scene.hero.position.distance_to(dest[0]))]

func write(canvas,x,y,s,sz,tint,w,align=HORIZONTAL_ALIGNMENT_LEFT):
 var font = Ink.typeface()
 while sz>11 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>w: sz-=1
 canvas.draw_string(font,Vector2(x,y),s,align,w,sz,tint)

func label_at(p,s,tint,sz=14,w=122):
 write(self,p.x-w*0.5,p.y+sz*0.34,s,sz,tint,w,HORIZONTAL_ALIGNMENT_CENTER)

func doorway():
 if not guide.running or guide.manual or guide.current.is_empty() or guide.contact.active: return
 if scene.zoom>0.08 or scene.raised>0 or scene.calls.ttl>0 or scene.paper.ttl>0 or scene.courier.time>0: return
 var room = Venues.selected(scene,guide.current.point)
 if room==null or room.area.has_point(player()): return
 var door = Venues.entrance(room,scene.hero.position)
 var distance = ceili(door.distance_to(scene.hero.position))
 var loc = door + Vector3.UP*minf(2.45,1.7+distance*0.22)
 if scene.cam.is_position_behind(loc): return
 var spot = scene.cam.unproject_position(loc)*size/scene.cam.get_viewport().get_visible_rect().size
 if not Rect2(0,80,1280,460).has_point(spot): return
 var nameplate = room.title+"   "+str(distance)+" м"
 var w = clampf(Ink.typeface().get_string_size(nameplate,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+52,138,256)
 var pos = Vector2(clampf(spot.x-w/2,16,1264-w),spot.y-49)
 if mini_on and pos.y<266 and pos.x+w>1068: pos.x=1064-w
 var col = Venues.tint(room.title)
 overlay.draw_line(pos+Vector2(w/2,34),spot,col,1.5,true)
 overlay.draw_rect(Rect2(pos,Vector2(w,34)),Color("08131cf0"))
 overlay.draw_rect(Rect2(pos,Vector2(w,2)),col)
 Venues.icon(overlay,pos+Vector2(18,18),room.title,0.96)
 write(overlay,pos.x+36,pos.y+23,nameplate,16,WHITE,w-40)
 overlay.draw_colored_polygon(PackedVector2Array([spot+Vector2(-6,-3),spot+Vector2(6,-3),spot+Vector2(0,5)]),col)

func find_speaker():
 if not guide.running or guide.manual or guide.contact.active or not (guide.current.get("id","").begins_with("tape") or guide.current.get("id","").begins_with("return")): return
 var c = scene.courier
 if c.time>0 or scene.zoom>0.05 or scene.quiet.focus: return
 var i = guide.book.selected-1 if guide.book.selected>1 else c.ROUTE[c.step]
 var at = c.people[i].global_position
 var d = at.distance_to(scene.hero.position)
 if d>21: return
 var v = at+Vector3.UP*1.7
 var loc = scene.cam.unproject_position(v)*size/scene.cam.get_viewport().get_visible_rect().size
 if not scene.cam.is_position_behind(v) and loc.x>42 and loc.x<1238:
  c.pins[i].modulate.a = 1
  return
 var side = 1 if scene.cam.to_local(v).x>0 else -1
 var x = 1108 if side>0 else 28
 var text = guide.current.name+"   "+str(ceili(d))+" м"
 overlay.draw_rect(Rect2(x,333,144,37),Color("09151ef0"))
 var a = Vector2(x+(127 if side>0 else 17),351)
 overlay.draw_colored_polygon(PackedVector2Array([a+Vector2(7*side,0),a+Vector2(-5*side,7),a+Vector2(-5*side,-7)]),GOLD)
 write(overlay,x+(7 if side>0 else 31),357,text,17,WHITE,106,HORIZONTAL_ALIGNMENT_CENTER)

func draw_hud():
 if guide.running and not guide.book.discovered and not guide.contact.active and not guide.skills.panel and not scene.quiet.focus and guide.current.get("id","")=="letter" and scene.courier.step==0 and not guide.manual and not scene.courier.card.visible and scene.quiet.quick=="":
  overlay.draw_rect(Rect2(308,590,664,35),Color("08131dd9"))
  write(overlay,318,613,"На карте «?» отмечает жителей с поручениями.   J   Поговорить",16,GOLD,644,HORIZONTAL_ALIGNMENT_CENTER)
 elif not guide.running and not scene.quiet.focus and scene.quiet.intro>0. and scene.turret<=0. and scene.surge<=0. and scene.emp<=0.:
  write(overlay,30,693,"U   Мои задания",15,GOLD,170)
 doorway()
 find_speaker()
 if not mini_on: return
 if not scene.courier.events.compass.visible:
  overlay.draw_rect(Rect2(1073,64,180,22),Color("081117dd"))
  write(overlay,1083,80,caption(),14,GOLD,158)
 overlay.draw_rect(Rect2(1073,86,180,179),Color("081117dd"))
 overlay.draw_rect(Rect2(1073,86,180,179),Color("88a5a784"),false,1)
 write(overlay,1083,256,area(),14,WHITE,133)
 write(overlay,1225,256,"M",14,GOLD,19,HORIZONTAL_ALIGNMENT_CENTER)

func txt(x,y,s,sz=15,c=WHITE,w=166):
 write(self,x,y,s,sz,c,w)

func _draw():
 if journal and not scene.linked:
  jobs.draw(self)
  return
 draw_rect(Rect2(0,0,1280,720),DARK)
 Ink.ticket(self,18,70,194,580,PANEL,Ink.ORANGE,15)
 Ink.ticket(self,1068,70,194,580,PANEL,TEAL,15)
 draw_rect(Rect2(18,19,5,34),Ink.ORANGE)
 txt(35,45,"03:17",27,GOLD,82)
 txt(120,45,"КИСАРАГИ",26,WHITE,210)
 txt(372,30,"ВЫ ЗДЕСЬ",12,MUTED)
 var face = ["Север","Северо-восток","Восток","Юго-восток","Юг","Юго-запад","Запад","Северо-запад"][posmod(roundi(-scene.yaw*4/PI),8)]
 txt(372,52,area()+"   /   "+face,19,TEAL,300)
 txt(706,30,"ОРИЕНТИР   /   ПО ПРЯМОЙ",12,MUTED,264)
 txt(706,52,caption(),19,GOLD,310)
 draw_rect(Rect2(1068,18,194,37),GOLD)
 label_at(Vector2(1165,36),"Tab    Задания",DARK,17,180)
 if Input.is_physical_key_pressed(KEY_SHIFT):
  txt(32,100,"ЗАВЕДЕНИЯ",16,TEAL)
  for i in Venues.NAMES.size():
   var y = 136+i*49
   var place = Venues.NAMES[i]
   Venues.icon(self,Vector2(45,y),place,1.15)
   txt(68,y+5,place,15,WHITE,136)
 else:
  txt(32,100,"ОБОЗНАЧЕНИЯ",16,TEAL)
  var legend = [
   ["player","Ваш персонаж"],["goal","Ориентир"],["01","Узел питания"],["03","Вход в депо"],
   ["!","Босс"],["1","Сигнал 1–3"],["?","Есть поручение"],["sos","Нужна помощь"],
   ["med","Аптечка"],["call","Телефон"],["mail","Письма Мио"],["cam","Место для фото"],
   ["box","Тайник"],["relay","Реле моста"],["shop","Аптека"],["12","Камера хранения"]]
  for i in legend.size():
   var y = 131+i*31
   Atlas.symbol(self,Vector2(44,y),legend[i][0],1.0)
   txt(67,y+5,legend[i][1],15,WHITE,140)
 draw_rect(Rect2(32,617,166,1),RULE)
 txt(32,638,"Отпусти Shift" if Input.is_physical_key_pressed(KEY_SHIFT) else "Shift   Все заведения",15,GOLD)
 var q = scene.circuit
 var chapter = "ПОСЛЕДНИЙ ПОЕЗД"
 if guide.running and not guide.current.is_empty():
  if guide.book.selected>1: chapter = guide.book.TITLES[guide.book.selected].to_upper()
  elif guide.current.id.begins_with("tape"): chapter = "СТОРОНА А    %d/4"%scene.courier.step
  elif guide.current.id in ["bell","drowned"]: chapter = "МЕДНЫЙ ЗВОН"
 var run = scene.grid_run
 var priority = run.active or jobs.tracked==8
 txt(1082,100,"ПОСЛЕДНИЙ ТОК" if priority else chapter,15,GOLD,170)
 var nodes = int((q.flags&1)!=0)+int((q.flags&2)!=0)
 var phase = 0 if nodes<2 else (1 if not (q.flags&4) else (2 if scene.kills<6 else 3))
 if priority:
  if run.active:
   txt(1082,129,run.NAMES[run.choice],17)
   txt(1082,151,"Удержи круг 5 с",15,MUTED)
   txt(1082,178,"Заряд   %.1f с"%run.charge,15,TEAL)
  else:
   txt(1082,129,"У перехода",17)
   txt(1082,151,"1   Больница",15,MUTED)
   txt(1082,178,"2   Пути",15,TEAL)
 elif guide.running and not guide.current.is_empty():
  var goal = guide.current
  txt(1082,129,goal.name,17)
  txt(1082,151,goal.summary,15,MUTED)
  txt(1082,178,"Ур. %d     Души  %d"%[scene.lv,scene.souls],15,TEAL)
 else:
  txt(1082,129,["Западный порт","Площадь порта","Путь к станции","Станция 03"][phase],17)
  txt(1082,151,["B   Включи оба узла","Убей Смотрителя","Победи 6 врагов","G   Войди в депо"][phase],15,MUTED)
  txt(1082,178,"Узлы   %d/2     Враги   %d/6" % [nodes,mini(scene.kills,6)],15,TEAL)
 draw_rect(Rect2(1082,196,166,1),RULE)
 txt(1082,223,"СИГНАЛЫ     %d / 3"%scene.radio.signals,16,GOLD)
 var ev = scene.courier.events
 for i in ev.list.size():
  var v = ev.list[i]
  var y = 239+44*i
  var selected = ev.selected==i
  draw_rect(Rect2(1077,y,176,38),Color("254448") if selected else DARK)
  Atlas.symbol(self,Vector2(1094,y+19),str(i+1),0.9,v.done)
  txt(1112,y+24,"Упущено" if v.get("failed",false) else "Готово" if v.done else (ev.NAMES[v.kind] if v.seen or v.kind==4 else "Сигнал"),14,TEAL if selected else WHITE,85)
  if not v.done: write(self,1199,y+24,"%d м"%ceili(scene.hero.position.distance_to(ev.point(v))),14,GOLD,47,HORIZONTAL_ALIGNMENT_RIGHT)
 txt(1082,393,"1–3   Поставить метку",14)
 txt(1082,413,"Повторно — снять",14,MUTED)
 draw_rect(Rect2(1082,431,166,1),RULE)
 txt(1082,458,"РАЙОН",16,TEAL)
 var ready = scene.radio.pending()>=0
 var accent = GOLD if ready else TEAL
 draw_rect(Rect2(222,655,836,2),RULE)
 for i in 3:
  var color = TEAL if scene.radio.picked[i]>=0 else (GOLD if scene.radio.opened[i] else RULE)
  draw_rect(Rect2(222+i*280,655,276,2),color)
 var notes = 0
 var loot = 0
 for i in 6:
  notes += scene.stories.count(i)
  loot += int(scene.stories.owns(i))
 var stats = [["Линия 03",int(bool(scene.calls.flags&1))+int(bool(scene.calls.flags&2))+int(bool(scene.calls.flags&4)),3],["Сторона А",scene.courier.step,4],["Мосты",scene.paper.locks_count(),3],["Полевой набор",mini(3,scene.alarms.supplies),3],["Записки",notes,12],["Находки",loot,6],["Багаж",scene.stories.bag_count(),8]]
 for i in stats.size():
  var row = stats[i]
  txt(1082,485+i*24,row[0],14,MUTED)
  write(self,1190,485+i*24,"%d/%d"%[row[1],row[2]],15,TEAL if row[1]==row[2] else WHITE,56,HORIZONTAL_ALIGNMENT_RIGHT)
 txt(20,690,"Отпусти M   /   В город",16,GOLD,196)
 txt(235,690,"Колесо или +/−   Масштаб",15,WHITE,225)
 txt(475,690,"WASD   Сдвиг при зуме",15,MUTED,210)
 txt(690,690,"Пробел   К игроку",15,MUTED,165)
 txt(880,690,"F4   Миникарта",15,WHITE,156)
 txt(1080,690,"O   Эфир  •  Выбор" if ready else "O   Ночной эфир",15,accent,180)


