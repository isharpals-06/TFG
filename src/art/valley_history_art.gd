extends RefCounted

# These ordinary objects connect valley history; none concerns the traveler.
const OBSERVATIONS := {
	"waterworks_spillway": {"phase":"waterworks", "name":"the spillway tally", "position":Vector2(590,270), "flag":"waterworks_spillway_seen", "clue":"waterworks_spillway_tally"},
	"archive_book_wrap": {"phase":"archive", "name":"the oilcloth book bundle", "position":Vector2(215,305), "flag":"archive_book_wrap_seen", "clue":"archive_grafting_wrap"},
	"refuge_cutting": {"phase":"highland_refuge", "name":"the cutting by the warm wall", "position":Vector2(540,280), "flag":"refuge_cutting_seen", "clue":"refuge_orchard_cutting"},
}

static func targets_for(phase: String) -> Array[Dictionary]:
	var targets: Array[Dictionary] = []
	for id in OBSERVATIONS:
		var entry: Dictionary = OBSERVATIONS[id]
		if entry.phase == phase:
			targets.append({"id":id,"name":entry.name,"position":entry.position})
	return targets

static func draw_graft_mark(canvas: Node2D, point: Vector2) -> void:
	# The same crossed-twig cut appears on the lowland label and the refuge tag.
	canvas.draw_line(point+Vector2(-1,-1),point+Vector2(2,2),Color("#536546"))
	canvas.draw_line(point+Vector2(-1,2),point+Vector2(2,-1),Color("#536546"))

static func draw_history(canvas: Node2D, phase: String, flags: Dictionary) -> void:
	match phase:
		"waterworks":
			var base: Vector2 = OBSERVATIONS.waterworks_spillway.position-Vector2(0,24)
			canvas.draw_rect(Rect2(base+Vector2(-18,-33),Vector2(36,35)),Color("#263d38"))
			canvas.draw_rect(Rect2(base+Vector2(-16,-32),Vector2(31,32)),Color("#7e8168"))
			canvas.draw_line(base+Vector2(-15,-31),base+Vector2(14,-31),Color("#b2ad85"))
			canvas.draw_rect(Rect2(base+Vector2(-13,-26),Vector2(11,20)),Color("#b5a278"))
			for line in range(4):
				canvas.draw_line(base+Vector2(-11,-23+line*4),base+Vector2(-5,-23+line*4),Color("#665c45"))
			canvas.draw_rect(Rect2(base+Vector2(4,-29),Vector2(7,26)),Color("#3e564a"))
			for mark in range(3):
				canvas.draw_line(base+Vector2(5,-8-mark*8),base+Vector2(13,-8-mark*8),Color("#c3bd90"))
			canvas.draw_line(base+Vector2(-16,-13),base+Vector2(15,-13),Color("#5b6c53"),2)
			canvas.draw_rect(Rect2(base+Vector2(-10,1),Vector2(29,5)),Color("#3b5147"))
			canvas.draw_rect(Rect2(base+Vector2(-8,2),Vector2(26,2)),Color("#8ac0b3") if flags.get("waterworks_solved",false) else Color("#77765b"))
		"archive":
			var base: Vector2 = OBSERVATIONS.archive_book_wrap.position-Vector2(0,24)
			var read: bool = flags.get("archive_book_wrap_seen",false)
			canvas.draw_rect(Rect2(base+Vector2(-20,-4),Vector2(41,9)),Color("#263e38"))
			canvas.draw_rect(Rect2(base+Vector2(-19,-11),Vector2(38,13)),Color("#79795b"))
			canvas.draw_line(base+Vector2(-18,-10),base+Vector2(17,-10),Color("#aca27a"))
			canvas.draw_rect(Rect2(base+Vector2(-13,-15),Vector2(26,14)),Color("#73583f"))
			canvas.draw_rect(Rect2(base+Vector2(-11,-13),Vector2(22,10)),Color("#d0c49a") if read else Color("#4f6857"))
			canvas.draw_line(base+Vector2(-17,-10),base+Vector2(15,0),Color("#b9a57b"))
			if read:
				canvas.draw_line(base+Vector2(0,-13),base+Vector2(0,-3),Color("#8f805d"))
				canvas.draw_line(base+Vector2(4,-11),base+Vector2(8,-6),Color("#557453"),2)
				canvas.draw_line(base+Vector2(4,-8),base+Vector2(9,-10),Color("#7a925b"),2)
			else:
				canvas.draw_line(base+Vector2(0,-15),base+Vector2(0,1),Color("#b9a57b"),2)
		"highland_refuge":
			var base: Vector2 = OBSERVATIONS.refuge_cutting.position-Vector2(0,24)
			canvas.draw_rect(Rect2(base+Vector2(-13,-2),Vector2(26,5)),Color("#334333"))
			canvas.draw_rect(Rect2(base+Vector2(-10,-12),Vector2(20,13)),Color("#876146"))
			canvas.draw_rect(Rect2(base+Vector2(-12,-14),Vector2(24,4)),Color("#af8358"))
			canvas.draw_rect(Rect2(base+Vector2(-8,-14),Vector2(16,2)),Color("#3d4632"))
			canvas.draw_line(base+Vector2(0,-13),base+Vector2(-2,-34),Color("#b49d65"),2)
			for leaf in [Vector2(-7,-27),Vector2(3,-32),Vector2(5,-21)]:
				canvas.draw_line(base+Vector2(-1,leaf.y+3),base+leaf,Color("#6e9254"),3)
				canvas.draw_rect(Rect2(base+leaf,Vector2(4,2)),Color("#b2be79"))
			canvas.draw_line(base+Vector2(2,-22),base+Vector2(12,-16),Color("#baae7f"))
			canvas.draw_rect(Rect2(base+Vector2(9,-18),Vector2(8,6)),Color("#d7c49a"))
			draw_graft_mark(canvas,base+Vector2(13,-16))
