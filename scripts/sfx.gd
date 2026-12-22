extends Node
## Autoload "Sfx". Every sound is synthesized at startup; there are no audio files
## except optional music you drop in assets/music/ (see THEME_SONG.md).
## Buses: Master > Music, SFX. Volumes come from Settings.

const RATE := 16000
const MUSIC_FILES := {
	"title": ["res://assets/music/theme.ogg", "res://assets/music/theme.mp3", "res://assets/music/theme.wav"],
	"game": ["res://assets/music/game.ogg", "res://assets/music/game.mp3", "res://assets/music/game.wav"],
}

var _streams := {}
var _players: Array[AudioStreamPlayer] = []
var _players_3d: Array[AudioStreamPlayer3D] = []
var _music: AudioStreamPlayer
var _synth_music := {}
var _music_key := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_make_buses()
	_make_effects()
	_make_guns()
	for i in 12:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_players.append(p)
	var holder := Node3D.new()
	add_child(holder)
	for i in 16:
		var p3 := AudioStreamPlayer3D.new()
		p3.bus = "SFX"
		p3.unit_size = 6.0
		p3.max_distance = 45.0
		holder.add_child(p3)
		_players_3d.append(p3)
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	add_child(_music)
	_synth_music["title"] = _make_theme_synth()
	_synth_music["game"] = _make_game_synth()


func play(sound: String, pitch_jitter := 0.1, volume_db := 0.0) -> void:
	if not _streams.has(sound):
		return
	for p in _players:
		if not p.playing:
			p.stream = _streams[sound]
			p.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
			p.volume_db = volume_db
			p.play()
			return


## A sound in the 3D world (zombie groans, footsteps, hits).
func play_at(sound: String, pos: Vector3, pitch := 1.0, volume_db := 0.0) -> void:
	if not _streams.has(sound):
		return
	for p in _players_3d:
		if not p.playing:
			p.stream = _streams[sound]
			p.global_position = pos
			p.pitch_scale = pitch * randf_range(0.92, 1.08)
			p.volume_db = volume_db
			p.play()
			return


## mode: "title", "game" or "off". Uses your song files if Settings says so and they exist.
func set_music(mode: String) -> void:
	var choice: String = Settings.value("music_track")
	if mode == "off" or choice == "off":
		_music.stop()
		_music_key = ""
		return
	var key := mode + ":" + choice
	if key == _music_key and _music.playing:
		return
	var stream: AudioStream = null
	if choice == "theme":
		for path in MUSIC_FILES[mode]:
			if ResourceLoader.exists(path):
				stream = load(path)
				break
	if stream == null:
		stream = _synth_music[mode]
	if "loop" in stream:
		stream.set("loop", true)
	_music.stream = stream
	_music.play()
	_music_key = key


var _voice: AudioStreamPlayer
var _voice_ready_at := 0.0


## Speaks a line. A recording at assets/voice/<key>.ogg (or .wav/.mp3) wins; otherwise
## Windows text-to-speech, deep and slow for Dr. Heron, high and fast for Gary.
## Gary's barks are rate-limited so he doesn't talk over himself.
func say(text: String, who := "gary", key := "", force := false) -> void:
	if not Settings.value("voice"):
		return
	var now := Time.get_ticks_msec() / 1000.0
	if not force and now < _voice_ready_at:
		return
	_voice_ready_at = now + Tuning.VOICE_COOLDOWN
	if key != "":
		for ext in ["ogg", "wav", "mp3"]:
			var path := "res://assets/voice/%s.%s" % [key, ext]
			if ResourceLoader.exists(path):
				if _voice == null:
					_voice = AudioStreamPlayer.new()
					_voice.bus = "SFX"
					add_child(_voice)
				_voice.stream = load(path)
				_voice.volume_db = linear_to_db(maxf(float(Settings.value("voice_volume")), 0.0001))
				_voice.play()
				return
	if not DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		return
	var voices := DisplayServer.tts_get_voices_for_language("en")
	if voices.is_empty():
		return
	var vol := int(clampf(float(Settings.value("voice_volume")) * float(Settings.value("master")), 0.0, 1.0) * 100.0)
	DisplayServer.tts_stop()
	if who == "heron":
		DisplayServer.tts_speak(text, voices[0], vol, 0.6, 0.8)
	else:
		DisplayServer.tts_speak(text, voices[mini(1, voices.size() - 1)], vol, 1.6, 1.2)


