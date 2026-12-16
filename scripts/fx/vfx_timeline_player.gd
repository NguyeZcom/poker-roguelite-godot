class_name PRVfxTimelinePlayer
extends Node2D
## Bộ phát Timeline chuẩn Data-Driven vfx_timeline_v1 (đọc trực tiếp res://data/vfx_skills_v1.json).
## Điều phối trọn vẹn 65 chiêu (15+ Kiếm, 15+ Quyền, 15+ Ám Khí, 20 Phụ Trợ/Boss),
## 60 loại VFX Event, 6 Lãnh Địa, 9 Bảng Màu + Chromatic, Hero/Boss/Rừng Trúc/Compositor/Camera 2.0.

signal skill_finished
signal boss_hit(is_finisher: bool, power: float, hit_pos: Vector2)

const JSON_PATH := "res://data/vfx_skills_v1.json"

## Ánh xạ 19 Hợp Chiêu vào 5 bậc sức mạnh (0..4 -> T0, T00, T1, T2, T3)
const COMBO_TIER_MAP := {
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

## Kho 45+ chiêu võ chia theo 3 hệ × 5 bậc để mỗi đòn đánh luôn biến hóa đa dạng đúng tầm chiêu!
const DISCIPLINE_TIERS := {
	"sword": [
		["sword_0", "sword_0_v2", "sword_0_v3"],
		["sword_00", "sword_00_v2", "sword_00_v3"],
		["sword_1", "sword_1_v2", "sword_1_v3"],
		["sword_canyon_burst", "sword_2_v2", "sword_2_v3", "new_ink_kanji_slash", "new_bagua_impale"],
		["sword_3", "sword_3_v2", "sword_3_v3", "new_blood_eclipse_fissure", "new_time_freeze_cut"],
	],
	"fist": [
		["fist_0", "fist_0_v2", "fist_0_v3"],
		["fist_00", "fist_00_v2", "fist_00_v3"],
		["fist_1", "fist_1_v2", "fist_1_v3"],
		["fist_2", "fist_2_v2", "fist_2_v3"],
		["fist_3", "fist_3_v2", "fist_3_v3", "new_buddha_palm_ult", "new_sky_pillar_wrath", "new_spirit_dragon_fist"],
	],
	"hidden": [
		["hidden_0", "hidden_0_v2", "hidden_0_v3"],
		["hidden_00", "hidden_00_v2", "hidden_00_v3"],
		["hidden_1", "hidden_1_v2", "hidden_1_v3"],
		["hidden_2", "hidden_2_v2", "hidden_2_v3"],
		["hidden_3", "hidden_3_v2", "hidden_3_v3", "new_pentagram_seal", "new_talisman_chains"],
	],
}

static var _db_loaded := false
static var _skills_by_id: Dictionary = {}
static var _all_skill_ids: Array[String] = []

var speed_multiplier := 1.50
var geometry: PRVfxGeometryRenderer
var advanced: PRVfxAdvancedRenderer

var _fx: Node = null
var _hero: Node = null
var _boss: Node = null
var _backdrop: Node = null

var _world_time := 0.0
var _active: Dictionary = {}
var _last_hit_pt := Vector2.ZERO
var _last_hit_sfx_ms: int = 0
var _sfx_cooldown_ms: Dictionary = {}
var _hit_chain_idx: int = 0


func _ready() -> void:
	ensure_loaded()
	geometry = PRVfxGeometryRenderer.new()
	advanced = PRVfxAdvancedRenderer.new()
	add_child(geometry)
	add_child(advanced)


static func ensure_loaded() -> void:
	if _db_loaded:
		return
	_db_loaded = true
	_skills_by_id.clear()
	_all_skill_ids.clear()
	if not FileAccess.file_exists(JSON_PATH):
		push_warning("VfxTimelinePlayer: missing %s" % JSON_PATH)
		return
	var txt := FileAccess.get_file_as_string(JSON_PATH)
	var parsed: Variant = JSON.parse_string(txt)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("VfxTimelinePlayer: invalid JSON in %s" % JSON_PATH)
		return
	var data: Dictionary = parsed
	var arr: Array = data.get("skills", [])
	for raw in arr:
		if typeof(raw) == TYPE_DICTIONARY:
			var sk: Dictionary = raw
			var sid := String(sk.get("id", ""))
			if sid != "":
				_skills_by_id[sid] = sk
				_all_skill_ids.append(sid)


static func get_all_skill_ids() -> Array[String]:
	ensure_loaded()
	return _all_skill_ids.duplicate()


static func get_skill_data(skill_id: String) -> Dictionary:
	ensure_loaded()
	return _skills_by_id.get(skill_id, {})


static func pick_skill_id_for_combo(combo_id: String, dominant_suit: int) -> String:
	ensure_loaded()
	var disp := "sword"
	if dominant_suit == 1:
		disp = "fist"
	elif dominant_suit == 2:
		disp = "hidden"
	var tier_idx := clampi(int(COMBO_TIER_MAP.get(combo_id, 0)), 0, 4)
	var tiers: Array = DISCIPLINE_TIERS.get(disp, DISCIPLINE_TIERS["sword"])
	var pool: Array = tiers[tier_idx]
	if pool.is_empty():
		return "sword_0"
	var chosen := String(pool[randi() % pool.size()])
	if _skills_by_id.has(chosen):
		return chosen
	return String(pool[0])


func bind_actors(fx_node: Node, hero_node: Node, boss_node: Node, backdrop_node: Node) -> void:
	_fx = fx_node
	_hero = hero_node
	_boss = boss_node
	_backdrop = backdrop_node


func is_playing() -> bool:
	return not _active.is_empty()


func start_skill_by_id(skill_id: String, origin: Vector2, boss_center: Vector2, is_crit: bool = false) -> Dictionary:
	ensure_loaded()
	if not _active.is_empty():
		_finish_active()

	var sk: Dictionary = _skills_by_id.get(skill_id, {})
	if sk.is_empty():
		if _all_skill_ids.is_empty():
			return {}
		sk = _skills_by_id[_all_skill_ids[0]]

	var pal := PRVfxPaletteUtil.get_preset(sk.get("palette", "platinum"))
	var tgt := PRVfxPaletteUtil.rand_boss_pt(boss_center, _last_hit_pt)
	_last_hit_pt = tgt
	var ang := (tgt - origin).angle() + randf_range(-0.14, 0.14)
	var vp := get_viewport().get_visible_rect().size if get_viewport() != null else Vector2(1920, 1080)
	var sw := maxf(vp.x, 1920.0)
	var sh := maxf(vp.y, 1080.0)

	var events: Array = (sk.get("events", []) as Array).duplicate(true)
	events.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a.get("t", 0.0)) < float(b.get("t", 0.0)))

	var dur := maxf(0.35, float(sk.get("duration", 1.2)))
	var dom_raw: Variant = sk.get("domain", "")
	var domain := "" if dom_raw == null else String(dom_raw)
	var disp_raw: Variant = sk.get("discipline", "sword")
	var disp := "sword" if disp_raw == null else String(disp_raw)

	if is_instance_valid(_hero):
		var hero_disp := disp if disp in ["sword", "fist", "hidden"] else "sword"
		if _hero.has_method("set_palette"):
			_hero.call("set_palette", hero_disp, pal["core"], pal["edge"], pal["accent"])

	if is_instance_valid(_backdrop) and domain != "" and domain != "normal" and _backdrop.has_method("trigger_domain"):
		_backdrop.call("trigger_domain", domain, dur / maxf(0.5, speed_multiplier) + 0.55)
		_play_event_sfx("domain_shift", -9.0, 1.0, 220)

	_hit_chain_idx = 0

	_active = {
		"id": String(sk.get("id", skill_id)),
		"name": String(sk.get("name", skill_id)),
		"disp": disp,
		"category": String(sk.get("category", "attack")),
		"dur": dur,
		"t": 0.0,
		"cursor": 0,
		"events": events,
		"palette": pal,
		"is_crit": is_crit,
		"ctx": {
			"origin": origin,
			"boss_center": boss_center,
			"target": tgt,
			"angle": ang,
			"sw": sw,
			"sh": sh,
		},
	}
	return pal


