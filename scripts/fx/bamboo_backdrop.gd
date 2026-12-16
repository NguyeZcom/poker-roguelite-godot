class_name PRBambooBackdrop
extends Control
## Rừng Trúc 2.0 & 6 Lãnh Địa Kiến Trúc (port 1:1 từ Animation - v2.html v1.4).
## Gồm: 7 bảng màu Lãnh Địa (normal + 6 domain), tháp chùa cổ (drawPagodaSilhouette),
## kiếm trận khổng lồ (drawSwordDomainBlades), Nhật thực Huyết Nguyệt (blade_domain),
## trận pháp Thái Cực trên trời (spell_domain), vật lý lò xo 3 lớp trúc,
## vết nứt đất (ground_decal), bụi đất (ground_dust), và chém đôi lá trúc (slice_leaves_near).

const DOMAIN_THEMES := {
	"normal": {
		"sky_top": Color("#040d14"), "sky_mid": Color("#0a222c"), "sky_bot": Color("#12383c"),
		"moon_core": Color("#fef9c3"), "moon_glow": Color(0.73, 0.90, 0.99, 0.36),
		"far_mount": Color("#071b22"), "mist": Color(0.20, 0.83, 0.60, 0.14),
		"bamboo_far": Color("#06191d"), "bamboo_mid": Color("#0b2e2a"), "bamboo_edge": Color("#14532d"),
		"bamboo_fg": Color("#031012"), "ground_top": Color("#0a2520"), "ground_bot": Color("#051414"),
		"leaf": Color("#34d399"),
	},
	"sword_domain": {
		"sky_top": Color("#021614"), "sky_mid": Color("#06312c"), "sky_bot": Color("#0d4a40"),
		"moon_core": Color("#d1fae5"), "moon_glow": Color(0.06, 0.73, 0.51, 0.55),
		"far_mount": Color("#04201c"), "mist": Color(0.06, 0.73, 0.51, 0.25),
		"bamboo_far": Color("#031b17"), "bamboo_mid": Color("#07342c"), "bamboo_edge": Color("#10b981"),
		"bamboo_fg": Color("#02100d"), "ground_top": Color("#062e26"), "ground_bot": Color("#031714"),
		"leaf": Color("#34d399"),
	},
	"fist_domain": {
		"sky_top": Color("#0a041a"), "sky_mid": Color("#1b0d3b"), "sky_bot": Color("#2c1654"),
		"moon_core": Color("#fef08a"), "moon_glow": Color(0.98, 0.80, 0.08, 0.50),
		"far_mount": Color("#120929"), "mist": Color(0.66, 0.33, 0.97, 0.24),
		"bamboo_far": Color("#100824"), "bamboo_mid": Color("#1e1040"), "bamboo_edge": Color("#a855f7"),
		"bamboo_fg": Color("#090316"), "ground_top": Color("#1c0e38"), "ground_bot": Color("#0c061c"),
		"leaf": Color("#facc15"),
	},
	"hidden_domain": {
		"sky_top": Color("#02030e"), "sky_mid": Color("#090d29"), "sky_bot": Color("#151a45"),
		"moon_core": Color("#e0f2fe"), "moon_glow": Color(0.22, 0.74, 0.97, 0.48),
		"far_mount": Color("#05071c"), "mist": Color(0.55, 0.36, 0.96, 0.22),
		"bamboo_far": Color("#040617"), "bamboo_mid": Color("#0c1030"), "bamboo_edge": Color("#6366f1"),
		"bamboo_fg": Color("#02030d"), "ground_top": Color("#0a0f2b"), "ground_bot": Color("#040716"),
		"leaf": Color("#38bdf8"),
	},
	"blade_domain": {
		"sky_top": Color("#160206"), "sky_mid": Color("#330510"), "sky_bot": Color("#520a19"),
		"moon_core": Color("#040103"), "moon_glow": Color(0.96, 0.25, 0.37, 0.72),
		"far_mount": Color("#20040b"), "mist": Color(0.96, 0.25, 0.37, 0.28),
		"bamboo_far": Color("#1a0308"), "bamboo_mid": Color("#2f0711"), "bamboo_edge": Color("#f43f5e"),
		"bamboo_fg": Color("#110105"), "ground_top": Color("#2b060f"), "ground_bot": Color("#140307"),
		"leaf": Color("#fb7185"),
	},
	"spell_domain": {
		"sky_top": Color("#140f03"), "sky_mid": Color("#2e2107"), "sky_bot": Color("#47330c"),
		"moon_core": Color("#fef9c3"), "moon_glow": Color(0.98, 0.80, 0.08, 0.62),
		"far_mount": Color("#211705"), "mist": Color(0.96, 0.62, 0.04, 0.24),
		"bamboo_far": Color("#1b1304"), "bamboo_mid": Color("#302309"), "bamboo_edge": Color("#eab308"),
		"bamboo_fg": Color("#120c02"), "ground_top": Color("#291e07"), "ground_bot": Color("#140f03"),
		"leaf": Color("#fde047"),
	},
	"boss_domain": {
		"sky_top": Color("#120307"), "sky_mid": Color("#290814"), "sky_bot": Color("#3b0d1f"),
		"moon_core": Color("#fca5a5"), "moon_glow": Color(0.94, 0.27, 0.27, 0.55),
		"far_mount": Color("#1c050d"), "mist": Color(0.94, 0.27, 0.27, 0.24),
		"bamboo_far": Color("#17040a"), "bamboo_mid": Color("#2b0914"), "bamboo_edge": Color("#dc2626"),
		"bamboo_fg": Color("#0e0206"), "ground_top": Color("#240710"), "ground_bot": Color("#110308"),
		"leaf": Color("#f87171"),
	},
}

