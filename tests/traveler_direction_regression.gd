extends "res://tests/garden_regression.gd"

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	var actor = load("res://src/scenes/traveler.tscn").instantiate()
	root.add_child(actor)
	actor.set_physics_process(false)
	var checks := 0
	for angle in range(4):
		actor.rotation = angle * PI / 2
		for strength in [0.01,1.0]:
			for direction in [Vector2(1,0.5),Vector2(-1,0.5),Vector2(1,-0.5),Vector2(-1,-0.5),Vector2.UP,Vector2.DOWN]:
				actor.facing = direction.rotated(actor.rotation)*strength
				check(actor._is_back_facing() == (direction.y < 0),"Traveler pose must follow view-relative direction at either input strength")
				checks += 1
		for reduced in [false,true]:
			state.settings["reduced_motion"] = reduced
			actor.inspect_at(actor.position+Vector2(0,-20).rotated(actor.rotation))
			check(actor._is_back_facing(),"Examining an object above the view must turn the traveler away")
			check((actor._inspect_time == 0.0) == reduced,"Reduced motion must keep the inspection pose still")
	for texture in [actor.TRAVELER_WALK_SPRITE,actor.TRAVELER_BACK_WALK]:
		for crop in actor.WALK_FRAME_SOURCE_RECTS:
			check(Rect2(Vector2.ZERO,texture.get_size()).encloses(crop),"Every walking crop must fit its imported sheet")
	check(Rect2(Vector2.ZERO,actor.TRAVELER_BACK_IDLE.get_size()).encloses(actor.BACK_IDLE_SOURCE_RECT),"Rear idle crop must fit the imported texture")
	check(actor.material is ShaderMaterial,"Traveler palette must have its own shader material")
	actor.queue_free()
	await process_frame
	print("TRAVELER_DIRECTION_REGRESSION: ","PASS" if failures == 0 else "FAIL"," (",checks," directional cases)")
	quit(0 if failures == 0 else 1)