func _process(delta: float) -> void:
	_world_time += delta
	var dt := delta * speed_multiplier

	if is_instance_valid(geometry):
		geometry.step(dt)
	if is_instance_valid(advanced):
		advanced.step(dt)

	if _active.is_empty():
		return

	_active["t"] = float(_active["t"]) + dt
	var cur_t := float(_active["t"])
	var events: Array = _active["events"]
	var cursor: int = int(_active["cursor"])

	while cursor < events.size():
		var ev: Dictionary = events[cursor]
		if cur_t < float(ev.get("t", 0.0)):
			break
		_dispatch_event(ev)
		cursor += 1
	_active["cursor"] = cursor

	if cur_t >= float(_active["dur"]):
		_finish_active()


func _dispatch_event(ev: Dictionary) -> void:
	var ev_type := String(ev.get("type", ""))
	if ev_type == "":
		return
	var pal: Dictionary = _active["palette"]
	var ctx: Dictionary = _active["ctx"]
	var core: Color = pal.get("core", Color.WHITE)
	var edge := PRVfxPaletteUtil.live_edge(pal, _world_time)
	var acc := PRVfxPaletteUtil.live_accent(pal, _world_time)

	# Phát SFX sáng sắc đồng bộ chính xác theo từng loại Event trong Timeline
	_play_timeline_event_sfx(ev_type, ev)

	# 1. Geometry Renderer (20+ types)
	if is_instance_valid(geometry) and geometry.spawn_event(ev_type, ev, ctx, pal, _world_time):
		if ev_type in ["crescent", "rift", "claw_slash"] and is_instance_valid(_backdrop) and _backdrop.has_method("slice_leaves_near"):
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
			_backdrop.call("slice_leaves_near", pt.x, pt.y, 190.0, float(ev.get("angle", 0.0)))
		elif ev_type in ["ground_fissure", "ground_impale", "sky_pillar"] and is_instance_valid(_backdrop):
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
			if _backdrop.has_method("add_ground_decal"):
				_backdrop.call("add_ground_decal", pt.x, 584.0, 110.0, edge * 0.45, 2.2)
			if _backdrop.has_method("spawn_ground_dust"):
				_backdrop.call("spawn_ground_dust", pt.x, 580.0, 10, false, Color(0.45, 0.55, 0.52))
		return

	# 2. Advanced Renderer (24+ types)
	if is_instance_valid(advanced) and advanced.spawn_event(ev_type, ev, ctx, pal, _world_time):
		if ev_type in ["buddha_palm", "giant_sky_sword", "twin_palm_clap"] and is_instance_valid(_backdrop):
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
			if _backdrop.has_method("add_ground_decal"):
				_backdrop.call("add_ground_decal", pt.x, 585.0, 145.0, edge * 0.4, 2.6)
			if _backdrop.has_method("spawn_ground_dust"):
				_backdrop.call("spawn_ground_dust", pt.x, 580.0, 16, false, Color(0.50, 0.58, 0.54))
		return

	# 3. System / Actor / Compositor / Shatter / Camera 2.0 Events
	match ev_type:
		"hero_pose":
			if is_instance_valid(_hero):
				if bool(ev.get("afterimage", false)) and _hero.has_method("spawn_afterimage"):
					_hero.call("spawn_afterimage")
				if ev.has("stance"):
					_hero.set("stance", String(ev["stance"]))
				if ev.has("dash_x"):
					_hero.set("target_dash_x", float(ev["dash_x"]))
				if ev.has("dash_y"):
					_hero.set("target_dash_y", float(ev["dash_y"]))
				if ev.has("sword_scale"):
					_hero.set("sword_scale", float(ev["sword_scale"]))
				if ev.has("hand_tear"):
					_hero.set("hand_tear", bool(ev["hand_tear"]))
				if ev.has("hand_lightning"):
					_hero.set("hand_lightning", bool(ev["hand_lightning"]))

		"boss_hit":
			var boss_c: Vector2 = ctx["boss_center"]
			var hp := PRVfxPaletteUtil.rand_boss_pt(boss_c, _last_hit_pt)
			_last_hit_pt = hp
			ctx["target"] = hp
			var pwr := float(ev.get("power", 1.2))
			var is_fin := bool(ev.get("is_finisher", false))
			var scars := int(ev.get("scars", 2 if is_fin else 1))
			var scar_c := Color(String(ev["scar_color"])) if ev.has("scar_color") and String(ev["scar_color"]) != "" else edge
			if is_instance_valid(_boss) and _boss.has_method("on_hit"):
				_boss.call("on_hit", scar_c, scars, pwr)
			if is_instance_valid(_fx) and _fx.get("shake") != null:
				_fx.get("shake").add_trauma(clampf(0.16 + pwr * 0.08 + (0.22 if is_fin else 0.0), 0.14, 0.65))
			_play_synced_hit_sfx(pwr, is_fin)
			boss_hit.emit(is_fin, pwr, hp)

		"bamboo_blast":
			if is_instance_valid(_backdrop) and _backdrop.has_method("push_bamboo_blast"):
				var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
				_backdrop.call("push_bamboo_blast", pt.x, float(ev.get("force", 1.8)), bool(ev.get("dir_right", false)))

		"hit_stop":
			var dur := float(ev.get("duration", 0.055))
			if is_instance_valid(_fx):
				if bool(ev.get("impact_frame", false)) and _fx.has_method("trigger_impact_frame"):
					_fx.call("trigger_impact_frame", dur + 0.055)
				if float(ev.get("chromatic", 0.0)) > 0.0 and _fx.has_method("trigger_chromatic_pulse"):
					_fx.call("trigger_chromatic_pulse", float(ev.get("chromatic", 0.85)))
				if _fx.get("hit_stop") != null:
					_fx.get("hit_stop").freeze(minf(dur, 0.09))

		"screen_flash":
			if is_instance_valid(_fx) and _fx.has_method("screen_flash"):
				_fx.call("screen_flash", core, clampf(float(ev.get("alpha", 0.35)), 0.08, 0.65))

		"letterbox":
			if is_instance_valid(_fx) and _fx.has_method("set_letterbox"):
				_fx.call("set_letterbox", float(ev.get("px", 0.0)))

		"camera_action":
			if is_instance_valid(_fx):
				if _fx.has_method("trigger_camera_action"):
					_fx.call("trigger_camera_action", float(ev.get("zoom", 1.0)), float(ev.get("roll", 0.0)), float(ev.get("speedlines", 0.0)))

		"split_screen":
			if is_instance_valid(_fx) and _fx.has_method("set_compositor_split"):
				var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
				_fx.call("set_compositor_split", pt, float(ev.get("angle", float(ctx["angle"]))), float(ev.get("strength", 1.2)), core, edge, acc, float(ev.get("fade_rate", 1.35)))

		"blackhole_warp":
			if is_instance_valid(_fx) and _fx.has_method("set_compositor_blackhole"):
				var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
				_fx.call("set_compositor_blackhole", pt, float(ev.get("strength", 1.0)), float(ev.get("spin_speed", 4.5)), core, edge)

		"spiral_rip":
			if is_instance_valid(_fx) and _fx.has_method("set_compositor_spiral_rip"):
				var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
				_fx.call("set_compositor_spiral_rip", pt, float(ev.get("strength", 1.0)), float(ev.get("spin_speed", 5.5)), core, edge, float(ev.get("fade_rate", 1.15)))

		"local_twist":
			if is_instance_valid(_fx) and _fx.has_method("set_compositor_local_twist"):
				var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
				_fx.call("set_compositor_local_twist", pt, float(ev.get("radius", 240.0)), float(ev.get("spin_dir", 1.0)), float(ev.get("duration", 0.75)), core, edge)

		"multi_dir_rip":
			if is_instance_valid(_fx) and _fx.has_method("set_compositor_multi_rip"):
				var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
				_fx.call("set_compositor_multi_rip", pt, int(ev.get("dirs", 6)), float(ev.get("strength", 1.0)), float(ev.get("duration", 0.75)), core, edge)

		"time_freeze":
			if is_instance_valid(_fx) and _fx.has_method("trigger_time_freeze"):
				_fx.call("trigger_time_freeze", float(ev.get("duration", 0.9)))

		"polygon_shatter":
			if is_instance_valid(_fx) and _fx.has_method("trigger_polygon_shatter"):
				var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
				_fx.call("trigger_polygon_shatter", pt, int(ev.get("count", 28)), float(ev.get("max_r", 640.0)), float(ev.get("boost", 1.25)), core, edge, float(ev.get("duration", 0.95)))

		"boost_shatter":
			if is_instance_valid(_fx) and _fx.has_method("boost_polygon_shatter"):
				_fx.call("boost_polygon_shatter", float(ev.get("boost", 1.65)), float(ev.get("duration", 0.95)))

		"flying_chunks":
			if is_instance_valid(_fx) and _fx.has_method("trigger_flying_chunks"):
				var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
				_fx.call("trigger_flying_chunks", pt, int(ev.get("count", 36)), edge, bool(ev.get("dir_right", true)), float(ev.get("duration", 1.45)))


