class_name PRWuxiaVfxLayer
extends Node2D
## Lớp VFX 15 chiêu võ hiệp chuẩn 1:1 từ Mèo Kiếm Sĩ Rừng Trúc Chibi VFX Workbench
## (port đầy đủ updateActiveSkill dòng 2030-2451 & renderComposite dòng 2562-2949 — không cắt gọt chi tiết).
## Điều khiển trực tiếp Hero (charge/leap/strike/afterimage/handTear/handLightning),
## Boss (flinch/flash/scars), Rừng Trúc (push_bamboo_blast/domain_shift),
## và Screen-Space Compositor thật (SplitScreen / BlackHoleWarp / PolygonShatter / FlyingChunks / SpiralRip / ImpactFrame / Letterbox).

signal skill_finished
signal boss_hit(is_finisher: bool, power: float, hit_pos: Vector2)

const TIER_MAP := {
	"don_kich": 0,
	"song_kich": 1,
	"song_kich_hop": 2,
	"tu_lien_thuc": 2,
	"tam_hoa_tu_dinh": 2,
	"ngu_lien_thuc": 3,
	"tam_hoa_song_dinh": 3,
	"tu_hoa_hop_tu": 3,
	"tu_tuong_binh_nguyen": 3,
	"tam_kich_lien_hop": 3,
	"ngu_hoa_bach_hop": 4,
	"ngu_khi_trieu_nguyen": 4,
	"hon_nguyen_diet_the": 4,
	"tam_hoa_song_linh": 4,
	"hoa_hop_song_tu": 4,
	"van_hoa_phan_thien": 4,
	"luc_dao_thien_nguyen": 4,
	"luc_nguyen_thon_thien": 4,
	"luc_nguyen_song_than": 4,
}

const SKILL_TABLE := {
	"sword": [
		{"id": "sword_basic_1", "name": "Kiếm 0: Trảm Cơ Bản", "tier": 0, "dur": 0.62, "domain": ""},
		{"id": "sword_basic_2", "name": "Kiếm 00: Song Trảm Cơ Bản", "tier": 1, "dur": 1.05, "domain": ""},
		{"id": "sword_triple_cleave", "name": "Kiếm 1: Ngự Kiếm Liên Hoàn", "tier": 2, "dur": 1.85, "domain": ""},
		{"id": "sword_canyon_burst", "name": "Kiếm 2: Tụ Lực Đoạn Không Trảm", "tier": 3, "dur": 2.90, "domain": ""},
		{"id": "sword_5hit_spiral", "name": "Kiếm 3: Huyết Nguyệt Vô Cực", "tier": 4, "dur": 4.40, "domain": "sword_domain"},
	],
	"fist": [
		{"id": "fist_basic_1", "name": "Quyền 0: Trực Quyền Cơ Bản", "tier": 0, "dur": 0.62, "domain": ""},
		{"id": "fist_basic_2", "name": "Quyền 00: Liên Hoàn Quyền", "tier": 1, "dur": 1.05, "domain": ""},
		{"id": "fist_blackhole", "name": "Quyền 1: Đấm Vô Cực Hố Đen", "tier": 2, "dur": 1.90, "domain": ""},
		{"id": "fist_glass_shatter", "name": "Quyền 2: Toái Không Quyền", "tier": 3, "dur": 2.90, "domain": ""},
		{"id": "fist_thunder_blast", "name": "Quyền 3: Lôi Ngục Phá Thiên", "tier": 4, "dur": 4.45, "domain": "fist_domain"},
	],
	"hidden": [
		{"id": "hidden_basic_1", "name": "Ám Khí 0: Phi Đao Cơ Bản", "tier": 0, "dur": 0.62, "domain": ""},
		{"id": "hidden_basic_2", "name": "Ám Khí 00: Song Tiêu Cơ Bản", "tier": 1, "dur": 1.05, "domain": ""},
		{"id": "hidden_sky_puncture", "name": "Ám Khí 1: Mãn Thiên Hoa Vũ", "tier": 2, "dur": 1.95, "domain": ""},
		{"id": "hidden_fan_3layer", "name": "Ám Khí 2: Vạn Tiêu Quy Tông", "tier": 3, "dur": 3.00, "domain": ""},
		{"id": "hidden_nested_orbits", "name": "Ám Khí 3: Ám Dạ Hư Không Trận", "tier": 4, "dur": 4.50, "domain": "hidden_domain"},
	],
}

var speed_multiplier := 1.50
var _fx: Node = null
var _hero: Node = null
var _boss: Node = null
var _backdrop: Node = null
var _active: Dictionary = {}
var _last_hit_sfx_ms: int = 0
var _last_hit_pt: Vector2 = Vector2.ZERO


func _ready() -> void:
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = mat


func bind_actors(fx_node: Node, hero_node: Node, boss_node: Node, backdrop_node: Node) -> void:
	_fx = fx_node
	_hero = hero_node
	_boss = boss_node
	_backdrop = backdrop_node


static func pick_skill_for_combo(combo_id: String, dominant_suit: int) -> Dictionary:
	var disp := "sword"
	if dominant_suit == 1:
		disp = "fist"
	elif dominant_suit == 2:
		disp = "hidden"
	var tier_idx := clampi(int(TIER_MAP.get(combo_id, 0)), 0, 4)
	var arr: Array = SKILL_TABLE[disp]
	var info: Dictionary = arr[tier_idx].duplicate()
	info["discipline"] = disp
	return info


func is_playing() -> bool:
	return not _active.is_empty()


func _rand_boss_pt(base_tgt: Vector2) -> Vector2:
	# Rải điểm trúng rộng khắp toàn thân quái (370x280px) và tránh chụm vào vị trí vừa đánh (< 115px).
	var best := base_tgt
	var best_dist := -1.0
	for _attempt in range(10):
		var cand := base_tgt + Vector2(randf_range(-185.0, 185.0), randf_range(-145.0, 135.0))
		if _last_hit_pt == Vector2.ZERO:
			best = cand
			break
		var d := cand.distance_to(_last_hit_pt)
		if d >= 115.0:
			best = cand
			break
		if d > best_dist:
			best_dist = d
			best = cand
	_last_hit_pt = best
	return best


