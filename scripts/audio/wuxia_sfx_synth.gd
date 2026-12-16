class_name PRWuxiaSfxSynth
extends RefCounted
## Bộ tổng hợp 28+ SFX Võ Hiệp Sáng Sắc — Tươi Tắn (0 file ngoài, thuần GDScript WAV).
## Gu âm thanh: tinh tinh đồng xu, leng keng sắt thép va chạm, xoẹt cắt gió sắc gọn,
## chuông ngũ cung đàn tranh trong trẻo, kính pha lê vỡ lanh canh — KHÔNG bụp/bộp/cụp trầm đục.

const SAMPLE_RATE := 22050


static func build_all() -> Dictionary:
	var s: Dictionary = {}

	# --- UI & Cơ bản (nâng cấp sáng trong, tươi tắn) ---
	s["ui_hover"] = _coin_ting(1318.5, 1760.0, 0.055, 0.16)
	s["ui_click"] = _coin_ting(1046.5, 1568.0, 0.075, 0.24)
	s["card_select"] = _coin_ting(1174.7, 1760.0, 0.085, 0.25)
	s["card_flip"] = _bright_whoosh(0.11, 1800.0, 4200.0, 0.24)
	s["coin"] = _coin_ting(1568.0, 2349.3, 0.19, 0.34)
	s["slash"] = _crisp_slash(0.15, 4200.0, 1400.0, 2100.0, 0.38)
	s["hit"] = _steel_clang(1280.0, 0.14, 0.36, [1.0, 1.48, 2.65, 3.92])
	s["crit"] = _steel_clang(1760.0, 0.24, 0.44, [1.0, 1.50, 2.76, 4.18, 5.45])
	s["shield"] = _bright_bell(784.0, 0.26, 0.32)
	s["heal"] = _pentatonic_arpeggio([1046.5, 1174.7, 1318.5, 1568.0, 2093.0], 0.045, 0.38, 0.28)
	s["hoa"] = _bright_whoosh(0.24, 1400.0, 3600.0, 0.30)
	s["bang"] = _crystal_shatter(0.24, 0.34)
	s["loi"] = _electric_crackle(0.20, 0.38)
	s["tam_hop"] = _pentatonic_arpeggio([880.0, 1174.7, 1318.5, 1760.0, 2349.3], 0.05, 0.45, 0.36)
	s["reward"] = _pentatonic_arpeggio([1046.5, 1318.5, 1568.0, 2093.0], 0.06, 0.42, 0.34)

	# --- 1. Tụ Lực & Di Chuyển ---
	s["charge_qi"] = _bright_whoosh(0.24, 900.0, 3400.0, 0.26)
	s["charge_thunder"] = _electric_crackle(0.18, 0.30)
	s["dash_whoosh"] = _bright_whoosh(0.13, 2800.0, 1200.0, 0.28)
	s["afterimage_pop"] = _coin_ting(1680.0, 2240.0, 0.09, 0.22)

	# --- 2. Kiếm & Trảm Khí (xoẹt sắc + leng keng thép) ---
	s["sword_slash"] = _crisp_slash(0.15, 4800.0, 1600.0, 2350.0, 0.40)
	s["ink_brush"] = _bright_whoosh(0.17, 3600.0, 1400.0, 0.32)
	s["space_rift"] = _steel_clang(1920.0, 0.24, 0.42, [1.0, 1.38, 2.52, 3.85, 5.10])
	s["greatsword_slam"] = _steel_clang(980.0, 0.30, 0.44, [1.0, 1.50, 2.75, 4.12, 5.60])
	s["grid_cut"] = _crisp_slash(0.10, 5600.0, 2400.0, 2800.0, 0.36)

	# --- 3. Quyền, Sét & Chưởng (sắc gọn, sét giòn, chuông sáng — không bụp đục) ---
	s["fist_boom"] = _crisp_slash(0.14, 2400.0, 900.0, 1180.0, 0.38)
	s["thunder_clap"] = _electric_crackle(0.24, 0.42)
	s["sky_pillar_beam"] = _bright_bell(1046.5, 0.32, 0.38)
	s["temple_bell"] = _bright_bell(659.25, 0.42, 0.38)
	s["palm_thud"] = _crisp_slash(0.11, 2900.0, 1100.0, 1480.0, 0.34)
	s["twin_clap"] = _steel_clang(1520.0, 0.20, 0.42, [1.0, 1.62, 2.88, 4.30])

	# --- 4. Ám Khí & Xoay Cắt (vút nhọn + tinh tách + leng keng xích) ---
	s["kunai_throw"] = _crisp_slash(0.09, 5400.0, 2600.0, 3100.0, 0.32)
	s["zigzag_snap"] = _coin_ting(2200.0, 3100.0, 0.08, 0.30)
	s["orbit_lock"] = _coin_ting(1480.0, 1975.5, 0.11, 0.28)
	s["fan_saw_spin"] = _steel_clang(2450.0, 0.16, 0.32, [1.0, 1.32, 2.15, 3.40])
	s["chain_rattle"] = _crystal_shatter(0.20, 0.32)

	# --- 5. Trận Pháp, Phù & Rồng (chiêng sáng, phù bay, rồng ngân) ---
	s["rune_gong"] = _bright_bell(880.0, 0.36, 0.36)
	s["talisman_flutter"] = _bright_whoosh(0.14, 2600.0, 4800.0, 0.26)
	s["talisman_twist"] = _pentatonic_arpeggio([1318.5, 1568.0, 1975.5, 2637.0], 0.035, 0.26, 0.28)
	s["dragon_roar"] = _bright_whoosh(0.32, 1100.0, 3200.0, 0.36)
	s["earth_shatter"] = _crystal_shatter(0.24, 0.38)

	# --- 6. Thủ, Hồi & Lãnh Địa ---
	s["shield_hum"] = _bright_bell(784.0, 0.28, 0.32)
	s["shield_crack"] = _crystal_shatter(0.18, 0.34)
	s["heal_chime"] = _pentatonic_arpeggio([1046.5, 1174.7, 1318.5, 1568.0, 2093.0], 0.045, 0.38, 0.30)
	s["domain_shift"] = _pentatonic_arpeggio([659.25, 880.0, 1318.5, 1760.0], 0.055, 0.42, 0.32)

	# --- 7. Hậu Kỳ & Kết Liễu ---
	s["hitstop_bass"] = _steel_clang(1174.7, 0.16, 0.36, [1.0, 1.50, 2.40])
	s["glass_shatter"] = _crystal_shatter(0.28, 0.42)
	s["time_stop"] = _coin_ting(2637.0, 1318.5, 0.26, 0.32)
	s["taiko_drum"] = _bright_bell(587.3, 0.24, 0.36)
	s["boss_hit"] = _steel_clang(1420.0, 0.14, 0.38, [1.0, 1.45, 2.70, 4.05])

	return s


