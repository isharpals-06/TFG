extends Control

const MEDALLION: Texture2D = preload("res://design/assets/app_icon.png")
var save_warning: Label

func _ready() -> void:
	var large: bool = RunState.settings.get("large_text", false)
	_add_centered_text(preload("res://src/core/journal_catalog.gd").INSCRIPTION_MESSAGE,
		Rect2(24, 48, 272, 24), 11 if large else 9, Color("#e7e2cf"))
	_add_centered_text("Beth leans close to the medallion. The old stone gives one quiet pulse.",
		Rect2(34, 78, 252, 35), 9 if large else 7, Color("#b9c6bd"))
	_add_centered_text("Beyond the arch, a second light answers.",
		Rect2(32, 118, 256, 18), 8 if large else 7, Color("#d0c9a9"))
	var button := Button.new()
	button.text = "Return to title"
	button.position = Vector2(90, 148)
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size", 10 if large else 8)
	for kind in ["normal", "hover", "pressed", "focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#26373b") if kind == "normal" else Color("#3b5557")
		style.border_color = Color("#a4b8a4") if kind == "focus" else Color("#667873")
		style.set_border_width_all(1)
		style.content_margin_left = 4
		style.content_margin_right = 4
		style.content_margin_top = 1
		style.content_margin_bottom = 1
		if kind == "focus":
			style.draw_center = false
		button.add_theme_stylebox_override(kind, style)
	button.pressed.connect(_return_to_title)
	add_child(button)
	button.update_minimum_size()
	button.size = Vector2(140, 20)
	button.grab_focus()
	save_warning = Label.new()
	save_warning.add_theme_font_size_override("font_size", 8 if large else 7)
	save_warning.add_theme_color_override("font_color", Color("#eed0a1"))
	save_warning.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	save_warning.text = "Progress not saved. Keep this window open and retry."
	add_child(save_warning)
	save_warning.update_minimum_size()
	save_warning.position = Vector2(18, 168)
	save_warning.size = Vector2(284, 12)
	RunState.save_status_changed.connect(_on_save_status_changed)
	_on_save_status_changed(RunState.last_save_error.is_empty())
	queue_redraw()

func _on_save_status_changed(_succeeded: bool) -> void:
	save_warning.visible = not RunState.last_save_error.is_empty()

func _return_to_title() -> void:
	RunState.save_game()
	if RunState.last_save_error.is_empty():
		get_tree().change_scene_to_file("res://src/scenes/main_menu.tscn")

func _add_centered_text(text: String, bounds: Rect2, font_size: int, color: Color) -> void:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(label)
	# Establish wrapping width before shaping text, so its minimum height is
	# calculated for this reading area rather than a one-pixel column.
	label.size.x = bounds.size.x
	label.text = text
	label.update_minimum_size()
	label.position = bounds.position
	label.size = bounds.size

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(320, 180)), Color("#101c26"))
	for index in range(44):
		var x := (index * 71 + 19) % 320
		var y := (index * 29 + 7) % 130
		draw_rect(Rect2(x, y, 1, 1), Color("#9bb0b1"))
	draw_rect(Rect2(0, 133, 320, 47), Color("#1c2a30"))
	draw_rect(Rect2(72, 131, 8, 39), Color("#364544"))
	draw_rect(Rect2(240, 127, 9, 43), Color("#3b4946"))
	draw_rect(Rect2(64, 127, 25, 5), Color("#59665b"))
	draw_rect(Rect2(232, 123, 25, 5), Color("#5a675c"))
	draw_texture_rect(MEDALLION, Rect2(147, 12, 26, 28), false)
	var echo := clampf(float(RunState.total_hint_points) / 16.0, 0.0, 1.0)
	var beth_light := Color("#a8e1ec").lerp(Color("#d08faa"), echo)
	var glow := Color(beth_light.r, beth_light.g, beth_light.b, 0.22)
	draw_rect(Rect2(170, 37, 12, 6), glow)
	draw_texture_rect_region(Beth.BETH_EXPRESSIONS, Rect2(170, 27, 20, 20),
		Beth.EXPRESSION_SOURCE_RECTS[2], Color.WHITE.lerp(beth_light, 0.3))
	if RunState.hint_uses >= 3:
		for index in range(mini(RunState.hint_uses - 2, 6)):
			var mote_x := 185 + (index * 13) % 25
			var mote_y := 39 + (index * 7) % 12
			draw_rect(Rect2(mote_x, mote_y, 1, 1), glow)