func _palette_for(skill_id: String) -> Dictionary:
	match skill_id:
		"sword_basic_1":
			return {"core": Color(1.0, 1.0, 1.0), "edge": Color(0.22, 0.74, 0.97), "accent": Color(0.51, 0.55, 0.97), "chromatic": false}
		"sword_basic_2":
			return {"core": Color(0.94, 1.0, 0.98), "edge": Color(0.06, 0.78, 0.58), "accent": Color(0.14, 0.78, 0.92), "chromatic": false}
		"sword_triple_cleave":
			return {"core": Color(0.96, 0.98, 1.0), "edge": Color(0.22, 0.74, 0.97), "accent": Color(0.66, 0.36, 0.98), "chromatic": true}
		"sword_canyon_burst":
			return {"core": Color(1.0, 0.98, 0.92), "edge": Color(0.22, 0.74, 0.97), "accent": Color(0.98, 0.76, 0.14), "chromatic": true}
		"sword_5hit_spiral":
			return {"core": Color(1.0, 0.94, 0.95), "edge": Color(0.96, 0.25, 0.37), "accent": Color(0.98, 0.57, 0.24), "chromatic": true}
		"fist_basic_1":
			return {"core": Color(1.0, 0.98, 0.86), "edge": Color(0.98, 0.75, 0.14), "accent": Color(0.96, 0.45, 0.14), "chromatic": false}
		"fist_basic_2":
			return {"core": Color(1.0, 0.95, 0.90), "edge": Color(0.98, 0.48, 0.18), "accent": Color(0.96, 0.25, 0.37), "chromatic": false}
		"fist_blackhole":
			return {"core": Color(0.98, 0.95, 1.0), "edge": Color(0.66, 0.33, 0.97), "accent": Color(0.22, 0.74, 0.97), "chromatic": true}
		"fist_glass_shatter":
			return {"core": Color(0.99, 0.95, 0.98), "edge": Color(0.93, 0.28, 0.60), "accent": Color(0.20, 0.83, 0.60), "chromatic": true}
		"fist_thunder_blast":
			return {"core": Color(1.0, 0.99, 0.90), "edge": Color(0.98, 0.80, 0.08), "accent": Color(0.66, 0.33, 0.97), "chromatic": true}
		"hidden_basic_1":
			return {"core": Color(0.99, 0.94, 1.0), "edge": Color(0.68, 0.36, 0.98), "accent": Color(0.93, 0.28, 0.60), "chromatic": false}
		"hidden_basic_2":
			return {"core": Color(0.99, 0.94, 0.98), "edge": Color(0.93, 0.28, 0.60), "accent": Color(0.20, 0.83, 0.60), "chromatic": false}
		"hidden_sky_puncture":
			return {"core": Color(1.0, 0.95, 0.98), "edge": Color(0.94, 0.32, 0.68), "accent": Color(0.98, 0.78, 0.18), "chromatic": true}
		"hidden_fan_3layer":
			return {"core": Color(0.93, 1.0, 0.97), "edge": Color(0.06, 0.78, 0.56), "accent": Color(0.66, 0.33, 0.97), "chromatic": true}
		"hidden_nested_orbits":
			return {"core": Color(1.0, 0.96, 1.0), "edge": Color(0.68, 0.36, 0.98), "accent": Color(0.14, 0.84, 0.94), "chromatic": true}
	return {"core": Color(1.0, 1.0, 1.0), "edge": Color(0.22, 0.74, 0.97), "accent": Color(0.51, 0.55, 0.97), "chromatic": false}


func start_skill(info: Dictionary, origin: Vector2, boss_center: Vector2, is_crit: bool = false) -> Dictionary:
	if not _active.is_empty():
		_finish_active()

	var skill_id := String(info["id"])
	var disp := String(info["discipline"])
	var pal := _palette_for(skill_id)
	var tgt := _rand_boss_pt(boss_center)
	var ang := (tgt - origin).angle() + randf_range(-0.12, 0.12)
	var vp := get_viewport().get_visible_rect().size
	var sw := maxf(vp.x, 1920.0)
	var sh := maxf(vp.y, 1080.0)

	var s := {
		"id": skill_id,
		"disp": disp,
		"tier": int(info["tier"]),
		"dur": float(info["dur"]),
		"domain": String(info.get("domain", "")),
		"is_crit": is_crit,
		"t": 0.0,
		"origin": origin,
		"boss_center": boss_center,
		"target": tgt,
		"angle": ang,
		"core": pal["core"],
		"edge": pal["edge"],
		"accent": pal["accent"],
		"chromatic": bool(pal["chromatic"]),
		"flags": {},
		"crescents": [],
		"rifts": [],
		"wind_cones": [],
		"crackle_branches": [],
		"rings": [],
		"sparks": [],
		"basic_projectiles": [],
		"bh_debris": [],
		"sky_darts": [],
		"punctures": [],
		"h2_blades": [],
		"h2_mega": {},
		"h3_rising": [],
		"h3_waves": [],
	}

	# Khởi tạo pool đúng y hệt dòng 1939-1994 HTML!
	if skill_id == "fist_blackhole":
		for i in range(84):
			s["bh_debris"].append({
				"ang": randf() * TAU,
				"dist": randf_range(170.0, 440.0),
				"size": randf_range(7.0, 21.0),
				"spd": randf_range(2.8, 5.4),
				"ctype": i % 3,
			})
	elif skill_id == "hidden_sky_puncture":
		for i in range(80):
			var from_top := i < 58
			var pt := _rand_boss_pt(boss_center)
			s["sky_darts"].append({
				"delay": 0.16 + float(i) * 0.015,
				"sx": randf_range(0.0, sw) if from_top else (-60.0 if randf() < 0.5 else sw + 60.0),
				"sy": randf_range(-240.0, -60.0) if from_top else randf_range(0.0, sh * 0.6),
				"tx": pt.x + randf_range(-sw * 0.24, sw * 0.24),
				"ty": pt.y + randf_range(-sh * 0.22, sh * 0.22),
				"prog": 0.0,
				"size": randf_range(38.0, 54.0),
				"is_shuriken": (i % 3 == 0),
				"hit": false,
			})
	elif skill_id == "hidden_fan_3layer":
		for i in range(84):
			s["h2_blades"].append({
				"x": randf_range(40.0, sw - 40.0),
				"y": randf_range(35.0, sh - 70.0),
				"rot": randf() * TAU,
				"size": randf_range(36.0, 50.0),
				"is_shuriken": (i % 2 == 0),
			})
	elif skill_id == "hidden_nested_orbits":
		for i in range(72):
			s["h3_rising"].append({
				"x": randf_range(0.0, sw),
				"y": sh + randf_range(0.0, 120.0),
				"vy": randf_range(-580.0, -320.0),
				"rot": randf() * TAU,
				"size": randf_range(32.0, 46.0),
			})
		for w_i in range(4):
			s["h3_waves"].append({
				"spawn_t": 0.72 + float(w_i) * 0.62,
				"sx": sw * (0.24 + float(w_i % 3) * 0.20),
				"sy": sh * (0.20 + float(w_i % 2) * 0.16),
				"x": 0.0, "y": 0.0,
				"prog": 0.0, "rot": 0.0, "scale": 0.4,
				"hit": false, "is_last": (w_i == 3),
			})

	if is_instance_valid(_hero) and _hero.has_method("set_palette"):
		_hero.call("set_palette", disp, pal["core"], pal["edge"], pal["accent"])
		_hero.set("stance", "charge")
		_hero.set("charge_glow", 0.25 if int(info["tier"]) <= 1 else 1.0)
	if is_instance_valid(_backdrop) and String(s["domain"]) != "" and _backdrop.has_method("trigger_domain"):
		_backdrop.call("trigger_domain", String(s["domain"]), float(s["dur"]) / maxf(0.5, speed_multiplier) + 0.5)

	_active = s
	queue_redraw()
	return pal


func _finish_active() -> void:
	_active.clear()
	if is_instance_valid(_hero) and _hero.has_method("reset_to_idle"):
		_hero.call("reset_to_idle")
	if is_instance_valid(_fx):
		if _fx.has_method("clear_compositor"):
			_fx.call("clear_compositor")
		if _fx.has_method("set_letterbox"):
			_fx.call("set_letterbox", 0.0)
	queue_redraw()
	skill_finished.emit()


func _spawn_sparks(s: Dictionary, at: Vector2, count: int, speed_mult: float, is_basic: bool = false) -> void:
	var sp_arr: Array = s["sparks"]
	for i in range(count):
		var ang := randf() * TAU
		var spd := randf_range(180.0, 580.0 if is_basic else 920.0) * speed_mult
		sp_arr.append({
			"x": at.x + randf_range(-16.0, 16.0),
			"y": at.y + randf_range(-16.0, 16.0),
			"vx": cos(ang) * spd,
			"vy": sin(ang) * spd,
			"life": randf_range(0.24, 0.52),
			"max_life": 0.52,
			"width": randf_range(2.2, 4.8),
			"length": randf_range(18.0, 42.0),
			"ctype": i % 3,
		})


