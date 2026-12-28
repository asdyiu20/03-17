extends Node
var clips={}
var weather=AudioStreamPlayer.new()
var g
var last_step=-1
var mate_step=-1
var gate={}
var random=RandomNumberGenerator.new()
var channels=["Общая громкость","Выстрелы и механика","Шаги","Противники","Дождь"]
static var levels=[48,62,55,58,56]
var buses=["Mix12","Guns12","Steps12","Mobs12","Rain12"]
func adjust(value,index):
	levels[index]=int(value)
	var b=AudioServer.get_bus_index(buses[index])
	AudioServer.set_bus_mute(b,value<=0)
	AudioServer.set_bus_volume_db(b,linear_to_db(maxf(.0001,value*.01)))

# Short filtered noise bursts with different envelopes, no ambient loop.
func patch_noise():
	var noise=RandomNumberGenerator.new()
	noise.seed=317
	for j in 5:
		var wav=AudioStreamWAV.new()
		wav.format=AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate=24000
		var bytes=PackedByteArray()
		var count=int([.21,.51,.64,.67,.29][j]*24000)
		bytes.resize(count*2)
		var low=0.
		var high=0.
		var phase=0.
		for i in count:
			var u=float(i)/count
			var t=float(i)/24000.
			var white=noise.randf_range(-1.,1.)
			var gate=exp(-6.*u)
			var freq=1300.*gate+79.
			match j:
				1:
					gate=exp(-43.*fmod(t,.063))*exp(-3.6*u)
					freq=90.+gate*1810.
				2:
					gate=exp(-4.3*u)*(.58+.42*cos(88.*t))
					freq=85.+405.*exp(-8.*u)
				3:
					gate=sin(PI*sqrt(u))*(.62+.38*sin(73.*t))
					freq=55.+u*u*280.
				4:
					gate=exp(-4.*u)
					freq=64.+265.*gate
			low+=.087*(white-low)
			high+=(.18+.58*gate)*(white-high)
			phase+=TAU*freq/24000.*(1.+.38*white)
			var sample=gate*((high-low)*.48+low*.66+sin(phase)*.31)
			sample*=minf(1.,i/26.)*minf(1.,(count-i)/300.)
			bytes.encode_s16(i*2,int(clampf(sample,-1,1)*24300))
		wav.data=bytes
		clips[["spark","fork","seal","wake","fan"][j]]=wav

func street_sounds():
	var noise=RandomNumberGenerator.new()
	noise.seed=2303
	for alarm in [true,false]:
		var wav=AudioStreamWAV.new()
		wav.format=AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate=24000
		var samples=PackedByteArray()
		var count=7680 if alarm else 14160
		samples.resize(count*2)
		var phase=0.
		var last=0.
		for i in count:
			var t=i/24000.
			var x=0.
			if alarm:
				phase+=TAU*(695.+130.*sin(t*16.))/24000.
				x=(.52*sin(phase)+.19*sin(phase*2.)+.07*sin(phase*3.))*minf(1.,t*95.)
			else:
				var white=noise.randf_range(-1.,1.)
				x=(white-last)*.36*exp(-19.*t)
				last=white
				for j in 9:
					var age=t-.004*j*j
					if age>0.:x+=.14*sin(TAU*(2100.+fmod(853.*j,3900.))*age)*exp(-27.*age)
			samples.encode_s16(i*2,int(clampf(x,-1.,1.)*28000.*minf(1.,(count-i)/670.)))
		wav.data=samples
		clips["alarm" if alarm else "shards"]=wav

var reverb=AudioEffectReverb.new()
var lowpass=AudioEffectLowPassFilter.new()
var interior=0.

func _exit_tree():
	for pair in [[buses[0],reverb],["Rain12",lowpass]]:
		var bus=AudioServer.get_bus_index(pair[0])
		if bus<0:continue
		for i in AudioServer.get_bus_effect_count(bus):
			if AudioServer.get_bus_effect(bus,i)==pair[1]:
				AudioServer.remove_bus_effect(bus,i)
				break

