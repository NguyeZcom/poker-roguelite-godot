class_name PRBambooBackdrop
extends Control
## Cảnh nền Rừng Trúc 3 lớp parallax có gió đung đưa, đèn lồng linh khí, lá trúc bay
## và hiệu ứng Đổi Thiên Địa (Domain Shift) khi tung Tuyệt Kỹ bậc 3.
## Ported từ Mèo Kiếm Sĩ Rừng Trúc Chibi VFX Workbench (5.2 Art/VFX).

var _time := 0.0
var _wind_force := 0.0
var _wind_vel := 0.0
var _domain_active := ""
var _domain_alpha := 0.0
var _domain_timer := 0.0

var _bamboo_far: Array = []
var _bamboo_mid: Array = []
var _bamboo_fg: Array = []
var _lanterns: Array = []
var _leaves: Array = []
var _bg_swords: Array = []
var _initialized := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_init_scene_data()


func _init_scene_data() -> void:
	if _initialized:
		return
	_initialized = true
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261215

	# Lớp trúc xa (18 thân)
	for i in range(18):
		_bamboo_far.append({
			"x": rng.randf_range(20.0, 1900.0),
			"w": rng.randf_range(10.0, 18.0),
			"lean": rng.randf_range(-0.07, 0.07),
			"phase": rng.randf_range(0.0, TAU),
		})

	# Lớp trúc giữa có đốt và lá (14 thân, chừa thoáng vùng giữa chiến đấu 550..1350)
	for i in range(14):
		var bx := rng.randf_range(20.0, 480.0) if i < 6 else (rng.randf_range(1420.0, 1900.0) if i < 12 else rng.randf_range(680.0, 1240.0))
		_bamboo_mid.append({
			"x": bx,
			"w": rng.randf_range(18.0, 30.0),
			"lean": rng.randf_range(-0.06, 0.06),
			"phase": rng.randf_range(0.0, TAU),
			"bend": 0.0,
			"bend_vel": 0.0,
		})

	# Lớp trúc cận cảnh 2 mép màn hình (4 thân tối)
	for x_pos in [35.0, 115.0, 1805.0, 1885.0]:
		_bamboo_fg.append({
			"x": x_pos,
			"w": rng.randf_range(34.0, 46.0),
			"lean": rng.randf_range(-0.05, 0.05),
			"phase": rng.randf_range(0.0, TAU),
		})

	# Đèn lồng linh khí lơ lửng
	for i in range(10):
		_lanterns.append({
			"x": rng.randf_range(120.0, 1800.0),
			"y": rng.randf_range(150.0, 520.0),
			"size": rng.randf_range(7.0, 13.0),
			"phase": rng.randf_range(0.0, TAU),
		})

	# Lá trúc bay lững lờ
	for i in range(22):
		_leaves.append({
			"x": rng.randf_range(0.0, 1920.0),
			"y": rng.randf_range(0.0, 900.0),
			"vx": rng.randf_range(-34.0, -14.0),
			"vy": rng.randf_range(16.0, 36.0),
			"rot": rng.randf_range(0.0, TAU),
			"vrot": rng.randf_range(-2.2, 2.2),
			"sz": rng.randf_range(7.0, 13.0),
		})

	# Kiếm cổ cắm đất cho Kiếm Vực (sword_domain)
	for i in range(14):
		_bg_swords.append({
			"x": rng.randf_range(140.0, 1780.0),
			"y": rng.randf_range(590.0, 660.0),
			"h": rng.randf_range(75.0, 145.0),
			"tilt": rng.randf_range(-0.22, 0.22),
		})


func trigger_wind(strength: float = 0.65) -> void:
	_wind_force = clampf(_wind_force + strength, -1.8, 1.8)


