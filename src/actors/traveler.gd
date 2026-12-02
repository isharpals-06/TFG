extends CharacterBody2D
class_name Traveler

const TRAVELER_SPRITE: Texture2D = preload("res://design/assets/traveler_sprite.png")
const TRAVELER_WALK_SPRITE: Texture2D = preload("res://design/assets/traveler_walk_cycle.png")
const TRAVELER_BACK_IDLE: Texture2D = preload("res://design/assets/traveler_back_idle.png")
const TRAVELER_BACK_WALK: Texture2D = preload("res://design/assets/traveler_back_cycle.png")
const PALETTE_SHADER: Shader = preload("res://src/art/traveler_palette.gdshader")
const IDLE_SOURCE_RECT := Rect2(235,245,555,1120)
const BACK_IDLE_SOURCE_RECT := Rect2(235,183,555,1141)
const WALK_FRAME_SOURCE_RECTS := [
	Rect2(107, 67, 330, 590),
	Rect2(650, 67, 330, 590),
	Rect2(1193, 67, 330, 590),
	Rect2(1736, 67, 330, 590),
]

signal moved(direction: Vector2)

@export var walk_speed: float = 48.0
@export var run_speed: float = 74.0
@export var movement_bounds := Rect2(20, 36, 600, 300)

var facing := Vector2.DOWN
var movement_enabled := true
var walkable_regions: Array[Rect2] = []
var camera_reference: Camera2D
var _anim_time := 0.0
var _traversal_active := false
var _inspect_time := 0.0
const INSPECT_DURATION := 0.55
var _palette_material: ShaderMaterial
var _palette_choice := -1

func _ready() -> void:
	_palette_material = ShaderMaterial.new()
	_palette_material.shader = PALETTE_SHADER
	material = _palette_material

func _physics_process(delta: float) -> void:
	if not movement_enabled:
		velocity = Vector2.ZERO
		if _traversal_active and not RunState.settings.get("reduced_motion", false):
			_anim_time += delta * 8.0
			queue_redraw()
		move_and_slide()
		return
	var input_direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var iso_direction := Vector2(input_direction.x - input_direction.y, (input_direction.x + input_direction.y) * 0.5)
	if is_instance_valid(camera_reference):
		iso_direction = iso_direction.rotated(camera_reference.rotation)
	if iso_direction.length() > 1.0:
		iso_direction = iso_direction.normalized()
	if input_direction.length() > 0.01:
		_inspect_time = 0.0
		facing = iso_direction
		var speed := run_speed if Input.is_action_pressed("run") else walk_speed
		velocity = iso_direction * speed
		_anim_time += delta * (12.0 if speed == run_speed else 8.0)
		moved.emit(iso_direction)
	else:
		velocity = Vector2.ZERO
		_inspect_time = maxf(0.0, _inspect_time - delta)
	var previous_position := global_position
	move_and_slide()
	global_position.x = clampf(global_position.x, movement_bounds.position.x, movement_bounds.end.x)
	global_position.y = clampf(global_position.y, movement_bounds.position.y, movement_bounds.end.y)
	if not walkable_regions.is_empty():
		var on_ground := false
		for region in walkable_regions:
			if region.has_point(global_position):
				on_ground = true
				break
		if not on_ground:
			global_position = previous_position
	queue_redraw()

func inspect_at(point: Vector2) -> void:
	var direction := global_position.direction_to(point)
	if direction.length_squared() > 0.0:
		facing = direction
	_inspect_time = 0.0 if RunState.settings.get("reduced_motion", false) else INSPECT_DURATION
	queue_redraw()

func set_movement_enabled(value: bool) -> void:
	if not value:
		_inspect_time = 0.0
	movement_enabled = value

func hop_to(destination: Vector2, duration: float) -> void:
	set_movement_enabled(false)
	if duration <= 0.0:
		global_position = destination
		set_movement_enabled(true)
		return
	_traversal_active = true
	var takeoff := global_position
	var midair := takeoff.lerp(destination, 0.5) + Vector2(0, -8).rotated(rotation)
	var tween := create_tween()
	tween.tween_property(self, "global_position", midair, duration * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "global_position", destination, duration * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await tween.finished
	global_position = destination
	_traversal_active = false
	set_movement_enabled(true)

func _is_back_facing() -> bool:
	# Direction is relative to the viewing angle, independent of stick strength.
	return facing.rotated(-rotation).normalized().y < -0.2

func _draw() -> void:
	var reduced_motion := bool(RunState.settings.get("reduced_motion", false))
	var walking := velocity.length() > 2.0 or _traversal_active
	if _palette_choice != RunState.presentation:
		_palette_choice = RunState.presentation
		_palette_material.set_shader_parameter("mist_mantle", _palette_choice == 1)
	var tint := Color.WHITE
	draw_rect(Rect2(-8, -2, 16, 4), Color(0.04, 0.07, 0.075, 0.42))
	var side := -1.0 if facing.rotated(-rotation).normalized().x < -0.05 else 1.0
	var rear := _is_back_facing()
	var lean := sin(PI * _inspect_time / INSPECT_DURATION)
	draw_set_transform(Vector2.ZERO, side * 0.12 * lean, Vector2(side, 1.0 - 0.1 * lean))
	if walking and not reduced_motion:
		var frame := int(_anim_time) % WALK_FRAME_SOURCE_RECTS.size()
		draw_texture_rect_region(TRAVELER_BACK_WALK if rear else TRAVELER_WALK_SPRITE, Rect2(-9, -29, 18, 32), WALK_FRAME_SOURCE_RECTS[frame], tint)
	else:
		# The rear idle crop keeps its opaque head/boots aligned to the front pose.
		draw_texture_rect_region(TRAVELER_BACK_IDLE if rear else TRAVELER_SPRITE, Rect2(-9, -29, 18, 32), BACK_IDLE_SOURCE_RECT if rear else IDLE_SOURCE_RECT, tint)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