func _play_event_sfx(sfx_id: String, vol_db: float = -8.0, pitch: float = 1.0, min_gap_ms: int = 55) -> void:
	var now_ms := Time.get_ticks_msec()
	var prev_ms: int = int(_sfx_cooldown_ms.get(sfx_id, 0))
	if now_ms - prev_ms < min_gap_ms:
		return
	_sfx_cooldown_ms[sfx_id] = now_ms
	var audio := get_node_or_null("/root/AudioMan")
	if audio != null and audio.has_method("play_sfx"):
		audio.call("play_sfx", sfx_id, "SFX", vol_db, pitch)


func _play_timeline_event_sfx(ev_type: String, ev: Dictionary) -> void:
	var chain_pitch := clampf(1.0 + float(_hit_chain_idx % 8) * 0.055, 0.92, 1.48)
	match ev_type:
		"hero_pose":
			if bool(ev.get("afterimage", false)):
				_play_event_sfx("afterimage_pop", -11.0, chain_pitch, 70)
			var st := String(ev.get("stance", ""))
			if st == "charge":
				_play_event_sfx("charge_thunder" if bool(ev.get("hand_lightning", false)) else "charge_qi", -10.5, 1.0, 160)
			elif st == "leap" or st == "strike":
				_play_event_sfx("dash_whoosh", -11.5, 1.05, 110)
		"crescent", "giant_overhead_cleave":
			_play_event_sfx("sword_slash", -7.5, chain_pitch, 60)
		"ink_brush_slash", "ink_slash":
			_play_event_sfx("ink_brush", -8.0, chain_pitch, 70)
		"rift", "split_screen", "multi_dir_rip":
			_play_event_sfx("space_rift", -7.0, 1.0, 90)
		"giant_sky_sword":
			_play_event_sfx("greatsword_slam", -6.0, 1.0, 160)
		"caro_grid_slash":
			_play_event_sfx("grid_cut", -7.5, chain_pitch, 50)
		"wind_cone":
			_play_event_sfx("fist_boom", -8.0, chain_pitch, 65)
		"lightning_bolt", "crackle_chain", "thunder_wall":
			_play_event_sfx("thunder_clap", -7.5, chain_pitch, 75)
		"lightning_gather":
			_play_event_sfx("charge_thunder", -9.5, 1.0, 120)
		"sky_pillar", "sky_pillar_barrage":
			_play_event_sfx("sky_pillar_beam", -7.5, chain_pitch, 90)
		"buddha_palm":
			_play_event_sfx("temple_bell", -6.5, 1.0, 180)
		"horizontal_palm_barrage":
			_play_event_sfx("palm_thud", -8.5, chain_pitch, 55)
		"twin_palm_clap":
			_play_event_sfx("twin_clap", -6.5, 1.0, 140)
		"projectile_volley", "sky_rain", "fan_3layer", "swarm_spiral_barrage", "phantom_shuriken_blitz":
			_play_event_sfx("kunai_throw", -9.0, chain_pitch, 60)
		"zigzag_volley":
			_play_event_sfx("zigzag_snap", -8.5, chain_pitch, 55)
		"nested_orbits":
			_play_event_sfx("orbit_lock", -8.5, chain_pitch, 75)
		"tethered_fan_slashes":
			_play_event_sfx("fan_saw_spin", -8.5, chain_pitch, 80)
		"spectral_chains", "chain_seal":
			_play_event_sfx("chain_rattle", -8.0, 1.0, 100)
		"bagua_array", "pentagram_array":
			_play_event_sfx("rune_gong", -8.0, 1.0, 140)
		"talisman_seal":
			_play_event_sfx("talisman_flutter", -9.5, 1.05, 90)
		"talisman_twist":
			_play_event_sfx("talisman_twist", -8.5, 1.0, 110)
		"dragon_surge", "dragon_scatter":
			_play_event_sfx("dragon_roar", -7.5, 1.0, 150)
		"ground_fissure", "ground_impale":
			_play_event_sfx("earth_shatter", -7.5, 1.0, 110)
		"shield_dome":
			_play_event_sfx("shield_crack" if bool(ev.get("cracked", false)) else "shield_hum", -7.5, 1.0, 120)
		"heal_orbs", "lotus_bloom":
			_play_event_sfx("heal_chime", -7.5, 1.0, 150)
		"polygon_shatter", "boost_shatter", "flying_chunks":
			_play_event_sfx("glass_shatter", -6.5, 1.0, 110)
		"time_freeze":
			_play_event_sfx("time_stop", -7.5, 1.0, 160)
		"kanji_impact":
			_play_event_sfx("taiko_drum", -7.0, 1.05, 110)
		"hit_stop":
			if bool(ev.get("impact_frame", false)):
				_play_event_sfx("hitstop_bass", -8.0, 1.0, 90)
		"claw_slash":
			_play_event_sfx("sword_slash", -7.5, 0.92, 70)


