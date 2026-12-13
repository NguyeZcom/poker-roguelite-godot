class_name PRAudioManager
extends Node
## Autoload "AudioMan" — native AudioServer first (stable, no licensing).
## Buses: Master <- Music, SFX, UI, Ambience, Voice.
## All placeholder sounds are ORIGINAL procedural tones generated in code
## (no copyrighted music, no binary audio files to push). Replace streams
## in assets/audio/ later; keep play_sfx(name) / set_music_intensity(x).
## Loudness target for real assets: integrated about -24 LUFS on PC,
## true peak <= -1 dBTP. Sliders map 0..1 -> dB by squaring (perceptual).

const BUS_NAMES: Array[String] = ["Music", "SFX", "UI", "Ambience", "Voice"]
const SFX_POOL_SIZE := 16
const SAMPLE_RATE := 22050

var _players: Array[AudioStreamPlayer] = []
var _cursor := 0
var _streams: Dictionary = {}
var _music_base: AudioStreamPlayer
var _music_combat: AudioStreamPlayer
var _ambience: AudioStreamPlayer
var _music_slider := 0.0
var _duck_tween: Tween
var music_intensity := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	ensure_buses()
	_build_streams()
	for i in range(SFX_POOL_SIZE):
		var player := AudioStreamPlayer.new()
		player.bus = "SFX"
		add_child(player)
		_players.append(player)
	_music_base = _make_player("Music")
	_music_combat = _make_player("Music")
	_ambience = _make_player("Ambience")
	_music_base.stream = _streams["music_base"]
	_music_combat.stream = _streams["music_combat"]
	_ambience.stream = _streams["ambience"]
	_music_base.volume_db = -16.0
	_music_combat.volume_db = -60.0
	_ambience.volume_db = -26.0
	# Mặc định tắt nhạc nền & ambience cho tới khi Ngài tự thêm nhạc thật (chốt 2026-12-13).
	set_bus_slider("Music", 0.0)
	set_bus_slider("Ambience", 0.0)
	_music_base.play()
	_music_combat.play()
	_ambience.play()


func _make_player(bus_name: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = bus_name
	add_child(player)
	return player


static func ensure_buses() -> void:
	for bus_name in BUS_NAMES:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			var idx := AudioServer.get_bus_count() - 1
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, "Master")


static func slider_to_db(slider01: float) -> float:
	var gain := clampf(slider01, 0.0, 1.0)
	if gain <= 0.001:
		return -80.0
	return linear_to_db(gain * gain)


func set_bus_slider(bus_name: String, slider01: float) -> void:
	ensure_buses()
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	if bus_name == "Music":
		_music_slider = clampf(slider01, 0.0, 1.0)
	AudioServer.set_bus_mute(idx, slider01 <= 0.001)
	AudioServer.set_bus_volume_db(idx, slider_to_db(slider01))


func play_sfx(sfx_name: String, bus_name: String = "SFX",
		volume_db: float = -8.0) -> void:
	if _players.is_empty() or not _streams.has(sfx_name):
		return
	var player := _players[_cursor]
	_cursor = (_cursor + 1) % _players.size()
	player.stream = _streams[sfx_name]
	player.bus = bus_name
	player.volume_db = volume_db + randf_range(-1.5, 1.5)
	player.pitch_scale = randf_range(0.94, 1.06)
	player.play()


func play_ui(sfx_name: String = "ui_click") -> void:
	play_sfx(sfx_name, "UI", -14.0)


## Duck music under a big impact / voice line, then recover.
func duck_music(amount_db: float = 6.0, hold_seconds: float = 0.35) -> void:
	ensure_buses()
	var idx := AudioServer.get_bus_index("Music")
	if idx == -1:
		return
	if _duck_tween and _duck_tween.is_valid():
		_duck_tween.kill()
	var base_db := slider_to_db(_music_slider)
	_duck_tween = create_tween()
	_duck_tween.tween_method(func(v: float) -> void:
		AudioServer.set_bus_volume_db(idx, v),
		AudioServer.get_bus_volume_db(idx), base_db - amount_db, 0.08)
	_duck_tween.tween_interval(hold_seconds)
	_duck_tween.tween_method(func(v: float) -> void:
		AudioServer.set_bus_volume_db(idx, v),
		base_db - amount_db, base_db, 0.45)


## Vertical adaptive music: combat stem fades in with intensity 0..1.
## Horizontal re-sequencing (swap segment on bar line) hooks here later.
func set_music_intensity(intensity: float, fade_seconds: float = 1.2) -> void:
	music_intensity = clampf(intensity, 0.0, 1.0)
	if _music_combat == null:
		return
	var target_db := lerpf(-60.0, -15.0, music_intensity)
	var tween := create_tween()
	tween.tween_property(_music_combat, "volume_db", target_db, fade_seconds)


# ---------------------------------------------------------- procedural audio
# Original placeholder tones only. Documented so collaborator can replace
# every stream with licensed/original assets without touching call sites.

