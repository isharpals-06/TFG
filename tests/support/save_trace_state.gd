extends "res://src/core/run_state.gd"

var committed_snapshots: Array[String] = []

func save_game() -> void:
	super.save_game()
	if FileAccess.file_exists(SAVE_PATH):
		committed_snapshots.append(FileAccess.get_file_as_string(SAVE_PATH))
