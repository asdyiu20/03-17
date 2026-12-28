extends CanvasLayer
const Ink=preload("res://ink34.gd")
var readouts=[]
var heal_btn
var g
var page=0
var cursor=0
var pinned=-1
var rows=[]
var pin_button
var forecast
var effect
var extra
var next_cost
func goal()->int:
	if pinned>=0 and g.ranks[pinned]<g.MAX_RANK:return pinned
	return g.cheapest_stat()
func track():
	if page!=1 or g.ranks[cursor]>=g.MAX_RANK:return
	pinned=-1 if pinned==cursor else cursor
	g.soundbank.sound("click",-16,1.12)
	refresh()
var active=[]
var detail
var quote
var buy
var account
var list_titles=["Живучесть","Выносливость","Стрельба","Сила","Техника","Стойкость"]
var definitions=["Максимум здоровья","Запас выносливости","Базовый урон оружия","Урон удара рукоятью","Мощность турели и импульса","Получаемый урон"]
var notes=["Дополнительные ОЗ помогают пережить\nтяжёлую атаку Машиниста.","Дольше беги и чаще прыгай. Ускоряется\nи восстановление выносливости.","Усиливает пистолет и обрез. Больше урона\nполучат также турель, удар и импульс.","Удар рукоятью становится сильнее.\nИспользуй V в ближнем бою.","Увеличивает урон турели и импульса\nна 12% от исходной мощности.","Снижает урон от всех противников\nна 3 процентных пункта за ранг."]
const INK=Color("11181c")
const LIGHT=Color("efe5d1")
const GOLD=Color("e9be78")
const DIM=Color("a7b3b0")
const RUST=Color("dc805d")
const TEAL=Color("82cec1")
func rect(x,y,w,h,c):
	return g.panel(self,x,y,w,h,c)
func txt(t,x,y,size,c=LIGHT):
	var l=g.label(self,t,x,y,size,c)
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return l
func btn(t,x,y,w,h,fn,accent=false):
	var b=Button.new()
	b.text=t
	b.position=Vector2(x,y)
	b.size=Vector2(w,h)
	Ink.style(b,accent)
	add_child(b)
	b.pressed.connect(fn)
	return b
func display(n):
	for child in get_children():
		remove_child(child)
		child.queue_free()
	page=n
	g.paused=n!=0
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if page else Input.MOUSE_MODE_CAPTURED
	g.queued_shot=false
	g.held_trigger=true
	if not page:return
	cursor=pinned if page==1 and pinned>=0 else 0
	rows.clear()
	active.clear()
	Ink.mount(self,page+1)
	btn("L    Развитие",452,77,182,43,display.bind(1),page==1)
	btn("I    Инвентарь",641,77,186,43,display.bind(2),page==2)
	btn("Esc    Закрыть",974,77,166,43,display.bind(0))

	account=txt("",141,152,20)
	txt("БОЙ ПРОДОЛЖАЕТСЯ" if g.linked else "II     ПАУЗА",957,156,15,RUST if g.linked else DIM)
	if page==1:
		txt("ХАРАКТЕРИСТИКА",158,208,14,DIM)
		txt("РАНГ",361,208,14,DIM)
		txt("ЦЕНА В ДУШАХ",467,208,14,DIM)
		for i in 6:
			var y=240+i*59
			var b=btn("",140,y,451,51,select.bind(i))
			active.append(b)
			var mark=rect(140,y,4,51,GOLD)
			var name_tag=txt("",190,y+13,17)
			var rank=txt("",361,y+6,15)
			var cost=txt("",469,y+12,18)
			cost.size.x=102
			cost.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
			var ticks=[]
			for j in g.MAX_RANK:ticks.append(rect(347+j*8,y+34,6,5,DIM))
			rows.append([mark,name_tag,rank,cost,ticks])
		Ink.mount(self,4)
		detail=txt("",637,221,22,GOLD)
		pin_button=btn("",939,218,177,37,track)
		forecast=txt("",638,271,17,DIM)
		effect=txt("",637,291,34,TEAL)
		extra=txt("",638,345,16,LIGHT)
		extra.size=Vector2(470,65)
		extra.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		rect(638,412,477,1,Color("3b494b"))
		quote=txt("",638,427,18,GOLD)
		next_cost=txt("",638,463,15,DIM)
		buy=btn("",637,511,478,54,purchase,true)
		txt("↑ ↓    Выбор     /     Enter    Повысить     /     G    Закрепить           •           У каждой характеристики своя цена",142,623,16,DIM)
	else:
		txt("СНАРЯЖЕНИЕ",141,209,15,DIM)
		for i in 2:active.append(btn("",141,239+56*i,455,47,equip.bind(i)))
		heal_btn=btn("H    Перевязка    /    +%d ОЗ"%(g.alarms.healing()+(5 if g.courier.step==4 else 0)+(10 if g.stories.owns(1) else 0)),141,352,455,44,heal)
		txt("НАХОДКИ    /    ПРОКРУТКА КОЛЕСОМ МЫШИ",141,414,14,GOLD)
		var scroll=ScrollContainer.new()
		scroll.position=Vector2(141,440)
		scroll.size=Vector2(458,152)
		scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
		add_child(scroll)
		detail=txt("",0,0,14)
		detail.reparent(scroll,false)
		detail.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		detail.add_theme_constant_override("line_spacing",-3)
		Ink.mount(self,5).who=2 if g.model.rogue else int(g.model.mage)
		txt("СОСТОЯНИЕ     /     "+("ЛОВКАЧ" if g.model.rogue else "МАГ СЕТИ" if g.model.mage else "ИНЖЕНЕР"),649,214,17,GOLD)
		readouts.clear()
		for j in 9:
			var y=247+j*25
			rect(649,y+23,464,1,Color("2b3c44"))
			var stat=txt("",649,y,16,DIM)
			var amount=txt("",845,y,16,TEAL)
			amount.size.x=266
			amount.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
			readouts.append([stat,amount])
		if not g.linked:
			var items=[]
			for k in 6:
				if g.stories.owns(k):items.append(g.stories.ITEM[k])
			txt("N   /   Архив района   •   Предметы %d из 6"%items.size(),650,488,14,GOLD)
			for k in items.size():txt(items[k],650+230*(k%2),516+22*floori(k/2.),14)
		txt("ПКМ перед ударом или тараном   •   ЛКМ / V в ответ ×1,65   •   Удержание ПКМ снижает урон спереди на 76%" if g.model.rogue else "ЛКМ   Метка на 6 с     •     Q   Цепь +50% по метке     •     E   Стазис     •     F   +30 ОЗ и ускорение" if g.model.mage else "Выбери оружие мышью. Снаряжение и развитие сохраняются между петлями до выхода из игры.",141,623,14,DIM)
	refresh()
