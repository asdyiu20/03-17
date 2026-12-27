extends Control

const Ink = preload("res://ink34.gd")
const VIEW = Vector2(1280,720)
const DARK = Color("08131b")
const PALE = Color("f6f1df")
const GOLD = Color("ffce7d")
const MINT = Color("82e4cd")
var guide
var awaiting = true
var active = false
var watch_reward = false
var kills_before = 0
var box = Rect2()
var target_name = ""
var gain = 0
var rows = []
var heading = ""
var reward_text = ""
var reward_time = 0.0

func _ready():
 size = VIEW
 mouse_filter = MOUSE_FILTER_IGNORE
 process_mode = Node.PROCESS_MODE_WHEN_PAUSED
 z_index = 5
 hide()

func reset_lesson():
 awaiting = true
 watch_reward = false
 reward_time = 0.0

func screen_point(g,p):
 return g.cam.unproject_position(p) * VIEW / g.cam.get_viewport().get_visible_rect().size

func visible_target(g):
 var best = null
 var distance = INF
 for enemy in g.enemies:
  if enemy.big or enemy.elite or enemy.flooded or enemy.hp<=0 or enemy.rise>0.26: continue
  var node = enemy.node
  if not node.is_visible_in_tree(): continue
  var base = node.global_position
  var d = base.distance_to(g.hero.global_position)
  if d>16.0 or d>=distance: continue
  var top = base + Vector3.UP*node.scale.y*1.9
  var chest = base.lerp(top,0.63)
  if g.cam.is_position_behind(chest): continue
  var at = screen_point(g,chest)
  if not Rect2(56,65,1168,505).has_point(at): continue
  if not g.city.clear(g.cam.global_position,chest): continue
  if not g.city.clear(g.hero.global_position+Vector3.UP*1.35,chest): continue
  var head = screen_point(g,top)
  var foot = screen_point(g,base)
  var h = clampf(foot.y-head.y+24,68,380)
  var w = clampf(h*0.52,54,198)
  box = Rect2(Vector2(at.x-w/2,clampf(head.y-11,45,675-h)),Vector2(w,h))
  best = enemy
  distance = d
 return best

func stage_first_enemy(g):
 # Use the normal spawn budget. Prefer a clear spot ahead instead of
 # waiting for a random encounter behind the player's back.
 if not awaiting or not guide.running or guide.quiet_start or g.kills>0: return
 if g.next_spawn>0.45 or not g.enemies.is_empty() or g.calls.freeze>0: return
 if g.circuit.flags!=0 or g.hero.position.y>0.4 or g.city.room_at(g.hero.position)!="": return
 if g.calls.ttl>0 or g.paper.ttl>0 or (g.courier.card.visible and g.courier.time>0): return
 var origin = g.hero.position
 var front = Vector3.FORWARD.rotated(Vector3.UP,g.yaw)
 for reach in [11.0,12.5,10.6]:
  for side in [0.14,0.0,-0.16,0.31,-0.32]:
   var point = origin+front.rotated(Vector3.UP,side)*reach
   point.y = 0
   if absf(point.x)>20 or point.z< -51 or point.z>29: continue
   if not g.city.space.free_at(point,0.46) or not g.city.clear(origin,point): continue
   var chest = point+Vector3.UP*1.18
   if g.cam.is_position_behind(chest) or not g.city.clear(g.cam.global_position,chest): continue
   if not Rect2(130,95,1020,460).has_point(screen_point(g,chest)): continue
   g.spawn(point,false,0)
   g.next_spawn = 4.8
   return

func scan(g):
 if not awaiting or not guide.running or active or get_tree().paused: return
 # A visible threat takes priority over quest text, including stale speech timers.
 var enemy = visible_target(g)
 if enemy==null: return
 awaiting = false
 target_name = g.TYPES[enemy.kind]
 gain = g.TRIBUTES[enemy.kind] + (3 if g.stories.owns(5) else 0)
 if g.model.rogue:
  heading = "Защита и удар"
  rows = [["ПКМ","Удерживай для блока. Нажми перед ударом для парирования."],["ЛКМ","Подойди ближе и нанеси серию ударов катаной."],["V","Используй «Раскол», когда враг откроется."]]
 elif g.model.mage:
  heading = "Как атаковать" if g.gun.short else "Как стрелять лучом"
  rows = [["ПКМ","Зажми и наведи прицел на противника."],["ЛКМ","Выпусти веер по группе врагов." if g.gun.short else "Удерживай кнопку и веди луч за целью."],["Tab","Переключись между лучом и веером."]]
 else:
  heading = "Как стрелять"
  rows = [["ПКМ","Зажми и наведи прицел на противника."],["ЛКМ","Подойди на 9 м или ближе. Стреляй из обреза." if g.gun.short else "Нажми, чтобы выстрелить. В голову — двойной урон."],["R","Перезаряди оружие в укрытии."]]
 kills_before = g.kills
 watch_reward = true
 g.queued_shot = false
 guide.hide()
 active = true
 show()
 queue_redraw()
 get_tree().paused = true

