extends Node

const SAMPLE_RATE := 22050
const LOOP_SECONDS := 10.0
const AMBIENCE_LEVEL_DB := -22.0
const AREA_CHORDS := {
	"crossing": [110.0, 165.0, 220.0],
	"ruins": [82.4, 164.8, 246.9],
	"orchard": [98.0, 146.8, 196.0, 293.7],
	"waterworks": [73.42, 110.0, 146.8, 220.0],
	"cistern_vault": [65.41, 98.0, 146.8, 196.0],
	"reed_causeway": [73.42, 110.0, 146.8, 220.0],
	"empty_quarter": [87.31, 130.81, 174.61, 261.63],
	"reading_room": [98.0, 123.47, 196.0, 246.94],
	"archive": [73.42, 110.0, 220.0, 293.66],
	"map_chamber": [73.42, 98.0, 146.8, 220.0],
	"gallery": [65.41, 98.0, 146.8, 220.0],
	"bell_court": [82.4, 123.47, 185.0, 246.94],
	"highland_refuge": [87.31, 110.0, 164.8, 220.0],
	"quiet_garden": [130.81, 196.0, 261.63, 329.63],
	"high_steps": [110.0, 146.83, 220.0, 293.66],
	"observatory": [55.0, 110.0, 164.8, 261.6]
}

var _ambience_players: Array[AudioStreamPlayer] = []
var _active_ambience_index := 0
var _ambience_tween: Tween
var _effect_player: AudioStreamPlayer
var _effects: Dictionary = {}
var _area_streams: Dictionary = {}
var _area_name := ""

func _ready() -> void:
	for index in range(2):
		var ambience_player := AudioStreamPlayer.new()
		ambience_player.volume_db = -60.0
		_ambience_players.append(ambience_player)
		add_child(ambience_player)
	_effect_player = AudioStreamPlayer.new()
	_effect_player.volume_db = -10.0
	add_child(_effect_player)
	_effects["pickup"] = _make_tone([660.0, 880.0], 0.26, 0.10)
	_effects["wake"] = _make_tone([523.0, 659.0, 784.0], 0.72, 0.13)
	_effects["journal"] = _make_tone([440.0, 660.0], 0.30, 0.08)
	_effects["resonance"] = _make_tone([392.0, 523.0], 0.34, 0.10)
	_effects["complete"] = _make_tone([392.0, 494.0, 587.0, 784.0], 1.1, 0.12)
	_effects["soft_fade"] = _make_tone([246.0, 293.0], 0.42, 0.07)
	_effects["garden_water"] = _make_tone([523.25, 1569.75], 0.7, 0.11)
	_effects["garden_seed"] = _make_tone([659.25, 1977.75], 0.75, 0.10)
	_effects["garden_moon"] = _make_tone([783.99, 2351.97], 0.9, 0.09)
	_effects["bell_moon"] = _make_tone([246.94, 493.88, 739.9], 0.95, 0.19)
	_effects["bell_water"] = _make_tone([329.63, 659.26, 984.0], 0.82, 0.18)
	_effects["bell_seed"] = _make_tone([369.99, 739.98, 1114.0], 0.72, 0.17)
	_effects["hint"] = _make_tone([349.0, 523.0], 0.48, 0.065)

func leave_journey() -> void:
	if is_instance_valid(_ambience_tween):
		_ambience_tween.kill()
		_ambience_tween = null
	for player in _ambience_players:
		player.stop()
		player.stream = null
	_effect_player.stop()
	_effect_player.stream = null
	_area_name = ""

func play_event(event_name: String) -> void:
	if not _effects.has(event_name) or not is_instance_valid(_effect_player):
		return
	_effect_player.stream = _effects[event_name]
	_effect_player.play()

func set_ambience_enabled(enabled: bool) -> void:
	if _ambience_players.is_empty():
		return
	if not enabled:
		if is_instance_valid(_ambience_tween) and _ambience_tween.is_running():
			_ambience_tween.kill()
		for ambience_player in _ambience_players:
			ambience_player.stop()
		return
	var active_player := _ambience_players[_active_ambience_index]
	if active_player.stream == null:
		return
	active_player.volume_db = AMBIENCE_LEVEL_DB
	if not active_player.playing:
		active_player.play()

