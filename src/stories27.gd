extends Node3D
const S=preload("res://shops27.gd")
const NAMES=["Последний кредит","Бирка № 8","Сторона Б","Красный шарф","Кадр 36","Седьмая миска"]
const ITEM=["Жетон близнецов","Полевая сумка","Латунный медиатор","Шарф курьера","Тросик затвора","Талон ночной смены"]
const EFFECT=["Перезарядка способности Z на 2 с короче","Аптечка восстанавливает ещё 10 ОЗ","Способность C действует на 1 с дольше","Максимум выносливости +12","Перезарядка способности на X на 1 с короче","За обычного врага ещё 3 души"]
const OBJECT=["Крайний автомат","Клетка № 8","Проигрыватель","Барабан с шарфом","Ванночка с отпечатком","Остывшая миска"]
const NOTES=[
["На обороте таблицы рекордов","Рэн, я снова выбил наши инициалы. Вдвоём было проще. Ты держал рычаг, я бил по кнопкам. Жетон спрятал наверху в крайнем автомате под фиолетовой вывеской, у левой стены."],
["Тетрадь техника","После закрытия из зала опять доносился стук. Выдернул вилку. Стук продолжался. Потом понял, что мальчишка из подвала выстукивает комбинацию для второго игрока. Нашёл лом."],
["Лист приёма","Пёс из восьмой клетки отказывался идти с нами. Каждые несколько шагов оборачивался. Я отпустила поводок. Он потащил меня к автоматам через дорогу."],
["Записка на бинте","Из подвала вывели двоих. Мальчик обнял брата, а пёс наконец уснул. Моя сумка осталась за крайней левой клеткой, на ней ещё висит восьмой номер."],
["Вкладыш в конверт","На стороне А только шипение. Переверни. На стороне Б слышно, как отец настраивает гитару и ворчит на меня за раннее вступление. Ключ от студии на втором этаже я оставила в двери."],
["Чек за ремонт","Заменил иглу и ремень. Под правым проигрывателем нашёл латунный медиатор с выцарапанной буквой. Оставил под крышкой. Хозяйка просила не стирать шум перед первой песней."],
["Объявление у двери","Машинка с красным шарфом всё ещё крутится. Курьер занёс его сушиться и ушёл за девочкой на велостоянку. Обещал вернуться через семь минут."],
["Список выдачи","Отдал девочке сухую куртку и ключ от заднего выхода. Шарф брать не стала. Сказала, что папа по нему найдёт дорогу. Он в первом барабане справа."],
["Заказ на проявку","В тёмную комнату на втором этаже. Проявить все тридцать шесть. Даже засвеченные. На последнем, если присмотреться, в стекле трамвая видно того, кто держит камеру. У нас ни одной общей фотографии."],
["Карандашом на полях","Я вытянул тени. В отражении вы оба смеётесь. Снимок сохнет над столом. Тросик затвора положил под крайнюю левую ванночку, чтобы не потерять."],
["Кухонный журнал","Последний автобус привёз шестерых. Я поставил семь мисок. Они сказали, что водитель уже уехал. Через десять минут он вернулся за следующей группой."],
["Талон с жирным пятном","Каждый рейс он спрашивал, не остыл ли суп. Каждый раз я варил заново. Талон для него лежит под седьмой миской у левого края стойки. За последним автобусом больше никто не пришёл."]]
const BAGS=preload("res://ruins28.gd").BAGS
var tags=[]
var searched=0
var receipt=""
var receipt_time=0.
func bag_count():
	var total=0
	for k in BAGS.size():total+=int(bool(searched&(1<<k)))
	return total
func near_bag():
	if g.boss or g.linked:return -1
	for k in BAGS.size():
		if searched&(1<<k):continue
		var point=Vector3(BAGS[k].x,.69,BAGS[k].y)
		if g.hero.position.distance_to(point)>1.81:continue
		var end=g.city.bullet_limit(g.hero.position+Vector3.UP*1.22,point)
		if end.distance_to(point)<.025:return k
	return -1
