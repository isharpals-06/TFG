extends CanvasLayer

signal retry_requested
signal keep_open_requested

var large_text := false
var panel: PanelContainer
var retry_button: Button
var keep_button: Button

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 120
	var backdrop := ColorRect.new()
	backdrop.size = Vector2(320,180)
	backdrop.color = Color("#101b22",0.96)
	add_child(backdrop)
	panel = PanelContainer.new()
	panel.position = Vector2(18,24)
	panel.size = Vector2(284,132)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#192b2d")
	style.border_color = Color("#b4a47c")
	style.set_border_width_all(1)
	for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
		style.set_content_margin(side,8)
	panel.add_theme_stylebox_override("panel",style)
	add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",4)
	panel.add_child(column)
	var title := Label.new()
	title.text = "Progress not saved"
	title.add_theme_font_size_override("font_size",12 if large_text else 10)
	title.add_theme_color_override("font_color",Color("#eed9ab"))
	column.add_child(title)
	var body := Label.new()
	body.text = "The game stayed open. Your latest progress is still here. Free disk space or fix access to the save folder, then retry."
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_size_override("font_size",9 if large_text else 7)
	body.add_theme_color_override("font_color",Color("#d4ded0"))
	column.add_child(body)
	retry_button = _button("Retry save and quit",func() -> void:
		get_viewport().set_input_as_handled()
		retry_requested.emit()
	)
	column.add_child(retry_button)
	keep_button = _button("Keep window open",_keep_open)
	column.add_child(keep_button)
	retry_button.grab_focus()

func _button(text: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size.y = 22 if large_text else 18
	button.add_theme_font_size_override("font_size",10 if large_text else 8)
	button.pressed.connect(callback)
	return button

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_keep_open()

func _keep_open() -> void:
	get_viewport().set_input_as_handled()
	keep_open_requested.emit()