## Lực đẩy vật lý lò xo thổi rạp từng thân trúc lớp giữa & lá trúc (port 1:1 pushBambooBlast dòng 817 HTML).
func push_bamboo_blast(origin_x: float, force: float, directional_right: bool = false) -> void:
	var w := maxf(size.x, 1920.0)
	_wind_vel += (force * 1.8) if directional_right else ((1.0 if randf() < 0.5 else -1.0) * force)
	for b in _bamboo_mid:
		var bx := float(b["x"])
		var dir := 1.0 if directional_right else (1.0 if bx >= origin_x else -1.0)
		var dist_factor := maxf(0.25, 1.0 - absf(bx - origin_x) / (w * 1.2))
		b["bend_vel"] = float(b["bend_vel"]) + dir * force * dist_factor * 1.05
	for lf in _leaves:
		var lx := float(lf["x"])
		var dir := 1.0 if directional_right else (1.0 if lx >= origin_x else -1.0)
		lf["vx"] = float(lf["vx"]) + dir * randf_range(240.0, 600.0) * minf(2.4, force)
		lf["vy"] = float(lf["vy"]) + randf_range(-140.0, 140.0)


func trigger_domain(domain_name: String, duration: float = 1.6) -> void:
	if domain_name == "":
		return
	_domain_active = domain_name
	_domain_timer = maxf(_domain_timer, duration)