func stop_voice() -> void:
	if DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		DisplayServer.tts_stop()
	if _voice:
		_voice.stop()


func has_theme_file() -> bool:
	for path in MUSIC_FILES["title"]:
		if ResourceLoader.exists(path):
			return true
	return false


# ---------------------------------------------------------------- building sounds

func _make_buses() -> void:
	for bus in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus) == -1:
			AudioServer.add_bus()
			var idx := AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, bus)
			AudioServer.set_bus_send(idx, "Master")


func _make_effects() -> void:
	_add("chew", 0.14, func(t: float, _d: float) -> float:
		return randf_range(-1, 1) * exp(-t * 35.0) * 0.7 + _sq(70.0, t) * exp(-t * 25.0) * 0.3)
	_add("timber", 0.9, func(t: float, _d: float) -> float:
		return sin(TAU * (220.0 - t * 160.0) * t) * 0.4 * (1.0 - t / 0.9) + randf_range(-1, 1) * 0.15 * exp(-t * 3.0))
	_add("thunk", 0.3, func(t: float, _d: float) -> float:
		return sin(TAU * 80.0 * t) * exp(-t * 14.0) * 0.9)
	_add("slap", 0.2, func(t: float, _d: float) -> float:
		return randf_range(-1, 1) * exp(-t * 45.0) * 0.8 + sin(TAU * 130.0 * t) * exp(-t * 20.0) * 0.5)
	_add("splash", 0.6, func(t: float, d: float) -> float:
		return randf_range(-1, 1) * 0.5 * sin(PI * t / d))
	_add("click", 0.12, func(t: float, _d: float) -> float:
		return sin(TAU * 2200.0 * t) * (exp(-t * 300.0) + exp(-absf(t - 0.06) * 300.0)) * 0.7)
	_add("empty", 0.08, func(t: float, _d: float) -> float:
		return sin(TAU * 1500.0 * t) * exp(-t * 200.0) * 0.5)
	_add("crunch", 0.25, func(t: float, _d: float) -> float:
		return randf_range(-1, 1) * absf(sin(t * 90.0)) * exp(-t * 8.0) * 0.6)
	_add("slurp", 0.5, func(t: float, _d: float) -> float:
		return sin(TAU * (300.0 + t * 700.0) * t) * 0.3 + randf_range(-1, 1) * 0.15)
	_add("squeak", 0.25, func(t: float, _d: float) -> float:
		return sin(TAU * (1400.0 + 600.0 * sin(t * 40.0)) * t) * exp(-t * 10.0) * 0.4)
	_add("moose", 1.4, func(t: float, d: float) -> float:
		return _saw(55.0 + 15.0 * sin(t * 3.0), t) * 0.5 * sin(PI * t / d))
	_add("faint", 1.2, func(t: float, d: float) -> float:
		return sin(TAU * (900.0 - 600.0 * t / d) * t) * 0.4 * (1.0 - t / d))
	_add("steal", 0.3, func(t: float, _d: float) -> float:
		return _sq(600.0 + t * 1500.0, t) * 0.25 * exp(-t * 6.0))
	_add("beep", 0.35, func(t: float, _d: float) -> float:
		return sin(TAU * 440.0 * t) * 0.4 * (1.0 if t < 0.3 else 0.0))
	_add("buzz", 1.5, func(t: float, d: float) -> float:
		return _sq(120.0, t) * 0.08 * (1.0 if fmod(t, 0.4) < 0.37 else 0.0) * (1.0 - t / d))
	_add("reload", 0.35, func(t: float, _d: float) -> float:
		return randf_range(-1, 1) * (exp(-t * 80.0) + exp(-absf(t - 0.22) * 80.0)) * 0.6)
	_add("buy", 0.4, func(t: float, _d: float) -> float:
		return (sin(TAU * 1318.0 * t) * (1.0 if t < 0.1 else 0.0) + sin(TAU * 1760.0 * t) * (1.0 if t >= 0.1 else 0.0)) * exp(-t * 6.0) * 0.4)
	_add("perk", 1.2, func(t: float, _d: float) -> float:
		var notes := [523.0, 659.0, 784.0, 1046.0, 784.0, 1046.0]
		var f: float = notes[mini(int(t / 0.2), notes.size() - 1)]
		return (_sq(f, t) * 0.15 + sin(TAU * f * t) * 0.25) * (1.0 - t / 1.2))
	_add("round_start", 2.5, func(t: float, d: float) -> float:
		return (_saw(73.4, t) + _saw(110.0, t) * 0.6 + sin(TAU * 36.7 * t)) * 0.25 * sin(PI * t / d))
	_add("round_end", 2.0, func(t: float, d: float) -> float:
		return (_saw(110.0 - t * 30.0, t) + _saw(82.4, t) * 0.6) * 0.3 * sin(PI * t / d))
	_add("powerup", 0.6, func(t: float, _d: float) -> float:
		return sin(TAU * (600.0 + t * 1200.0) * t) * 0.35 * (1.0 - t / 0.6))
	_add("powerup_spawn", 0.4, func(t: float, _d: float) -> float:
		return sin(TAU * 880.0 * t) * sin(TAU * 6.0 * t) * 0.3 * (1.0 - t / 0.4))
	_add("door", 0.8, func(t: float, _d: float) -> float:
		return sin(TAU * (90.0 + 40.0 * sin(t * 9.0)) * t) * 0.4 * exp(-t * 2.0) + randf_range(-1, 1) * 0.1 * exp(-t * 4.0))
	_add("hurt", 0.3, func(t: float, _d: float) -> float:
		return _sq(220.0 - t * 300.0, t) * 0.3 * exp(-t * 6.0))
	_add("box", 3.0, func(t: float, _d: float) -> float:
		var tune := [1046.0, 1318.0, 1568.0, 1318.0, 1175.0, 1568.0, 1046.0, 1760.0]
		var i := int(t / 0.18) % tune.size()
		return sin(TAU * tune[i] * t) * 0.25 * exp(-fmod(t, 0.18) * 12.0))
	_add("groan", 1.1, func(t: float, d: float) -> float:
		var f := 85.0 + 20.0 * sin(t * 5.0)
		return (_saw(f, t) * 0.5 + sin(TAU * f * 3.1 * t) * 0.3) * sin(PI * t / d) * 0.45)
	_add("groan_high", 0.8, func(t: float, d: float) -> float:
		var f := 160.0 + 60.0 * sin(t * 9.0)
		return (_saw(f, t) * 0.4 + randf_range(-1, 1) * 0.15) * sin(PI * t / d) * 0.4)
	_add("dirt", 1.2, func(t: float, d: float) -> float:
		return randf_range(-1, 1) * 0.35 * absf(sin(t * 18.0)) * (1.0 - t / d))
	_add("goo", 0.18, func(t: float, _d: float) -> float:
		return sin(TAU * (300.0 - t * 900.0) * t) * exp(-t * 18.0) * 0.5 + randf_range(-1, 1) * 0.2 * exp(-t * 30.0))
	_add("headshot", 0.25, func(t: float, _d: float) -> float:
		return randf_range(-1, 1) * exp(-t * 25.0) * 0.6 + sin(TAU * 900.0 * t) * exp(-t * 20.0) * 0.3)
	_add("ricochet", 0.2, func(t: float, _d: float) -> float:
		return sin(TAU * (2500.0 - t * 6000.0) * t) * exp(-t * 15.0) * 0.15 + randf_range(-1, 1) * exp(-t * 60.0) * 0.3)
	_add("grinder", 1.0, func(t: float, _d: float) -> float:
		return (_saw(60.0, t) * 0.4 + randf_range(-1, 1) * 0.3) * (0.7 + 0.3 * sin(t * 30.0)))
	_add("eel", 0.5, func(t: float, _d: float) -> float:
		return (_sq(70.0 + randf() * 400.0, t) * 0.3) * exp(-t * 5.0))
	_add("menu", 0.06, func(t: float, _d: float) -> float:
		return sin(TAU * 1200.0 * t) * exp(-t * 60.0) * 0.3)
	_add("step", 0.08, func(t: float, _d: float) -> float:
		return randf_range(-1, 1) * exp(-t * 70.0) * 0.25)


