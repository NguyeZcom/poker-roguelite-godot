class_name PRVfxPaletteUtil
extends RefCounted
## 9 Bảng màu chuẩn HTML v1.4 + Live Chromatic Hue Shift + Hệ thống 8 Anchor 1920x1080.

const PRESETS := {
	"jade": {"core": Color("#ecfdf5"), "edge": Color("#10b981"), "accent": Color("#38bdf8"), "chromatic": true},
	"thunder": {"core": Color("#fefce8"), "edge": Color("#facc15"), "accent": Color("#a855f7"), "chromatic": true},
	"crimson": {"core": Color("#fff1f2"), "edge": Color("#f43f5e"), "accent": Color("#fb923c"), "chromatic": true},
	"lotus": {"core": Color("#fdf2f8"), "edge": Color("#ec4899"), "accent": Color("#a855f7"), "chromatic": true},
	"abyss": {"core": Color("#eff6ff"), "edge": Color("#6366f1"), "accent": Color("#06b6d4"), "chromatic": true},
	"platinum": {"core": Color("#ffffff"), "edge": Color("#38bdf8"), "accent": Color("#818cf8"), "chromatic": false},
	"frost": {"core": Color("#f0f9ff"), "edge": Color("#38bdf8"), "accent": Color("#22d3ee"), "chromatic": false},
	"ink": {"core": Color("#f8fafc"), "edge": Color("#1e293b"), "accent": Color("#f43f5e"), "chromatic": false},
	"gold": {"core": Color("#fefce8"), "edge": Color("#f59e0b"), "accent": Color("#fde047"), "chromatic": true},
}


static func get_preset(name_or_dict: Variant) -> Dictionary:
	if typeof(name_or_dict) == TYPE_DICTIONARY:
		var d: Dictionary = name_or_dict
		return {
			"core": Color(String(d.get("core", "#ffffff"))),
			"edge": Color(String(d.get("edge", "#38bdf8"))),
			"accent": Color(String(d.get("accent", "#818cf8"))),
			"chromatic": bool(d.get("chromatic", false)),
		}
	var key := String(name_or_dict)
	if PRESETS.has(key):
		return (PRESETS[key] as Dictionary).duplicate()
	return (PRESETS["platinum"] as Dictionary).duplicate()


static func shift_hue(col: Color, deg_delta: float, min_sat: float = 0.0) -> Color:
	var h := fposmod(col.h + deg_delta / 360.0, 1.0)
	var s := maxf(col.s, min_sat)
	return Color.from_hsv(h, s, col.v, col.a)


static func live_edge(pal: Dictionary, world_time: float, phase_deg: float = 0.0) -> Color:
	var c: Color = pal.get("edge", Color("#38bdf8"))
	if bool(pal.get("chromatic", false)):
		return shift_hue(c, fmod(world_time * 95.0 + phase_deg, 360.0), 0.55)
	return c


static func live_accent(pal: Dictionary, world_time: float, phase_deg: float = 0.0) -> Color:
	var c: Color = pal.get("accent", Color("#818cf8"))
	if bool(pal.get("chromatic", false)):
		return shift_hue(c, fmod(world_time * 115.0 + 48.0 + phase_deg, 360.0), 0.55)
	return c


static func resolve_color(pal: Dictionary, ev: Dictionary, world_time: float, default_slot: String = "edge") -> Color:
	var ov_raw: Variant = ev.get("color_override", null)
	if typeof(ov_raw) == TYPE_STRING and String(ov_raw) != "":
		return Color(String(ov_raw))
	if typeof(ov_raw) == TYPE_DICTIONARY:
		var od: Dictionary = ov_raw
		var hex := String(od.get("edge", od.get("core", "")))
		if hex != "":
			return Color(hex)
	var slot_raw: Variant = ev.get("color_slot", default_slot)
	var slot := default_slot if typeof(slot_raw) != TYPE_STRING else String(slot_raw)
	if slot == "core":
		return pal.get("core", Color.WHITE)
	if slot == "accent":
		return live_accent(pal, world_time)
	return live_edge(pal, world_time)


static func rand_boss_pt(boss_center: Vector2, last_pt: Vector2) -> Vector2:
	var best := boss_center
	var best_dist := -1.0
	for _i in range(8):
		var cand := boss_center + Vector2(randf_range(-175.0, 175.0), randf_range(-135.0, 125.0))
		if last_pt == Vector2.ZERO:
			return cand
		var d := cand.distance_to(last_pt)
		if d >= 110.0:
			return cand
		if d > best_dist:
			best_dist = d
			best = cand
	return best


static func resolve_anchor(anchor_name: String, ctx: Dictionary, ev: Dictionary = {}) -> Vector2:
	var hero_pos: Vector2 = ctx.get("origin", Vector2(490.0, 445.0))
	var boss_pos: Vector2 = ctx.get("boss_center", Vector2(1260.0, 460.0))
	var tgt_pos: Vector2 = ctx.get("target", boss_pos)
	var sw: float = float(ctx.get("sw", 1920.0))
	var sh: float = float(ctx.get("sh", 1080.0))

	var base := tgt_pos
	match anchor_name:
		"hero":
			base = hero_pos
		"hero_sky":
			base = Vector2(hero_pos.x, maxf(95.0, hero_pos.y - 260.0))
		"boss":
			base = tgt_pos
		"boss_center":
			base = boss_pos
		"boss_sky":
			base = Vector2(boss_pos.x, maxf(80.0, boss_pos.y - 310.0))
		"center":
			base = Vector2((hero_pos.x + boss_pos.x) * 0.5, (hero_pos.y + boss_pos.y) * 0.5 - 30.0)
		"top_center":
			base = Vector2(sw * 0.50, sh * 0.24)
		"combo_table":
			base = Vector2(1700.0, 320.0)
		_:
			base = tgt_pos

	var ox := float(ev.get("x_offset", 0.0))
	var oy := float(ev.get("y_offset", 0.0))
	return base + Vector2(ox, oy)
