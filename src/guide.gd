extends Control

const Ink = preload("res://ink34.gd")
const FLAG = "user://kis_guide_041.done"
const PORT_LEVEL = 5
const DEPOT_LEVEL = 6

var book = preload("res://quest_book.gd").new()
var core = {}
var skills = preload("res://skills.gd").new()
var bypass_bell = false
var last_tape = -1
var bell_awarded = false
var contact = preload("res://first_contact.gd").new()
var running = not FileAccess.file_exists(FLAG)
var current = {}
var manual = false
var quiet_start = true
var was_dead = false
var finished_calls = false
var last_lv = 0
var acknowledgement = ""
var hold = 0.0
var first_steps = true
var title = ""
var action = ""
var age = 0.0
var visited_growth = false
var last_collection = 0

func _ready():
 mouse_filter = MOUSE_FILTER_IGNORE
 size = Vector2(1280,720)
 hide()

func stop():
 running = false
 current.clear()
 hide()
 var f = FileAccess.open(FLAG,FileAccess.WRITE)
 if f: f.store_line("off")

func key(k):
 if k == KEY_F6:
  contact.reset_lesson()
  skills.reset()
  book.selected = 0
  book.host.jobs.tracked = -1
  book.g.courier.events.selected = -1
  bypass_bell = false
  if FileAccess.file_exists(FLAG):
   DirAccess.remove_absolute(ProjectSettings.globalize_path(FLAG))
  running = true
  current = {}
  title = ""
  hold = 0
 elif running and k == KEY_K: stop()
 elif running and k==KEY_Y and not manual and current.get("id","")=="bell":
  bypass_bell = true
  acknowledge("К каналу можно вернуться до входа на станцию.",3.5)

func task(id,label,point,story,hint,summary):
 return {"id":id,"name":label,"point":point,"story":story,"hint":hint,"summary":summary}

func nearest(g,items):
 var best = null
 var dist = INF
 for it in items:
  if not it.visible: continue
  var d = it.position.distance_squared_to(g.hero.position)
  if d < dist:
   dist = d
   best = it.position
 return best

func cache(g,i):
 var at = g.cases[i].position
 var room = g.city.room_at(at)
 var label = "Тайник" if room=="" else room
 var hint = "Подойди вплотную к ящику. Он откроется сам."
 var story = "Три тайника дадут оберег от смерти. Найдено %d из 3." % g.collected
 if i==0:
  story = "По пути в кофейню загляни в аптеку. В ящике — запас здоровья."
  hint = "От перехода иди на север. Аптека слева, сразу за фотолабораторией."
  if room==g.city.room_at(g.hero.position):
   story = "Ты в аптеке. Найди ящик в дальнем углу."
   hint = "T   Фонарь     Подойди к ящику вплотную, чтобы забрать запас здоровья."
  elif g.hero.position.distance_to(at)<13:
   hint = "Войди под зелёным крестом. Внутри подойди к ящику."
 elif g.collected==1:
  story = "Ещё два тайника — и оберег спасёт от смертельного удара."
 return task("cache"+str(i),label,at,story,hint,"Забери тайник")

