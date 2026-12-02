extends "res://tests/camera_journey_regression.gd"

var keys: Dictionary = {}
var held: Dictionary = {}
var used: Dictionary = {}
var panel_rooms: Array[String] = []
var physical_steps := 0
var scrolled_journal := false
var hint_panel_rooms: Array[String] = []

func prepare_journey() -> void:
	for index in range(state.REBINDABLE_ACTIONS.size()):
		var action: String = state.REBINDABLE_ACTIONS[index]
		keys[action] = KEY_F1 + index
		var event := InputEventKey.new()
		event.physical_keycode = keys[action]
		check(state.rebind_action(action,event), "Custom journey must bind " + action)
	check(state.load_game(), "Complete custom control set must reload before the journey")

func physical_key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)

func hold_action(action: String, pressed: bool) -> void:
	if bool(held.get(action,false)) == pressed:
		return
	held[action] = pressed
	if pressed:
		used[action] = true
	physical_key(keys[action],pressed)

func tap_action(action: String) -> void:
	hold_action(action,true)
	hold_action(action,false)

func release_movement() -> void:
	for action in ["move_left","move_right","move_up","move_down","run"]:
		hold_action(action,false)

func key(code: Key) -> void:
	# The inherited camera route requests default commands; dispatch their remaps.
	var camera_actions := {KEY_C:"camera_right",KEY_Z:"camera_left",KEY_V:"camera_snap_toggle",KEY_EQUAL:"zoom_in",KEY_MINUS:"zoom_out"}
	check(camera_actions.has(code),"Camera route must use a known custom command")
	tap_action(camera_actions[code])
	await process_frame
	await process_frame

func walk_to(destination: Vector2) -> void:
	for frame in range(1200):
		var delta: Vector2 = destination - room.traveler.position
		if delta.length() < 3.5:
			break
		var best := Vector2.ZERO
		var score := -INF
		for x in [-1,0,1]:
			for y in [-1,0,1]:
				if x == 0 and y == 0:
					continue
				var candidate := Vector2(x,y).normalized()
				var direction := Vector2(candidate.x-candidate.y,(candidate.x+candidate.y)*0.5).rotated(room.camera.rotation).normalized()
				var alignment := direction.dot(delta.normalized())
				if alignment > score:
					score = alignment
					best = candidate
		hold_action("move_left",best.x < -0.1)
		hold_action("move_right",best.x > 0.1)
		hold_action("move_up",best.y < -0.1)
		hold_action("move_down",best.y > 0.1)
		hold_action("run",true)
		await physics_frame
		physical_steps += 1
	release_movement()
	await physics_frame
	check(room.traveler.position.distance_to(destination) < 4.0,"Custom physical keys must reach " + str(destination) + " in " + room.phase + "; got " + str(room.traveler.position))

func check_room_panels() -> void:
	panel_rooms.append(room.phase)
	for action in ["inventory","journal","hints","pause"]:
		if action == "hints":
			if not state.story_flags.get("beth_awake",false):
				continue
			hint_panel_rooms.append(room.phase)
		var property: String = {"inventory":"inventory_panel","journal":"journal_panel","hints":"hint_panel","pause":"pause_panel"}[action]
		var position_before: Vector2 = room.traveler.position
		tap_action(action)
		for frame in range(24):
			await process_frame
		check(room.get(property) != null,"Custom key must open " + action + " in " + room.phase)
		check(not room.traveler.movement_enabled,"Custom panel must pause movement")
		if action == "inventory" and state.inventory.has("medallion"):
			physical_key(KEY_ENTER,true)
			physical_key(KEY_ENTER,false)
			await process_frame
			check(state.selected_item_id == "medallion","Keyboard UI accept must select the keepsake")
		if action == "journal":
			var scroll_before: int = room.journal_scroll.scroll_vertical
			hold_action("move_down",true)
			for frame in range(25):
				await process_frame
			hold_action("move_down",false)
			scrolled_journal = scrolled_journal or room.journal_scroll.scroll_vertical > scroll_before
		check(room.traveler.position.distance_to(position_before) < 0.1,"Custom panel navigation must not move the traveler")
		tap_action(action)
		for frame in range(24):
			await process_frame
		check(room.get(property) == null and room.traveler.movement_enabled,"Custom key must close " + action + " and restore control")
	check(state.hint_uses == 0,"Opening and closing custom-bound hints must not charge a request")

func interact(id: String, examine := false) -> void:
	if not panel_rooms.has(room.phase):
		await check_room_panels()
	for target in room._get_targets():
		if target.id == id:
			await approach(target.position)
			check(room._nearest_target().get("id","") == id,"Custom key route must reach interaction " + id)
			var action := "examine" if examine else "activate"
			check(room.prompt_label.text.contains(state.get_binding_text(action)),"Nearby prompt must show the custom " + action + " key at " + id + "; got: " + room.prompt_label.text)
			tap_action(action)
			await process_frame
			while room.transitioning:
				await process_frame
			return
	check(false,"Missing custom-control target: " + id)

func take_current_target() -> void:
	tap_action("pick_up")

func activate_current_target() -> void:
	# The final medallion action exercises the remapped Use keepsake command.
	tap_action("use_item")

func return_from_ending() -> void:
	physical_key(KEY_ENTER,true)
	physical_key(KEY_ENTER,false)

func continue_from_title() -> void:
	physical_key(KEY_DOWN,true)
	physical_key(KEY_DOWN,false)
	await process_frame
	await process_frame
	var button := root.gui_get_focus_owner() as Button
	check(button != null and button.text == "Continue","Default menu navigation must remain independent from journey remaps")
	physical_key(KEY_ENTER,true)
	physical_key(KEY_ENTER,false)

func audit_journey() -> void:
	super.audit_journey()
	check(physical_steps > 1000,"Journey must use sustained physical-key movement")
	check(panel_rooms.size() == 12,"Custom panel controls must work in all twelve main rooms")
	check(hint_panel_rooms.size() == 10,"Beth's custom hint control must work in every main room after she wakes")
	check(scrolled_journal,"Custom movement keys must scroll accumulated journal records")
	for action in state.REBINDABLE_ACTIONS:
		check(used.has(action),"Journey must exercise every remappable action: " + action)
		check(state.input_bindings.get(action,{}).get("key",0) == keys[action],"Ending Continue must retain the custom binding: " + action)
	print("CUSTOM_CONTROLS_JOURNEY_AUDIT: ","PASS" if failures == 0 else "FAIL"," (",physical_steps," movement frames, ",used.size()," actions)")