## One gunshot per weapon: [body freq, noise, decay, thump].
func _make_guns() -> void:
	var guns := {
		"lancet": [180.0, 0.7, 30.0, 0.4], "sugar_glider": [260.0, 0.6, 45.0, 0.2],
		"insulinator": [90.0, 0.9, 10.0, 0.8], "a1c_47": [150.0, 0.8, 28.0, 0.5],
		"type2_tommy": [120.0, 0.7, 32.0, 0.5], "chomp_machine": [70.0, 0.8, 35.0, 0.7],
	}
	for id in guns:
		var g: Array = guns[id]
		_add("gun_" + id, 0.35, func(t: float, _d: float) -> float:
			return (randf_range(-1, 1) * g[1] + sin(TAU * g[0] * t) * 0.5) * exp(-t * g[2]) \
				+ sin(TAU * 45.0 * t) * exp(-t * 12.0) * g[3])
	_add("gun_dam_buster", 1.2, func(t: float, _d: float) -> float:
		return randf_range(-1, 1) * exp(-t * 3.5) * 0.8 + sin(TAU * 45.0 * t) * exp(-t * 4.0) * 0.7)
	_add("gun_pancreas_ray", 0.35, func(t: float, _d: float) -> float:
		return _sq(1200.0 - t * 2400.0, t) * exp(-t * 9.0) * 0.35 + sin(TAU * 300.0 * t) * exp(-t * 12.0) * 0.2)
	_add("gun_thunder_dam", 1.0, func(t: float, _d: float) -> float:
		return randf_range(-1, 1) * exp(-t * 3.0) * (0.6 + 0.4 * sin(t * 40.0)))
	_streams["boom"] = _streams["gun_dam_buster"]