func _play_synced_hit_sfx(power: float, is_finisher: bool) -> void:
	var now_ms := Time.get_ticks_msec()
	if not is_finisher and (now_ms - _last_hit_sfx_ms < 58):
		return
	_last_hit_sfx_ms = now_ms
	_hit_chain_idx += 1
	var pitch := clampf(1.0 + float((_hit_chain_idx - 1) % 7) * 0.055, 0.95, 1.42)
	var audio := get_node_or_null("/root/AudioMan")
	if audio == null or not audio.has_method("play_sfx"):
		return
	var disp := String(_active.get("disp", "sword"))
	var is_crit := bool(_active.get("is_crit", false))
	if disp == "sword":
		audio.call("play_sfx", "sword_slash", "SFX", -6.5 if is_finisher else -9.5, pitch)
		audio.call("play_sfx", "crit" if (is_finisher and is_crit) else "boss_hit", "SFX", -5.5 if is_finisher else -9.5, pitch)
	elif disp == "fist":
		audio.call("play_sfx", "boss_hit", "SFX", -5.5 if is_finisher else -8.5, pitch)
		if is_finisher and power >= 2.6:
			audio.call("play_sfx", "thunder_clap", "SFX", -6.5, 1.05)
		if is_finisher and is_crit:
			audio.call("play_sfx", "crit", "SFX", -5.5, 1.1)
	else:
		audio.call("play_sfx", "kunai_throw", "SFX", -7.0 if is_finisher else -10.0, pitch)
		audio.call("play_sfx", "crit" if (is_finisher and is_crit) else "boss_hit", "SFX", -5.5 if is_finisher else -9.5, pitch)


func _finish_active() -> void:
	_active.clear()
	if is_instance_valid(_hero) and _hero.has_method("reset_to_idle"):
		_hero.call("reset_to_idle")
	if is_instance_valid(_fx):
		if _fx.has_method("set_letterbox"):
			_fx.call("set_letterbox", 0.0)
		if _fx.has_method("clear_compositor"):
			_fx.call("clear_compositor")
		if _fx.has_method("trigger_camera_action"):
			_fx.call("trigger_camera_action", 1.0, 0.0, 0.0)
	skill_finished.emit()