func _hit_boss(s: Dictionary, power: float, is_finisher: bool, hit_pos: Vector2 = Vector2.ZERO) -> void:
	if is_instance_valid(_boss) and _boss.has_method("on_hit"):
		_boss.call("on_hit", s["edge"], 2 if is_finisher else 1, power)
	if is_instance_valid(_fx) and _fx.get("shake") != null:
		_fx.get("shake").add_trauma(0.45 if is_finisher else 0.18)

	# Đồng bộ âm thanh chính xác ngay tại frame va chạm vào quái!
	var now_ms := Time.get_ticks_msec()
	if is_finisher or (now_ms - _last_hit_sfx_ms >= 65):
		_last_hit_sfx_ms = now_ms
		var audio := get_node_or_null("/root/AudioMan")
		if audio != null and audio.has_method("play_sfx"):
			var disp := String(s.get("disp", "sword"))
			var is_crit := bool(s.get("is_crit", false))
			var skill_id := String(s.get("id", ""))
			if disp == "sword":
				audio.call("play_sfx", "slash", "SFX", -6.5 if is_finisher else -10.0)
				if is_finisher and is_crit:
					audio.call("play_sfx", "crit", "SFX", -5.5)
				else:
					audio.call("play_sfx", "hit", "SFX", -6.0 if is_finisher else -10.5)
			elif disp == "fist":
				audio.call("play_sfx", "hit", "SFX", -4.5 if is_finisher else -8.0)
				if skill_id == "fist_thunder_blast" or (is_finisher and power >= 3.0):
					audio.call("play_sfx", "loi", "SFX", -6.0)
				if is_finisher and is_crit:
					audio.call("play_sfx", "crit", "SFX", -5.5)
			else:
				audio.call("play_sfx", "slash", "SFX", -7.5 if is_finisher else -11.0)
				audio.call("play_sfx", "hit", "SFX", -6.0 if is_finisher else -10.0)
				if is_finisher and is_crit:
					audio.call("play_sfx", "crit", "SFX", -5.5)

	var emit_pos := hit_pos if hit_pos != Vector2.ZERO else Vector2(s.get("target", Vector2.ZERO))
	boss_hit.emit(is_finisher, power, emit_pos)


func _bamboo_blast(origin_x: float, force: float, dir_right: bool) -> void:
	if is_instance_valid(_backdrop) and _backdrop.has_method("push_bamboo_blast"):
		_backdrop.call("push_bamboo_blast", origin_x, force, dir_right)


func _hit_stop_impact(dur: float) -> void:
	if is_instance_valid(_fx):
		if _fx.has_method("trigger_impact_frame"):
			_fx.call("trigger_impact_frame", dur + 0.035)
		if _fx.has_method("trigger_chromatic_pulse"):
			_fx.call("trigger_chromatic_pulse", 1.0)
		if _fx.has_method("screen_flash"):
			_fx.call("screen_flash", _active.get("core", Color.WHITE), 0.42)
		if _fx.get("hit_stop") != null:
			_fx.get("hit_stop").freeze(dur)