func _process(delta: float) -> void:
	_time += delta
	# Lò xo gió chung
	_wind_vel += (-_wind_force) * 18.0 * delta
	_wind_vel *= pow(0.08, delta)
	_wind_force = clampf(_wind_force + _wind_vel * delta, -1.8, 1.8)

	if _domain_timer > 0.0:
		_domain_timer = maxf(0.0, _domain_timer - delta)
		_domain_alpha = minf(1.0, _domain_alpha + delta * 4.5)
	else:
		_domain_alpha = maxf(0.0, _domain_alpha - delta * 1.8)
		if _domain_alpha <= 0.01:
			_domain_active = ""

	# Vật lý lò xo uốn cong từng thân trúc lớp giữa (dòng 1541-1545 HTML)
	var domain_wind := (sin(_time * 4.2) * 0.14) if _domain_alpha > 0.25 else 0.0
	for b in _bamboo_mid:
		var bend := float(b["bend"])
		var bvel := float(b["bend_vel"])
		bvel += (-bend + domain_wind) * 24.0 * delta
		bvel *= pow(0.06, delta)
		bend = clampf(bend + bvel * delta, -0.58, 0.58)
		b["bend"] = bend
		b["bend_vel"] = bvel

	var w := maxf(size.x, 1920.0)
	var h := maxf(size.y, 1080.0)
	for lf in _leaves:
		# Kéo vận tốc lá trúc dần về vận tốc gió tự nhiên sau cú blast
		lf["vx"] = lerpf(float(lf["vx"]), -24.0, clampf(delta * 1.4, 0.0, 1.0))
		lf["vy"] = lerpf(float(lf["vy"]), 24.0, clampf(delta * 1.4, 0.0, 1.0))
		lf["x"] = float(lf["x"]) + (float(lf["vx"]) + _wind_force * 160.0) * delta
		lf["y"] = float(lf["y"]) + float(lf["vy"]) * delta
		lf["rot"] = float(lf["rot"]) + float(lf["vrot"]) * delta
		if float(lf["x"]) < -60.0 or float(lf["x"]) > w + 100.0 or float(lf["y"]) > h + 40.0:
			lf["x"] = randf_range(w * 0.25, w + 80.0)
			lf["y"] = randf_range(-60.0, h * 0.35)
			lf["vx"] = randf_range(-34.0, -14.0)
			lf["vy"] = randf_range(16.0, 36.0)
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w <= 1.0 or h <= 1.0:
		return

	# 1. Bầu trời Rừng Trúc (chuyển sắc khi kích Domain Shift)
	var sky_top := Color(0.03, 0.14, 0.16)
	var sky_mid := Color(0.06, 0.24, 0.23)
	var sky_bot := Color(0.11, 0.34, 0.28)
	if _domain_alpha > 0.02:
		if _domain_active == "sword_domain":
			sky_top = sky_top.lerp(Color(0.16, 0.02, 0.05), _domain_alpha)
			sky_mid = sky_mid.lerp(Color(0.32, 0.05, 0.10), _domain_alpha)
			sky_bot = sky_bot.lerp(Color(0.12, 0.02, 0.06), _domain_alpha)
		elif _domain_active == "fist_domain":
			sky_top = sky_top.lerp(Color(0.09, 0.07, 0.16), _domain_alpha)
			sky_mid = sky_mid.lerp(Color(0.18, 0.12, 0.08), _domain_alpha)
			sky_bot = sky_bot.lerp(Color(0.12, 0.06, 0.04), _domain_alpha)
		elif _domain_active == "hidden_domain":
			sky_top = sky_top.lerp(Color(0.06, 0.02, 0.14), _domain_alpha)
			sky_mid = sky_mid.lerp(Color(0.16, 0.05, 0.28), _domain_alpha)
			sky_bot = sky_bot.lerp(Color(0.05, 0.02, 0.10), _domain_alpha)

	var bands := 14
	for i in range(bands):
		var t0 := float(i) / float(bands)
		var t1 := float(i + 1) / float(bands)
		var col := sky_top.lerp(sky_mid, t0 * 2.0) if t0 < 0.5 else sky_mid.lerp(sky_bot, (t0 - 0.5) * 2.0)
		draw_rect(Rect2(0.0, h * t0, w, h * (t1 - t0) + 1.0), col)

	# 2. Vầng trăng ngọc (biến thành Huyết Nguyệt khi sword_domain)
	var moon_pos := Vector2(w * 0.52, h * 0.22)
	var moon_col := Color(0.84, 0.98, 0.90, 0.85)
	var halo_col := Color(0.28, 0.82, 0.68, 0.16)
	if _domain_active == "sword_domain" and _domain_alpha > 0.05:
		moon_col = moon_col.lerp(Color(0.98, 0.22, 0.34, 0.95), _domain_alpha)
		halo_col = halo_col.lerp(Color(0.96, 0.18, 0.28, 0.28), _domain_alpha)
	elif _domain_active == "hidden_domain" and _domain_alpha > 0.05:
		moon_col = moon_col.lerp(Color(0.76, 0.42, 0.98, 0.92), _domain_alpha)
		halo_col = halo_col.lerp(Color(0.66, 0.28, 0.95, 0.24), _domain_alpha)
	draw_circle(moon_pos, 155.0, Color(halo_col.r, halo_col.g, halo_col.b, halo_col.a * 0.5))
	draw_circle(moon_pos, 108.0, halo_col)
	draw_circle(moon_pos, 66.0, moon_col)

	# 3. Dãy núi thủy mặc phía xa
	var mt_col := Color(0.04, 0.16, 0.17, 0.72)
	if _domain_alpha > 0.2:
		mt_col = mt_col.lerp(Color(0.05, 0.02, 0.07, 0.85), _domain_alpha)
	var mt_pts := PackedVector2Array([
		Vector2(0, h * 0.72), Vector2(w * 0.10, h * 0.48), Vector2(w * 0.22, h * 0.58),
		Vector2(w * 0.36, h * 0.44), Vector2(w * 0.50, h * 0.56), Vector2(w * 0.66, h * 0.42),
		Vector2(w * 0.80, h * 0.55), Vector2(w * 0.92, h * 0.46), Vector2(w, h * 0.58),
		Vector2(w, h * 0.78), Vector2(0, h * 0.78),
	])
	draw_colored_polygon(mt_pts, mt_col)

	# Kiếm cắm đất khi kích Huyết Nguyệt Kiếm Vực
	if _domain_active == "sword_domain" and _domain_alpha > 0.05:
		var sw_fill := Color(0.08, 0.02, 0.05, _domain_alpha * 0.75)
		var sw_edge := Color(0.96, 0.25, 0.37, _domain_alpha * 0.65)
		for sw in _bg_swords:
			var p := Vector2(float(sw["x"]), float(sw["y"]))
			var sh := float(sw["h"])
			var tilt := float(sw["tilt"])
			var tip := p + Vector2(sin(tilt), -cos(tilt)) * sh
			draw_line(p, tip, sw_fill, 8.0)
			draw_line(p, tip, sw_edge, 2.0)
			var guard_c := p + Vector2(sin(tilt), -cos(tilt)) * (sh - 18.0)
			var perp := Vector2(cos(tilt), sin(tilt)) * 14.0
			draw_line(guard_c - perp, guard_c + perp, sw_edge, 4.0)

	# 4. Lớp trúc xa
	var far_col := Color(0.04, 0.17, 0.19, 0.75)
	if _domain_alpha > 0.3:
		far_col = far_col.lerp(Color(0.03, 0.02, 0.06, 0.82), _domain_alpha)
	for b in _bamboo_far:
		var sway := sin(_time * 1.2 + float(b["phase"])) * 0.015 + _wind_force * 0.07
		_draw_bamboo_stalk(float(b["x"]), float(b["w"]), float(b["lean"]) + sway, far_col, Color(0, 0, 0, 0), false)

	# 5. Sương mù lưng chừng
	draw_rect(Rect2(0, h * 0.46, w, h * 0.22), Color(0.20, 0.82, 0.62, 0.07))

	# 6. Lớp trúc giữa (có đốt + lá)
	var mid_col := Color(0.06, 0.26, 0.22, 0.90)
	var mid_node := Color(0.22, 0.83, 0.60, 0.36)
	if _domain_alpha > 0.3:
		if _domain_active == "sword_domain":
			mid_col = mid_col.lerp(Color(0.09, 0.03, 0.08, 0.92), _domain_alpha)
			mid_node = Color(0.96, 0.25, 0.37, 0.45)
		elif _domain_active == "fist_domain":
			mid_node = Color(0.98, 0.80, 0.12, 0.48)
		elif _domain_active == "hidden_domain":
			mid_col = mid_col.lerp(Color(0.05, 0.02, 0.10, 0.92), _domain_alpha)
			mid_node = Color(0.66, 0.33, 0.97, 0.45)
	for b in _bamboo_mid:
		var sway := sin(_time * 1.6 + float(b["phase"])) * 0.02 + float(b["bend"])
		_draw_bamboo_stalk(float(b["x"]), float(b["w"]), float(b["lean"]) + sway, mid_col, mid_node, true)

	# 7. Đèn lồng linh khí lơ lửng
	for lt in _lanterns:
		var ly := float(lt["y"]) + sin(_time * 1.8 + float(lt["phase"])) * 9.0
		var lp := Vector2(float(lt["x"]), ly)
		var lsz := float(lt["size"])
		draw_circle(lp, lsz * 2.8, Color(0.98, 0.62, 0.24, 0.14))
		draw_circle(lp, lsz * 1.5, Color(0.99, 0.84, 0.32, 0.32))
		draw_circle(lp, lsz * 0.65, Color(1.0, 0.96, 0.72, 0.88))

	# 8. Mặt đất chiến trường (y = 575..1080)
	var ground_y := 575.0
	var g_top := Color(0.06, 0.22, 0.20, 0.92)
	var g_bot := Color(0.02, 0.08, 0.09, 0.98)
	if _domain_alpha > 0.25:
		if _domain_active == "fist_domain":
			g_top = g_top.lerp(Color(0.14, 0.07, 0.04, 0.94), _domain_alpha)
		elif _domain_active == "hidden_domain":
			g_top = g_top.lerp(Color(0.07, 0.03, 0.13, 0.94), _domain_alpha)
		elif _domain_active == "sword_domain":
			g_top = g_top.lerp(Color(0.14, 0.03, 0.06, 0.94), _domain_alpha)
	draw_rect(Rect2(0.0, ground_y, w, h - ground_y), g_bot)
	draw_rect(Rect2(0.0, ground_y, w, 90.0), g_top)
	var line_col := Color(0.22, 0.83, 0.60, 0.35)
	if _domain_active == "fist_domain" and _domain_alpha > 0.2:
		line_col = Color(0.98, 0.80, 0.12, 0.55)
	elif _domain_active == "sword_domain" and _domain_alpha > 0.2:
		line_col = Color(0.96, 0.25, 0.37, 0.50)
	draw_line(Vector2(0.0, ground_y), Vector2(w, ground_y), line_col, 2.5)

	# 9. Lớp trúc cận cảnh 2 mép
	for b in _bamboo_fg:
		var sway := sin(_time * 1.8 + float(b["phase"])) * 0.02 + _wind_force * 0.15
		_draw_bamboo_stalk(float(b["x"]), float(b["w"]), float(b["lean"]) + sway, Color(0.01, 0.05, 0.06, 0.88), Color(0, 0, 0, 0), false)

	# 10. Lá trúc bay
	var leaf_col := Color(0.25, 0.82, 0.58, 0.55)
	for lf in _leaves:
		var lp := Vector2(float(lf["x"]), float(lf["y"]))
		var r := float(lf["rot"])
		var sz := float(lf["sz"])
		var dir := Vector2(cos(r), sin(r))
		var perp := Vector2(-dir.y, dir.x)
		var pts := PackedVector2Array([
			lp - dir * sz,
			lp + perp * (sz * 0.28),
			lp + dir * sz,
			lp - perp * (sz * 0.28),
		])
		draw_colored_polygon(pts, leaf_col)