func select(i):
	cursor=posmod(i,6)
	refresh()
func equip(i):
	if int(g.gun.short)!=i:
		if not g.linked:g.cooldown=0.
		g.swap_weapon()
	refresh()
func heal():
	g.heal()
	refresh()
func purchase():
	if page!=1 or buy.disabled:return
	g.upgrade(cursor)
	if pinned==cursor and g.ranks[cursor]>=g.MAX_RANK:pinned=-1
	refresh()
func value(i,k):
	return [str(g.maxhp+k*25),str(g.endurance()+k*15),str(g.damage+5*k),str(roundi(g.damage*(2.35+.32*(g.ranks[3]+k)))),str(100+12*(g.ranks[4]+k))+"%",str(100-3*(g.ranks[5]+k))+"%"][i]
func benefit(i):
	var r=g.ranks[i]
	var base=g.damage
	var mult=1.+.12*g.ranks[4]
	match i:
		1:return "Восстановление сил за секунду     %.1f  →  %.1f"%[17.+r*1.8,17.+(r+1)*1.8]
		2,4:
			var a=base*mult
			var b=(base+5)*mult if i==2 else base*(mult+.12)
			if g.model.rogue:
				return "Вихрь     %d  →  %d     •     Урон по каждой цели"%[roundi(a*2.5),roundi(b*2.5)]
			if g.model.mage:
				return "Цепь     %d  →  %d     •     Стазис     %d  →  %d"%[roundi(a*2.15),roundi(b*2.15),roundi(a*.94),roundi(b*.94)]
			return "Турель     %d  →  %d     •     Импульс     %d  →  %d"%[roundi(a*.61),roundi(b*.61),roundi(a*1.6),roundi(b*1.6)]
		3:
			var force=1.2 if g.paper.locks==7 else 1.
			return "Пробой защиты босса     ×%.2f  →  ×%.2f"%[(1.+.065*r)*force,(1.+.065*(r+1))*force]
	return notes[i]
