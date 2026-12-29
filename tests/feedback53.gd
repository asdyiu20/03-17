extends SceneTree
var g
func _initialize():call_deferred("run")
func run():
	g=load("res://street.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.play_now()
	g.reset()
	g.yaw=0.
	g.hero.position=Vector3(0,0,4)
	g.spawn(Vector3(0,0,5),false,0)
	var back=g.enemies.back()
	back.rise=0.
	g.spawn(Vector3(0,0,1),false,0)
	var target=g.enemies.back()
	target.rise=0.
	var eye=Vector3(0,1.1,7)
	var end=Vector3(0,1.1,-1)
	assert(g.trace_round(eye,end)[1]==back)
	assert(g.trace_round(eye,end,true)[1]==target)
	var hit=g.aim_from_player(eye,Vector3.FORWARD,15.,Vector3(0,1.1,3.8))
	assert(hit.z<2)
	print("REAR OK")
	var bad=0
	for i in 6:
		for j in 2:
			var spot=g.stories.at(i,j)
			var floor_y=3.36 if spot.y>3. else 0.
			var count=0
			for k in 16:
				var p=Vector3(spot.x,floor_y,spot.z)+Vector3.FORWARD.rotated(Vector3.UP,k*PI/8)*1.3
				if not g.city.space.free_at(p+Vector3.UP*.38,.24):continue
				g.hero.position=p
				if g.stories.where()==i and g.stories.in_reach(i,j):count+=1
			print("NOTE ",i," / ",j," approaches=",count)
			if count<2:bad+=1
			g.hero.position=spot+Vector3.UP*2.7
			assert(not g.stories.in_reach(i,j))
	assert(bad==0)
	for room in g.city.interiors:
		var v=room.area.get_center()
		var p=Vector3(v.x+2.9,1.42,v.y)
		var cam=g.city.safe_camera(p,p+Vector3(2,2.4,0),false)
		assert(cam.y<2.53)
	print("CAMERA / NOTES OK")
	g.queue_free()
	await process_frame
	quit()