var _time := 0.0
var _wind_force := 0.0
var _domain_active := ""
var _domain_timer := 0.0
var _domain_alpha := 0.0

var _bamboo_far: Array = []
var _bamboo_mid: Array = []
var _bamboo_fg: Array = []
var _leaves: Array = []
var _sliced_leaves: Array = []
var _lanterns: Array = []
var _bg_swords: Array = []
var _ground_decals: Array = []
var _ground_dust: Array = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_init_forest()


func _init_forest() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261217

	_bamboo_far.clear()
	for i in range(28):
		_bamboo_far.append({
			"x": rng.randf_range(0.0, 1920.0),
			"w": rng.randf_range(7.0, 14.0),
			"lean": rng.randf_range(-0.07, 0.07),
			"phase": rng.randf_range(0.0, TAU),
			"nodes": rng.randi_range(6, 9),
			"bend": 0.0, "bend_vel": 0.0,
		})

	_bamboo_mid.clear()
	for i in range(22):
		var bx := (float(i) / 22.0) * 1920.0 + rng.randf_range(-40.0, 40.0)
		_bamboo_mid.append({
			"x": bx,
			"w": rng.randf_range(15.0, 27.0),
			"lean": rng.randf_range(-0.06, 0.06),
			"phase": rng.randf_range(0.0, TAU),
			"nodes": rng.randi_range(5, 8),
			"bend": 0.0, "bend_vel": 0.0,
		})

	_bamboo_fg.clear()
	for i in range(6):
		var side_x := rng.randf_range(-10.0, 140.0) if i < 3 else rng.randf_range(1780.0, 1930.0)
		_bamboo_fg.append({
			"x": side_x,
			"w": rng.randf_range(34.0, 52.0),
			"lean": rng.randf_range(-0.09, 0.09),
			"phase": rng.randf_range(0.0, TAU),
			"nodes": rng.randi_range(4, 6),
			"bend": 0.0, "bend_vel": 0.0,
		})

	_leaves.clear()
	for i in range(44):
		_leaves.append({
			"x": rng.randf_range(0.0, 1920.0),
			"y": rng.randf_range(0.0, 820.0),
			"vx": rng.randf_range(-34.0, -10.0),
			"vy": rng.randf_range(14.0, 38.0),
			"rot": rng.randf_range(0.0, TAU),
			"rot_spd": rng.randf_range(-2.2, 2.2),
			"size": rng.randf_range(8.0, 15.0),
			"phase": rng.randf_range(0.0, TAU),
		})

	_lanterns.clear()
	for i in range(11):
		_lanterns.append({
			"x": rng.randf_range(180.0, 1740.0),
			"y": rng.randf_range(120.0, 510.0),
			"size": rng.randf_range(5.0, 10.0),
			"phase": rng.randf_range(0.0, TAU),
		})

	_bg_swords.clear()
	for i in range(16):
		_bg_swords.append({
			"x": rng.randf_range(120.0, 1800.0),
			"y": rng.randf_range(430.0, 585.0),
			"h": rng.randf_range(120.0, 250.0),
			"w": rng.randf_range(12.0, 22.0),
			"tilt": rng.randf_range(-0.22, 0.22),
		})


