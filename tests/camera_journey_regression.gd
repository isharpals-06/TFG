extends "res://tests/walking_journey_regression.gd"

var camera_rooms: Array[String] = []
var used_angles: Array[int] = []

func run() -> void:
	root.get_node("RunState").settings["large_text"] = true
	await super.run()

func key(code: Key) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = pressed
		Input.parse_input_event(event)
		await process_frame

func approach(point: Vector2) -> void:
	if not camera_rooms.has(room.phase):
		camera_rooms.append(room.phase)
		var wanted := camera_rooms.size() % 4
		for turn in range(4):
			var current := posmod(roundi(room.camera_target_rotation / (PI / 2.0)), 4)
			if current == wanted:
				break
			var before: float = room.camera_target_rotation
			var clockwise := camera_rooms.size() % 2 == 1
			await key(KEY_C if clockwise else KEY_Z)
			check(is_equal_approx(room.camera_target_rotation, before + (PI / 2.0 if clockwise else -PI / 2.0)), "Camera turn must dispatch through input")
		var snap_before: bool = room.camera_snap
		await key(KEY_V)
		check(room.camera_snap != snap_before, "Camera snap must toggle through input")
		var zoom_before: float = room.camera_zoom
		var zoom_in := camera_rooms.size() % 2 == 1
		await key(KEY_EQUAL if zoom_in else KEY_MINUS)
		check(is_equal_approx(room.camera_zoom, clampf(zoom_before + (0.05 if zoom_in else -0.05), 0.9, 1.1)), "Zoom must respond through input")
		for frame in range(90):
			await process_frame
		check(absf(angle_difference(room.camera.rotation, room.camera_target_rotation)) < 0.01, "Camera must settle at requested angle")
		var angle := posmod(roundi(room.camera_target_rotation / (PI / 2.0)), 4)
		if not used_angles.has(angle):
			used_angles.append(angle)
	await super.approach(point)
	for frame in range(12):
		await process_frame
	var screen_point: Vector2 = room.get_viewport().get_canvas_transform() * room.traveler.position
	check(screen_point.x >= 11.0 and screen_point.x <= 309.0, "Traveler must remain inside horizontal view after turning")
	check(screen_point.y >= 68.0, "Traveler and following Beth must have room beneath the header")
	check(screen_point.y <= room.hud_messages.get_global_rect().position.y - 4.0, "Traveler's feet must stay above messages at " + str(point) + " in " + room.phase + "; feet=" + str(screen_point.y) + " messages=" + str(room.hud_messages.get_global_rect().position.y) + "; prompt=" + room.prompt_label.text + "; status=" + room.status_label.text)
	for actor in [room.traveler, room.beth]:
		var up: Vector2 = actor.get_global_transform_with_canvas().basis_xform(Vector2.UP).normalized()
		check(up.dot(Vector2.UP) > 0.999, "Traveler and Beth must remain upright in the rotated view")

func audit_journey() -> void:
	check(camera_rooms.size() == 12, "Camera route must traverse all twelve main areas")
	check(used_angles.size() == 4, "Route must use all four camera orientations")
	print("CAMERA_JOURNEY_AUDIT: ", "PASS" if failures == 0 else "FAIL", " (", camera_rooms.size(), " rooms, ", used_angles.size(), " angles)")
