extends RefCounted

const CAUSEWAY_LANDINGS := [Vector2(320,258), Vector2(320,218), Vector2(320,178), Vector2(320,140)]

static func get_walkable_regions(phase: String, flags: Dictionary) -> Array[Rect2]:
	var regions: Array[Rect2] = []
	if phase != "reed_causeway":
		return regions
	regions.append(Rect2(22, 290, 596, 50))
	regions.append(Rect2(22, 40, 596, 88))
	for point in CAUSEWAY_LANDINGS:
		regions.append(Rect2(point - Vector2(12, 10), Vector2(24, 20)))
	if flags.get("causeway_solved", false):
		regions.append(Rect2(308, 110, 24, 200))
	return regions

# Coordinates use the 640 by 360 room canvas. Each outline describes solid
# ground-plane space, with a safe floor Y for checkpoints from older builds.
const ROOMS := {
	"orchard": {"safe_y": 280.0, "outlines": [
		[Vector2(22,70), Vector2(65,70), Vector2(78,112), Vector2(40,125), Vector2(22,112)],
		[Vector2(215,40), Vector2(250,40), Vector2(252,92), Vector2(215,92)],
		[Vector2(410,40), Vector2(450,40), Vector2(452,106), Vector2(410,106)],
		[Vector2(208,205), Vector2(285,221), Vector2(285,237), Vector2(208,220)],
		[Vector2(355,220), Vector2(455,200), Vector2(455,216), Vector2(355,237)]
	]},
	"high_steps": {"safe_y": 280.0, "outlines": [
		[Vector2(98,174), Vector2(130,174), Vector2(132,218), Vector2(98,218)],
		[Vector2(250,165), Vector2(280,165), Vector2(282,208), Vector2(250,208)],
		[Vector2(402,150), Vector2(435,150), Vector2(437,190), Vector2(402,190)],
		[Vector2(500,0), Vector2(640,0), Vector2(640,141), Vector2(500,141)]
	]},
	"crossing": {"safe_y": 300.0, "outlines": [
		[Vector2(255,166), Vector2(322,166), Vector2(334,192), Vector2(260,200)],
		[Vector2(22,140), Vector2(85,140), Vector2(110,185), Vector2(55,198), Vector2(22,185)],
		[Vector2(600,180), Vector2(640,180), Vector2(640,270), Vector2(585,255)]
	]},
	"ruins": {"safe_y": 275.0, "outlines": [
		[Vector2(55,95), Vector2(130,95), Vector2(135,210), Vector2(55,210)],
		[Vector2(150,40), Vector2(290,40), Vector2(290,194), Vector2(150,194)],
		[Vector2(200,212), Vector2(250,212), Vector2(252,245), Vector2(200,245)],
		[Vector2(300,210), Vector2(342,210), Vector2(345,246), Vector2(300,246)],
		[Vector2(400,212), Vector2(444,212), Vector2(448,246), Vector2(400,246)]
	]},
	"waterworks": {"safe_y": 290.0, "outlines": [[Vector2(100,210), Vector2(150,186), Vector2(500,186), Vector2(548,216), Vector2(520,249), Vector2(440,268), Vector2(225,268), Vector2(110,235)]]},
	"bell_court": {"safe_y": 310.0, "outlines": [
		[Vector2(0,0), Vector2(640,0), Vector2(640,190), Vector2(0,190)],
		[Vector2(22,252), Vector2(92,228), Vector2(106,241), Vector2(106,270), Vector2(45,290), Vector2(22,278)]
	]},
	"cistern_vault": {"safe_y": 282.0, "outlines": [
		[Vector2(110,40), Vector2(530,40), Vector2(530,148), Vector2(110,148)],
		[Vector2(110,192), Vector2(176,192), Vector2(176,252), Vector2(110,252)],
		[Vector2(200,192), Vector2(308,192), Vector2(308,252), Vector2(200,252)],
		[Vector2(332,192), Vector2(440,192), Vector2(440,252), Vector2(332,252)],
		[Vector2(464,192), Vector2(530,192), Vector2(530,252), Vector2(464,252)]
	]},
	"map_chamber": {"safe_y": 285.0, "outlines": [
		[Vector2(0,0), Vector2(640,0), Vector2(640,244), Vector2(0,244)],
		[Vector2(60,244), Vector2(245,244), Vector2(238,270), Vector2(60,270)],
		[Vector2(395,244), Vector2(575,244), Vector2(575,270), Vector2(402,270)]
	]},
	"observatory": {"safe_y": 245.0, "outlines": [
		[Vector2(240,40), Vector2(400,40), Vector2(400,178), Vector2(380,200), Vector2(260,200), Vector2(240,178)],
		[Vector2(85,165), Vector2(152,165), Vector2(158,200), Vector2(100,212), Vector2(85,200)]
	]},
	"empty_quarter": {"safe_y": 240.0, "outlines": [[Vector2(280,165), Vector2(320,155), Vector2(362,170), Vector2(366,200), Vector2(344,215), Vector2(300,215), Vector2(277,198)]]},
	"quiet_garden": {"safe_y": 245.0, "outlines": [
		[Vector2(157,169), Vector2(180,155), Vector2(229,155), Vector2(251,172), Vector2(246,200), Vector2(174,209), Vector2(156,193)],
		[Vector2(255,151), Vector2(285,137), Vector2(363,137), Vector2(395,155), Vector2(394,189), Vector2(363,209), Vector2(285,209), Vector2(255,190)],
		[Vector2(484,158), Vector2(590,173), Vector2(590,221), Vector2(484,203)]
	]},
	"reading_room": {"safe_y": 206.0, "outlines": [[Vector2(0,0), Vector2(640,0), Vector2(640,198), Vector2(0,198)]]},
	"gallery": {"safe_y": 235.0, "outlines": [[Vector2(100,150), Vector2(150,112), Vector2(240,100), Vector2(400,100), Vector2(500,123), Vector2(548,160), Vector2(495,195), Vector2(365,217), Vector2(250,217), Vector2(150,190)]]},
	"highland_refuge": {"safe_y": 280.0, "outlines": [[Vector2(240,215), Vector2(357,201), Vector2(393,226), Vector2(275,258)]]},
	"archive": {"safe_y": 280.0, "outlines": [[Vector2(118,210), Vector2(180,182), Vector2(465,182), Vector2(535,212), Vector2(535,248), Vector2(118,248)]]}
}

static func get_polygons(phase: String) -> Array[PackedVector2Array]:
	var polygons: Array[PackedVector2Array] = []
	for outline in ROOMS.get(phase, {}).get("outlines", []):
		polygons.append(PackedVector2Array(outline))
	return polygons

static func recover_position(phase: String, point: Vector2, flags: Dictionary = {}) -> Vector2:
	if phase == "reed_causeway":
		for region in get_walkable_regions(phase, flags):
			if region.has_point(point):
				return point
		return Vector2(320, 310)
	for polygon in get_polygons(phase):
		for offset in [Vector2.ZERO, Vector2(0,-6), Vector2(0,6), Vector2(-6,0), Vector2(6,0)]:
			if Geometry2D.is_point_in_polygon(point + offset, polygon):
				return Vector2(point.x, float(ROOMS[phase].safe_y))
	return point