func _add(sound: String, seconds: float, gen: Callable) -> void:
	_streams[sound] = _make(seconds, gen)


static func _sq(freq: float, t: float) -> float:
	return 1.0 if fmod(t * freq, 1.0) < 0.5 else -1.0


static func _saw(freq: float, t: float) -> float:
	return fmod(t * freq, 1.0) * 2.0 - 1.0


static func _midi(n: int) -> float:
	return 440.0 * pow(2.0, (n - 69) / 12.0)


func _make(seconds: float, gen: Callable) -> AudioStreamWAV:
	var n := int(seconds * RATE)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var s := clampf(gen.call(float(i) / RATE, seconds), -1.0, 1.0)
		data.encode_s16(i * 2, int(s * 32000.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.stereo = false
	wav.data = data
	return wav


func _looped(wav: AudioStreamWAV, seconds: float) -> AudioStreamWAV:
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = int(seconds * RATE)
	return wav


## The Diabeavers theme as a bouncy-sad oom-pah loop. Same melody as the chorus in THEME_SONG.md.
func _make_theme_synth() -> AudioStreamWAV:
	var mel := [69, 72, 76, 74, 72, 69, 71, 72, 74, 72, 71, 67, 69, 0, 69, 72,
		76, 77, 76, 74, 72, 74, 76, 72, 71, 69, 71, 68, 69, 0, 0, 0]
	var bass := [45, 52, 45, 52, 41, 48, 41, 48, 43, 50, 43, 50, 40, 47, 40, 47]
	var step := 0.28
	var total := mel.size() * step
	return _looped(_make(total, func(t: float, _d: float) -> float:
		var i := int(t / step)
		var local := fmod(t, step)
		var out := 0.0
		if mel[i] > 0:
			var f := _midi(mel[i])
			out += (_sq(f, t) * 0.12 + sin(TAU * f * t) * 0.2) * exp(-local * 3.0)
		var b := _midi(bass[(i) % bass.size()])
		out += sin(TAU * b * t) * 0.3 * exp(-local * 6.0)
		if i % 2 == 1:
			out += randf_range(-1, 1) * 0.06 * exp(-local * 40.0)  # off-beat snare
		return out), total)


## Low, uneasy in-game loop.
func _make_game_synth() -> AudioStreamWAV:
	var notes := [57, 60, 64, 62, 60, 59, 57, 55, 53, 57, 60, 59, 57, 52, 57, 0]
	var bass := [45, 45, 41, 41, 43, 43, 40, 40]
	var step := 0.75
	var total := notes.size() * step
	return _looped(_make(total, func(t: float, _d: float) -> float:
		var i := int(t / step)
		var local := fmod(t, step)
		var env := minf(local * 20.0, 1.0) * exp(-local * 2.5)
		var out := 0.0
		if notes[i] > 0:
			var f := _midi(notes[i])
			out += (sin(TAU * f * t) + 0.3 * sin(TAU * f * 2.0 * t)) * env * 0.3
		out += sin(TAU * _midi(bass[(i / 2) % bass.size()]) * t) * 0.25
		out += sin(TAU * 40.0 * t) * 0.08 * (0.5 + 0.5 * sin(t * 1.3))  # low drone
		return out), total)
