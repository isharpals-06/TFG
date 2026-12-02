extends RefCounted

const BELL_X := [148, 267, 395, 520]

static func pull_anchor(index: int) -> Vector2:
	return Vector2(BELL_X[index], 213)

static func mark_position(index: int) -> Vector2:
	return pull_anchor(index) + Vector2(14, -53)

static func draw_court(canvas: Node2D, sequence: Array[String], progress: int, ringing: int, pull: float) -> void:
	for index in range(4):
		var point := pull_anchor(index)
		var shift := 2.0 * pull if index == ringing else 0.0
		canvas.draw_line(Vector2(point.x, 126), point + Vector2(0,-43), Color("#494d40"), 3)
		canvas.draw_line(Vector2(point.x, 126), point + Vector2(0,-43), Color("#b4a578"))
		canvas.draw_rect(Rect2(point + Vector2(-3,-44),Vector2(6,5)),Color("#6b725d"))
		canvas.draw_line(point + Vector2(0,-42),point + Vector2(14,-42+shift),Color("#c7b58a"),2)
		canvas.draw_line(point + Vector2(14,-42+shift),point + Vector2(14,-15+shift),Color("#746f50"),3)
		canvas.draw_line(point + Vector2(14,-42+shift),point + Vector2(14,-15+shift),Color("#c0aa77"))
		canvas.draw_rect(Rect2(point + Vector2(8,-42+shift),Vector2(13,4)),Color("#d0b47d"))
		canvas.draw_rect(Rect2(point + Vector2(10,-41+shift),Vector2(9,2)),Color("#7a6b4d"))
		canvas.draw_rect(Rect2(point + Vector2(11,-17+shift),Vector2(7,4)),Color("#9c845b"))
		# Each bell's guild mark sits on a plaque beside the reachable pull.
		canvas.draw_rect(Rect2(point + Vector2(5,-61),Vector2(19,16)),Color("#48574b"))
		canvas.draw_rect(Rect2(point + Vector2(6,-61),Vector2(17,14)),Color("#7c8068"))
		canvas.draw_rect(Rect2(point + Vector2(8,-59),Vector2(13,11)),Color("#36483f"))
		canvas.draw_line(point + Vector2(7,-61),point + Vector2(21,-61),Color("#b0ab82"))
	_draw_carving(canvas,sequence,progress)

static func _draw_carving(canvas: Node2D, sequence: Array[String], progress: int) -> void:
	var width := sequence.size() * 20 + 12
	var left := 320 - width / 2
	canvas.draw_rect(Rect2(left-2,165,width+4,33),Color("#3e4e45"))
	canvas.draw_rect(Rect2(left,163,width,32),Color("#94977b"))
	canvas.draw_rect(Rect2(left+3,166,width-6,25),Color("#4a5b4e"))
	canvas.draw_line(Vector2(left+1,164),Vector2(left+width-1,164),Color("#c3b995"))
	for index in range(sequence.size()):
		var point := Vector2(left+16+index*20,178)
		var answered := index < progress
		var tint := Color("#ebdfac") if answered else Color("#b3b99a")
		if index == 4:
			# A separate, pale inset makes the borrowed fifth call visible in shape.
			canvas.draw_rect(Rect2(point-Vector2(9,11),Vector2(18,22)),Color("#716b69"))
			canvas.draw_line(point+Vector2(-8,-10),point+Vector2(7,-10),Color("#c2a9bc"))
			if not answered:
				tint = Color("#c4b5c6")
		_draw_caller(canvas,point,sequence[index],tint)
		canvas.draw_line(point+Vector2(-5,10),point+Vector2(5,10),Color("#dbe8bc") if answered else Color("#77856b"),2 if answered else 1)
		if answered:
			canvas.draw_rect(Rect2(point+Vector2(-1,7),Vector2(2,2)),Color("#e9edcc"))
	canvas.draw_rect(Rect2(314,198,12,20),Color("#626f5c"))

static func _draw_caller(canvas: Node2D, point: Vector2, mark: String, tint: Color) -> void:
	match mark:
		"moon":
			canvas.draw_rect(Rect2(point+Vector2(-5,-3),Vector2(10,9)),tint)
			for tooth in [-5,-1,3]:
				canvas.draw_rect(Rect2(point+Vector2(tooth,-6),Vector2(2,4)),tint)
			canvas.draw_rect(Rect2(point+Vector2(-1,0),Vector2(3,6)),Color("#4a5b4e"))
		"water":
			canvas.draw_colored_polygon(PackedVector2Array([point+Vector2(-7,1),point+Vector2(7,1),point+Vector2(4,6),point+Vector2(-4,6)]),tint)
			canvas.draw_line(point+Vector2(0,-7),point+Vector2(0,1),tint)
			canvas.draw_colored_polygon(PackedVector2Array([point+Vector2(1,-6),point+Vector2(6,-1),point+Vector2(1,-1)]),tint)
		"seed":
			for x in [-4,0,4]:
				canvas.draw_line(point+Vector2(x,6),point+Vector2(x,-5),tint)
				canvas.draw_line(point+Vector2(x,-1),point+Vector2(x-3,-4),tint)
				canvas.draw_line(point+Vector2(x,2),point+Vector2(x+3,-1),tint)