func rank_task(g,goal):
 var best = g.cheapest_stat()
 var price = g.price(best)
 if g.souls>=price:
  var stat = 0 if g.ranks[0]==0 else 2
  if g.ranks[stat]>=g.MAX_RANK or g.price(stat)>g.souls: stat = best
  var text = "Сейчас уровень %d. Перед портом поднимись до %d-го." % [g.lv,goal]
  if goal==DEPOT_LEVEL: text = "Смотритель повержен. Потрать души перед входом в депо."
  elif goal==3: text = "Золотой журавль на месте. Потрать души перед дорогой к больнице."
  elif goal==4: text = "На всех 43 браслетах твоё имя. Наберись сил перед дорогой на рынок."
  elif g.calls.flags==7: text = "Все три линии ответили. Усиль героиню перед дорогой в порт."
  if g.lv==1: text = "Душ хватит на первое усиление. Новый ранг вернёт всё здоровье."
  var hint = "L   Развитие     «%s» за %d душ.     Enter   Купить ранг" % [g.sheet.list_titles[stat],g.price(stat)]
  return task("rank","Развитие",null,text,hint,"L   Купить ранг")
 var left = price-g.souls
 var point = null
 var best_dist = INF
 for i in [2,3,4,6,9,10,11,12]:
  var v = g.cases[i]
  if v.visible and v.position.distance_squared_to(g.hero.position)<best_dist:
   point = v.position
   best_dist = point.distance_squared_to(g.hero.position)
 var text = "До следующего ранга не хватает %d душ. Цель — уровень %d." % [left,goal]
 var hint = "Собери души из тайника или победи врагов в городе." if point!=null else "Побеждай врагов в городе. За каждую победу дают души."
 return task("earn","Запас душ",point,text,hint,"Найди ещё %d душ"%left)

func phone(g,i):
 var texts = [
  "У перехода звонит таксофон. В городе нет света. Кто на линии?",
  "Кто ещё слышал поезд? Проверь линию крытого рынка.",
  "Голос в трубке назвал больницу. Найди телефон во дворе."]
 var hint = "На месте нажми E, чтобы снять трубку."
 if i==0: hint = "Иди к телефону справа у перехода. Рядом с ним нажми E."
 if g.calls.nearest(g.hero.position)==i: hint = "E   Ответить на звонок"
 return task("call"+str(i),g.calls.NAMES[i],g.calls.PLACES[i],texts[i],hint,"E   Ответь на звонок")

func cassette(g):
 var c = g.courier
 var step = c.step
 var i = c.ROUTE[step]
 var person = ["Рэн","Ая","Исао"][i]
 var p = c.people[i].position
 var intro = [
  "У магазина пластинок тебя окликает Рэн. В руке у него кассета.",
  "Рэн просил передать кассету Ае. Она у приёмного покоя на востоке.",
  "На записи слышен стук. Найди Исао под фонарями крытого рынка.",
  "Два удара означают «дома». Вернись к Рэну и передай слова отца."][step]
 var tip = [
  "WASD   Найди Рэна у магазина «Эхо».   E   Заговорить",
  "Иди к больнице.   E   Передать кассету",
  "Иди на запад.   E   Дай Исао послушать запись",
  "E   Поговори с Рэном возле «Эха» и забери плеер."][step]
 var summary = ["E   Взять кассету","E   Передать кассету","E   Включить запись","E   Вернуться к Рэну"][step]
 if c.unsafe(i):
  tip = "Сначала прогони нападающих. Когда станет безопасно, нажми E."
  summary = "Защити выжившего"
 elif c.pending[i]:
  tip = "E   Помоги подняться и поговори."
  summary = "E   Помочь"
 elif c.near()==i:
  tip = "E   "+["Спроси, что записано на кассете.","Отдай Ае кассету Рэна.","Включи запись для Исао.","Скажи Рэну, что отец возвращается."][step]
 return task("tape"+str(step),person,p,intro,tip,summary)

func bell(g):
 var at = g.EAST.CENTER
 for e in g.enemies:
  if e.flooded:
   at = e.node.position
   if g.hero.position.distance_to(at)<19:
    var tip = "Уклоняйся от тарана и перепрыгивай волну на пробел."
    if e.state in ["aim","attack","recover","broken"]:
     tip = g.trials.label_for(e)
    elif g.calls.flags==7 and not g.calls.spent:
     tip = "X   Останови время. Атакуй, пока Утопленник неподвижен."
    return task("drowned","Утопленник",at,"Утопленник охраняет Медный звон. Выходи из бирюзовых зон.",tip,"Победи Утопленника")
   break
 return task("bell","Утопленник",at,"На северо-востоке слышен колокол. Его охраняет Утопленник.",
  "Победа даст 225 душ и +17% урона Машинисту.   Y   Пройти мимо","Y   Пропустить бой")