func refresh():
	if not page:return
	account.text=("АКАМЕ" if g.model.rogue else "ЛЕЙН" if g.model.mage else "КУРИСУ")+"    /    УР. %d       •       %d ДУШ       •       ПЕРЕВЯЗКИ  %d"%[g.lv,g.souls,g.kits]
	if page==1:
		for i in 6:
			var row=rows[i]
			var capped=g.ranks[i]>=g.MAX_RANK
			row[0].visible=cursor==i
			row[1].text=("◆  " if pinned==i else "")+list_titles[i]
			row[1].add_theme_color_override("font_color",GOLD if cursor==i else LIGHT)
			row[2].text="%d / %d"%[g.ranks[i],g.MAX_RANK]
			row[3].text="МАКС." if capped else str(g.price(i))
			row[3].add_theme_color_override("font_color",GOLD if capped else (TEAL if g.souls>=g.price(i) else DIM))
			for j in g.MAX_RANK:row[4][j].color=GOLD if j<g.ranks[i] else Color("506165")
		var r=g.ranks[cursor]
		var full=r>=g.MAX_RANK
		var cost=g.price(cursor)
		var left=g.souls-cost
		detail.text=list_titles[cursor].to_upper()
		forecast.text=definitions[cursor]
		effect.text=value(cursor,0)+("   →   "+value(cursor,1) if not full else "")
		extra.text=benefit(cursor) if not full else "Все десять рангов получены."
		quote.text="Максимальный ранг" if full else "Цена   %d     /     %s"%[cost,"Останется %d"%left if left>=0 else "Не хватает %d"%(-left)]
		quote.add_theme_color_override("font_color",RUST if left<0 and not full else GOLD)
		next_cost.text="" if full else ("Последний ранг" if r+1==g.MAX_RANK else "Следом   %d душ"%g.price(cursor,1))+"     •     Вернёт все ОЗ и силы"
		buy.disabled=full or left<0
		buy.text="ПОВЫСИТЬ РАНГ     %d → %d"%[r,r+1] if not full else "МАКСИМУМ"
		pin_button.disabled=full
		pin_button.text="G   Снять цель" if pinned==cursor else "G   Закрепить"
	else:
		for i in 2:
			if g.model.rogue:
				active[i].text=["◆   Катана   /   Алый шов","ПКМ   •   Парирование 0,18 с, затем блок"][i]
				active[i].disabled=true
				continue
			var chosen=i==int(g.gun.short)
			active[i].text="%s    %s      %d/%d      •     %d м"%["◆" if chosen else "◇",(["Луч","Веер"] if g.model.mage else ["Пистолет .45","Обрез 12К"])[i],g.ammo if chosen else g.magazines[i],[100 if g.model.mage else 8,2][i],[15,9][i]]
			active[i].disabled=not chosen and ((g.linked and g.cooldown>.03) or g.reload_time>0 or g.stab>.01 or g.jump_left>0)
		var found=[]
		for i in g.cases.size():
			if not g.cases[i].visible:found.append(g.rewards[i].split("   ")[0])
		if g.film.total==3:found.append("Плёнка   •   Бег −25%")
		if g.secret:found.append("Катушка обратного тока")
		if g.courier.step>0:found.push_front(g.courier.HINT[g.courier.step])
		if g.paper.farewell:found.push_front("Узелок  +8 выносливости")
		if g.paper.has(3):found.push_front("Крылья Мио +6 ОЗ")
		if g.paper.locks==7:found.push_front("Резонанс +20% пробоя")
		if g.trials.relic:found.push_front("Медный звон  +17% в депо")
		detail.text="Обычные тайники отмечены на карте M." if found.is_empty() else ""
		for i in range(0,found.size(),2):
			detail.text+=found[i]+("    •    "+found[i+1] if i+1<found.size() else "")+"\n"
		heal_btn.disabled=g.hp>=g.maxhp or g.kits<=0
		var pairs=[["Здоровье","%d / %d"%[maxi(0,roundi(g.hp)),g.maxhp]],["Выносливость","%d / %d"%[g.energy,g.endurance()]]]
		var power=g.damage*(1.+g.ranks[4]*.12)
		if g.model.rogue:
			pairs.append_array([["Удары серии","%d  →  %d  →  %d"%[roundi(g.blade.damage(0,false)),roundi(g.blade.damage(1,false)),roundi(g.blade.damage(2,false))]],["Вихрь","%d по каждой цели"%roundi(g.blade.damage(0,true))],["Раскол",value(3,0)],["Парирование","0,18 с"]])
		elif g.model.mage:
			pairs.append_array([["Базовый урон",str(g.damage)],["Ближний бой",value(3,0)],["Цепь","%d по первой цели"%roundi(power*2.15)],["Стазис","%d по каждой цели"%roundi(power*.94)]])
		else:
			pairs.append_array([["Урон оружия",str(g.damage)],["Удар рукоятью",value(3,0)],["Турель","%d за выстрел"%roundi(power*.61)],["Импульс","%d за источник"%roundi(power*1.6)]])
		pairs.append_array([["Защита","%d%%"%(3*g.ranks[5])],["Тайники","%d / 17"%g.collected],["Убийства в петле",str(g.kills)]])
		for j in pairs.size():
			readouts[j][0].text=pairs[j][0]
			readouts[j][1].text=pairs[j][1]