func inspect(k):
	searched|=1<<k
	tags[k].hide()
	g.soundbank.sound("mag",-9,.8)
	var kind=k%4
	if kind==0:
		g.kits+=1
		receipt="Аптечка   +1"
	elif kind==2:
		g.hp=minf(g.maxhp,g.hp+30)
		g.souls+=25
		receipt="Паёк   •   до +30 ОЗ     /     +25 душ"
	else:
		g.souls+=45
		receipt="Кошелёк   •   +45 душ"
	receipt_time=3.
var g
var read_bits=0
var taken=0
var page=-1
var opened=false
var card
var title
var left
var right
var foot
var badge
var tip
var pointers=[]
var age=0.
var loot_time=0.
var last=0
func setup(game):
	g=game
	for v in BAGS:
		var tag=Node3D.new()
		add_child(tag);tags.append(tag)
		tag.position=Vector3(v.x,.742,v.y)
		g.block(tag,Vector3.ZERO,Vector3(.208,.07,.221),Color("ffb24e"))
		g.block(tag,Vector3(0,.021,.153),Vector3(.153,.032,.17),Color("ffe0ac"))
		for j in 3:g.block(tag,Vector3(0,.044,.123+.037*j),Vector3(.115,.011,.016),S.BLACK)
	for i in 6:
		for j in 3:
			var spot=Node3D.new()
			add_child(spot);spot.position=at(i,j)
			var col=S.LIGHT[i] if j==2 else Color("ffdb88")
			if j==2:
				for t in [-1,1]:
					for u in [-1,1]:g.block(spot,Vector3(.049*t,.05*u,0),Vector3(.032,.16,.032),col,.785*t*u)
			else:
				g.block(spot,Vector3.ZERO,Vector3(.177,.214,.024),Color("fff1c8"))
				for k in 3:
					for side in [-1,1]:g.block(spot,Vector3(0,.044-k*.04,side*.017),Vector3(.106,.011,.008),S.BLACK)
			pointers.append(spot)
	badge=g.panel(g.hud,32,356,420,75,Color("10131cf0"))
	g.panel(badge,0,0,4,75,Color("ffc376"))
	tip=g.label(badge,"",17,10,16,Color("ffe5b5"))
	badge.hide()
	card=g.Ink.panel_at(g.ui,190,124,900,464,Color("141e25fd"),g.Ink.GOLD)
	title=g.label(card,"",35,24,24,Color("ffcf90"))
	for j in 28:g.panel(card,450,90+j*8,1,4,Color("75817e"))
	left=g.label(card,"",35,88,18,Color("ece0c8"))
	right=g.label(card,"",479,88,18,Color("ece0c8"))
	for n in [left,right]:
		n.size.x=380
		n.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		n.add_theme_constant_override("line_spacing",4)
	g.panel(card,35,337,830,1,Color("56515a"))
	foot=g.label(card,"",35,355,18,Color("8ce1ca"))
	g.label(card,"←  →    Листать места                    E  /  N  /  Esc    Закрыть",35,412,16,Color("c0bec0"))
	card.hide()
func at(i,j):
	return S.spot(i,j)
func owns(i):return not g.linked and (taken&(1<<i))!=0
func read_note(i,j):return (read_bits&(1<<(i*2+j)))!=0
func count(i):return int(read_note(i,0))+int(read_note(i,1))
func where():
	return S.TITLES.find(g.city.room_at(g.hero.position))
func in_reach(i,j):
	if j==2 and owns(i):return false
	var point=at(i,j)
	var eye=g.hero.position+Vector3.UP*1.48
	if j==2:return point.distance_to(g.hero.position+Vector3.UP)<1.94 and g.city.clear(eye,point+Vector3.UP*.23)
	if where()!=i or absf(g.hero.position.y+1.-point.y)>.93:return false
	if Vector2(point.x-eye.x,point.z-eye.z).length()>2.18:return false
	# Trace over the desk, keeping the wall and floor between rooms solid.
	return g.city.bullet_limit(eye,point+Vector3.UP*.60).distance_to(point+Vector3.UP*.60)<.02

