extends "res://src/core/run_state.gd"

var finished_quit_requests := 0

func _finish_quit() -> void:
	finished_quit_requests += 1
