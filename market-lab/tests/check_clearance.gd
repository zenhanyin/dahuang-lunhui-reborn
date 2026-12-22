extends SceneTree
func _initialize():
	call_deferred("check")
func check():
	var s=load("res://market.tscn").instantiate()
	root.add_child(s)
	await process_frame
	s.set_physics_process(false)
	var errors=0
	for c in [1,2]:
		s.set_crowd(c)
		var points=s.bodies.duplicate()
		s.set_crowd(0)
		var nearest=99.
		for p in points:
			if not s.free_at(p.x,p.y):
				print("PROP CLIP ",p)
				errors+=1
			for q in points:
				if p!=q:nearest=minf(nearest,p.distance_to(q))
		s.set_crowd(c)
		print("PRESET ",c," count ",points.size()," nearest ", nearest)
		for p in points:
			if s.free_at(p.x,p.y):errors+=1
		for step in [13.5,22.5]:
			for speed in [2.5,4.8]:
				for i in 10:
					s.place_actor(Vector2(step,-5.12-i*.009),PI)
					for tick in ceil(6.1*60/speed):s.walk(Vector2.UP,speed,1./60.)
					if s.actor.position.y<1.49:errors+=1
					for tick in ceil(6.1*60/speed):s.walk(Vector2.DOWN,speed,1./60.)
					if s.actor.position.z< -5.32:errors+=1
		print("40 stair return trips in preset ",c)
	print("ERRORS=",errors)
	quit(1 if errors else 0)