func _process(delta: float) -> void:
	if _active.is_empty():
		return
	var s := _active
	var dt := delta * speed_multiplier
	s["t"] = float(s["t"]) + dt
	var t := float(s["t"])
	var vfx := String(s["id"])
	var orig: Vector2 = s["origin"]
	var tgt: Vector2 = s["target"]
	var boss_c: Vector2 = s["boss_center"]
	var ang := float(s["angle"])
	var flags: Dictionary = s["flags"]
	var vp := get_viewport().get_visible_rect().size
	var sw := maxf(vp.x, 1920.0)
	var sh := maxf(vp.y, 1080.0)

	# =====================================================================
	# BƯỚC 3: 5 CHIÊU HỆ KIẾM (Chuẩn 1:1 dòng 2043-2245 HTML)
	# =====================================================================
	if vfx == "sword_basic_1" or vfx == "sword_basic_2":
		var hits: Array = [0.10] if vfx == "sword_basic_1" else [0.10, 0.48]
		for idx in range(hits.size()):
			var fk := "b%d" % idx
			if t >= float(hits[idx]) and not flags.has(fk):
				flags[fk] = true
				var hp := _rand_boss_pt(boss_c)
				if is_instance_valid(_hero):
					_hero.set("stance", "strike")
					_hero.set("target_dash_x", 220.0)
				s["crescents"].append({
					"x": hp.x, "y": hp.y,
					"angle": ang + randf_range(-0.75, 0.75),
					"radius": 145.0 if vfx == "sword_basic_1" else 160.0,
					"thickness": 28.0, "life": 0.34, "max_life": 0.34,
				})
				_hit_boss(s, 0.9 + float(idx) * 0.25, idx == hits.size() - 1, hp)
				_spawn_sparks(s, hp, 18, 0.85, true)
		if t > float(s["dur"]):
			_finish_active(); return

	elif vfx == "sword_triple_cleave":
		var hit_times := [0.16, 0.64, 1.24]
		var angles := [ang - 0.36, ang + 0.52, ang]
		var powers := [1.2, 1.9, 3.2]
		for i in range(3):
			var fk := "h%d" % i
			if t >= hit_times[i] and not flags.has(fk):
				flags[fk] = true
				var is_fin := (i == 2)
				var hp := _rand_boss_pt(boss_c)
				if is_instance_valid(_hero):
					_hero.call("spawn_afterimage")
					_hero.set("stance", "strike")
					_hero.set("target_dash_x", 180.0 + float(i) * 70.0)
				var r_w := 56.0 if is_fin else 26.0 + float(i) * 10.0
				var sw_w := 1.35 if is_fin else 0.5 + float(i) * 0.35
				s["rifts"].append({"x": hp.x, "y": hp.y, "angle": angles[i], "width": r_w, "alpha": 1.0, "is_canyon": false})
				s["crescents"].append({"x": hp.x, "y": hp.y, "angle": angles[i], "radius": 245.0 if is_fin else 155.0 + float(i) * 38.0, "thickness": 82.0 if is_fin else 42.0 + float(i) * 16.0, "life": 0.40, "max_life": 0.40})
				if is_instance_valid(_fx) and _fx.has_method("set_compositor_split"):
					_fx.call("set_compositor_split", hp, angles[i], sw_w, s["core"], s["edge"], s["accent"], 1.35)
				_hit_boss(s, powers[i], is_fin)
				_spawn_sparks(s, hp, 105 if is_fin else 36, 1.55 if is_fin else 1.05)
				s["rings"].append({"x": hp.x, "y": hp.y, "r": 16.0, "max_r": 270.0 if is_fin else 155.0, "alpha": 1.0, "lw": 9.0 if is_fin else 4.5})
				_bamboo_blast(hp.x, 2.2 if is_fin else 0.9, false)
				if is_fin:
					_hit_stop_impact(0.05)
		if t > float(s["dur"]):
			_finish_active(); return

	elif vfx == "sword_canyon_burst":
		if t < 0.85:
			if is_instance_valid(_hero):
				_hero.set("stance", "charge")
				_hero.set("sword_scale", 1.0 + (t / 0.85) * 1.65)
				_hero.set("hand_tear", minf(1.1, t / 0.55))
		elif t < 1.92:
			if is_instance_valid(_hero):
				_hero.set("hand_tear", 0.0)
			if not flags.has("canyon"):
				flags["canyon"] = true
				if is_instance_valid(_hero):
					_hero.call("spawn_afterimage")
					_hero.set("stance", "strike")
					_hero.set("target_dash_x", 90.0)
				s["rifts"].append({"x": tgt.x, "y": tgt.y, "angle": ang, "width": 68.0, "alpha": 1.0, "is_canyon": true})
				if is_instance_valid(_fx) and _fx.has_method("set_compositor_split"):
					_fx.call("set_compositor_split", tgt, ang, 1.2, s["core"], s["edge"], s["accent"], 0.95)
				_bamboo_blast(sw * 0.4, 1.7, true)
			var prog := (t - 0.85) / 1.02
			var target_idx := int(floor(prog * 18.0))
			var cbs: Array = s["crackle_branches"]
			while cbs.size() < mini(18, target_idx + 1):
				var idx := cbs.size()
				var frac := float(idx) / 17.0
				var bx := lerpf(orig.x + 50.0, tgt.x, frac)
				var by := lerpf(orig.y, tgt.y, frac)
				cbs.append({
					"x": bx, "y": by,
					"len": 42.0 * (0.6 + frac * 1.6),
					"angle": ang + (1.0 if idx % 2 == 0 else -1.0) * randf_range(0.6, 1.25),
					"width": 4.5 + frac * 9.0, "life": 0.75,
				})
				_spawn_sparks(s, Vector2(bx, by), 8, 0.9)
		elif not flags.has("burst"):
			flags["burst"] = true
			if is_instance_valid(_fx) and _fx.has_method("trigger_polygon_shatter"):
				_fx.call("clear_compositor")
				_fx.call("trigger_polygon_shatter", tgt, 26, minf(sw, sh) * 0.58, 1.25, s["core"], s["edge"], 0.95)
			_hit_boss(s, 3.8, true)
			_spawn_sparks(s, tgt, 165, 1.8)
			s["rings"].append({"x": tgt.x, "y": tgt.y, "r": 18.0, "max_r": 360.0, "alpha": 1.0, "lw": 13.0})
			s["rings"].append({"x": tgt.x, "y": tgt.y, "r": 45.0, "max_r": 260.0, "alpha": 0.9, "lw": 8.0})
			_bamboo_blast(tgt.x, 3.0, false)
			_hit_stop_impact(0.06)
		if t > float(s["dur"]):
			_finish_active(); return

	elif vfx == "sword_5hit_spiral":
		if is_instance_valid(_fx) and _fx.has_method("set_letterbox"):
			_fx.call("set_letterbox", 28.0)
		if t < 1.12:
			if is_instance_valid(_hero):
				_hero.set("stance", "charge")
				_hero.set("sword_scale", 1.0 + (t / 1.12) * 1.95)
				_hero.set("hand_tear", minf(1.55, t * 1.6))
		elif t < 2.95:
			var hit_times := [1.18, 1.50, 1.82, 2.14, 2.48]
			for i in range(5):
				var fk := "k%d" % i
				if t >= hit_times[i] and not flags.has(fk):
					flags[fk] = true
					var hp := _rand_boss_pt(boss_c)
					if is_instance_valid(_hero):
						_hero.call("spawn_afterimage")
						_hero.set("hand_tear", 0.9)
						_hero.set("stance", "strike")
						_hero.set("target_dash_x", 150.0 + float(i) * 45.0)
					var ha := ang + (-0.5 if i % 2 == 0 else 0.5) + float(i - 2) * 0.18
					s["rifts"].append({"x": hp.x, "y": hp.y, "angle": ha, "width": 42.0 + float(i) * 7.0, "alpha": 1.0, "is_canyon": true})
					s["crescents"].append({"x": hp.x, "y": hp.y, "angle": ha, "radius": 185.0 + float(i) * 24.0, "thickness": 56.0 + float(i) * 9.0, "life": 0.36, "max_life": 0.36})
					if is_instance_valid(_fx) and _fx.has_method("set_compositor_split"):
						_fx.call("set_compositor_split", hp, ha, 0.95, s["core"], s["edge"], s["accent"], 1.4)
					for _c in range(6):
						s["crackle_branches"].append({"x": hp.x + randf_range(-60, 60), "y": hp.y + randf_range(-60, 60), "len": 56.0, "angle": randf() * TAU, "width": 7.5, "life": 0.55})
					_hit_boss(s, 1.5 + float(i) * 0.4, false)
					_spawn_sparks(s, hp, 44, 1.35)
					s["rings"].append({"x": hp.x, "y": hp.y, "r": 16.0, "max_r": 210.0, "alpha": 0.95, "lw": 7.0})
					_bamboo_blast(hp.x, 1.5, false)
		elif t < 3.45:
			if is_instance_valid(_hero):
				_hero.set("hand_tear", 0.0)
		elif not flags.has("spiral_fin"):
			flags["spiral_fin"] = true
			if is_instance_valid(_fx) and _fx.has_method("trigger_polygon_shatter"):
				_fx.call("clear_compositor")
				_fx.call("trigger_polygon_shatter", tgt, 38, maxf(sw, sh) * 0.85, 1.45, s["core"], s["edge"], 1.0)
			_hit_boss(s, 5.2, true)
			_spawn_sparks(s, tgt, 220, 2.2)
			s["rings"].append({"x": tgt.x, "y": tgt.y, "r": 24.0, "max_r": 440.0, "alpha": 1.0, "lw": 16.0})
			s["rings"].append({"x": tgt.x, "y": tgt.y, "r": 50.0, "max_r": 310.0, "alpha": 0.95, "lw": 10.0})
			_bamboo_blast(tgt.x, 3.8, false)
			_hit_stop_impact(0.07)
		if t > float(s["dur"]):
			_finish_active(); return

	# =====================================================================
	# BƯỚC 4: 5 CHIÊU HỆ QUYỀN (Chuẩn 1:1 dòng 2064-2083 & 2247-2341 HTML)
	# =====================================================================
	elif vfx == "fist_basic_1" or vfx == "fist_basic_2":
		var hits: Array = [0.10] if vfx == "fist_basic_1" else [0.10, 0.48]
		for idx in range(hits.size()):
			var fk := "b%d" % idx
			if t >= float(hits[idx]) and not flags.has(fk):
				flags[fk] = true
				var hp := _rand_boss_pt(boss_c)
				if is_instance_valid(_hero):
					_hero.set("stance", "strike")
					_hero.set("target_dash_x", 240.0)
				s["wind_cones"].append({"x": hp.x, "y": hp.y, "angle": ang + randf_range(-0.45, 0.45), "length": 165.0, "life": 0.34, "max_life": 0.34})
				s["rings"].append({"x": hp.x, "y": hp.y, "r": 12.0, "max_r": 95.0, "alpha": 0.88, "lw": 5.0})
				_hit_boss(s, 0.9 + float(idx) * 0.25, idx == hits.size() - 1, hp)
				_spawn_sparks(s, hp, 16, 0.85, true)
		if t > float(s["dur"]):
			_finish_active(); return

	elif vfx == "fist_blackhole":
		if t < 0.28:
			if is_instance_valid(_hero):
				_hero.set("stance", "charge")
				_hero.set("target_dash_x", -24.0)
		elif t < 1.28:
			if not flags.has("open"):
				flags["open"] = true
				if is_instance_valid(_hero):
					_hero.call("spawn_afterimage")
					_hero.set("stance", "strike")
					_hero.set("target_dash_x", 220.0)
				if is_instance_valid(_fx) and _fx.has_method("set_compositor_blackhole"):
					_fx.call("set_compositor_blackhole", tgt, 1.0, 14.0, s["core"], s["edge"], 0.0)
				_hit_boss(s, 1.5, false)
			for d in s["bh_debris"]:
				d["ang"] = float(d["ang"]) + float(d["spd"]) * dt
				d["dist"] = maxf(12.0, float(d["dist"]) - 230.0 * dt)
		elif not flags.has("implode"):
			flags["implode"] = true
			if is_instance_valid(_fx) and _fx.has_method("clear_compositor"):
				_fx.call("clear_compositor")
			_hit_boss(s, 3.4, true)
			_spawn_sparks(s, tgt, 130, 1.75)
			s["rings"].append({"x": tgt.x, "y": tgt.y, "r": 16.0, "max_r": 340.0, "alpha": 1.0, "lw": 12.0})
			_bamboo_blast(tgt.x, 2.7, false)
			_hit_stop_impact(0.055)
		if t > float(s["dur"]):
			_finish_active(); return

	elif vfx == "fist_glass_shatter":
		if t < 0.45:
			if is_instance_valid(_hero):
				_hero.set("stance", "charge")
				_hero.set("target_dash_x", -28.0)
		elif not flags.has("s1"):
			flags["s1"] = true
			if is_instance_valid(_hero):
				_hero.call("spawn_afterimage")
				_hero.set("stance", "strike")
				_hero.set("target_dash_x", 230.0)
			if is_instance_valid(_fx) and _fx.has_method("trigger_polygon_shatter"):
				_fx.call("trigger_polygon_shatter", tgt, 28, maxf(sw, sh) * 0.82, 0.90, s["core"], s["edge"], 2.4)
			_hit_boss(s, 2.3, false)
			_spawn_sparks(s, tgt, 75, 1.3)
			s["rings"].append({"x": tgt.x, "y": tgt.y, "r": 18.0, "max_r": 260.0, "alpha": 1.0, "lw": 10.0})
			_bamboo_blast(tgt.x, 2.0, false)
		elif t >= 1.55 and not flags.has("s2"):
			flags["s2"] = true
			if is_instance_valid(_fx) and _fx.has_method("boost_polygon_shatter"):
				_fx.call("boost_polygon_shatter", 1.65, 1.15)
			_hit_boss(s, 3.6, true)
			_spawn_sparks(s, tgt, 160, 1.85)
			s["rings"].append({"x": tgt.x, "y": tgt.y, "r": 22.0, "max_r": 380.0, "alpha": 1.0, "lw": 14.0})
			s["rings"].append({"x": tgt.x, "y": tgt.y, "r": 44.0, "max_r": 280.0, "alpha": 0.9, "lw": 9.0})
			_bamboo_blast(tgt.x, 2.9, false)
			_hit_stop_impact(0.06)
		if t > float(s["dur"]):
			_finish_active(); return

	elif vfx == "fist_thunder_blast":
		if is_instance_valid(_fx) and _fx.has_method("set_letterbox"):
			_fx.call("set_letterbox", 28.0)
		if t < 1.45:
			if is_instance_valid(_hero):
				_hero.set("stance", "charge")
				_hero.set("target_dash_x", -90.0)
				_hero.set("hand_lightning", minf(1.8, 0.35 + t * 1.15))
		elif t < 2.25:
			if is_instance_valid(_hero):
				_hero.set("hand_lightning", 0.0)
			if not flags.has("wall"):
				flags["wall"] = true
				if is_instance_valid(_hero):
					_hero.set("stance", "strike")
					_hero.set("target_dash_x", -15.0)
				_bamboo_blast(-sw * 0.2, 4.2, true)
				if is_instance_valid(_fx) and _fx.has_method("screen_flash"):
					_fx.call("screen_flash", s["edge"], 0.35)
		elif not flags.has("explode_right"):
			flags["explode_right"] = true
			if is_instance_valid(_fx) and _fx.has_method("trigger_flying_chunks"):
				_fx.call("trigger_flying_chunks", tgt, 42, Color(0.98, 0.80, 0.08), true, 1.7)
			_hit_boss(s, 5.4, true)
			_spawn_sparks(s, tgt, 230, 2.2)
			s["rings"].append({"x": tgt.x, "y": tgt.y, "r": 24.0, "max_r": 450.0, "alpha": 1.0, "lw": 16.0})
			s["rings"].append({"x": tgt.x, "y": tgt.y, "r": 54.0, "max_r": 320.0, "alpha": 0.95, "lw": 10.0})
			_bamboo_blast(-sw * 0.15, 4.5, true)
			_hit_stop_impact(0.07)
		if t > float(s["dur"]):
			_finish_active(); return

	# =====================================================================
	# BƯỚC 5: 5 CHIÊU HỆ ÁM KHÍ (Chuẩn 1:1 dòng 2085-2112 & 2343-2450 HTML)
	# =====================================================================
	elif vfx == "hidden_basic_1" or vfx == "hidden_basic_2":
		var volleys: Array = [{"t": 0.08, "n": 2}] if vfx == "hidden_basic_1" else [{"t": 0.08, "n": 3}, {"t": 0.46, "n": 4}]
		for v_i in range(volleys.size()):
			var fk := "v%d" % v_i
			if t >= float(volleys[v_i]["t"]) and not flags.has(fk):
				flags[fk] = true
				if is_instance_valid(_hero):
					_hero.set("stance", "strike")
				var n_d := int(volleys[v_i]["n"])
				for k in range(n_d):
					var spread_y := (float(k) - float(n_d - 1) * 0.5) * 28.0
					var d_pt := _rand_boss_pt(boss_c)
					s["basic_projectiles"].append({
						"sx": orig.x + 26.0, "sy": orig.y + spread_y * 0.4,
						"tx": d_pt.x,
						"ty": d_pt.y,
						"prog": 0.0, "hit": false, "is_shuriken": (k % 2 == 1),
						"is_last": (v_i == volleys.size() - 1 and k == n_d - 1),
					})
		for bp in s["basic_projectiles"]:
			bp["prog"] = minf(1.0, float(bp["prog"]) + dt * 5.8)
			if float(bp["prog"]) >= 1.0 and not bool(bp["hit"]):
				bp["hit"] = true
				var b_pos := Vector2(float(bp["tx"]), float(bp["ty"]))
				_hit_boss(s, 0.65 if bool(bp.get("is_last", false)) else 0.5, bool(bp.get("is_last", false)), b_pos)
				_spawn_sparks(s, b_pos, 9, 0.8, true)
		if t > float(s["dur"]):
			_finish_active(); return

	elif vfx == "hidden_sky_puncture":
		if is_instance_valid(_fx) and _fx.has_method("set_letterbox"):
			_fx.call("set_letterbox", 32.0)
		if t < 0.18:
			if is_instance_valid(_hero):
				_hero.set("stance", "leap")
				_hero.set("target_dash_y", -42.0)
		else:
			if is_instance_valid(_hero):
				_hero.set("stance", "strike")
			for d in s["sky_darts"]:
				if t < float(d["delay"]):
					continue
				d["prog"] = minf(1.0, float(d["prog"]) + dt * 4.8)
				if float(d["prog"]) >= 1.0 and not bool(d["hit"]):
					d["hit"] = true
					if s["punctures"].size() < 16 and randf() < 0.28:
						s["punctures"].append({"x": float(d["tx"]), "y": float(d["ty"]), "r": randf_range(24.0, 50.0), "life": 1.05})
					if randf() < 0.22:
						_hit_boss(s, 0.55, false)
					_spawn_sparks(s, Vector2(float(d["tx"]), float(d["ty"])), 6, 0.95)
		if t > float(s["dur"]):
			_finish_active(); return

	elif vfx == "hidden_fan_3layer":
		var cx := sw * 0.50
		var cy := sh * 0.36
		if t < 0.72:
			if is_instance_valid(_hero):
				_hero.set("stance", "charge")
			for b in s["h2_blades"]:
				b["rot"] = float(b["rot"]) + dt * 11.0
		elif t < 1.85:
			for b in s["h2_blades"]:
				b["x"] = lerpf(float(b["x"]), cx, minf(1.0, dt * 8.0))
				b["y"] = lerpf(float(b["y"]), cy, minf(1.0, dt * 8.0))
				b["rot"] = float(b["rot"]) + dt * 18.0
			if s["h2_mega"].is_empty():
				s["h2_mega"] = {"x": cx, "y": cy, "rot1": 0.0, "rot2": 0.0, "rot3": 0.0, "scale": 0.2, "prog": 0.0, "hit": false}
			var m: Dictionary = s["h2_mega"]
			m["scale"] = minf(1.15, float(m["scale"]) + dt * 1.3)
			m["rot1"] = float(m["rot1"]) + dt * 18.0
			m["rot2"] = float(m["rot2"]) + dt * 9.0
			m["rot3"] = float(m["rot3"]) + dt * 4.2
		elif not s["h2_mega"].is_empty():
			var m: Dictionary = s["h2_mega"]
			m["prog"] = minf(1.0, float(m["prog"]) + dt * 4.2)
			m["x"] = lerpf(cx, tgt.x, float(m["prog"]))
			m["y"] = lerpf(cy, tgt.y, float(m["prog"]))
			m["rot1"] = float(m["rot1"]) + dt * 24.0
			m["rot2"] = float(m["rot2"]) + dt * 12.0
			m["rot3"] = float(m["rot3"]) + dt * 6.0
			if float(m["prog"]) >= 1.0 and not bool(m["hit"]):
				m["hit"] = true
				if is_instance_valid(_hero):
					_hero.set("stance", "strike")
				if is_instance_valid(_fx) and _fx.has_method("set_compositor_spiral_rip"):
					_fx.call("set_compositor_spiral_rip", tgt, 1.0, 5.5, s["core"], s["edge"], 1.15)
				_hit_boss(s, 4.1, true)
				_spawn_sparks(s, tgt, 175, 1.95)
				s["rings"].append({"x": tgt.x, "y": tgt.y, "r": 20.0, "max_r": 390.0, "alpha": 1.0, "lw": 14.0})
				s["rings"].append({"x": tgt.x, "y": tgt.y, "r": 44.0, "max_r": 280.0, "alpha": 0.9, "lw": 9.0})
				_bamboo_blast(tgt.x, 3.1, false)
				_hit_stop_impact(0.065)
		if t > float(s["dur"]):
			_finish_active(); return

	elif vfx == "hidden_nested_orbits":
		if is_instance_valid(_fx) and _fx.has_method("set_letterbox"):
			_fx.call("set_letterbox", 30.0)
		for rb in s["h3_rising"]:
			rb["y"] = float(rb["y"]) + float(rb["vy"]) * dt
			rb["rot"] = float(rb["rot"]) + dt * 13.0
		for w in s["h3_waves"]:
			if t < float(w["spawn_t"]):
				continue
			w["rot"] = float(w["rot"]) + dt * 5.4
			if float(w["prog"]) < 1.0:
				if not w.has("tx"):
					var wp := _rand_boss_pt(boss_c)
					w["tx"] = wp.x
					w["ty"] = wp.y
				var wt := Vector2(float(w["tx"]), float(w["ty"]))
				w["scale"] = minf(1.10, float(w["scale"]) + dt * 2.2)
				if t >= float(w["spawn_t"]) + 0.34:
					w["prog"] = minf(1.0, float(w["prog"]) + dt * 3.8)
					w["x"] = lerpf(float(w["sx"]), wt.x, float(w["prog"]))
					w["y"] = lerpf(float(w["sy"]), wt.y, float(w["prog"]))
				else:
					w["x"] = float(w["sx"])
					w["y"] = float(w["sy"])
				if float(w["prog"]) >= 1.0 and not bool(w["hit"]):
					w["hit"] = true
					var is_last := bool(w["is_last"])
					if is_instance_valid(_hero):
						_hero.set("stance", "strike")
					if is_instance_valid(_fx) and _fx.has_method("set_compositor_spiral_rip"):
						_fx.call("set_compositor_spiral_rip", wt, 1.0 if is_last else 0.78, 5.8, s["core"], s["edge"], 0.95)
					_hit_boss(s, 4.8 if is_last else 1.65, is_last, wt)
					_spawn_sparks(s, wt, 210 if is_last else 52, 2.1 if is_last else 1.3)
					s["rings"].append({"x": wt.x, "y": wt.y, "r": 18.0, "max_r": 430.0 if is_last else 230.0, "alpha": 1.0, "lw": 15.0 if is_last else 8.0})
					_bamboo_blast(wt.x, 3.6 if is_last else 1.4, false)
					if is_last:
						_hit_stop_impact(0.07)
		if t > float(s["dur"]):
			_finish_active(); return

	# Cập nhật chung cho các sub-elements (rifts, crescents, wind_cones, crackle, punctures, rings, sparks)
	for r in s["rifts"]:
		r["alpha"] = maxf(0.0, float(r["alpha"]) - dt * 1.15)
	_decay_list(s["crescents"], dt)
	_decay_list(s["wind_cones"], dt)
	_decay_list(s["crackle_branches"], dt)
	_decay_list(s["punctures"], dt)

	var ri: int = (s["rings"] as Array).size() - 1
	while ri >= 0:
		var rg: Dictionary = s["rings"][ri]
		rg["r"] = lerpf(float(rg["r"]), float(rg["max_r"]), minf(1.0, dt * 10.5))
		rg["alpha"] = float(rg["alpha"]) - dt * 1.9
		if float(rg["alpha"]) <= 0.01:
			s["rings"].remove_at(ri)
		ri -= 1

	var si: int = (s["sparks"] as Array).size() - 1
	while si >= 0:
		var sp: Dictionary = s["sparks"][si]
		sp["x"] = float(sp["x"]) + float(sp["vx"]) * dt
		sp["y"] = float(sp["y"]) + float(sp["vy"]) * dt
		var damp := pow(0.08, dt)
		sp["vx"] = float(sp["vx"]) * damp
		sp["vy"] = float(sp["vy"]) * damp
		sp["life"] = float(sp["life"]) - dt
		if float(sp["life"]) <= 0.0:
			s["sparks"].remove_at(si)
		si -= 1

	queue_redraw()


