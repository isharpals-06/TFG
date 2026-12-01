extends RefCounted

const CAPACITIES := [3, 5, 8]
const NAMES := ["three-measure", "five-measure", "eight-measure"]
const GOAL := 4

# The first two quantities encode every distribution of eight measures.
# Their capacities give 4 * 6 = 24 valid states; the third is the remainder.
static func amounts(state: int) -> Array[int]:
	state = clampi(state, 0, 23)
	var west := state / 6
	var center := state % 6
	return [west, center, 8 - west - center]

static func pour(state: int, source: int, destination: int) -> int:
	if source == destination or source < 0 or source > 2 or destination < 0 or destination > 2:
		return state
	var water := amounts(state)
	var transferred := mini(water[source], CAPACITIES[destination] - water[destination])
	water[source] -= transferred
	water[destination] += transferred
	return water[0] * 6 + water[1]

static func next_pour(state: int) -> Vector2i:
	var queue: Array[int] = [state]
	var first_moves := {state: Vector2i(-1, -1)}
	while not queue.is_empty():
		var current: int = queue.pop_front()
		if current == GOAL:
			return first_moves[current]
		for source in range(3):
			for destination in range(3):
				var next := pour(current, source, destination)
				if not first_moves.has(next):
					first_moves[next] = Vector2i(source, destination) if current == state else first_moves[current]
					queue.append(next)
	return Vector2i(-1, -1)

static func hint(state: int, level: int) -> String:
	if level == 1:
		return "Beth looks from the largest vessel to the two waiting bowls. All eight measures must stay in the vessels."
	if level == 2:
		return "Pour until the source empties or the destination fills. Use the three-measure vessel to leave four in the five-measure vessel."
	var move := next_pour(state)
	if move.x < 0:
		return "The five- and eight-measure vessels each hold four. Read the keeper's newly opened drawer."
	return "Select the %s vessel, then the %s vessel. The water will stop when one is empty or the other is full." % [NAMES[move.x], NAMES[move.y]]