func next_task(g):
 var m = g.paper
 var q = g.circuit
 var guardian = (q.flags & 4)!=0
 var active_boss = (q.flags & 3)==3 and not guardian
 var goal = DEPOT_LEVEL if guardian else PORT_LEVEL
 if active_boss:
  var point = q.CENTER
  for enemy in g.enemies:
   if enemy.elite: point = enemy.node.position
  var tip = "Уйди с линии тарана, зайди сбоку и ударь." if g.model.rogue else "Уйди с линии тарана. После рывка целься в прожектор."
  return task("guard","Смотритель",point,"На площади под краном ожил Смотритель.",tip,"Площадь под краном")
 if not g.trials.drowned and not bypass_bell and g.hero.position.distance_to(g.EAST.CENTER)<15.8:
  return bell(g)
 if not guardian:
  if not m.has(0):
   var hint = "WASD   Подойди к чемодану слева от перехода.   E   Прочитать письмо"
   if m.nearby()==0: hint = "E   Открой чемодан с белым журавлём."
   elif not first_steps: hint = "Иди по пунктиру к белому журавлю. У чемодана нажми E."
   return task("letter","Письмо Мио",m.P[0],"03:17. Поезда встали. У перехода лежит письмо с белым журавлём.",hint,"E   Прочти письмо")
  if not finished_calls and g.calls.flags==0: return phone(g,0)
  if g.lv==1 and g.souls>=g.price(g.cheapest_stat()): return rank_task(g,goal)
  if not m.has(3):
   if g.cases[0].visible and g.collected<3 and not m.has(1): return cache(g,0)
   if not m.has(1):
    return task("red","Кофейня",m.P[1],"Мио оставила брату двух журавлей. Первый — там, где они пили кофе.","Найди красную птицу в кофейне.   E   Взять журавля","E   Красный журавль")
   if g.collected<3 and g.cases[2].visible: return cache(g,2)
   if not m.has(2):
    return task("blue","Бюро станции",m.P[2],"В письме упоминалось бюро станции. Оно через дорогу от кофейни.","Найди синего журавля.   E   Взять","E   Синий журавль")
   if g.collected<3 and g.cases[3].visible: return cache(g,3)
   if g.collected<3 and g.cases[1].visible: return cache(g,1)
   return task("temple","Южный храм",m.P[3],"Оба журавля у тебя. Мио ждала брата у табличек в храме.","Иди на юг.   Shift   Бег      E   Открыть сундук у табличек","E   Сундук у храма")
  if not m.farewell:
   return task("farewell","Светофор",m.CROSSING,"Брат Мио просил оставить знак, если она успела на лодку.","Вернись к цветам у перехода.   E   Привязать золотого журавля","E   Оставь знак")
  if g.lv<3 and g.souls>=g.price(g.cheapest_stat()): return rank_task(g,3)
  if not finished_calls and g.calls.ready_at(2): return phone(g,2)
  if (g.calls.flags&4) and g.lv<4 and g.souls>=g.price(g.cheapest_stat()):
   return rank_task(g,4)
  if not finished_calls and g.calls.ready_at(1): return phone(g,1)
 if g.lv<goal: return rank_task(g,goal)
 if g.kits<=0:
  var med = nearest(g,g.aid_bags)
  if med!=null:
   return task("supply","Аптечка",med,"Аптечки закончились. Собери запас перед боем.","Подойди к сумке медслужбы.   H   Перевязка","Подбери аптечку")
 if not guardian:
  var i = 0 if (q.flags&1)==0 else 1
  if (q.flags&3)==0 and g.hero.position.distance_to(q.STOPS[1])<g.hero.position.distance_to(q.STOPS[0]): i=1
  var text = "Чтобы добраться до поезда, верни питание станции через порт."
  var tip = "У щитка нажми E. Для запуска нужны оба узла."
  if q.flags&3:
   text = "Один узел работает. Второй разбудит Смотрителя."
   tip = "Проверь здоровье. Нажми E у щитка, когда будешь готов к бою."
  return task("power"+str(i),"Узел 0"+str(i+1),q.STOPS[i],text,tip,"E   Подай питание")
 if g.kills<6:
  return task("patrol","Путь к станции",null,"Питание есть. На пути к станции ещё остались враги.","Победи шестерых за эту петлю. Сейчас %d из 6."%g.kills,"Враги   %d / 6"%g.kills)
 if not g.trials.drowned and not bypass_bell: return bell(g)
 return task("gate","Станция 03",g.GATE,"Из депо доносится стук колёс. За воротами пути назад нет.","У северных ворот нажми E, когда будешь готов к бою с Машинистом.","E   Войти в депо")

