extends "res://tests/camera_journey_regression.gd"

const DEVICE := 3
const BUTTONS := {"run":JOY_BUTTON_LEFT_STICK,"examine":JOY_BUTTON_A,"pick_up":JOY_BUTTON_Y,"activate":JOY_BUTTON_X,"use_item":JOY_BUTTON_RIGHT_SHOULDER,"inventory":JOY_BUTTON_DPAD_RIGHT,"journal":JOY_BUTTON_BACK,"hints":JOY_BUTTON_B,"pause":JOY_BUTTON_START,"camera_left":JOY_BUTTON_DPAD_LEFT,"camera_right":JOY_BUTTON_LEFT_SHOULDER,"camera_snap_toggle":JOY_BUTTON_RIGHT_STICK,"zoom_in":JOY_BUTTON_DPAD_UP,"zoom_out":JOY_BUTTON_DPAD_DOWN}
var used: Dictionary = {}
var held: Dictionary = {}
var stick_value := Vector2.ZERO
var controller_frames := 0
var panel_rooms: Array[String] = []
var scrolled_journal := false

func prepare_journey() -> void:
	state.reset_input_bindings()

func button(index: int, pressed: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.device = DEVICE
	event.button_index = index
	event.pressed = pressed
	Input.parse_input_event(event)

func tap_button(index: int) -> void:
	button(index,true)
	button(index,false)

func hold_action(action: String, pressed: bool) -> void:
	if bool(held.get(action,false)) != pressed:
		held[action] = pressed
		if pressed:
			used[action] = true
		button(BUTTONS[action],pressed)

func tap_action(action: String) -> void:
	hold_action(action,true)
	hold_action(action,false)

func stick(value: Vector2) -> void:
	if stick_value.is_equal_approx(value):
		return
	stick_value = value
	for entry in [["move_left",value.x < -0.1],["move_right",value.x > 0.1],["move_up",value.y < -0.1],["move_down",value.y > 0.1]]:
		if entry[1]:
			used[entry[0]] = true
	for axis in range(2):
		var event := InputEventJoypadMotion.new()
		event.device = DEVICE
		event.axis = JOY_AXIS_LEFT_X if axis == 0 else JOY_AXIS_LEFT_Y
		event.axis_value = value[axis]
		Input.parse_input_event(event)

func key(code: Key) -> void:
	var commands := {KEY_C:"camera_right",KEY_Z:"camera_left",KEY_V:"camera_snap_toggle",KEY_EQUAL:"zoom_in",KEY_MINUS:"zoom_out"}
	tap_action(commands[code])
	await process_frame
	await process_frame

func walk_to(destination: Vector2) -> void:
	for frame in range(1200):
		var delta: Vector2 = destination-room.traveler.position
		if delta.length() < 3.5:
			break
		var relative := delta.rotated(-room.camera.rotation)
		stick(Vector2(relative.x+relative.y*2,relative.y*2-relative.x).normalized())
		hold_action("run",true)
		await physics_frame
		controller_frames += 1
	stick(Vector2.ZERO)
	hold_action("run",false)
	await physics_frame
	check(room.traveler.position.distance_to(destination) < 4,"Controller stick must reach " + str(destination) + " in " + room.phase + "; got " + str(room.traveler.position))

func check_room_panels() -> void:
	panel_rooms.append(room.phase)
	for action in ["inventory","journal","hints","pause"]:
		if action == "hints" and not state.story_flags.get("beth_awake",false):
			continue
		var property: String = {"inventory":"inventory_panel","journal":"journal_panel","hints":"hint_panel","pause":"pause_panel"}[action]
		var before: Vector2 = room.traveler.position
		tap_action(action)
		for frame in range(24):
			await process_frame
		check(room.get(property) != null,"Controller must open " + action + " in " + room.phase)
		check(not room.traveler.movement_enabled,"Controller panels must pause movement")
		if action == "inventory" and state.inventory.has("medallion"):
			tap_button(JOY_BUTTON_A)
			await process_frame
			check(state.selected_item_id == "medallion","Controller accept must select the story item")
		if action == "journal":
			var scroll_before: int = room.journal_scroll.scroll_vertical
			stick(Vector2.DOWN)
			for frame in range(25):
				await process_frame
			stick(Vector2.ZERO)
			scrolled_journal = scrolled_journal or room.journal_scroll.scroll_vertical > scroll_before
		check(room.traveler.position.distance_to(before) < 0.1,"Controller panel navigation must not move the traveler")
		tap_button(JOY_BUTTON_B)
		for frame in range(24):
			await process_frame
		check(room.get(property) == null and room.traveler.movement_enabled,"Controller cancel must close " + action + " without opening another panel")
	check(state.hint_uses == 0,"Controller panel cancellation must not buy hints")

func interact(id: String, examine := false) -> void:
	if not panel_rooms.has(room.phase):
		await check_room_panels()
	for target in room._get_targets():
		if target.id == id:
			await approach(target.position)
			check(room._nearest_target().get("id","") == id,"Controller must reach interaction " + id)
			var action := "examine" if examine else "activate"
			check(room.prompt_label.text.contains(state.get_binding_text(action)),"Nearby prompt must show controller action at " + id)
			tap_action(action)
			await process_frame
			while room.transitioning:
				await process_frame
			return
	check(false,"Missing controller route target: " + id)

func take_current_target() -> void:
	tap_action("pick_up")

func activate_current_target() -> void:
	tap_action("use_item")

func return_from_ending() -> void:
	tap_button(JOY_BUTTON_A)

func continue_from_title() -> void:
	tap_button(JOY_BUTTON_DPAD_DOWN)
	await process_frame
	await process_frame
	var focused := root.gui_get_focus_owner() as Button
	check(focused != null and focused.text == "Continue","Controller must focus Continue at the title")
	tap_button(JOY_BUTTON_A)

func audit_journey() -> void:
	super.audit_journey()
	check(panel_rooms.size() == 12 and scrolled_journal,"Controller panels and journal scrolling must work along the full route")
	check(controller_frames > 1000,"Controller journey must use sustained stick movement")
	check(state.last_input_device == "controller","Ending Continue must retain controller prompt mode")
	for action in state.REBINDABLE_ACTIONS:
		check(used.has(action),"Controller journey must exercise " + action)
	print("CONTROLLER_JOURNEY_AUDIT: ","PASS" if failures == 0 else "FAIL"," (device ",DEVICE,", ",controller_frames," movement frames, ",used.size()," actions)")
