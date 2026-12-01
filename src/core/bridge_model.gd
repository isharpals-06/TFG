extends RefCounted

const NAMES := ["runner", "miller", "gardener", "keeper"]
const COSTS := [1, 2, 5, 10]
const BUDGET := 17

static func cost(party: int) -> int:
	var amount := 0
	for person in range(4):
		if party & (1 << person):
			amount = maxi(amount, COSTS[person])
	return amount

static func cross(code: int, party: int) -> int:
	var state := code % 32
	var used := code / 32
	var lantern_far := bool(state & 16)
	var count := 0
	for person in range(4):
		if party & (1 << person):
			count += 1
			if bool(state & (1 << person)) != lantern_far:
				return -1
	if count < 1 or count > 2 or used + cost(party) > BUDGET:
		return -1
	return ((state ^ party) ^ 16) + (used + cost(party)) * 32

static func next_party(code: int) -> int:
	var queue: Array[int] = [code]
	var first := {code: 0}
	while not queue.is_empty():
		var current: int = queue.pop_front()
		if current % 32 == 31:
			return first[current]
		for party in range(1,16):
			var next := cross(current, party)
			if next >= 0 and not first.has(next):
				first[next] = party if current == code else first[current]
				queue.append(next)
	return -1

static func hint(code: int, level: int) -> String:
	if level == 1:
		return "Beth waits beside the lantern. Someone must carry it back before another party can cross."
	if level == 2:
		return "A pair uses the slower traveler's oil. Let the two slowest cross together, and use the quick travelers to return the lantern."
	var party := next_party(code)
	if party < 0:
		return "This arrangement cannot finish within the remaining oil. Reset the wooden model; the real keepsakes are untouched."
	var names: Array[String] = []
	for person in range(4):
		if party & (1 << person):
			names.append(NAMES[person])
	return "Select %s, then use the model's crossing lever." % " and ".join(names) if party > 0 else "Everyone and the lantern have reached the far bank. The well stair is ready."