func set_area(area_name: String) -> void:
	if not AREA_CHORDS.has(area_name):
		area_name = "ruins"
	if area_name == _area_name:
		return
	var previous_area := _area_name
	_area_name = area_name
	if _ambience_players.is_empty():
		return
	var active_player := _ambience_players[_active_ambience_index]
	var next_index := 1 - _active_ambience_index
	var next_player := _ambience_players[next_index]
	if not RunState.settings.get("ambient_audio", true):
		active_player.stop()
		active_player.stream = _get_area_stream(_area_name)
		active_player.volume_db = AMBIENCE_LEVEL_DB
		return
	if previous_area.is_empty() or not active_player.playing or active_player.stream == null:
		active_player.stream = _get_area_stream(_area_name)
		active_player.volume_db = AMBIENCE_LEVEL_DB
		active_player.play()
		return
	if is_instance_valid(_ambience_tween) and _ambience_tween.is_running():
		_ambience_tween.kill()
	for ambience_player in _ambience_players:
		if ambience_player != active_player:
			ambience_player.stop()
	next_player.stream = _get_area_stream(_area_name)
	next_player.volume_db = -100.0
	next_player.play()
	_ambience_tween = create_tween()
	var from_gain := db_to_linear(active_player.volume_db)
	var to_gain := db_to_linear(AMBIENCE_LEVEL_DB)
	_ambience_tween.tween_method(_crossfade_gains.bind(active_player, next_player, from_gain, to_gain), 0.0, 1.0, 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_ambience_tween.tween_callback(func() -> void: active_player.stop())
	_active_ambience_index = next_index

func _crossfade_gains(weight: float, outgoing: AudioStreamPlayer, incoming: AudioStreamPlayer, from_gain: float, to_gain: float) -> void:
	# Equal-power gains avoid the deep midpoint dip from interpolating decibels.
	outgoing.volume_db = linear_to_db(maxf(0.00001, from_gain * cos(weight * PI * 0.5)))
	incoming.volume_db = linear_to_db(maxf(0.00001, to_gain * sin(weight * PI * 0.5)))

func _get_area_stream(area_name: String) -> AudioStreamWAV:
	if not _area_streams.has(area_name):
		_area_streams[area_name] = _make_ambience(AREA_CHORDS.get(area_name, AREA_CHORDS["ruins"]))
	return _area_streams[area_name]

func _make_tone(frequencies: Array[float], duration: float, amplitude: float) -> AudioStreamWAV:
	var frame_count := int(SAMPLE_RATE * duration)
	var samples := PackedByteArray()
	samples.resize(frame_count * 2)
	for index in range(frame_count):
		var time := float(index) / SAMPLE_RATE
		var envelope := pow(maxf(0.0, 1.0 - float(index) / frame_count), 2.2)
		var wave := 0.0
		for frequency in frequencies:
			wave += sin(TAU * frequency * time)
		wave /= maxf(1.0, float(frequencies.size()))
		var sample := int(roundf(clampf(wave * envelope * amplitude, -1.0, 1.0) * 32767.0))
		samples[index * 2] = sample & 255
		samples[index * 2 + 1] = (sample >> 8) & 255
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = samples
	return stream

func _make_ambience(frequencies: Array) -> AudioStreamWAV:
	var frame_count := int(SAMPLE_RATE * LOOP_SECONDS)
	var loop_frequencies: Array[float] = []
	for frequency in frequencies:
		# Whole cycles in the buffer keep the loop join continuous. The adjustment
		# is at most 0.05 Hz for this ten-second ambience, not the event/bell tones.
		loop_frequencies.append(roundf(float(frequency) * LOOP_SECONDS) / LOOP_SECONDS)
	var samples := PackedByteArray()
	samples.resize(frame_count * 2)
	for index in range(frame_count):
		var time := float(index) / SAMPLE_RATE
		var slow_breath := 0.84 + 0.16 * sin(TAU * 0.2 * time)
		var wave := 0.0
		for note_index in range(loop_frequencies.size()):
			var strength := 0.48 / float(note_index + 1)
			wave += sin(TAU * loop_frequencies[note_index] * time) * strength
		wave /= 1.0 + float(loop_frequencies.size()) * 0.18
		# A slow, quiet chord-tone motif gives each area a little musical shape.
		var motif_step := int(time / 2.5) % loop_frequencies.size()
		var motif_age := fposmod(time, 2.5)
		var motif_envelope := minf(motif_age * 1.8, 1.0) * exp(-motif_age * 2.0) * clampf((2.5 - motif_age) / 0.15, 0.0, 1.0)
		wave += sin(TAU * loop_frequencies[motif_step] * time) * motif_envelope * 0.08
		var air := sin(TAU * 0.3 * time) * sin(TAU * 2.7 * time) * 0.045
		wave = (wave + air) * slow_breath * 0.075
		var sample := int(roundf(clampf(wave, -1.0, 1.0) * 32767.0))
		samples[index * 2] = sample & 255
		samples[index * 2 + 1] = (sample >> 8) & 255
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = frame_count
	stream.data = samples
	return stream