func near(i):
	var which=-1
	var dist=2.4
	for j in 3:
		if not in_reach(i,j):continue
		var d=at(i,j).distance_to(g.hero.position+Vector3.UP)
		if d<dist:dist=d;which=j
	return which

func display(i):
	page=posmod(i,6)
	opened=true;g.paused=true;g.queued_shot=false;card.show();badge.hide()
	title.text="%02d   /   %s     •     %s"%[page+1,S.TITLES[page],NAMES[page]]
	for j in 2:
		var pair=NOTES[page*2+j]
		var label=left if j==0 else right
		label.text=pair[0]+"\n\n"+pair[1] if read_note(page,j) else "Лист %d    /    Не найден\n\nПроверь стол и стойку."%(j+1) if count(page)>0 else "Лист %d    /    Не найден"%(j+1)
	foot.text=ITEM[page]+"    •    "+EFFECT[page] if owns(page) else "Находка ещё в здании. В записях есть подсказка."
func handle(e):
	if opened:
		if e is InputEventKey and e.pressed and not e.echo:
			match e.physical_keycode:
				KEY_N,KEY_ESCAPE,KEY_E:
					opened=false;card.hide();g.paused=false;g.held_trigger=true
				KEY_LEFT:display(page-1)
				KEY_RIGHT:display(page+1)
		return true
	if g.start or g.paused or g.linked or g.won or g.hp<=0 or g.film.held or g.map_view.visible or g.mixer.visible:return false
	if not e is InputEventKey or not e.pressed or e.echo:return false
	var i=where()
	if e.physical_keycode==KEY_N:
		display(i if i>=0 else maxi(page,0))
		return true
	return false

func read_at(i,j):
	if j==2:
		taken|=1<<i
		if i==3:g.energy=minf(g.energy+12,g.endurance())
		last=i;loot_time=4.
		g.soundbank.sound("fork",-7,1.08,at(i,j))
	else:
		read_bits|=1<<(i*2+j)
		g.soundbank.sound("click",-12,.86)
		loot_time=0.
		display(i)
	return true
func tick(dt):
	badge.hide()
	visible=not g.linked and not g.boss
	if not visible or g.start or g.hp<=0 or g.map_view.visible or g.paused or g.film.held:return
	age+=dt;loot_time=maxf(0.,loot_time-dt)
	var i=where()
	for k in pointers.size():
		var r=floori(k/3.)
		var j=k%3
		var n=pointers[k]
		n.visible=r==i and absf(g.hero.position.y+1.-at(r,j).y)<1.9 and (not read_note(r,j) if j<2 else (not owns(r) and (count(r)>0 or g.hero.position.distance_to(at(r,j))<1.88)))
		if n.visible:
			n.position.y=at(r,j).y+.34+.047*sin(age*2.7+j)
			n.rotation.y=atan2(g.cam.position.x-n.position.x,g.cam.position.z-n.position.z)
	receipt_time=maxf(0.,receipt_time-dt)
	if receipt_time>0.:
		badge.show();tip.text="Багаж   •   %d / 8\n"%bag_count()+receipt
		return
	if near_bag()>=0:
		badge.show();tip.text="Жёлтая бирка    /    Багаж\nE   Обыскать"
		return
	if loot_time>0. and (i==last or i<0):
		badge.show();tip.text=ITEM[last]+"    /    Получено\n"+EFFECT[last]
		return
	if i<0:return
	badge.show()
	var j=near(i)
	var desc="Записки %d / 2    •    %s    •    N   Архив"%[count(i),"Предмет найден" if owns(i) else "Ищи предмет"]
	if j>=0:desc="E    "+(OBJECT[i]+"   /   Обыскать" if j==2 else NOTES[2*i+j][0])
	var subtitle=S.UPPER[i] if (i%2==0 and g.hero.position.y>3.) or (i%2==1 and g.hero.position.z-S.POS[i].z>1.45) else ("2F  ↑  "+S.UPPER[i] if i%2==0 else "За дверью  •  "+S.UPPER[i])
	tip.text=S.TITLES[i]+"    /    "+subtitle+"\n"+desc