func observe(g):
 book.sync()
 contact.observe(g)
 if not running or g.start or g.linked: return
 skills.observe(g)
 if g.won:
  stop()
  return
 if g.sheet.page==1:
  visited_growth = true
 if g.hp<=0:
  was_dead = true
  return
 if g.boss: return
 if was_dead:
  was_dead = false
  quiet_start = false
  acknowledge("Снова 03:17. Уровень и души остались. Узлы и звонки сбросились.",5.0)
 if g.calls.flags==7: finished_calls = true
 if last_lv>0 and last_lv!=g.lv:
  acknowledge("Уровень %d. Здоровье и выносливость восстановлены."%g.lv,2.8)
 last_lv = g.lv
 if last_collection<3 and g.collected>=3:
  acknowledge("Три тайника открыты. Омамори спасёт от одного смертельного удара.",4.0)
 last_collection = g.collected
 if g.hero.position.distance_to(Vector3(0,0,4))>1.5: first_steps = false
 manual = g.grid_run.active or g.courier.events.selected>=0 or g.map_view.jobs.tracked>0
 if g.courier.step==4 and last_tape==3:
  acknowledge("Сторона А завершена. Плеер Рэна добавляет 5 ОЗ к каждой перевязке.",5)
 last_tape = g.courier.step
 if g.trials.drowned and not bell_awarded:
  bell_awarded = true
  acknowledge("Медный звон получен. +225 душ и +17% урона Машинисту.",5)
 core = next_task(g)
 current = book.objective(book.selected) if book.selected>0 else core
 if not manual and g.msg_timer>0 and g.kills==6 and g.message.text.begins_with("Порт "):
  g.message.text = "Шесть врагов повержены   /   "+current.summary

func acknowledge(text,seconds):
 acknowledgement = text
 hold = seconds

func opening(g):
 # Only defer future spawns. Existing enemies, scripted encounters and damage stay intact.
 if g.replay.clock>4.5 or manual or g.circuit.flags!=0 or g.hero.position.distance_to(Vector3(0,0,4))>9 or g.calls.flags!=0 or book.selected>0 or g.paper.has(0):
  quiet_start = false
 if manual or g.circuit.flags!=0: return
 if quiet_start or g.calls.ttl>0 or g.paper.ttl>0 or (g.courier.card.visible and g.courier.time>0):
  g.next_spawn = maxf(g.next_spawn,1.6)
 elif g.lv<3 and g.enemies.size()>=(1 if g.kills==0 else 2):
  g.next_spawn = maxf(g.next_spawn,0.8)