func trigger_domain(domain_id: String, duration: float = 2.6) -> void:
	if domain_id == "" or domain_id == "normal":
		_domain_timer = 0.0
		return
	if not DOMAIN_THEMES.has(domain_id):
		return
	_domain_active = domain_id
	_domain_timer = maxf(_domain_timer, duration)


func trigger_wind(strength: float = 0.65) -> void:
	_wind_force = clampf(_wind_force + strength, -1.8, 1.8)


func push_bamboo_blast(origin_x: float, force: float = 1.6, directional_right: bool = false) -> void:
	for layer in [_bamboo_far, _bamboo_mid, _bamboo_fg]:
		var scale_f := 0.45 if layer == _bamboo_far else (1.0 if layer == _bamboo_mid else 1.35)
		for b in layer:
			var dist := float(b["x"]) - origin_x
			var sign_dir := 1.0 if directional_right else (1.0 if dist >= 0.0 else -1.0)
			var falloff := 1.0 if directional_right else clampf(1.0 - absf(dist) / 1400.0, 0.18, 1.0)
			b["bend_vel"] = float(b["bend_vel"]) + sign_dir * force * falloff * scale_f * 2.2
	trigger_wind(force * 0.42 if directional_right else force * 0.25)


func add_ground_decal(x: float, y: float, radius: float = 95.0, col: Color = Color(0.12, 0.05, 0.03), dur: float = 2.4) -> void:
	if _ground_decals.size() > 14:
		_ground_decals.pop_front()
	_ground_decals.append({
		"x": x, "y": maxf(y, 578.0), "r": radius, "color": col,
		"life": dur, "max_life": dur, "seed": randi() % 1000,
	})


func spawn_ground_dust(x: float, y: float, count: int = 12, dir_right: bool = false, col: Color = Color(0.45, 0.56, 0.50)) -> void:
	var n := mini(count, 24)
	for _i in range(n):
		if _ground_dust.size() > 64:
			_ground_dust.pop_front()
		var vx := randf_range(120.0, 420.0) if dir_right else randf_range(-260.0, 260.0)
		_ground_dust.append({
			"x": x + randf_range(-40.0, 40.0),
			"y": maxf(y, 572.0) + randf_range(-10.0, 14.0),
			"vx": vx, "vy": randf_range(-140.0, -35.0),
			"r": randf_range(8.0, 22.0), "color": col,
			"life": randf_range(0.45, 0.90), "max_life": 0.90,
		})


func slice_leaves_near(cx: float, cy: float, radius: float, slash_angle: float) -> void:
	var r2 := radius * radius
	for lf in _leaves:
		var dx := float(lf["x"]) - cx
		var dy := float(lf["y"]) - cy
		if dx * dx + dy * dy <= r2:
			if _sliced_leaves.size() < 40:
				var nx := -sin(slash_angle)
				var ny := cos(slash_angle)
				for half_dir in [-1.0, 1.0]:
					_sliced_leaves.append({
						"x": float(lf["x"]), "y": float(lf["y"]),
						"vx": nx * half_dir * randf_range(95.0, 185.0) + cos(slash_angle) * 60.0,
						"vy": ny * half_dir * randf_range(95.0, 185.0) - 45.0,
						"rot": slash_angle, "rot_spd": half_dir * randf_range(6.0, 12.0),
						"size": float(lf["size"]) * 0.72, "life": 0.65, "max_life": 0.65,
					})
			lf["y"] = -20.0
			lf["x"] = randf_range(0.0, 1920.0)


