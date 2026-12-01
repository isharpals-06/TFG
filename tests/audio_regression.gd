extends "res://tests/garden_regression.gd"

func sample_at(bytes: PackedByteArray, frame: int) -> int:
	var value := int(bytes[frame * 2]) | (int(bytes[frame * 2 + 1]) << 8)
	return value - 65536 if value >= 32768 else value

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	var sound = root.get_node("Soundscape")
	var maximum_ambient_peak := 0
	for area in sound.AREA_CHORDS:
		var stream: AudioStreamWAV = sound._get_area_stream(area)
		var bytes := stream.data
		var frames := bytes.size() / 2
		var edge_step := 1
		var peak := 0
		for frame in range(frames):
			peak = maxi(peak, absi(sample_at(bytes, frame)))
		for frame in range(1,256):
			edge_step = maxi(edge_step, absi(sample_at(bytes, frame) - sample_at(bytes, frame - 1)))
			edge_step = maxi(edge_step, absi(sample_at(bytes, frames - frame) - sample_at(bytes, frames - frame - 1)))
		var seam := absi(sample_at(bytes, stream.loop_end - 1) - sample_at(bytes, stream.loop_begin))
		print("AUDIO_LOOP: ", area, " peak=", peak, " seam=", seam, " edge_step=", edge_step)
		check(peak > 0 and peak < 32767, "Area loop must be non-silent and unclipped: " + area)
		maximum_ambient_peak = maxi(maximum_ambient_peak, peak)
		check(seam <= edge_step * 1.25 + 2, "Loop seam must not introduce an abrupt step: " + area)
	var maximum_effect_peak := 0
	for effect_name in sound._effects:
		var effect: AudioStreamWAV = sound._effects[effect_name]
		var effect_bytes := effect.data
		var effect_peak := 0
		for frame in range(effect_bytes.size() / 2):
			effect_peak = maxi(effect_peak, absi(sample_at(effect_bytes, frame)))
		check(effect_peak > 0 and effect_peak < 32767, "Effect must be non-silent and unclipped: " + effect_name)
		maximum_effect_peak = maxi(maximum_effect_peak, effect_peak)
	var mix_bound := 2.0 * maximum_ambient_peak / 32767.0 * db_to_linear(sound.AMBIENCE_LEVEL_DB) + maximum_effect_peak / 32767.0 * db_to_linear(sound._effect_player.volume_db)
	print("AUDIO_MIX_PEAK_BOUND: ", mix_bound)
	check(mix_bound < 1.0, "Two ambience players plus one effect must retain digital headroom")
	state.settings["ambient_audio"] = true
	sound.leave_journey()
	sound.set_area("crossing")
	var reference_power := pow(db_to_linear(sound._ambience_players[sound._active_ambience_index].volume_db), 2)
	sound.set_area("ruins")
	sound._ambience_tween.custom_step(0.7)
	var middle_power := 0.0
	for player in sound._ambience_players:
		middle_power += pow(db_to_linear(player.volume_db), 2)
	print("AUDIO_CROSSFADE_POWER_RATIO: ", middle_power / reference_power)
	check(middle_power >= reference_power * 0.90 and middle_power <= reference_power * 1.10, "Crossfade must retain balanced gain power at its midpoint")
	state.settings["ambient_audio"] = false
	sound.set_ambience_enabled(false)
	sound.set_area("observatory")
	for player in sound._ambience_players:
		check(not player.playing, "Muted ambience must remain stopped through an area change")
	sound.play_event("pickup")
	check(sound._effect_player.playing, "Event sound must remain available independently of ambience")
	state.settings["ambient_audio"] = true
	sound.set_ambience_enabled(true)
	check(sound._ambience_players[sound._active_ambience_index].playing, "Enabling ambience must resume the current area")
	check(sound._ambience_players[sound._active_ambience_index].stream == sound._get_area_stream("observatory"), "Resume must use the most recently selected area")
	sound.set_area("archive")
	sound._ambience_tween.custom_step(0.3)
	sound.set_area("gallery")
	sound._ambience_tween.custom_step(1.5)
	var playing := 0
	for player in sound._ambience_players:
		playing += int(player.playing)
	check(playing == 1, "An interrupted crossfade must settle with one ambience player")
	check(sound._ambience_players[sound._active_ambience_index].stream == sound._get_area_stream("gallery"), "An interrupted crossfade must settle on the newest area")
	sound.set_area("bell_court")
	sound.leave_journey()
	for player in sound._ambience_players:
		check(not player.playing and player.stream == null, "Leaving journey must stop and detach ambience")
	check(not sound._effect_player.playing and sound._effect_player.stream == null, "Leaving journey must stop and detach effects")
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("AUDIO_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
