extends SceneTree

var world
var frame:=1.0/60.0
func _initialize():
	call_deferred("run_test")

func verify(ok,message):
	if not ok:
		push_error(message+" at "+str(world.actor.position))
		quit(1)
		assert(false,message)
func advance(dir,ticks):
	for i in ticks:
		if world.transfer>0:world.travel_tick()
		else:world.walk(dir,4.8,frame)

func run_test():
	world=load("res://market.tscn").instantiate()
	root.add_child(world)
	await process_frame
	world.set_physics_process(false)
	for size in [0,1]:
		world.select(size)
		for i in 3:
			world.rite=i!=1
			world.place_actor(Vector2(24.5,-4.5),PI/2)
			var n=world.crossings
			advance(Vector2.RIGHT,102)
			verify(world.woods and world.actor.position.distance_to(Vector3(1.5,0,9))<.1,"forest arrival")
			verify(absf(world.actor.rotation.y-PI/2)<.01,"facing trail")
			advance(Vector2.LEFT,50)
			verify(world.crossings==n+1 and world.woods,"held after flip")
			advance(Vector2.ZERO,2)
			advance(Vector2.LEFT,52)
			verify(not world.woods and world.actor.position.distance_to(Vector3(28.4,0,-4.5))<.1,"city arrival")
			verify(absf(world.actor.rotation.y+PI/2)<.01,"facing market")
			advance(Vector2.RIGHT,60)
			verify(world.crossings==n+2 and not world.woods and world.lens==size and world.rite==(i!=1),"preserve state")
			advance(Vector2.ZERO,2)
	print("PASS transfers=",world.crossings)
	quit(0)
