extends RefCounted

const SIGNALS := preload("res://src/core/signal_lanterns.gd")

static func anchor(lamp: int) -> Vector2:
	return Vector2(205 + lamp * 55, 300)

static func draw_signals(canvas: Node2D, state: int, focused_lamp: int, large_text: bool) -> void:
	var brass := Color("#a28b60")
	var shade := Color("#494e45")
	# The low rail and its return run make the end-to-end linkage visible.
	canvas.draw_rect(Rect2(189, 279, 252, 40), Color("#23332f", 0.55))
	for y in [283, 315]:
		canvas.draw_line(Vector2(205, y + 1), Vector2(425, y + 1), shade, 3)
		canvas.draw_line(Vector2(205, y), Vector2(425, y), brass, 1)
	for x in [205, 425]:
		canvas.draw_line(Vector2(x, 283), Vector2(x, 315), brass, 2)
		canvas.draw_rect(Rect2(x - 3, 312, 6, 5), Color("#655c46"))
		canvas.draw_rect(Rect2(x - 1, 313, 2, 2), Color("#d4ba7e"))
	for lamp in range(5):
		var point := anchor(lamp)
		var lit := bool(state & (1 << lamp))
		canvas.draw_rect(Rect2(point + Vector2(-11, -6), Vector2(23, 5)), Color("#3b4941"))
		canvas.draw_rect(Rect2(point + Vector2(-9, -9), Vector2(19, 5)), Color("#7e806a"))
		canvas.draw_line(point + Vector2(-8, -9), point + Vector2(9, -9), Color("#b2ab85"))
		canvas.draw_rect(Rect2(point + Vector2(-2, -34), Vector2(4, 25)), shade)
		canvas.draw_line(point + Vector2(-1, -33), point + Vector2(-1, -11), brass)
		var lamp_center := point + Vector2(0, -42)
		canvas.draw_rect(Rect2(lamp_center - Vector2(8, 10), Vector2(16, 20)), Color("#3a453f"))
		canvas.draw_rect(Rect2(lamp_center - Vector2(7, 9), Vector2(14, 18)), brass)
		canvas.draw_rect(Rect2(lamp_center - Vector2(5, 7), Vector2(10, 14)), Color("#25383a"))
		canvas.draw_rect(Rect2(lamp_center + Vector2(-9, -11), Vector2(18, 3)), Color("#c0a271"))
		canvas.draw_rect(Rect2(lamp_center + Vector2(-8, 9), Vector2(16, 3)), Color("#776a50"))
		if lit:
			canvas.draw_rect(Rect2(lamp_center - Vector2(4, 6), Vector2(8, 12)), Color("#d4a867"))
			canvas.draw_rect(Rect2(lamp_center - Vector2(2, 4), Vector2(4, 8)), Color("#f5e2a5"))
			canvas.draw_rect(Rect2(lamp_center + Vector2(0, -6), Vector2(1, 8)), Color("#fff4cf"))
		else:
			# Closed slats differ in shape as well as brightness from an open light.
			for slat in range(3):
				canvas.draw_line(lamp_center + Vector2(-4, -5 + slat * 4), lamp_center + Vector2(4, -2 + slat * 4), Color("#6a776b"))
		canvas.draw_circle(point + Vector2(7, -13), 3, Color("#c1a773"))
		canvas.draw_circle(point + Vector2(7, -13), 1, shade)
		canvas.draw_string(ThemeDB.fallback_font, point + Vector2(-3, 11), str(lamp + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 9 if large_text else 8, Color("#e8d6ad"))
		if lamp == focused_lamp:
			for corner in [Vector2(-11, -14), Vector2(8, -14), Vector2(-11, 13), Vector2(8, 13)]:
				canvas.draw_rect(Rect2(lamp_center + corner, Vector2(3, 2)), Color("#e3edc7"))
	_draw_plate(canvas)

static func _draw_plate(canvas: Node2D) -> void:
	canvas.draw_rect(Rect2(471, 209, 59, 22), Color("#34453e"))
	canvas.draw_rect(Rect2(473, 207, 55, 21), Color("#a19673"))
	canvas.draw_rect(Rect2(476, 210, 49, 15), Color("#46554b"))
	for lamp in range(5):
		var point := Vector2(481 + lamp * 9, 217)
		var lit := bool(SIGNALS.GOAL & (1 << lamp))
		canvas.draw_rect(Rect2(point - Vector2(3, 4), Vector2(6, 8)), Color("#eed8a5") if lit else Color("#293a38"))
		if not lit:
			canvas.draw_line(point + Vector2(-2, -2), point + Vector2(2, 2), Color("#8c9a82"))
	canvas.draw_line(Vector2(477, 223), Vector2(523, 223), Color("#cbb787"))
	canvas.draw_rect(Rect2(495, 231, 10, 22), Color("#535f51"))
