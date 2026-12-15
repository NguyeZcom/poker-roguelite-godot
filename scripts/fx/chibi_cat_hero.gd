class_name PRChibiCatHero
extends Control
## Model nhân vật Mèo Kiếm Sĩ Rừng Trúc Chibi — Port 1:1 từ drawChibiCatHero (dòng 898-1161 HTML):
## - Đủ 4 stance (idle / charge / leap / strike) + dash_x / dash_y mượt mà
## - Bóng dư ảnh (afterimages) mờ dần 0.4s khi lao đánh
## - Cự kiếm phóng to 1.0 -> 2.95x + khe nứt không gian đen + 4-7 tia sét tại lưỡi kiếm (Kiếm 2/3)
## - 8 tia sét trời đất hút vào nắm đấm (Quyền 3)
## - 3 phi đao xòe tay (Ám Khí) & Nón Lá Việt Nam quai đỏ

var discipline := "sword" # "sword" | "fist" | "hidden"
var stance := "idle"      # "idle" | "charge" | "leap" | "strike"
var charge_glow := 0.0
var hand_tear := 0.0
var hand_lightning := 0.0
var sword_scale := 1.0
var hero_scale := 2.15

var dash_x := 0.0
var dash_y := 0.0
var target_dash_x := 0.0
var target_dash_y := 0.0

var core_color := Color(1.0, 1.0, 1.0)
var edge_color := Color(0.22, 0.74, 0.97)
var accent_color := Color(0.51, 0.55, 0.97)

var _time := 0.0
var _afterimages: Array = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_palette(disp: String, core: Color, edge: Color, accent: Color) -> void:
	discipline = disp
	core_color = core
	edge_color = edge
	accent_color = accent


func spawn_afterimage() -> void:
	_afterimages.append({
		"dx": dash_x,
		"dy": dash_y,
		"stance": stance,
		"sword_scale": sword_scale,
		"life": 0.40,
		"max_life": 0.40,
	})


func reset_to_idle() -> void:
	stance = "idle"
	target_dash_x = 0.0
	target_dash_y = 0.0
	sword_scale = 1.0
	charge_glow = 0.0
	hand_tear = 0.0
	hand_lightning = 0.0


func play_attack_pose(disp: String, tier: int = 0, custom_edge: Color = Color(-1, 0, 0), custom_accent: Color = Color(-1, 0, 0)) -> void:
	discipline = disp
	if custom_edge.r >= 0.0:
		edge_color = custom_edge
	if custom_accent.r >= 0.0:
		accent_color = custom_accent
	stance = "strike"
	charge_glow = 0.45 + float(tier) * 0.28
	sword_scale = 1.0 + float(tier) * 0.22
	hand_tear = 1.0 if (disp == "sword" and tier >= 2) else 0.0
	hand_lightning = 1.1 if (disp == "fist" and tier >= 2) else 0.0


func _process(delta: float) -> void:
	_time += delta
	dash_x = lerpf(dash_x, target_dash_x, clampf(delta * 13.0, 0.0, 1.0))
	dash_y = lerpf(dash_y, target_dash_y, clampf(delta * 13.0, 0.0, 1.0))

	var i := _afterimages.size() - 1
	while i >= 0:
		_afterimages[i]["life"] = float(_afterimages[i]["life"]) - delta
		if float(_afterimages[i]["life"]) <= 0.0:
			_afterimages.remove_at(i)
		i -= 1

	if stance == "idle":
		charge_glow = lerpf(charge_glow, 0.0, clampf(delta * 4.0, 0.0, 1.0))
		hand_tear = lerpf(hand_tear, 0.0, clampf(delta * 5.0, 0.0, 1.0))
		hand_lightning = lerpf(hand_lightning, 0.0, clampf(delta * 5.0, 0.0, 1.0))
		sword_scale = lerpf(sword_scale, 1.0, clampf(delta * 4.5, 0.0, 1.0))
	queue_redraw()