func _ready():
	add_child(splashes)
	street_sounds()
	patch_noise()
	for k in buses.size():
		if AudioServer.get_bus_index(buses[k])<0:
			AudioServer.add_bus()
			var i=AudioServer.bus_count-1
			AudioServer.set_bus_name(i,buses[k])
			AudioServer.set_bus_send(i,"Master" if k==0 else buses[0])
		adjust(levels[k],k)
	reverb.wet=0.
	reverb.dry=1.
	reverb.room_size=.54
	lowpass.cutoff_hz=20000.
	AudioServer.add_bus_effect(AudioServer.get_bus_index(buses[0]),reverb)
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Rain12"),lowpass)
	weather.bus="Rain12"
	random.randomize()
	var f=FileAccess.open("res://foley.bin",FileAccess.READ)
	while f.get_position()<f.get_length():
		var key=f.get_pascal_string()
		var data=f.get_buffer(f.get_32())
		var wav=AudioStreamWAV.new()
		wav.format=AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate=24000
		wav.data=data
		clips[key]=wav
	f.close()
	add_child(weather)
	weather.stream=clips.rain
	weather.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
	weather.stream.loop_end=weather.stream.data.size()/2
	weather.volume_db=-32
	if DisplayServer.get_name()!="headless":weather.play()
func sound(id,db=-6.,speed=1.,pos=null,lock=.04):
	if DisplayServer.get_name()=="headless":return
	var now=Time.get_ticks_msec()
	if gate.get(id,0)>now or get_child_count()>23:return
	var p
	if pos==null:
		p=AudioStreamPlayer.new()
	else:
		if pos.distance_to(g.hero.position)>29:return
		p=AudioStreamPlayer3D.new()
		p.max_distance=32.
		p.unit_size=5.
		p.max_db=db
		p.position=pos+Vector3.UP*1.12
		p.panning_strength=.72
	gate[id]=now+lock*1000
	add_child(p)
	p.bus="Steps12" if id.begins_with("dry") or id.begins_with("wet") else ("Mobs12" if id in ["cry","pain","fall","mask","bash"] else "Guns12")
	p.volume_db=db
	p.stream=clips[id]
	p.pitch_scale=speed*random.randf_range(.966,1.036)
	p.finished.connect(p.queue_free)
	p.play()
func mob(e,event):
	var pitch=[.91,1.19,.79,.69][e.kind]
	var id=["cry","pain","fall"][event]
	if event==0 and e.kind>=2:id="mask"
	sound(id,[-8.,-10.,-7.][event],pitch,e.node.position,.26)
var splashes=preload("res://splash21.gd").new()
func contact(node,delta,strength):
	var p=node.position+delta
	if p.y>.025 or g.boss or g.city.room_at(p)!="":return
	if absf(p.x+35)<5.6 and absf(p.z+27)<21:return
	if p.x>38.5 and absf(p.z+26)<8:return
	splashes.contact(p,strength)
func step(body,node,previous,other):
	var k=int(body.clock/16.)
	if k!=previous and body.blend>.42 and body.weight<.03 and node.visible:
		if body.jump<.01:
			var stride=lerpf(.18,.29,body.sprint)
			contact(node,Vector3(.1 if k==1 else -.1,0.,stride).rotated(Vector3.UP,node.rotation.y),.56+.48*body.sprint)
		var inside=g.boss or g.city.room_at(node.position)!=""
		sound(("dry" if inside else "wet")+str(random.randi_range(0,4)),(-17 if other else -11)+body.sprint*1.6,1.04+body.sprint*.06,node.position if other else null,.046)
	return k
func tick(dt):
	splashes.tick(dt)
	var db=-26. if g.start else (-44. if g.boss else (-21. if g.rain.visible else -31.))
	var pos=g.hero.position
	var covered=g.boss or g.city.room_at(pos)!="" or (pos.x>44. and pos.x<50.7 and absf(pos.z+25.)<2.45)
	interior=move_toward(interior,1. if covered and not g.start else 0.,dt*2.7)
	reverb.wet=interior*(.23 if g.boss else .15)
	lowpass.cutoff_hz=lerpf(20000.,1450.,interior)
	db-=interior*9.
	if g.paused:db-=6.
	weather.volume_db=lerpf(weather.volume_db,db,1.-exp(-dt*5.))
	if g.start or (g.paused and not g.linked):return
	last_step=step(g.model,g.hero,last_step,false)
	if g.linked:mate_step=step(g.mate_model,g.partner,mate_step,true)





