extends "res://tests/journey_regression.gd"

var grid: AStarGrid2D
var grid_phase := ""

func blocked(point: Vector2) -> bool:
	for polygon in room.ROOM_GEOMETRY.get_polygons(room.phase):
		for offset in [Vector2.ZERO, Vector2(6,0), Vector2(-6,0), Vector2(0,6), Vector2(0,-6)]:
			if Geometry2D.is_point_in_polygon(point + offset, polygon):
				return true
	return false

func closest_node(point: Vector2) -> Vector2i:
	var best := Vector2i.ZERO
	var distance := INF
	for x in range(60):
		for y in range(30):
			var cell := Vector2i(x,y)
			if not grid.is_point_solid(cell):
				var next_distance: float = grid.get_point_position(cell).distance_squared_to(point)
				if next_distance < distance:
					distance = next_distance
					best = cell
	return best

func approach(point: Vector2) -> void:
	if room.traveler.position.distance_to(point) < 1.0:
		return
	if grid_phase != room.phase:
		grid_phase = room.phase
		grid = AStarGrid2D.new()
		grid.region = Rect2i(0,0,60,30)
		grid.cell_size = Vector2(10,10)
		grid.offset = Vector2(25,45)
		grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
		grid.update()
		for x in range(60):
			for y in range(30):
				var cell := Vector2i(x,y)
				grid.set_point_solid(cell, blocked(grid.get_point_position(cell)))
		print("WALKING_ROOM: ", room.phase)
	var route := grid.get_point_path(closest_node(room.traveler.position), closest_node(point))
	check(not route.is_empty(), "A physical route must exist to " + str(point) + " in " + room.phase)
	for waypoint in route:
		await walk_to(waypoint)
		if failures > 0:
			quit(1)
			return
	await walk_to(point)
	if room.phase == "observatory" and point == Vector2(320,232):
		print("WALKING_BASELINE_SECONDS: ", snappedf(state.seconds_played, 0.1))
	if failures > 0:
		quit(1)

func interact(id: String, examine := false) -> void:
	for target in room._get_targets():
		if target.id == id:
			await approach(target.position)
			check(room._nearest_target().get("id", "") == id, "Walking must reach interaction: " + id)
			if examine:
				room._examine_target()
			else:
				room._activate_target()
			await process_frame
			while room.transitioning:
				await process_frame
			return
	check(false, "Missing walking-route target: " + id)