func _draw() -> void:
	var origin := Vector2(size.x * 0.46, size.y * 0.88)
	# Vẽ bóng dư ảnh (afterimages) phía sau Mèo
	for ai in _afterimages:
		var a := (float(ai["life"]) / float(ai["max_life"])) * 0.55
		_draw_cat(origin + Vector2(float(ai["dx"]), float(ai["dy"])), a, true, String(ai["stance"]), float(ai["sword_scale"]))
	# Vẽ Mèo chính
	_draw_cat(origin + Vector2(dash_x, dash_y), 1.0, false, stance, sword_scale)


func _draw_cat(base: Vector2, alpha: float, is_after: bool, cur_stance: String, cur_sword_scale: float) -> void:
	var s := hero_scale
	var bob := sin(_time * 5.5) * 2.5
	var tail_wag := sin(_time * 10.4) * 0.35
	var scarf_wave := sin(_time * 9.3) * 9.0

	var body_tilt := 0.08
	var arm_angle := -0.35
	var arm_extend := 0.0
	if cur_stance == "charge":
		body_tilt = -0.20
		arm_angle = -2.35 if discipline == "sword" else -1.1
	elif cur_stance == "leap":
		body_tilt = 0.25
		arm_angle = -0.8
	elif cur_stance == "strike":
		body_tilt = 0.34
		arm_angle = 0.20
		arm_extend = 15.0

	var white_c := Color(edge_color.r, edge_color.g, edge_color.b, alpha * 0.75) if is_after else Color(0.97, 0.98, 0.99, alpha)
	var edge_a := Color(edge_color.r, edge_color.g, edge_color.b, alpha)
	var acc_a := Color(accent_color.r, accent_color.g, accent_color.b, alpha)
	var core_a := Color(core_color.r, core_color.g, core_color.b, alpha)

	# Bóng dưới chân
	if not is_after:
		_draw_ellipse(base + Vector2(0, 4.0 * s), 30.0 * s, 9.0 * s, Color(0, 0, 0, 0.52))

	# Đuôi mèo
	var tail_origin := base + Vector2(-14.0, -18.0 + bob) * s
	var t_pts := PackedVector2Array()
	for i in range(9):
		var t := float(i) / 8.0
		var p1 := Vector2(-20.0, -8.0).rotated(tail_wag)
		var p2 := Vector2(-16.0, -26.0).rotated(tail_wag)
		var q := 2.0 * (1.0 - t) * t * p1 + t * t * p2
		t_pts.append(tail_origin + q * s)
	draw_polyline(t_pts, white_c, 6.5 * s, true)

	# Khăn choàng linh khí (kẹp biên độ sóng để polygon không bao giờ tự cắt)
	var sc_orig := base + Vector2(-4.0, -36.0 + bob) * s
	var sw := clampf(scarf_wave, -7.5, 7.5)
	var sc_pts := PackedVector2Array([
		sc_orig + Vector2(0.0, -4.0) * s,
		sc_orig + Vector2(-26.0, -12.0 + sw * 0.7) * s,
		sc_orig + Vector2(-50.0, -4.0 - sw * 0.6) * s,
		sc_orig + Vector2(-76.0, 2.0 + sw * 0.5) * s,
		sc_orig + Vector2(-64.0, 14.0 + sw * 0.5) * s,
		sc_orig + Vector2(-36.0, 12.0 - sw * 0.4) * s,
		sc_orig + Vector2(0.0, 6.0) * s,
	])
	draw_colored_polygon(sc_pts, Color(edge_color.r, edge_color.g, edge_color.b, alpha * 0.85))

	# Thân
	var body_pos := base + Vector2(0.0, -18.0 + bob) * s
	draw_set_transform(body_pos, body_tilt, Vector2(s, s))

	_draw_ellipse(Vector2(-8, 16), 6.5, 4.2, white_c)
	_draw_ellipse(Vector2(8, 16), 6.5, 4.2, white_c)

	var robe := PackedVector2Array([
		Vector2(-15, 14), Vector2(-12, -15), Vector2(12, -15), Vector2(15, 14)
	])
	var robe_fill := Color(edge_color.r, edge_color.g, edge_color.b, alpha * 0.55) if is_after else Color(0.06, 0.09, 0.16, alpha)
	draw_colored_polygon(robe, robe_fill)
	draw_polyline(PackedVector2Array([robe[0], robe[1], robe[2], robe[3], robe[0]]), edge_a, 2.0, true)
	draw_rect(Rect2(-14, 0, 28, 5), edge_a)

	# Đầu
	var head_c := Vector2(0, -30)
	draw_circle(head_c, 18.0, Color(accent_color.r, accent_color.g, accent_color.b, alpha * 0.65) if is_after else white_c)
	draw_arc(head_c, 18.0, 0.0, TAU, 28, Color(0.06, 0.09, 0.16, alpha), 2.0, true)

	for side in [-1.0, 1.0]:
		var ear := PackedVector2Array([
			head_c + Vector2(side * 10.0, -12.0),
			head_c + Vector2(side * 20.0, -24.0),
			head_c + Vector2(side * 17.0, -6.0),
		])
		draw_colored_polygon(ear, white_c)
		draw_polyline(PackedVector2Array([ear[0], ear[1], ear[2], ear[0]]), Color(0.06, 0.09, 0.16, alpha), 2.0, true)

	if not is_after:
		_draw_ellipse(head_c + Vector2(5.0, 1.0), 5.0, 3.5, Color(edge_color.r, edge_color.g, edge_color.b, 0.35))
		_draw_ellipse(head_c + Vector2(13.5, 1.0), 4.2, 3.2, Color(edge_color.r, edge_color.g, edge_color.b, 0.35))
		_draw_ellipse(head_c + Vector2(5.0, 1.0), 3.6, 2.3, edge_a)
		_draw_ellipse(head_c + Vector2(13.5, 1.0), 2.9, 2.1, edge_a)
		draw_circle(head_c + Vector2(10.0, 5.0), 1.6, Color(0.98, 0.44, 0.52))

	# Nón Lá Việt Nam
	var hat_c := head_c + Vector2(-1.0, -11.0)
	var hat_pts := PackedVector2Array([
		hat_c + Vector2(-34, 4), hat_c + Vector2(0, -25),
		hat_c + Vector2(34, 4), hat_c + Vector2(0, 8.5),
	])
	var hat_col := Color(edge_color.r, edge_color.g, edge_color.b, alpha * 0.55) if is_after else Color(0.96, 0.84, 0.24, alpha)
	draw_colored_polygon(hat_pts, hat_col)
	draw_polyline(PackedVector2Array([hat_pts[0], hat_pts[1], hat_pts[2], hat_pts[3], hat_pts[0]]), Color(0.44, 0.25, 0.07, alpha), 2.0, true)
	if not is_after:
		draw_line(hat_c + Vector2(-21, -5), hat_c + Vector2(21, -5), Color(0.44, 0.25, 0.07, 0.45), 1.2)
		draw_line(hat_c + Vector2(-11, -14), hat_c + Vector2(11, -14), Color(0.44, 0.25, 0.07, 0.45), 1.2)
		draw_polyline(PackedVector2Array([
			hat_c + Vector2(-10, 5), hat_c + Vector2(-5, 14), hat_c + Vector2(0, 16),
			hat_c + Vector2(5, 14), hat_c + Vector2(10, 5)
		]), Color(0.88, 0.11, 0.28), 1.8, true)

	# Tay vũ khí
	var arm_pos := Vector2(10.0 + arm_extend, -4.0)
	draw_set_transform(body_pos + arm_pos.rotated(body_tilt) * s, body_tilt + arm_angle, Vector2(s, s))

	if discipline == "sword":
		var b_len := 68.0 * cur_sword_scale
		var b_thick := 3.2 * sqrt(cur_sword_scale)
		draw_rect(Rect2(-12, -2.5, 14, 5), Color(0.44, 0.25, 0.07, alpha))
		draw_rect(Rect2(1, -6, 3.5, 12), core_a)
		var glow_pts := PackedVector2Array([
			Vector2(4, -b_thick * 2.2), Vector2(b_len + 6, 0.0), Vector2(4, b_thick * 2.2)
		])
		draw_colored_polygon(glow_pts, Color(edge_color.r, edge_color.g, edge_color.b, alpha * (0.28 + charge_glow * 0.28)))
		var blade := PackedVector2Array([
			Vector2(4, -b_thick), Vector2(b_len, -0.8),
			Vector2(b_len - 10.0, b_thick * 1.15), Vector2(4, b_thick)
		])
		draw_colored_polygon(blade, core_a.lerp(edge_a, 0.35))

		# Khe nứt không gian đen + 4-7 tia sét giật tại lưỡi kiếm (Kiếm 2 & Kiếm 3 — dòng 1094 HTML!)
		if not is_after and hand_tear > 0.05:
			var ht := hand_tear
			var tc := Vector2(b_len * 0.45, 0.0)
			_draw_ellipse(tc, 32.0 * ht, 9.5 * ht, Color(0, 0, 0, 0.96))
			draw_arc(tc, 18.0 * ht, 0.0, TAU, 18, core_a, 2.6, true)
			var bolts := 7 if ht > 1.0 else 4
			for b_i in range(bolts):
				var ba := randf() * TAU
				var p_end := tc + Vector2(cos(ba), sin(ba)) * (54.0 * ht)
				_draw_mini_bolt(tc, p_end, 4, 12.0, edge_a if b_i % 2 == 0 else acc_a, 2.5)
	elif discipline == "fist":
		var r := 11.0 + charge_glow * 17.0
		draw_circle(Vector2(8, 0), r * 1.5, Color(edge_color.r, edge_color.g, edge_color.b, alpha * 0.32))
		draw_circle(Vector2(8, 0), r, edge_a)
		draw_circle(Vector2(8, 0), r * 0.55, core_a)
		# 8 tia sét trời đất hút vào nắm đấm (Quyền 3 — dòng 1124 HTML!)
		if not is_after and hand_lightning > 0.05:
			var hl := hand_lightning
			for b_i in range(8):
				var ba := randf() * TAU
				var dist := 65.0 + randf() * 115.0 * hl
				var p_start := Vector2(8.0 + cos(ba) * dist, sin(ba) * dist)
				_draw_mini_bolt(p_start, Vector2(8.0, 0.0), 5, 18.0, Color(0.98, 0.80, 0.08) if b_i % 2 == 0 else edge_a, 2.6 + hl * 1.4)
	else:
		for k in range(-1, 2):
			var ka := float(k) * 0.25
			var pts := PackedVector2Array([
				Vector2(34, 0).rotated(ka), Vector2(6, -7).rotated(ka),
				Vector2(12, 0).rotated(ka), Vector2(6, 7).rotated(ka),
			])
			draw_colored_polygon(pts, core_a)
			draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]]), edge_a, 2.0, true)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_mini_bolt(p1: Vector2, p2: Vector2, segs: int, jitter: float, col: Color, width: float) -> void:
	var pts := PackedVector2Array([p1])
	for i in range(1, segs):
		var t := float(i) / float(segs)
		pts.append(p1.lerp(p2, t) + Vector2(randf_range(-jitter, jitter), randf_range(-jitter, jitter)))
	pts.append(p2)
	draw_polyline(pts, col, width, true)


func _draw_ellipse(center: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(20):
		var a := TAU * float(i) / 20.0
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, col)
