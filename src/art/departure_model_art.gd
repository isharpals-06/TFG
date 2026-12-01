extends RefCounted

const MODEL := preload("res://src/core/bridge_model.gd")

static func draw_model(canvas: Node2D, code: int, party: int) -> void:
	# A shallow wooden relief laid into the paving, with fixed selection plaques.
	canvas.draw_rect(Rect2(207, 241, 229, 83), Color("#242d2b", 0.72))
	canvas.draw_rect(Rect2(208, 237, 226, 82), Color("#443b31"))
	canvas.draw_rect(Rect2(210, 238, 222, 77), Color("#947b55"))
	canvas.draw_rect(Rect2(213, 241, 216, 71), Color("#514c3c"))
	canvas.draw_line(Vector2(211, 239), Vector2(430, 239), Color("#c0a573"))
	canvas.draw_line(Vector2(211, 315), Vector2(430, 315), Color("#645039"), 2)
	for corner in [Vector2(211,240), Vector2(430,240), Vector2(211,313), Vector2(430,313)]:
		canvas.draw_rect(Rect2(corner, Vector2(2, 2)), Color("#dbc397"))
	for bank_y in [243, 283]:
		canvas.draw_rect(Rect2(215, bank_y, 212, 24), Color("#6a7058"))
		for mark in range(15):
			var point := Vector2(220 + mark * 14, bank_y + 4 + (mark * 7) % 14)
			canvas.draw_line(point, point + Vector2(6, 0), Color("#858368"))
			canvas.draw_rect(Rect2(point + Vector2(3, 2), Vector2(3, 1)), Color("#4f5c4b"))
	# Cut river bed, stone banks, and the single two-person crossing.
	canvas.draw_rect(Rect2(215, 266, 212, 17), Color("#293f45"))
	canvas.draw_rect(Rect2(216, 268, 210, 12), Color("#42686a"))
	for ripple in range(12):
		var point := Vector2(220 + ripple * 17, 271 + ripple % 3 * 3)
		canvas.draw_line(point, point + Vector2(7, 0), Color("#77938b"))
	for stone in range(21):
		for bank_y in [264, 281]:
			canvas.draw_rect(Rect2(215 + stone * 10, bank_y, 8, 3), Color("#9c9877") if stone % 2 == 0 else Color("#7e8266"))
	canvas.draw_rect(Rect2(300, 261, 26, 26), Color("#493e31"))
	for plank in range(6):
		var point := Vector2(303, 262 + plank * 4)
		canvas.draw_rect(Rect2(point, Vector2(20, 3)), Color("#b0996e"))
		canvas.draw_line(point + Vector2(1, 1), point + Vector2(18, 1), Color("#d0b884"))
	for rail_x in [300, 324]:
		canvas.draw_line(Vector2(rail_x, 260), Vector2(rail_x, 286), Color("#766044"), 2)
		for post_y in [260, 272, 284]:
			canvas.draw_rect(Rect2(rail_x - 1, post_y, 3, 3), Color("#d4b988"))
	for person in range(4):
		var point := Vector2(230 + person * 50, 255 if code & (1 << person) else 293)
		var selected := bool(party & (1 << person))
		_draw_traveler(canvas, point, person, selected)
		var plaque := Rect2(point.x - 9, 300, 19, 11)
		canvas.draw_rect(plaque, Color("#3f4035"))
		canvas.draw_line(plaque.position, plaque.position + Vector2(18, 0), Color("#aa9872"))
		canvas.draw_string(ThemeDB.fallback_font, Vector2(point.x - (5 if person == 3 else 2), 308), str(MODEL.COSTS[person]), HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#eee0b8"))
		if selected:
			canvas.draw_rect(plaque.grow(1), Color("#d5e1b6"), false)
	_draw_lantern(canvas, Vector2(418, 254 if code & 16 else 293))
	var oil_left := MODEL.BUDGET - code / 32
	canvas.draw_rect(Rect2(218, 265, 65, 17), Color("#384239"))
	canvas.draw_rect(Rect2(219, 266, 63, 15), Color("#665b44"))
	canvas.draw_string(ThemeDB.fallback_font, Vector2(223, 274), "Oil %d/17" % oil_left, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#efe1b9"))
	for measure in range(MODEL.BUDGET):
		canvas.draw_rect(Rect2(224 + measure * 3, 277, 2, 3), Color("#d3b479") if measure < oil_left else Color("#3d4136"))
	# Keeper's open instruction book.
	canvas.draw_rect(Rect2(486, 265, 29, 12), Color("#4b4034"))
	canvas.draw_rect(Rect2(488, 264, 12, 10), Color("#b5a178"))
	canvas.draw_rect(Rect2(501, 264, 12, 10), Color("#d0ba8a"))
	for line_y in [267, 270]:
		canvas.draw_line(Vector2(490,line_y), Vector2(497,line_y), Color("#746c50"))
		canvas.draw_line(Vector2(503,line_y), Vector2(510,line_y), Color("#8c7d5c"))
	canvas.draw_line(Vector2(500, 265), Vector2(500, 276), Color("#66533e"))
	# Crossing lever and separate reset crank retain their interaction anchors.
	canvas.draw_rect(Rect2(304, 311, 23, 10), Color("#423e31"))
	canvas.draw_rect(Rect2(306, 311, 19, 7), Color("#8f7950"))
	canvas.draw_rect(Rect2(310, 313, 11, 3), Color("#4b4938"))
	canvas.draw_line(Vector2(315,315), Vector2(320,304), Color("#dec38b"), 2)
	canvas.draw_rect(Rect2(317, 302, 7, 3), Color("#665541"))
	canvas.draw_rect(Rect2(530, 300, 20, 17), Color("#4d5647"))
	canvas.draw_rect(Rect2(532, 301, 16, 14), Color("#7c8065"))
	canvas.draw_arc(Vector2(540, 307), 5, 0, TAU, 12, Color("#c5bc90"))
	canvas.draw_line(Vector2(540,307), Vector2(546,301), Color("#5b503a"), 2)
	canvas.draw_rect(Rect2(544, 298, 5, 4), Color("#d5bd86"))

static func _draw_traveler(canvas: Node2D, point: Vector2, person: int, selected: bool) -> void:
	canvas.draw_rect(Rect2(point + Vector2(-5, 4), Vector2(10, 3)), Color("#3d4738"))
	canvas.draw_rect(Rect2(point + Vector2(-4, 3), Vector2(8, 2)), Color("#c1a374"))
	canvas.draw_rect(Rect2(point + Vector2(-2, -8), Vector2(4, 4)), Color("#ddc596"))
	canvas.draw_rect(Rect2(point + Vector2(-3, -4), Vector2(6, 7)), Color("#a98a5c"))
	canvas.draw_line(point + Vector2(1,-3), point + Vector2(1,2), Color("#d0b180"))
	match person:
		0: # Runner: narrow cloak and a trailing scarf.
			canvas.draw_rect(Rect2(point + Vector2(-4,-4), Vector2(2,6)), Color("#6a7960"))
			canvas.draw_rect(Rect2(point + Vector2(-6,-5), Vector2(5,2)), Color("#d5c49b"))
		1: # Miller: broad apron and a grain sack.
			canvas.draw_rect(Rect2(point + Vector2(-3,-2), Vector2(6,5)), Color("#d4c293"))
			canvas.draw_rect(Rect2(point + Vector2(3,-4), Vector2(4,6)), Color("#806c4a"))
			canvas.draw_rect(Rect2(point + Vector2(4,-5), Vector2(2,2)), Color("#b8a172"))
		2: # Gardener: broad hat and a sprig.
			canvas.draw_rect(Rect2(point + Vector2(-5,-7), Vector2(10,2)), Color("#cab07a"))
			canvas.draw_rect(Rect2(point + Vector2(-3,-9), Vector2(6,2)), Color("#9b8356"))
			canvas.draw_line(point + Vector2(5,2), point + Vector2(5,-5), Color("#b9bd83"))
			canvas.draw_rect(Rect2(point + Vector2(6,-5), Vector2(3,2)), Color("#8b9f6c"))
		3: # Keeper: hood, dark coat, and walking staff.
			canvas.draw_rect(Rect2(point + Vector2(-3,-9), Vector2(6,3)), Color("#77785e"))
			canvas.draw_rect(Rect2(point + Vector2(-4,-3), Vector2(8,6)), Color("#686e55"))
			canvas.draw_line(point + Vector2(6,-8), point + Vector2(6,4), Color("#c5a475"), 1)
	if selected:
		canvas.draw_line(point + Vector2(-6,7), point + Vector2(6,7), Color("#deebc1"), 2)
		canvas.draw_rect(Rect2(point + Vector2(-1,-13), Vector2(3,2)), Color("#deebc1"))

static func _draw_lantern(canvas: Node2D, point: Vector2) -> void:
	canvas.draw_rect(Rect2(point + Vector2(-7,-10), Vector2(14,17)), Color("#dcc28a", 0.12))
	canvas.draw_rect(Rect2(point + Vector2(-3,-11), Vector2(6,4)), Color("#b39b69"), false)
	canvas.draw_rect(Rect2(point + Vector2(-4,-7), Vector2(8,11)), Color("#514c36"))
	canvas.draw_rect(Rect2(point + Vector2(-2,-5), Vector2(4,7)), Color("#dcbf76"))
	canvas.draw_rect(Rect2(point + Vector2(0,-4), Vector2(1,4)), Color("#fff0bc"))
	canvas.draw_rect(Rect2(point + Vector2(-5,-8), Vector2(10,2)), Color("#c6aa72"))
	canvas.draw_rect(Rect2(point + Vector2(-5,4), Vector2(10,2)), Color("#a48b5d"))
