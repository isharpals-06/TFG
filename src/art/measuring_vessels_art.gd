extends RefCounted

const MEASURE := preload("res://src/core/water_measure.gd")
const VIEW_BOUNDS := Rect2(475, 200, 155, 78)

static func anchor(jug: int) -> Vector2:
	return Vector2(495 + jug * 55, 285)

static func vessel_bounds(jug: int) -> Rect2:
	var height: int = 14 + MEASURE.CAPACITIES[jug] * 3
	return Rect2(anchor(jug) + Vector2(-14, -33-height-12), Vector2(34, height+17))

static func draw_station(canvas: Node2D, state: int, source: int, focused: int, solved: bool, read: bool, large_text: bool) -> void:
	var wood := Color("#65543e")
	var brass := Color("#b39868")
	var ink := Color("#243b39")
	# The teaching bench stands behind the unchanged floor interaction points.
	canvas.draw_rect(Rect2(475,253,155,17), Color("#283c35"))
	canvas.draw_rect(Rect2(477,253,151,7), wood)
	canvas.draw_line(Vector2(478,254),Vector2(626,254),Color("#ac9366"))
	for x in [481,621]:
		canvas.draw_rect(Rect2(x,260,5,14),wood)
		canvas.draw_rect(Rect2(x+1,260,1,13),Color("#8a7854"))
	var water := MEASURE.amounts(state)
	for jug in range(3):
		var base := anchor(jug) + Vector2(0,-33)
		var capacity: int = MEASURE.CAPACITIES[jug]
		var height := 14+capacity*3
		var top := base-Vector2(0,height)
		# Squared glass body, stepped shoulder, pouring lip and loop handle.
		canvas.draw_rect(Rect2(base+Vector2(-12,-height+6),Vector2(24,height-4)),ink)
		canvas.draw_rect(Rect2(base+Vector2(-10,-height+5),Vector2(20,height-6)),Color("#52766b"))
		canvas.draw_rect(Rect2(top+Vector2(-8,2),Vector2(16,7)),Color("#748c73"))
		canvas.draw_rect(Rect2(top+Vector2(-10,0),Vector2(20,3)),brass)
		canvas.draw_rect(Rect2(top+Vector2(-14,0),Vector2(5,2)),brass)
		canvas.draw_rect(Rect2(top+Vector2(12,8),Vector2(7,12)),brass)
		canvas.draw_rect(Rect2(top+Vector2(13,10),Vector2(4,8)),ink)
		canvas.draw_rect(Rect2(base+Vector2(-8,-capacity*3-2),Vector2(16,capacity*3)),Color("#314e49"))
		if water[jug] > 0:
			canvas.draw_rect(Rect2(base+Vector2(-8,-water[jug]*3-2),Vector2(16,water[jug]*3)),Color("#72b4b0"))
			canvas.draw_line(base+Vector2(-8,-water[jug]*3-2),base+Vector2(7,-water[jug]*3-2),Color("#d2e4cc"))
		canvas.draw_rect(Rect2(base+Vector2(-12,-2),Vector2(24,4)),brass)
		canvas.draw_line(top+Vector2(-9,6),base+Vector2(-9,-4),Color("#aac6a4"))
		for notch in range(capacity):
			var y := base.y-4-notch*3
			canvas.draw_line(Vector2(base.x+5,y),Vector2(base.x+9,y),brass)
		# Numbers supplement the notches and visible level; color is never required.
		canvas.draw_rect(Rect2(top+Vector2(-14,-12),Vector2(30,10)),ink)
		canvas.draw_string(ThemeDB.fallback_font,top+Vector2(-11,-4),"%d/%d" % [water[jug],capacity],HORIZONTAL_ALIGNMENT_LEFT,-1,9 if large_text else 8,Color("#efe1bd"))
		if jug == source:
			canvas.draw_rect(Rect2(top+Vector2(-15,1),Vector2(2,height)),Color("#efe1bd"))
			canvas.draw_rect(Rect2(top+Vector2(-15,1),Vector2(5,2)),Color("#efe1bd"))
		if jug == focused:
			var bounds := vessel_bounds(jug)
			for corner in [bounds.position,Vector2(bounds.end.x-3,bounds.position.y),Vector2(bounds.position.x,bounds.end.y-2),bounds.end-Vector2(3,2)]:
				canvas.draw_rect(Rect2(corner,Vector2(3,2)),Color("#e3edc7"))
	# A drawer changes silhouette when the lesson is complete.
	canvas.draw_rect(Rect2(536,261,28,9),Color("#352f27"))
	canvas.draw_rect(Rect2(537,263 if solved else 261,26,9 if solved else 7),wood)
	canvas.draw_rect(Rect2(548,266,5,2),brass)
	if solved and not read:
		canvas.draw_rect(Rect2(541,261,18,3),Color("#dbd0a7"))
	# Return channel and a hand-operated refill spout, beside its floor approach.
	canvas.draw_line(Vector2(579,276),Vector2(579,305),ink,5)
	canvas.draw_line(Vector2(579,276),Vector2(579,305),brass,2)
	canvas.draw_line(Vector2(579,305),Vector2(552,305),brass,3)
	canvas.draw_line(Vector2(552,305),Vector2(552,310),brass,3)
	canvas.draw_circle(Vector2(580,290),4,ink)
	canvas.draw_line(Vector2(576,290),Vector2(584,290),brass,2)
	canvas.draw_line(Vector2(580,286),Vector2(580,294),brass,2)
	canvas.draw_rect(Rect2(542,311,20,5),Color("#51685c"))
	canvas.draw_rect(Rect2(544,311,16,2),Color("#8cbeb4"))
