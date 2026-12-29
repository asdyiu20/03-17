extends CanvasLayer
const Ink=preload("res://ink34.gd")
var g
static var sensitivity=1.
var prior=false
var sliders=[]
var values=[]
func setup(scene):
	g=scene
	layer=11
	hide()
	g.panel(self,0,0,1280,720,Color(.012,.021,.036,.84)).mouse_filter=Control.MOUSE_FILTER_STOP
	Ink.panel_at(self,310,95,660,530,Color("101c25"),Ink.ORANGE)
	g.label(self,"03:17     /     НАСТРОЙКИ",353,128,26,Ink.PAPER)
	g.label(self,"Настройки действуют до выхода из игры",353,174,16)
	for i in 6:
		var y=220+49*i
		g.label(self,g.soundbank.channels[i] if i<5 else "Чувствительность",353,y,17)
		var bar=HSlider.new()
		bar.position=Vector2(571,y-3)
		bar.size=Vector2(273,32)
		for part in ["slider","grabber_area","grabber_area_highlight"]:
			var skin=StyleBoxFlat.new()
			skin.bg_color=Ink.LINE if part=="slider" else (Ink.JADE if part=="grabber_area" else Ink.ORANGE)
			skin.corner_radius_bottom_right=4
			skin.corner_radius_top_left=4
			skin.skew=Vector2(.16,0.)
			skin.content_margin_top=3
			skin.content_margin_bottom=3
			bar.add_theme_stylebox_override(part,skin)
		bar.min_value=0 if i<5 else 25
		bar.max_value=100 if i<5 else 200
		bar.step=1
		bar.focus_mode=Control.FOCUS_CLICK
		bar.scrollable=false
		bar.value=g.soundbank.levels[i] if i<5 else sensitivity*100
		add_child(bar)
		sliders.append(bar)
		values.append(g.label(self,str(int(bar.value))+"%",864,y,17,Ink.JADE))
		bar.value_changed.connect(change.bind(i))
	for i in 2:
		var b=Button.new()
		add_child(b)
		b.position=Vector2(353+i*296,536)
		b.size=Vector2(275,47)
		b.text=["Сбросить","Esc     Вернуться"][i]
		Ink.style(b,i==1)
		b.pressed.connect(defaults if not i else toggle)
func defaults():
	for k in 6:sliders[k].value=[48,62,55,58,56,100][k]
func change(value,i):
	values[i].text=str(int(value))+"%"
	if i==5:sensitivity=value*.01
	else:g.soundbank.adjust(value,i)
func toggle():
	if visible:
		hide()
		g.paused=prior
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if g.start or prior else Input.MOUSE_MODE_CAPTURED
	else:
		prior=g.paused
		if not g.start:g.paused=true
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		g.queued_shot=false
		show()
		sliders[0].release_focus()