func _draw_bamboo_stalk(x: float, bw: float, angle: float, col: Color, node_col: Color, with_leaves: bool) -> void:
	var base := Vector2(x, size.y * 1.12)
	var up := Vector2(sin(angle), -cos(angle))
	var right := Vector2(cos(angle), sin(angle))
	var total_h := size.y * 1.35
	var top := base + up * total_h
	var hw := bw * 0.5
	var quad := PackedVector2Array([
		base - right * hw, base + right * hw,
		top + right * hw, top - right * hw,
	])
	draw_colored_polygon(quad, col)
	# Vệt highlight dọc thân trúc
	var hl := PackedVector2Array([
		base - right * (bw * 0.32), base - right * (bw * 0.10),
		top - right * (bw * 0.10), top - right * (bw * 0.32),
	])
	draw_colored_polygon(hl, Color(1.0, 1.0, 1.0, 0.06))

	if node_col.a > 0.01:
		var seg_h := maxf(68.0, bw * 4.0)
		var count := int(ceil(total_h / seg_h))
		for i in range(1, count):
			var p := base + up * (float(i) * seg_h)
			draw_line(p - right * (bw * 0.62), p + right * (bw * 0.62), node_col, maxf(1.8, bw * 0.12))
			if with_leaves and i % 2 == 0 and p.y < size.y * 0.58:
				var side := 1.0 if i % 4 == 0 else -1.0
				var anchor := p + right * (side * bw * 0.42)
				for l in range(3):
					var la := angle * 0.8 + side * (0.35 + float(l) * 0.32)
					var ldir := Vector2(cos(la) * side, sin(la))
					var lperp := Vector2(-ldir.y, ldir.x)
					var l_len := bw * 2.1
					var l_pts := PackedVector2Array([
						anchor,
						anchor + ldir * (l_len * 0.5) + lperp * (bw * 0.24),
						anchor + ldir * l_len,
						anchor + ldir * (l_len * 0.5) - lperp * (bw * 0.24),
					])
					draw_colored_polygon(l_pts, col)