func _decay_list(arr: Array, dt: float) -> void:
	var i := arr.size() - 1
	while i >= 0:
		arr[i]["life"] = float(arr[i]["life"]) - dt
		if float(arr[i]["life"]) <= 0.0:
			arr.remove_at(i)
		i -= 1


func _draw() -> void:
	if _active.is_empty():
		return
	var s := _active
	var t := float(s["t"])
	var vfx := String(s["id"])
	var tgt: Vector2 = s["target"]
	var core: Color = s["core"]
	var base_edge: Color = s["edge"]
	var base_acc: Color = s["accent"]
	var edge := base_edge.lerp(base_acc, 0.5 + 0.5 * sin(t * 5.0)) if bool(s["chromatic"]) else base_edge
	var acc := base_acc.lerp(base_edge, 0.5 + 0.5 * cos(t * 5.0)) if bool(s["chromatic"]) else base_acc
	var vp := get_viewport().get_visible_rect().size
	var far := maxf(vp.x, vp.y) * 1.6

	# 1. Basic Hidden Projectiles (0 / 00)
	for bp in s["basic_projectiles"]:
		var pr := float(bp["prog"])
		if pr >= 1.0:
			continue
		var p0 := Vector2(float(bp["sx"]), float(bp["sy"]))
		var p1 := Vector2(float(bp["tx"]), float(bp["ty"]))
		var pos := p0.lerp(p1, pr)
		var dir := (p1 - p0).normalized()
		draw_line(pos - dir * 68.0, pos, Color(edge.r, edge.g, edge.b, 0.80), 4.5, true)
		_draw_large_blade(pos, dir.angle() + (pr * 16.0 if bool(bp["is_shuriken"]) else 0.0), 32.0, bool(bp["is_shuriken"]), core, edge)

	# 2. Directional Wind Cones (Quyền 0 / 00)
	for wc in s["wind_cones"]:
		var a := clampf(float(wc["life"]) / float(wc["max_life"]), 0.0, 1.0)
		var c_pos := Vector2(float(wc["x"]), float(wc["y"]))
		var dir := Vector2(cos(float(wc["angle"])), sin(float(wc["angle"])))
		var perp := Vector2(-dir.y, dir.x)
		var tip := c_pos + dir * 24.0
		var back := c_pos - dir * float(wc["length"])
		var cone := PackedVector2Array([tip, back + perp * (48.0 * a), back - perp * (48.0 * a)])
		draw_colored_polygon(cone, Color(edge.r, edge.g, edge.b, a * 0.55))
		draw_polyline(PackedVector2Array([cone[1], cone[0], cone[2]]), Color(core.r, core.g, core.b, a * 0.95), 5.0 * a, true)

	# 3. Crescents (Kiếm 0, 00, 1, 3)
	for cr in s["crescents"]:
		var a := clampf(float(cr["life"]) / float(cr["max_life"]), 0.0, 1.0)
		_draw_crescent_poly(Vector2(float(cr["x"]), float(cr["y"])), float(cr["angle"]), float(cr["radius"]), float(cr["thickness"]), a, core, edge, acc)

	# 4. Spatial Rifts (Kiếm 1, 2, 3)
	for r in s["rifts"]:
		var a := float(r["alpha"])
		if a <= 0.02:
			continue
		var c_pos := Vector2(float(r["x"]), float(r["y"]))
		var d := Vector2(cos(float(r["angle"])), sin(float(r["angle"]))) * far
		var rw := float(r["width"])
		draw_line(c_pos - d, c_pos + d, Color(edge.r, edge.g, edge.b, a * 0.85), rw * 0.55, true)
		draw_line(c_pos - d, c_pos + d, Color(core.r, core.g, core.b, a), 10.0 if bool(r["is_canyon"]) else 5.0, true)

	# 5. Crackle Branches (Kiếm 2 & 3)
	for cb in s["crackle_branches"]:
		var a := clampf(float(cb["life"]) / 0.32, 0.0, 1.0)
		var c_pos := Vector2(float(cb["x"]), float(cb["y"]))
		var ca := float(cb["angle"])
		var cl := float(cb["len"])
		var p_a := c_pos - Vector2(cos(ca), sin(ca)) * cl
		var p_b := c_pos + Vector2(cos(ca + 0.4), sin(ca + 0.4)) * (cl * 1.15)
		var pts := PackedVector2Array([p_a, c_pos, p_b])
		draw_polyline(pts, Color(edge.r, edge.g, edge.b, a * 0.9), float(cb["width"]), true)
		draw_polyline(pts, Color(core.r, core.g, core.b, a), float(cb["width"]) * 0.4, true)

	# 6. Kiếm 3 Swirling 6-Arm Vortex Buildup (2.95s -> 3.45s)
	if vfx == "sword_5hit_spiral" and t >= 2.95 and not s["flags"].has("spiral_fin"):
		var prog := clampf((t - 2.95) / 0.50, 0.0, 1.0)
		var rad := 220.0 * (1.0 - prog * 0.65)
		var lw := 8.5 * (1.2 - prog * 0.4)
		for i in range(6):
			var a0 := t * 16.0 + float(i) * (TAU / 6.0)
			draw_arc(tgt, rad, a0, a0 + PI * 0.75, 18, core if i % 2 == 0 else edge, lw, true)

	# 7. Quyền 1 Black Hole Debris (84 mảnh vỡ bay xoáy hút vào tâm)
	if vfx == "fist_blackhole" and s["flags"].has("open") and not s["flags"].has("implode"):
		for d in s["bh_debris"]:
			var da := float(d["ang"])
			var pos := tgt + Vector2(cos(da), sin(da)) * float(d["dist"])
			var dir := Vector2(-sin(da), cos(da)) * float(d["size"])
			var col := core if int(d["ctype"]) == 0 else (edge if int(d["ctype"]) == 1 else acc)
			draw_line(pos - dir, pos + dir, col, float(d["size"]) * 0.55, true)

	# 8. Quyền 3 Left-to-Right Thunder Wall (1.45s -> 2.25s)
	if vfx == "fist_thunder_blast" and s["flags"].has("wall") and not s["flags"].has("explode_right"):
		var wp := clampf((t - 1.45) / 0.80, 0.0, 1.0)
		var wx := lerpf(-80.0, tgt.x + 120.0, wp)
		var half_h := vp.y * 0.42
		var wall_pts := PackedVector2Array([Vector2(wx - 340.0, tgt.y - half_h)])
		for i in range(13):
			var a := -PI * 0.5 + float(i) / 12.0 * PI
			wall_pts.append(Vector2(wx + cos(a) * 165.0, tgt.y + sin(a) * half_h))
		wall_pts.append(Vector2(wx - 340.0, tgt.y + half_h))
		draw_colored_polygon(wall_pts, Color(0.98, 0.80, 0.08, 0.55))
		draw_line(Vector2(wx + 20.0, tgt.y - half_h), Vector2(wx + 20.0, tgt.y + half_h), core, 14.0, true)
		_draw_jagged_bolt(Vector2(wx - 240.0, tgt.y - 70.0), Vector2(wx + 25.0, tgt.y + 50.0), 6, 34.0, Color(0.98, 0.80, 0.08), 6.0)

	# 9. Ám Khí 1 Sky Darts + 16 Puncture Holes
	if vfx == "hidden_sky_puncture":
		for d in s["sky_darts"]:
			var pr := float(d["prog"])
			if t < float(d["delay"]) or pr >= 1.0:
				continue
			var p0 := Vector2(float(d["sx"]), float(d["sy"]))
			var p1 := Vector2(float(d["tx"]), float(d["ty"]))
			var pos := p0.lerp(p1, pr)
			var dir := (p1 - p0).normalized()
			draw_line(pos - dir * 140.0, pos, Color(edge.r, edge.g, edge.b, 0.78), 6.0, true)
			_draw_large_blade(pos, dir.angle() + (pr * 14.0 if bool(d["is_shuriken"]) else 0.0), float(d["size"]), bool(d["is_shuriken"]), core, edge)
		for pc in s["punctures"]:
			var a := clampf(float(pc["life"]) / 0.40, 0.0, 1.0)
			var p_pos := Vector2(float(pc["x"]), float(pc["y"]))
			var pr_r := float(pc["r"])
			draw_arc(p_pos, pr_r * 0.48, 0.0, TAU, 16, Color(core.r, core.g, core.b, a), 3.5, true)
			for r_i in range(7):
				var ra := float(r_i) * (TAU / 7.0) + p_pos.x * 0.02
				draw_line(p_pos, p_pos + Vector2(cos(ra), sin(ra)) * (pr_r * 2.2), Color(edge.r, edge.g, edge.b, a * 0.9), 3.0, true)

	# 10. Ám Khí 2 (84 Blades + 3-Layer Concentric Fan 1 -> 4 -> 8)
	if vfx == "hidden_fan_3layer":
		if t < 1.25:
			for b in s["h2_blades"]:
				_draw_large_blade(Vector2(float(b["x"]), float(b["y"])), float(b["rot"]), float(b["size"]), bool(b["is_shuriken"]), core, edge)
		if not s["h2_mega"].is_empty():
			var m: Dictionary = s["h2_mega"]
			_draw_fan_3layer_shuriken(Vector2(float(m["x"]), float(m["y"])), float(m["rot1"]), float(m["rot2"]), float(m["rot3"]), float(m["scale"]), core, edge, acc)

	# 11. Ám Khí 3 (72 Rising Blades + 4 Sequential Nested 3-Tier Orbits 1 -> 3 -> 5)
	if vfx == "hidden_nested_orbits":
		if t < 1.35:
			for rb in s["h3_rising"]:
				_draw_large_blade(Vector2(float(rb["x"]), float(rb["y"])), float(rb["rot"]), float(rb["size"]), true, core, edge)
		for w in s["h3_waves"]:
			if t < float(w["spawn_t"]) or (bool(w["hit"]) and float(w["prog"]) >= 1.0):
				continue
			_draw_nested_epicyclic_vortex(Vector2(float(w["x"]), float(w["y"])), float(w["rot"]), float(w["scale"]), core, edge, acc)

	# 12. Shockwave Rings
	for rg in s["rings"]:
		var a := clampf(float(rg["alpha"]), 0.0, 1.0)
		draw_arc(Vector2(float(rg["x"]), float(rg["y"])), float(rg["r"]), 0.0, TAU, 40, Color(edge.r, edge.g, edge.b, a * 0.9), float(rg["lw"]) * a, true)

	# 13. Sparks
	for sp in s["sparks"]:
		var a := clampf(float(sp["life"]) / float(sp["max_life"]), 0.0, 1.0)
		var pos := Vector2(float(sp["x"]), float(sp["y"]))
		var vel := Vector2(float(sp["vx"]), float(sp["vy"]))
		var spd := maxf(1.0, vel.length())
		var tail := pos - (vel / spd) * float(sp["length"]) * a
		var col := core if int(sp["ctype"]) == 0 else (edge if int(sp["ctype"]) == 1 else acc)
		draw_line(pos, tail, Color(col.r, col.g, col.b, a * 0.95), float(sp["width"]), true)


