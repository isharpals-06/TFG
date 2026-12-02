extends "res://src/core/run_state.gd"

var committed_snapshots: Array[String] = []

func _write_save_game() -> void:
	super._write_save_game()
	if last_save_error.is_empty() and FileAccess.file_exists(SAVE_PATH):
		committed_snapshots.append(FileAccess.get_file_as_string(SAVE_PATH))