func _process(delta: float) -> void:
	_time += delta
	_wind_force = lerpf(_wind_force, 0.0, clampf(delta * 1.4, 0.0, 1.0))

	for layer in [_bamboo_far, _bamboo_mid, _bamboo_fg]:
		for b in layer:
			var bend := float(b["bend"])
			var vel := float(b["bend_vel"])
			vel += (-bend * 16.0 - vel * 3.8) * delta
			bend = clampf(bend + vel * delta, -0.58, 0.58)
			b["bend"] = bend
			b["bend_vel"] = vel

	if _domain_timer > 0.0:
		_domain_timer -= delta
		_domain_alpha = minf(1.0, _domain_alpha + delta * 3.2)
	else:
		_domain_alpha = maxf(0.0, _domain_alpha - delta * 1.5)
		if _domain_alpha <= 0.01:
			_domain_active = ""

	var w := maxf(size.x, 1920.0)
	var h := maxf(size.y, 1080.0)
	for lf in _leaves:
		lf["x"] = float(lf["x"]) + (float(lf["vx"]) + _wind_force * 120.0) * delta
		lf["y"] = float(lf["y"]) + (float(lf["vy"]) + sin(_time * 2.4 + float(lf["phase"])) * 16.0) * delta
		lf["rot"] = float(lf["rot"]) + float(lf["rot_spd"]) * delta
		if float(lf["x"]) < -30.0:
			lf["x"] = w + 24.0
		elif float(lf["x"]) > w + 30.0:
			lf["x"] = -24.0
		if float(lf["y"]) > h * 0.85:
			lf["y"] = -20.0
			lf["x"] = randf_range(0.0, w)

	var sli := _sliced_leaves.size() - 1
	while sli >= 0:
		var sl: Dictionary = _sliced_leaves[sli]
		sl["x"] = float(sl["x"]) + float(sl["vx"]) * delta
		sl["y"] = float(sl["y"]) + float(sl["vy"]) * delta
		sl["vy"] = float(sl["vy"]) + 280.0 * delta
		sl["rot"] = float(sl["rot"]) + float(sl["rot_spd"]) * delta
		sl["life"] = float(sl["life"]) - delta
		if float(sl["life"]) <= 0.0:
			_sliced_leaves.remove_at(sli)
		sli -= 1

	var di := _ground_decals.size() - 1
	while di >= 0:
		var dc: Dictionary = _ground_decals[di]
		dc["life"] = float(dc["life"]) - delta
		if float(dc["life"]) <= 0.0:
			_ground_decals.remove_at(di)
		di -= 1

	var dui := _ground_dust.size() - 1
	while dui >= 0:
		var du: Dictionary = _ground_dust[dui]
		du["x"] = float(du["x"]) + float(du["vx"]) * delta
		du["y"] = float(du["y"]) + float(du["vy"]) * delta
		du["vx"] = float(du["vx"]) * (1.0 - minf(1.0, delta * 2.2))
		du["r"] = float(du["r"]) + 26.0 * delta
		du["life"] = float(du["life"]) - delta
		if float(du["life"]) <= 0.0:
			_ground_dust.remove_at(dui)
		dui -= 1

	queue_redraw()


func _theme_color(key: String) -> Color:
	var base: Color = DOMAIN_THEMES["normal"][key]
	if _domain_active != "" and _domain_alpha > 0.01 and DOMAIN_THEMES.has(_domain_active):
		var target: Color = DOMAIN_THEMES[_domain_active][key]
		return base.lerp(target, _domain_alpha)
	return base