func _build_streams() -> void:
	_streams["ui_hover"] = _tone(880.0, 0.05, 0.18, "sine")
	_streams["ui_click"] = _tone(620.0, 0.08, 0.30, "triangle")
	_streams["card_select"] = _tone(740.0, 0.07, 0.28, "triangle")
	_streams["card_flip"] = _noise_burst(0.12, 0.22)
	_streams["slash"] = _noise_burst(0.18, 0.42)
	_streams["hit"] = _tone(150.0, 0.16, 0.55, "sine")
	_streams["crit"] = _tone(1180.0, 0.22, 0.45, "saw_soft")
	_streams["shield"] = _tone(520.0, 0.20, 0.35, "sine")
	_streams["coin"] = _tone(1320.0, 0.14, 0.32, "sine")
	_streams["heal"] = _tone(660.0, 0.35, 0.30, "sine")
	_streams["hoa"] = _noise_burst(0.30, 0.36)
	_streams["bang"] = _tone(1560.0, 0.25, 0.28, "sine")
	_streams["loi"] = _noise_burst(0.22, 0.45)
	_streams["tam_hop"] = _tone(990.0, 0.45, 0.42, "triangle")
	_streams["reward"] = _tone(880.0, 0.40, 0.36, "triangle")
	_streams["music_base"] = _music_loop(false)
	_streams["music_combat"] = _music_loop(true)
	_streams["ambience"] = _ambience_loop()


func _wav(samples: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in range(samples.size()):
		var value := int(clampf(samples[i], -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, value)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = data
	if loop:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = samples.size()
	return stream


func _tone(freq: float, duration: float, amplitude: float,
		kind: String) -> AudioStreamWAV:
	var count := int(duration * SAMPLE_RATE)
	var samples := PackedFloat32Array()
	samples.resize(count)
	for i in range(count):
		var t := float(i) / SAMPLE_RATE
		var envelope := exp(-3.5 * t / duration)
		var phase := TAU * freq * t
		var value := sin(phase)
		if kind == "triangle":
			value = 2.0 * absf(2.0 * fposmod(freq * t, 1.0) - 1.0) - 1.0
		elif kind == "saw_soft":
			value = sin(phase) * 0.7 + sin(phase * 2.0) * 0.3
		samples[i] = value * amplitude * envelope
	return _wav(samples)


func _noise_burst(duration: float, amplitude: float) -> AudioStreamWAV:
	var count := int(duration * SAMPLE_RATE)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var rng := RandomNumberGenerator.new()
	rng.seed = 777
	var smoothed := 0.0
	for i in range(count):
		var t := float(i) / SAMPLE_RATE
		smoothed = lerpf(smoothed, rng.randf_range(-1.0, 1.0), 0.35)
		samples[i] = smoothed * amplitude * exp(-4.0 * t / duration)
	return _wav(samples)


func _music_loop(combat: bool) -> AudioStreamWAV:
	# 8-second original chord pad: A minor - F - C - G, 2 s each.
	var chords := [[220.0, 261.63, 329.63], [174.61, 220.0, 261.63],
		[261.63, 329.63, 392.0], [196.0, 246.94, 293.66]]
	var duration := 8.0
	var count := int(duration * SAMPLE_RATE)
	var samples := PackedFloat32Array()
	samples.resize(count)
	for i in range(count):
		var t := float(i) / SAMPLE_RATE
		var chord: Array = chords[int(t / 2.0) % 4]
		var value := 0.0
		for freq in chord:
			value += sin(TAU * float(freq) * t) * 0.10
			value += sin(TAU * float(freq) * 2.0 * t) * 0.025
		if combat:
			var beat := fposmod(t, 0.5)
			if beat < 0.09:
				value += sin(TAU * 90.0 * beat) * 0.35 * exp(-18.0 * beat)
			var offbeat := fposmod(t + 0.25, 0.5)
			if offbeat < 0.04:
				value += sin(TAU * 5200.0 * offbeat) * 0.05 * exp(-40.0 * offbeat)
		# Crossfade ends for a clean loop.
		var fade := minf(1.0, minf(t, duration - t) / 0.25)
		samples[i] = value * fade
	return _wav(samples, true)


func _ambience_loop() -> AudioStreamWAV:
	var duration := 6.0
	var count := int(duration * SAMPLE_RATE)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	var smoothed := 0.0
	for i in range(count):
		var t := float(i) / SAMPLE_RATE
		smoothed = lerpf(smoothed, rng.randf_range(-1.0, 1.0), 0.015)
		var birds := sin(TAU * (2400.0 + 500.0 * sin(TAU * 0.35 * t)) * t) \
			* 0.012 * maxf(0.0, sin(TAU * 0.22 * t))
		var fade := minf(1.0, minf(t, duration - t) / 0.5)
		samples[i] = (smoothed * 0.16 + birds) * fade
	return _wav(samples, true)