func _draw_crescent_poly(center: Vector2, angle: float, radius: float, thickness: float, a: float,
		core: Color, edge: Color, acc: Color) -> void:
	var steps := 20
	var sweep := 2.30
	var outer_pts := PackedVector2Array()
	var inner_pts := PackedVector2Array()
	var core_in := PackedVector2Array()
	for i in range(steps + 1):
		var frac := float(i) / float(steps)
		var ang := angle - sweep * 0.5 + sweep * frac
		var taper := sin(frac * PI)
		var d := Vector2(cos(ang), sin(ang))
		outer_pts.append(center + d * radius)
		inner_pts.append(center + d * (radius - thickness * taper * a))
		core_in.append(center + d * (radius - thickness * 0.36 * taper * a))
	var poly := PackedVector2Array()
	for pt in outer_pts: poly.append(pt)
	for i in range(inner_pts.size() - 1, -1, -1): poly.append(inner_pts[i])
	var cpoly := PackedVector2Array()
	for pt in outer_pts: cpoly.append(pt)
	for i in range(core_in.size() - 1, -1, -1): cpoly.append(core_in[i])
	draw_colored_polygon(poly, Color(acc.r, acc.g, acc.b, a * 0.45))
	draw_colored_polygon(poly, Color(edge.r, edge.g, edge.b, a * 0.85))
	draw_colored_polygon(cpoly, Color(core.r, core.g, core.b, a * 0.98))