func _draw() -> void:
	var w := maxf(size.x, 1920.0)
	var h := maxf(size.y, 1080.0)

	# 1. Bầu trời đêm chuyển sắc 3 tầng theo Lãnh Địa
	var sky_top := _theme_color("sky_top")
	var sky_mid := _theme_color("sky_mid")
	var sky_bot := _theme_color("sky_bot")
	var bands := 14
	for i in range(bands):
		var t0 := float(i) / float(bands)
		var t1 := float(i + 1) / float(bands)
		var col := sky_top.lerp(sky_mid, t0 * 2.0) if t0 < 0.5 else sky_mid.lerp(sky_bot, (t0 - 0.5) * 2.0)
		draw_rect(Rect2(0.0, h * t0, w, h * (t1 - t0) + 1.0), col)

	# 2. Vầng trăng / Nhật Thực Huyết Nguyệt / Trận Pháp Thái Cực trên trời
	var moon_pos := Vector2(w * 0.50, h * 0.24)
	var moon_core := _theme_color("moon_core")
	var moon_glow := _theme_color("moon_glow")
	draw_circle(moon_pos, 170.0, Color(moon_glow.r, moon_glow.g, moon_glow.b, moon_glow.a * 0.25))
	draw_circle(moon_pos, 108.0, Color(moon_glow.r, moon_glow.g, moon_glow.b, moon_glow.a * 0.55))
	draw_circle(moon_pos, 58.0, moon_core)
	if _domain_active == "blade_domain" and _domain_alpha > 0.08:
		# Vành nhật thực đỏ rực quanh lõi đen
		draw_arc(moon_pos, 60.0, 0.0, TAU, 48, Color(0.98, 0.28, 0.40, _domain_alpha * 0.92), 4.5, true)
		draw_arc(moon_pos, 72.0, 0.0, TAU, 48, Color(0.98, 0.55, 0.62, _domain_alpha * 0.45), 2.0, true)
	elif _domain_active == "spell_domain" and _domain_alpha > 0.08:
		# Trận pháp Thái Cực xoay trên nền trời
		var a_sp := _domain_alpha * 0.42
		var sp_col := Color(0.98, 0.82, 0.22, a_sp)
		draw_arc(moon_pos, 145.0, 0.0, TAU, 48, sp_col, 2.5, true)
		draw_arc(moon_pos, 128.0, 0.0, TAU, 48, sp_col, 1.5, true)
		for k in range(8):
			var ka := _time * 0.45 + float(k) * (TAU / 8.0)
			var p1 := moon_pos + Vector2(cos(ka), sin(ka)) * 128.0
			var p2 := moon_pos + Vector2(cos(ka), sin(ka)) * 145.0
			draw_line(p1, p2, sp_col, 2.2)

	# 3. Dãy núi xa + Tháp chùa cổ (drawPagodaSilhouette)
	var mount_col := _theme_color("far_mount")
	var m_pts := PackedVector2Array([
		Vector2(0, 585), Vector2(0, 445), Vector2(210, 365), Vector2(460, 420),
		Vector2(740, 325), Vector2(1010, 395), Vector2(1310, 315),
		Vector2(1610, 385), Vector2(1920, 345), Vector2(1920, 585),
	])
	draw_colored_polygon(m_pts, Color(mount_col.r, mount_col.g, mount_col.b, 0.86))
	_draw_pagoda_silhouette(Vector2(w * 0.20, 405.0), 0.72, Color(mount_col.r * 0.75, mount_col.g * 0.75, mount_col.b * 0.85, 0.82))
	_draw_pagoda_silhouette(Vector2(w * 0.79, 375.0), 0.92, Color(mount_col.r * 0.75, mount_col.g * 0.75, mount_col.b * 0.85, 0.85))

	# 4. Lớp trúc xa
	var far_col := _theme_color("bamboo_far")
	for b in _bamboo_far:
		var sway := sin(_time * 1.1 + float(b["phase"])) * 0.015 + _wind_force * 0.05 + float(b["bend"]) * 0.5
		_draw_stalk(float(b["x"]), 600.0, float(b["w"]), 760.0, float(b["lean"]) + sway, int(b["nodes"]), Color(far_col.r, far_col.g, far_col.b, 0.74), Color(far_col.r, far_col.g, far_col.b, 0.45), false)

	# 4b. Kiếm trận khổng lồ cho sword_domain (drawSwordDomainBlades)
	if _domain_active == "sword_domain" and _domain_alpha > 0.05:
		_draw_sword_domain_blades(_domain_alpha)

	# 5. Sương mù lưng chừng
	var mist_col := _theme_color("mist")
	draw_rect(Rect2(0, h * 0.42, w, h * 0.20), mist_col)

	# 6. Lớp trúc giữa (có đốt + lá)
	var mid_col := _theme_color("bamboo_mid")
	var edge_col := _theme_color("bamboo_edge")
	for b in _bamboo_mid:
		var sway := sin(_time * 1.45 + float(b["phase"])) * 0.018 + _wind_force * 0.09 + float(b["bend"])
		_draw_stalk(float(b["x"]), 620.0, float(b["w"]), 860.0, float(b["lean"]) + sway, int(b["nodes"]), Color(mid_col.r, mid_col.g, mid_col.b, 0.92), Color(edge_col.r, edge_col.g, edge_col.b, 0.38), true)

	# 7. Đèn lồng linh khí lơ lửng
	for lt in _lanterns:
		var ly := float(lt["y"]) + sin(_time * 1.6 + float(lt["phase"])) * 12.0
		var lp := Vector2(float(lt["x"]), ly)
		var lsz := float(lt["size"])
		draw_circle(lp, lsz * 2.8, Color(0.98, 0.62, 0.24, 0.14))
		draw_circle(lp, lsz * 1.5, Color(0.99, 0.84, 0.32, 0.32))
		draw_circle(lp, lsz * 0.65, Color(1.0, 0.96, 0.72, 0.88))

	# 8. Mặt đất chiến trường (y = 575..1080) — chuyển sắc mượt liền mạch, không cắt viền đen phía sau lá bài.
	var ground_y := 575.0
	var g_top := _theme_color("ground_top")
	var g_bot := _theme_color("ground_bot")
	var g_bands := 12
	var g_h := h - ground_y
	for gi in range(g_bands):
		var gt0 := float(gi) / float(g_bands)
		var gt1 := float(gi + 1) / float(g_bands)
		draw_rect(Rect2(0.0, ground_y + g_h * gt0, w, g_h * (gt1 - gt0) + 1.0), g_top.lerp(g_bot, gt0))
	draw_line(Vector2(0.0, ground_y), Vector2(w, ground_y), Color(edge_col.r, edge_col.g, edge_col.b, 0.45), 2.5)

	# 8b. Vết nứt / cháy sém trên mặt đất (ground_decal)
	for dc in _ground_decals:
		var df := clampf(float(dc["life"]) / maxf(0.1, float(dc["max_life"])), 0.0, 1.0)
		var dp := Vector2(float(dc["x"]), float(dc["y"]))
		var dr := float(dc["r"])
		var dcol: Color = dc["color"]
		draw_set_transform(dp, 0.0, Vector2(1.0, 0.28))
		draw_circle(Vector2.ZERO, dr, Color(dcol.r, dcol.g, dcol.b, df * 0.55))
		draw_arc(Vector2.ZERO, dr * 0.82, 0.0, TAU, 24, Color(edge_col.r, edge_col.g, edge_col.b, df * 0.38), 2.2, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 8c. Bụi đất mặt đất (ground_dust)
	for du in _ground_dust:
		var duf := clampf(float(du["life"]) / maxf(0.1, float(du["max_life"])), 0.0, 1.0)
		var duc: Color = du["color"]
		draw_circle(Vector2(float(du["x"]), float(du["y"])), float(du["r"]), Color(duc.r, duc.g, duc.b, duf * 0.35))

	# 9. Lớp trúc cận cảnh 2 mép
	var fg_col := _theme_color("bamboo_fg")
	for b in _bamboo_fg:
		var sway := sin(_time * 1.8 + float(b["phase"])) * 0.02 + _wind_force * 0.15 + float(b["bend"]) * 1.2
		_draw_stalk(float(b["x"]), h + 20.0, float(b["w"]), h + 120.0, float(b["lean"]) + sway, int(b["nodes"]), Color(fg_col.r, fg_col.g, fg_col.b, 0.92), Color(edge_col.r, edge_col.g, edge_col.b, 0.22), false)

	# 10. Lá trúc bay theo gió + mảnh lá bị chém đôi
	var leaf_col := _theme_color("leaf")
	for lf in _leaves:
		var p := Vector2(float(lf["x"]), float(lf["y"]))
		var r := float(lf["rot"])
		var s := float(lf["size"])
		draw_set_transform(p, r, Vector2.ONE)
		var pts := PackedVector2Array([Vector2(-s, 0), Vector2(0, -s * 0.32), Vector2(s, 0), Vector2(0, s * 0.32)])
		draw_colored_polygon(pts, Color(leaf_col.r, leaf_col.g, leaf_col.b, 0.62))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	for sl in _sliced_leaves:
		var sf := clampf(float(sl["life"]) / maxf(0.1, float(sl["max_life"])), 0.0, 1.0)
		var p := Vector2(float(sl["x"]), float(sl["y"]))
		var s := float(sl["size"])
		draw_set_transform(p, float(sl["rot"]), Vector2.ONE)
		var pts := PackedVector2Array([Vector2(-s, 0), Vector2(0, -s * 0.35), Vector2(s * 0.5, 0)])
		draw_colored_polygon(pts, Color(leaf_col.r, leaf_col.g, leaf_col.b, sf * 0.85))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_pagoda_silhouette(base_pos: Vector2, sc: float, col: Color) -> void:
	for tier in range(3):
		var ty := base_pos.y - float(tier) * 44.0 * sc
		var bw := (68.0 - float(tier) * 14.0) * sc
		var rw := (96.0 - float(tier) * 18.0) * sc
		draw_rect(Rect2(base_pos.x - bw * 0.5, ty - 34.0 * sc, bw, 36.0 * sc), col)
		var roof := PackedVector2Array([
			Vector2(base_pos.x - rw * 0.55, ty - 32.0 * sc),
			Vector2(base_pos.x - bw * 0.42, ty - 48.0 * sc),
			Vector2(base_pos.x + bw * 0.42, ty - 48.0 * sc),
			Vector2(base_pos.x + rw * 0.55, ty - 32.0 * sc),
		])
		draw_colored_polygon(roof, col)
	var spire_base := base_pos.y - 3.0 * 44.0 * sc
	draw_line(Vector2(base_pos.x, spire_base), Vector2(base_pos.x, spire_base - 38.0 * sc), col, 3.0 * sc)


func _draw_sword_domain_blades(alpha: float) -> void:
	var sw_fill := Color(0.03, 0.14, 0.12, alpha * 0.80)
	var sw_edge := Color(0.06, 0.85, 0.62, alpha * 0.72)
	for sw in _bg_swords:
		var p := Vector2(float(sw["x"]), float(sw["y"]))
		var sh := float(sw["h"])
		var sw_w := float(sw["w"])
		draw_set_transform(p, float(sw["tilt"]), Vector2.ONE)
		var blade := PackedVector2Array([
			Vector2(-sw_w * 0.4, 0.0), Vector2(-sw_w * 0.35, -sh * 0.78),
			Vector2(0.0, -sh), Vector2(sw_w * 0.35, -sh * 0.78), Vector2(sw_w * 0.4, 0.0),
		])
		draw_colored_polygon(blade, sw_fill)
		draw_polyline(blade, sw_edge, 1.8)
		draw_line(Vector2(-sw_w * 1.15, -sh * 0.16), Vector2(sw_w * 1.15, -sh * 0.16), sw_edge, 3.2)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_stalk(bx: float, by: float, bw: float, bh: float, angle: float,
		nodes: int, fill_col: Color, node_col: Color, with_leaves: bool) -> void:
	var base := Vector2(bx, by)
	var up := Vector2(sin(angle), -cos(angle))
	var right := Vector2(cos(angle), sin(angle))
	var top := base + up * bh
	var hw0 := bw * 0.5
	var hw1 := bw * 0.36
	var poly := PackedVector2Array([
		base - right * hw0, base + right * hw0, top + right * hw1, top - right * hw1,
	])
	draw_colored_polygon(poly, fill_col)
	var count := maxi(2, nodes)
	var seg_h := bh / float(count)
	for i in range(1, count):
		var p := base + up * (float(i) * seg_h)
		draw_line(p - right * (bw * 0.62), p + right * (bw * 0.62), node_col, maxf(1.8, bw * 0.12))
		if with_leaves and i % 2 == 0 and p.y < 540.0:
			var side := 1.0 if i % 4 == 0 else -1.0
			var anchor := p + right * (side * bw * 0.42)
			for k in range(3):
				var la := angle + side * (0.55 + float(k) * 0.28)
				var tip := anchor + Vector2(cos(la) * side, sin(la)) * (26.0 + float(k) * 8.0)
				draw_line(anchor, tip, Color(node_col.r, node_col.g, node_col.b, 0.55), 3.0)
