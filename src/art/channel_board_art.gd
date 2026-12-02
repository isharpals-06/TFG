extends RefCounted

const BOARD := preload("res://src/core/channel_board.gd")
const VIEW_BOUNDS := Rect2(225, 264, 175, 64)

static func piece_position(tile: int) -> Vector2:
	return Vector2(260 + (tile % 3) * 50, 278 + (tile / 3) * 18)

static func draw_board(canvas: Node2D, state: int, focused_tile := -1) -> void:
	var flow := BOARD.flow(state)
	canvas.draw_rect(Rect2(237, 268, 149, 62), Color("#263a35", 0.65))
	canvas.draw_rect(Rect2(237, 264, 148, 64), Color("#424e43"))
	canvas.draw_rect(Rect2(239, 265, 144, 60), Color("#92977b"))
	canvas.draw_rect(Rect2(243, 269, 136, 54), Color("#4a584b"))
	canvas.draw_line(Vector2(240,266), Vector2(381,266), Color("#b9b99a"))
	canvas.draw_line(Vector2(240,325), Vector2(382,325), Color("#596247"), 2)
	for point in [Vector2(240,267), Vector2(380,267), Vector2(240,322), Vector2(380,322)]:
		canvas.draw_rect(Rect2(point, Vector2(2,2)), Color("#c8b383"))
	# Fixed troughs join tile edges. Water only crosses a seam with both ports open.
	for tile in range(9):
		var point := piece_position(tile)
		if tile % 3 < 2:
			var connected := bool(BOARD.mask(state,tile) & 2) and bool(BOARD.mask(state,tile + 1) & 8)
			var wet: bool = connected and flow.wet.has(tile) and flow.wet.has(tile + 1)
			_draw_channel(canvas, point + Vector2(11,0), point + Vector2(39,0), wet)
		if tile < 6:
			var connected := bool(BOARD.mask(state,tile) & 4) and bool(BOARD.mask(state,tile + 3) & 1)
			var wet: bool = connected and flow.wet.has(tile) and flow.wet.has(tile + 3)
			_draw_channel(canvas, point + Vector2(0,8), point + Vector2(0,10), wet)
	for tile in range(9):
		var point := piece_position(tile)
		var ports := BOARD.mask(state, tile)
		canvas.draw_rect(Rect2(point - Vector2(12,8), Vector2(24,17)), Color("#34483f"))
		canvas.draw_rect(Rect2(point - Vector2(11,8), Vector2(22,15)), Color("#a69d79"))
		canvas.draw_rect(Rect2(point - Vector2(10,6), Vector2(20,12)), Color("#7c8267"))
		canvas.draw_line(point + Vector2(-10,-7), point + Vector2(10,-7), Color("#c5ba92"))
		canvas.draw_line(point + Vector2(-10,7), point + Vector2(10,7), Color("#5c674f"))
		canvas.draw_rect(Rect2(point + Vector2(-8,3), Vector2(2,1)), Color("#9aa17b"))
		canvas.draw_rect(Rect2(point + Vector2(6,-4), Vector2(2,1)), Color("#9aa17b"))
		for side in range(4):
			if ports & (1 << side):
				var direction := Vector2(BOARD.DIRECTIONS[side])
				var reach := 11.0 if side % 2 == 1 else 8.0
				_draw_channel(canvas, point, point + direction * reach, flow.wet.has(tile))
		if tile == focused_tile:
			for corner in [Vector2(-13,-9), Vector2(10,-9), Vector2(-13,8), Vector2(10,8)]:
				canvas.draw_rect(Rect2(point + corner, Vector2(3,2)), Color("#e3edc7"))
	_draw_channel(canvas, Vector2(225,278), Vector2(249,278), true)
	_draw_arrow(canvas, Vector2(232,278), Color("#d1eee0"))
	var outlet_wet: bool = flow.wet.has(8) and bool(BOARD.mask(state,8) & 2)
	_draw_channel(canvas, Vector2(371,314), Vector2(398,314), outlet_wet)
	_draw_arrow(canvas, Vector2(390,314), Color("#cde8d4") if outlet_wet else Color("#989c7b"))
	canvas.draw_rect(Rect2(395,316,5,4), Color("#465c4d"))
	if flow.solved:
		canvas.draw_line(Vector2(396,320), Vector2(396,324), Color("#a4d5c4"), 2)
	# Separate inlet plate keeps its existing floor interaction anchor at (500,300).
	canvas.draw_rect(Rect2(486,286,29,12), Color("#465247"))
	canvas.draw_rect(Rect2(488,285,25,10), Color("#b3a47d"))
	canvas.draw_line(Vector2(490,287), Vector2(510,287), Color("#dbcc9f"))
	for notch in range(3):
		canvas.draw_rect(Rect2(492 + notch * 6,290,3,2), Color("#5c6b57"))

static func _draw_channel(canvas: Node2D, start: Vector2, end: Vector2, wet: bool) -> void:
	canvas.draw_line(start, end, Color("#b4a884"), 5)
	canvas.draw_line(start, end, Color("#77b3a7") if wet else Color("#354c43"), 3)
	if wet:
		canvas.draw_line(start, end, Color("#b5dece"), 1)

static func _draw_arrow(canvas: Node2D, point: Vector2, color: Color) -> void:
	canvas.draw_line(point + Vector2(-3,-2), point + Vector2(0,0), color)
	canvas.draw_line(point, point + Vector2(-3,2), color)
