extends RefCounted

const INITIAL := 24833
const PIECES := [10,10,3,3,10,3,3,10,10]
const TARGET := [10,10,12,6,10,9,3,10,10]
const DIRECTIONS := [Vector2i(0,-1), Vector2i(1,0), Vector2i(0,1), Vector2i(-1,0)]

static func connections(ports: int) -> String:
	var names: Array[String] = []
	for side in range(4):
		if ports & (1 << side):
			names.append(["north", "east", "south", "west"][side])
	return " and ".join(names)

static func mask(state: int, tile: int) -> int:
	var ports: int = PIECES[tile]
	for turn in range((state >> (tile * 2)) & 3):
		ports = ((ports << 1) & 15) | (ports >> 3)
	return ports

static func rotate(state: int, tile: int) -> int:
	var shift := tile * 2
	return (state & ~(3 << shift)) | ((((state >> shift) + 1) & 3) << shift)

static func flow(state: int) -> Dictionary:
	var wet: Array[int] = []
	if not mask(state, 0) & 8:
		return {"wet": wet, "solved": false}
	var queue: Array[int] = [0]
	var leaks := false
	var outlet := false
	while not queue.is_empty():
		var tile: int = queue.pop_front()
		if wet.has(tile):
			continue
		wet.append(tile)
		var cell := Vector2i(tile % 3, tile / 3)
		for direction in range(4):
			if not mask(state, tile) & (1 << direction):
				continue
			if tile == 0 and direction == 3:
				continue
			if tile == 8 and direction == 1:
				outlet = true
				continue
			var neighbor: Vector2i = cell + DIRECTIONS[direction]
			if neighbor.x < 0 or neighbor.x > 2 or neighbor.y < 0 or neighbor.y > 2:
				leaks = true
				continue
			var next := neighbor.y * 3 + neighbor.x
			if mask(state, next) & (1 << ((direction + 2) % 4)):
				queue.append(next)
			else:
				leaks = true
	return {"wet": wet, "solved": wet.size() == 9 and outlet and not leaks}

static func hint(state: int, level: int) -> String:
	if level == 1:
		return "Beth follows the water from the board's upper-left inlet. The dry pieces wait farther along its path."
	if level == 2:
		return "The water must visit all nine pieces without an open end. Follow the top row east, the middle row west, then the bottom row east."
	for tile in range(9):
		if mask(state, tile) != TARGET[tile]:
			var ports: Array[String] = []
			for side in range(4):
				if TARGET[tile] & (1 << side):
					ports.append(["north", "east", "south", "west"][side])
			return "Set row %d, column %d to connect %s and %s. The inlet begins at the upper left." % [tile / 3 + 1, tile % 3 + 1, ports[0], ports[1]]
	return "The channels form one unbroken route. The village gate is ready."
