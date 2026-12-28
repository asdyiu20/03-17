extends Node3D
const Parts=preload("res://parts.gd")
var mount
var head
var barrel
var spark
var age=0.
var lock=0.
var target=Vector3.ZERO
var kick=0.

func _ready():
	var f=FileAccess.open("res://turret.bin",FileAccess.READ)
	Parts.part(f,self,true)
	var leg=Parts.part(f,self,true)
	for j in 3:
		var foot=leg if j==0 else leg.duplicate()
		if j:add_child(foot)
		foot.rotation.y=TAU*j/3
		foot.position=Vector3(0,.35,.12).rotated(Vector3.UP,foot.rotation.y)
	mount=Parts.part(f,self,true)
	mount.position.y=.86
	head=Parts.part(f,mount,true)
	barrel=Parts.part(f,head,true)
	spark=Parts.flash(barrel,.895,0)

func aim_at(world_pos):
	target=world_pos
	lock=.2

func muzzle_world():
	return barrel.to_global(Vector3(0,0,.895))

func fire():
	kick=1.
	spark.show()

func tick(dt):
	age+=dt
	lock=maxf(0,lock-dt)
	var yaw=PI+.41*sin(age*1.25)
	var pitch=-.03
	if lock>0:
		var v=to_local(target)-mount.position
		yaw=atan2(v.x,v.z)
		pitch=clampf(-atan2(v.y,Vector2(v.x,v.z).length()),-.52,.46)
	mount.rotation.y=rotate_toward(mount.rotation.y,yaw,dt*11)
	head.rotation.x=rotate_toward(head.rotation.x,pitch,dt*6)
	kick=maxf(0,kick-dt*6)
	barrel.position.z=-.07*kick*kick
	spark.visible=kick>.74

func aligned(goal):
	return head.global_basis.z.dot((goal-head.global_position).normalized())>.985