func _input(e):
 if not active: return
 get_viewport().set_input_as_handled()
 var proceed = e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_RIGHT
 if e is InputEventKey and e.pressed and not e.echo:
  if e.physical_keycode==KEY_K: guide.stop()
  proceed = e.physical_keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_ESCAPE,KEY_K]
 if not proceed: return
 active = false
 hide()
 get_tree().paused = false

func observe(g):
 if not guide.running:
  watch_reward = false
  reward_time = 0
  return
 if g.hp<=0 or g.won:
  reward_time = 0
  kills_before = 0
  return
 if not watch_reward: return
 if g.kills<kills_before: kills_before = g.kills
 if g.kills<=kills_before or g.fallen.is_empty(): return
 kills_before = g.kills
 var foe = g.fallen.back()
 if foe.big or foe.elite or foe.flooded: return
 # The game has already applied loot bonuses and credited the kill.
 var paid = g.reward_label.text.get_slice("+",1).to_int()
 if paid<=0: return
 reward_text = "%s    /    +%d душ     •     Всего душ  %d" % [g.TYPES[foe.kind],paid,g.souls]
 reward_time = 6.0
 watch_reward = false

func show_reward(g,dt):
 if reward_time<=0: return false
 reward_time -= dt
 var stat = g.cheapest_stat()
 var hint = "Все характеристики уже на максимуме."
 if stat>=0:
  var cost = g.price(stat)
  if g.souls>=cost:
   hint = "L   Развитие     Душ хватает на новый ранг. Он восстановит здоровье."
  else:
   hint = "L   Развитие     До ближайшего улучшения осталось %d душ из %d."%[cost-g.souls,cost]
 guide.present(reward_text,hint,dt)
 return true

func text_line(s,x,y,w,sz,color,align=HORIZONTAL_ALIGNMENT_LEFT):
 var font = Ink.typeface()
 while sz>12 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>w: sz-=1
 draw_string(font,Vector2(x,y),s,align,w,sz,color)

func _draw():
 if not active: return
 var shade = Color("04101b80")
 draw_rect(Rect2(0,0,1280,box.position.y),shade)
 draw_rect(Rect2(0,box.end.y,1280,720-box.end.y),shade)
 draw_rect(Rect2(0,box.position.y,box.position.x,box.size.y),shade)
 draw_rect(Rect2(box.end.x,box.position.y,1280-box.end.x,box.size.y),shade)
 for x in [-1,1]:
  for y in [-1,1]:
   var p = box.get_center()+box.size*Vector2(x,y)*0.5
   var corner = PackedVector2Array([p-Vector2(14*x,0),p,p-Vector2(0,14*y)])
   draw_polyline(corner,DARK,5,true)
   draw_polyline(corner,GOLD,3,true)
 var tag_x = clampf(box.get_center().x-115,12,1038)
 var tag_y = box.position.y-40
 draw_rect(Rect2(tag_x,tag_y,230,31),DARK)
 text_line(target_name,tag_x+12,tag_y+21,116,16,PALE)
 text_line("+%d душ"%gain,tag_x+125,tag_y+21,92,17,GOLD,HORIZONTAL_ALIGNMENT_RIGHT)
 var x = 304
 var y = 467
 if box.end.y>461:
  x = 34 if box.get_center().x>640 else 574
  if box.position.y>290: y = 38
 draw_rect(Rect2(x,y,672,224),Color("08131bf5"))
 draw_rect(Rect2(x,y,4,224),GOLD)
 text_line(heading,x+23,y+36,379,26,PALE)
 text_line("ПЕРВЫЙ БОЙ    /    ПАУЗА",x+405,y+33,244,15,MINT,HORIZONTAL_ALIGNMENT_RIGHT)
 for i in rows.size():
  var top = y+53+i*34
  draw_rect(Rect2(x+24,top,61,26),Color("263944"))
  text_line(rows[i][0],x+24,top+19,61,16,GOLD,HORIZONTAL_ALIGNMENT_CENTER)
  text_line(rows[i][1],x+100,top+19,548,17,PALE)
 text_line("За победу   +%d душ.   Потрать их на улучшения в меню L."%gain,x+24,y+173,620,16,GOLD)
 draw_rect(Rect2(x+24,y+184,625,1),Color("395058"))
 text_line("Enter или ПКМ    Продолжить",x+24,y+209,362,16,MINT)
 text_line("K    Пропустить обучение",x+389,y+209,259,15,Ink.MUTED,HORIZONTAL_ALIGNMENT_RIGHT)
