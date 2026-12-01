extends RefCounted

const GOAL := 21
const MASKS := [19, 7, 14, 28, 25]

static func toggle(state: int, lantern: int) -> int:
	return (state ^ MASKS[clampi(lantern, 0, 4)]) & 31

static func next_switch(state: int) -> int:
	var queue: Array[int] = [state]
	var first := {state: -1}
	while not queue.is_empty():
		var current: int = queue.pop_front()
		if current == GOAL:
			return first[current]
		for lantern in range(5):
			var next := toggle(current, lantern)
			if not first.has(next):
				first[next] = lantern if current == state else first[current]
				queue.append(next)
	return -1

static func hint(state: int, level: int) -> String:
	if level == 1:
		return "Beth follows a brass rod from one shutter to the next. A turn moves more than one light."
	if level == 2:
		return "Each shutter changes its own lamp and both neighbors. The two ends are linked too. Match lit, dark, lit, dark, lit from west to east."
	var next := next_switch(state)
	return "Turn signal lantern %d from the west next. Then compare the changed lights with the plate." % (next + 1) if next >= 0 else "The signal matches the plate. The old inscription is ready."