static func _wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in range(samples.size()):
		var v := int(clampf(samples[i], -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, v)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = data
	return stream


## Xoẹt cắt gió cao tần sắc gọn + ngân thép mỏng (đã lọc sạch tần số thấp gây đục).
static func _crisp_slash(duration: float, f_start: float, f_end: float, metal_freq: float, amp: float) -> AudioStreamWAV:
	var count := int(duration * SAMPLE_RATE)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(f_start) + int(metal_freq)
	var lp := 0.0
	var phase := 0.0
	for i in range(count):
		var t := float(i) / float(SAMPLE_RATE)
		var prog := t / maxf(0.001, duration)
		var env := minf(1.0, t / 0.004) * exp(-5.2 * prog)
		var raw := rng.randf_range(-1.0, 1.0)
		lp = lerpf(lp, raw, 0.22)
		var hp := raw - lp  # High-pass sắc gọn, không ù trầm
		var f := lerpf(f_start, f_end, prog)
		phase += TAU * f / float(SAMPLE_RATE)
		var whistle := sin(phase) * 0.28 + sin(TAU * metal_freq * t) * 0.16 * exp(-7.0 * prog)
		var metallic := sin(TAU * metal_freq * 2.76 * t) * 0.10 * exp(-9.0 * prog)
		samples[i] = (hp * 0.58 + whistle + metallic) * env * amp
	return _wav(samples)


## Leng keng sắt thép va chạm (tổng hợp bội âm phi điều hòa kim loại sáng).
static func _steel_clang(base_freq: float, duration: float, amp: float, partials: Array) -> AudioStreamWAV:
	var count := int(duration * SAMPLE_RATE)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(base_freq * 10.0)
	var lp := 0.0
	for i in range(count):
		var t := float(i) / float(SAMPLE_RATE)
		var prog := t / maxf(0.001, duration)
		var attack := minf(1.0, t / 0.002)
		var val := 0.0
		for pi in range(partials.size()):
			var ratio := float(partials[pi])
			var decay := exp(-(4.2 + float(pi) * 2.2) * prog)
			val += sin(TAU * base_freq * ratio * t) * (0.42 / (1.0 + float(pi) * 0.55)) * decay
		# Tia va chạm kim loại cực ngắn ở 15ms đầu
		var raw := rng.randf_range(-1.0, 1.0)
		lp = lerpf(lp, raw, 0.18)
		var transient := (raw - lp) * exp(-28.0 * prog) * 0.35
		samples[i] = (val + transient) * attack * amp
	return _wav(samples)


## Tinh-tinh đồng xu / điểm sáng 2 nốt trong trẻo.
static func _coin_ting(f1: float, f2: float, duration: float, amp: float) -> AudioStreamWAV:
	var count := int(duration * SAMPLE_RATE)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var split := duration * 0.32
	for i in range(count):
		var t := float(i) / float(SAMPLE_RATE)
		var env := minf(1.0, t / 0.002) * exp(-4.8 * t / maxf(0.001, duration))
		var f := f1 if t < split else f2
		var v := sin(TAU * f * t) * 0.72 + sin(TAU * f * 2.0 * t) * 0.22 + sin(TAU * f * 3.0 * t) * 0.08
		samples[i] = v * env * amp
	return _wav(samples)


## Chuỗi ngũ cung đàn tranh / chuông gió sáng trong.
static func _pentatonic_arpeggio(freqs: Array, step_sec: float, duration: float, amp: float) -> AudioStreamWAV:
	var count := int(duration * SAMPLE_RATE)
	var samples := PackedFloat32Array()
	samples.resize(count)
	for i in range(count):
		var t := float(i) / float(SAMPLE_RATE)
		var v := 0.0
		for k in range(freqs.size()):
			var dt := t - float(k) * step_sec
			if dt >= 0.0:
				var f := float(freqs[k])
				var env := minf(1.0, dt / 0.003) * exp(-6.2 * dt / maxf(0.05, duration - float(k) * step_sec))
				v += (sin(TAU * f * dt) * 0.7 + sin(TAU * f * 2.0 * dt) * 0.22) * env
		samples[i] = (v / maxf(1.0, sqrt(float(freqs.size())))) * amp
	return _wav(samples)


## Kính pha lê vỡ lanh canh / xích sắt leng keng (nhiều mảnh cao tần trong trẻo).
static func _crystal_shatter(duration: float, amp: float) -> AudioStreamWAV:
	var count := int(duration * SAMPLE_RATE)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9001
	var shards: Array = []
	for k in range(12):
		shards.append({
			"delay": rng.randf_range(0.0, duration * 0.42),
			"freq": rng.randf_range(2200.0, 6200.0),
		})
	var lp := 0.0
	for i in range(count):
		var t := float(i) / float(SAMPLE_RATE)
		var v := 0.0
		for sh in shards:
			var dt := t - float(sh["delay"])
			if dt >= 0.0 and dt < 0.08:
				var env := exp(-42.0 * dt)
				v += sin(TAU * float(sh["freq"]) * dt) * env * 0.22
		var raw := rng.randf_range(-1.0, 1.0)
		lp = lerpf(lp, raw, 0.15)
		var sparkle := (raw - lp) * exp(-10.0 * t / maxf(0.01, duration)) * 0.28
		samples[i] = (v + sparkle) * amp
	return _wav(samples)


## Sét nổ giòn tanh tách cao tần (không ù bass).
static func _electric_crackle(duration: float, amp: float) -> AudioStreamWAV:
	var count := int(duration * SAMPLE_RATE)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var rng := RandomNumberGenerator.new()
	rng.seed = 31337
	var lp := 0.0
	for i in range(count):
		var t := float(i) / float(SAMPLE_RATE)
		var prog := t / maxf(0.001, duration)
		var raw := rng.randf_range(-1.0, 1.0)
		lp = lerpf(lp, raw, 0.20)
		var hp := raw - lp
		var gate := 1.0 if sin(TAU * 42.0 * t) > -0.25 else 0.18
		var zap := sin(TAU * lerpf(3800.0, 1200.0, prog) * t) * 0.25
		var env := exp(-5.5 * prog)
		samples[i] = (hp * 0.65 * gate + zap) * env * amp
	return _wav(samples)


## Gió lướt / tụ khí sáng thoáng (high-mid sweep).
static func _bright_whoosh(duration: float, f_start: float, f_end: float, amp: float) -> AudioStreamWAV:
	var count := int(duration * SAMPLE_RATE)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234
	var lp := 0.0
	var phase := 0.0
	for i in range(count):
		var t := float(i) / float(SAMPLE_RATE)
		var prog := t / maxf(0.001, duration)
		var env := sin(prog * PI) * (1.0 - prog * 0.35)
		var raw := rng.randf_range(-1.0, 1.0)
		lp = lerpf(lp, raw, 0.25)
		var hp := raw - lp
		phase += TAU * lerpf(f_start, f_end, prog) / float(SAMPLE_RATE)
		samples[i] = (hp * 0.45 + sin(phase) * 0.32) * env * amp
	return _wav(samples)


## Chuông đồng / chiêng võ hiệp sáng ngân trong trẻo.
static func _bright_bell(base_freq: float, duration: float, amp: float) -> AudioStreamWAV:
	var count := int(duration * SAMPLE_RATE)
	var samples := PackedFloat32Array()
	samples.resize(count)
	for i in range(count):
		var t := float(i) / float(SAMPLE_RATE)
		var prog := t / maxf(0.001, duration)
		var attack := minf(1.0, t / 0.003)
		var v := sin(TAU * base_freq * t) * 0.55 * exp(-3.2 * prog)
		v += sin(TAU * base_freq * 2.0 * t) * 0.28 * exp(-5.0 * prog)
		v += sin(TAU * base_freq * 3.01 * t) * 0.14 * exp(-7.2 * prog)
		v += sin(TAU * base_freq * 4.52 * t) * 0.08 * exp(-10.0 * prog)
		samples[i] = v * attack * amp
	return _wav(samples)
