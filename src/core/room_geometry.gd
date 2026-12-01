extends RefCounted

# Coordinates use the 640 by 360 room canvas. Each outline describes solid
# ground-plane space, with a safe floor Y for checkpoints from older builds.
const ROOMS := {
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

static func recover_position(phase: String, point: Vector2) -> Vector2:
	for polygon in get_polygons(phase):
		for offset in [Vector2.ZERO, Vector2(0,-6), Vector2(0,6), Vector2(-6,0), Vector2(6,0)]:
			if Geometry2D.is_point_in_polygon(point + offset, polygon):
				return Vector2(point.x, float(ROOMS[phase].safe_y))
	return point
