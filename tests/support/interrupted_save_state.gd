extends "res://src/core/run_state.gd"

var stop_after_phase := ""

func _store_temporary_save(text: String) -> bool:
	var result := super._store_temporary_save(text)
	if result:
		stop_at("temporary")
	return result

func _rotate_previous_save() -> bool:
	var result := super._rotate_previous_save()
	if result:
		stop_at("rotated")
	return result

func _promote_temporary_save() -> bool:
	var result := super._promote_temporary_save()
	if result:
		stop_at("promoted")
	return result

func stop_at(phase: String) -> void:
	if phase != stop_after_phase or OS.get_environment("TFW_TEST_ISOLATED") != "1":
		return
	var marker := FileAccess.open(OS.get_environment("TFW_SAVE_READY_PATH"), FileAccess.WRITE)
	marker.store_string(phase)
	marker.flush()
	marker.close()
	# The harness kills this exact process after the real filesystem step above.
	while true:
		OS.delay_msec(20)