func battle(g):
 if g.hp<g.maxhp*0.42 and g.kits>0:
  return ["Ранение. Отойди за укрытие и перевяжись.","H   Использовать аптечку     Осталось %d"%g.kits]
 if current.id=="guard" and g.hero.position.distance_to(current.point)<17:
  if g.circuit.stripe.visible: return ["Смотритель идёт на таран.","Сойди с полосы. Атакуй после его рывка."]
  if g.calls.flags==7 and not g.calls.spent: return [current.hint,"X   Остановить время на четыре секунды"]
  return [current.story,current.hint]
 if g.kills!=0 or current.id in ["guard","drowned"]: return []
 for e in g.enemies:
  if e.elite or e.flooded or e.node.position.distance_to(g.hero.position)>9 or not g.city.clear(g.hero.position,e.node.position): continue
  if g.model.rogue: return ["Нападающий рядом. Прими удар на клинок и ответь.","ПКМ   Блок и парирование      ЛКМ   Серия ударов"]
  if g.model.mage: return ["Нападающий рядом. Держи его в луче.","ПКМ   Прицел      Удерживай ЛКМ   Луч" if not g.gun.short else "ЛКМ   Веер      Tab   Сменить заклинание"]
  return ["Нападающий рядом. Держи дистанцию.","ПКМ   Прицел      ЛКМ   Огонь      R   Перезарядка"]
 return []

func tick(g,dt):
 if not running or current.is_empty():
  hide()
  return
 opening(g)
 contact.stage_first_enemy(g)
 skills.panel = false
 if (g.calls.ttl>0 or g.paper.ttl>0 or (g.circuit.card.visible and not g.circuit.stripe.visible) or g.courier.events.urgent or g.paper.gauge.visible or (g.courier.card.visible and g.courier.time>0)) and contact.reward_time<=0:
  hide()
  age = 0
  return
 if current.id not in ["guard","drowned"] and contact.show_reward(g,dt): return
 var pair = battle(g)
 if pair.is_empty() and current.id not in ["guard","drowned"]:
  pair = skills.lesson(g,dt)
 if not pair.is_empty():
  present(pair[0],pair[1],dt)
  return
 if manual or g.quiet.quick!="":
  hide()
  return
 if book.new_quest>0 and book.selected>0:
  book.new_quest = maxf(0,book.new_quest-dt)
  present(book.TITLES[book.selected]+"   /   "+current.story,"U   Мои задания     Выбери основное обучение или продолжи поручение.",dt)
  return
 if hold>0 and current.id not in ["guard","drowned"]:
  hold-=dt
  present(acknowledgement,current.summary,dt)
  return
 var hint = current.hint
 if current.id=="rank" and visited_growth and g.lv>1:
  hint = "L   Развитие     Души  %d     Выбери ранг и нажми Enter."%g.souls
 if current.id=="red" and g.hero.position.distance_to(current.point)>10:
  hint = "Удерживай M, чтобы увидеть путь к кофейне.   Shift   Бег"
 if current.id=="power0" or current.id=="power1":
  if g.calls.flags==7 and not g.calls.spent and (g.circuit.flags&3)==0:
   hint = "E   Запитать узел     X   Стоп-кадр за три звонка. Прибереги его для боя."
 present(current.story,hint,dt)

func present(text,tip,dt):
 if text!=title or tip!=action:
  age = 0.0
  title = text
  action = tip
 age+=dt
 show()
 modulate.a = 1.0 if skills.panel or current.get("id","")=="drowned" else lerpf(0.38,1.0,smoothstep(0.0,0.24,age))*(1.0-0.21*smoothstep(7,10,age))
 queue_redraw()

func line(s,x,y,w,sz,col):
 var font = Ink.typeface()
 while font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>w and sz>11: sz-=1
 draw_string(font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_CENTER,w,sz,col)

func _draw():
 if not running: return
 draw_rect(Rect2(301,639,678,65),Color("08131dd5"))
 draw_rect(Rect2(301,639,3,65),Ink.GOLD)
 line(title,316,663,562,17,Ink.PAPER)
 line(action,316,688,562,16,Ink.GOLD)
 draw_rect(Rect2(889,651,1,40),Color("7f999956"))
 line("U   Задания",893,664,82,13,Ink.JADE)
 line("K   Скрыть",893,686,82,13,Ink.MUTED)
 skills.draw(self)