func _draw_fan_3layer_shuriken(c: Vector2, rot1: float, rot2: float, rot3: float, sc: float,
		core: Color, edge: Color, acc: Color) -> void:
	draw_arc(c, 152.0 * sc, 0.0, TAU, 36, Color(acc.r, acc.g, acc.b, 0.72), 4.0, true)
	for i in range(8):
		var a := rot3 + float(i) * (TAU / 8.0)
		_draw_large_blade(c + Vector2(cos(a), sin(a)) * (152.0 * sc), rot3 * 2.0 + a, 44.0 * sc, true, core, acc)
	draw_arc(c, 96.0 * sc, 0.0, TAU, 32, Color(edge.r, edge.g, edge.b, 0.88), 6.0, true)
	for i in range(4):
		var a := rot2 + float(i) * (TAU / 4.0)
		_draw_large_blade(c + Vector2(cos(a), sin(a)) * (96.0 * sc), rot2 * 2.0 + a, 64.0 * sc, true, core, edge)
	draw_arc(c, 58.0 * sc, 0.0, TAU, 28, core, 8.0, true)
	_draw_large_blade(c, rot1, 136.0 * sc, true, core, edge)


func _draw_nested_epicyclic_vortex(c: Vector2, rot: float, sc: float, core: Color, edge: Color, acc: Color) -> void:
	draw_arc(c, 46.0 * sc, 0.0, TAU, 28, core, 6.0, true)
	_draw_large_blade(c, rot * 2.2, 102.0 * sc, true, core, edge)
	for i in range(3):
		var a2 := rot + float(i) * (TAU / 3.0)
		var sub := c + Vector2(cos(a2), sin(a2)) * (92.0 * sc)
		draw_arc(sub, 28.0 * sc, 0.0, TAU, 18, edge, 3.2, true)
		_draw_large_blade(sub, -rot * 2.6, 52.0 * sc, true, core, acc)
		for j in range(5):
			var a3 := rot * 2.5 + float(j) * (TAU / 5.0)
			_draw_large_blade(sub + Vector2(cos(a3), sin(a3)) * (40.0 * sc), rot * 4.2, 24.0 * sc, true, core, edge)


