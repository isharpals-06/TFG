extends RefCounted

const SIDES := ["west","center","east"]
const DIRECTIONS := [Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]

static func anchor(side: String) -> Vector2:
	return Vector2({"west":145,"center":320,"east":525}[side],279)

static func center(side: String) -> Vector2:
	return anchor(side)-Vector2(0,66)

static func view_bounds(side: String) -> Rect2:
	return Rect2(center(side)+Vector2(-25,-28),Vector2(61,63))

static func arrow(canvas: Node2D, point: Vector2, direction: int, length: float, color: Color) -> void:
	var axis: Vector2 = DIRECTIONS[posmod(direction,4)]
	var tip := point+axis*length
	canvas.draw_line(point-axis*length*0.45,tip,color,2)
	for sign in [-1,1]:
		canvas.draw_line(tip,tip-axis*3+axis.orthogonal()*sign*3,color,2)

static func draw_lens(canvas: Node2D, side: String, direction: int, aligned: bool, focused: bool, older: bool, old_direction: int) -> void:
	var point := center(side)
	var brass := Color("#b59d6d")
	var shade := Color("#3c5149")
	canvas.draw_rect(Rect2(point+Vector2(-16,26),Vector2(33,9)),shade)
	canvas.draw_rect(Rect2(point+Vector2(-12,23),Vector2(25,9)),Color("#8a8d71"))
	canvas.draw_line(point+Vector2(-11,24),point+Vector2(12,24),Color("#c0b792"))
	canvas.draw_rect(Rect2(point+Vector2(-3,8),Vector2(6,16)),Color("#70694f"))
	canvas.draw_line(point+Vector2(-1,10),point+Vector2(-1,23),brass,2)
	canvas.draw_colored_polygon(PackedVector2Array([point+Vector2(-13,-8),point+Vector2(-8,-13),point+Vector2(8,-13),point+Vector2(13,-8),point+Vector2(13,8),point+Vector2(8,13),point+Vector2(-8,13),point+Vector2(-13,8)]),shade)
	canvas.draw_rect(Rect2(point-Vector2(10,10),Vector2(20,20)),brass)
	canvas.draw_rect(Rect2(point-Vector2(8,8),Vector2(16,16)),Color("#405f5c"))
	canvas.draw_line(point+Vector2(-6,-6),point+Vector2(3,-6),Color("#8daea3"),2)
	for axis in DIRECTIONS:
		canvas.draw_line(point+axis*15,point+axis*18,brass)
	canvas.draw_string(ThemeDB.fallback_font,point+Vector2(-3,-19),"N",HORIZONTAL_ALIGNMENT_LEFT,-1,7,Color("#ddd1aa"))
	arrow(canvas,point,direction,7,Color("#ece1b8"))
	canvas.draw_rect(Rect2(point+Vector2(-23,22),Vector2(9,11)),shade)
	canvas.draw_string(ThemeDB.fallback_font,point+Vector2(-22,30),{"west":"W","center":"C","east":"E"}[side],HORIZONTAL_ALIGNMENT_LEFT,-1,8,Color("#eee0b5"))
	# A lit slit and a bright bead supplement alignment color.
	canvas.draw_rect(Rect2(point+Vector2(5,27),Vector2(5,3)),Color("#b4d5bd") if aligned else Color("#31483f"))
	if aligned:
		canvas.draw_rect(Rect2(point+Vector2(7,25),Vector2(1,2)),Color("#e8e7c1"))
	if older:
		canvas.draw_rect(Rect2(point+Vector2(20,-9),Vector2(15,19)),Color("#314c4a"))
		canvas.draw_rect(Rect2(point+Vector2(21,-8),Vector2(13,17)),Color("#64817a"),false)
		arrow(canvas,point+Vector2(27,0),old_direction,4,Color("#b4d7d2"))
	if focused:
		for corner in [Vector2(-16,-15),Vector2(14,-15),Vector2(-16,14),Vector2(14,14)]:
			canvas.draw_rect(Rect2(point+corner,Vector2(3,2)),Color("#e5edcf"))

static func draw_duties(canvas: Node2D, point: Vector2) -> void:
	canvas.draw_rect(Rect2(point+Vector2(-54,-12),Vector2(108,26)),Color("#33463f"))
	canvas.draw_rect(Rect2(point+Vector2(-52,-10),Vector2(104,22)),Color("#b09f78"))
	for index in range(3):
		var tile := point+Vector2((index-1)*34,0)
		canvas.draw_rect(Rect2(tile+Vector2(-15,-8),Vector2(30,18)),Color("#4a5b4d"))
		canvas.draw_string(ThemeDB.fallback_font,tile+Vector2(-12,7),["W","C","E"][index],HORIZONTAL_ALIGNMENT_LEFT,-1,8,Color("#ece0b9"))
		match index:
			0: # Morning light at a shuttered window.
				canvas.draw_rect(Rect2(tile+Vector2(-1,-5),Vector2(10,11)),Color("#bba268"))
				canvas.draw_rect(Rect2(tile+Vector2(1,-3),Vector2(6,7)),Color("#5b725a"))
				canvas.draw_rect(Rect2(tile+Vector2(4,-3),Vector2(2,7)),Color("#d9c28c"))
				canvas.draw_line(tile+Vector2(-3,-6),tile+Vector2(0,-3),Color("#e3cb8f"))
			1: # A washing cup beneath a small spout.
				canvas.draw_line(tile+Vector2(0,-5),tile+Vector2(8,-5),Color("#c7b383"),2)
				canvas.draw_line(tile+Vector2(8,-5),tile+Vector2(8,-1),Color("#aad0c4"),2)
				canvas.draw_rect(Rect2(tile+Vector2(0,1),Vector2(11,5)),Color("#b7aa7b"))
				canvas.draw_rect(Rect2(tile+Vector2(2,1),Vector2(7,2)),Color("#aad0c4"))
			2: # The evening reader's open book and mending needle.
				canvas.draw_rect(Rect2(tile+Vector2(-1,-4),Vector2(13,9)),Color("#dccaa0"))
				canvas.draw_line(tile+Vector2(5,-4),tile+Vector2(5,5),Color("#766e51"))
				canvas.draw_line(tile+Vector2(0,7),tile+Vector2(11,2),Color("#c5d3b5"))