func _draw_large_blade(pos: Vector2, ang: float, sz: float, is_shuriken: bool, core: Color, edge: Color) -> void:
	if is_shuriken:
		for i in range(4):
			var ba := ang + float(i) * (PI * 0.5)
			var pts := PackedVector2Array([
				pos + Vector2(0.0, -sz * 0.18).rotated(ba),
				pos + Vector2(sz * 0.56, 0.0).rotated(ba),
				pos + Vector2(sz * 0.16, sz * 0.22).rotated(ba),
			])
			draw_colored_polygon(pts, core)
			draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[0]]), edge, 2.2, true)
		draw_circle(pos, sz * 0.12, Color(0.01, 0.02, 0.08))
	else:
		var pts := PackedVector2Array([
			pos + Vector2(sz * 0.68, 0.0).rotated(ang),
			pos + Vector2(-sz * 0.16, -sz * 0.23).rotated(ang),
			pos + Vector2(-sz * 0.02, 0.0).rotated(ang),
			pos + Vector2(-sz * 0.16, sz * 0.23).rotated(ang),
		])
		draw_colored_polygon(pts, core)
		draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]]), edge, 2.2, true)


func _draw_jagged_bolt(p1: Vector2, p2: Vector2, segs: int, jitter: float, col: Color, width: float) -> void:
	var pts := PackedVector2Array([p1])
	for i in range(1, segs):
		var frac := float(i) / float(segs)
		pts.append(p1.lerp(p2, frac) + Vector2(randf_range(-jitter, jitter), randf_range(-jitter * 0.5, jitter * 0.5)))
	pts.append(p2)
	draw_polyline(pts, col, width, true)
