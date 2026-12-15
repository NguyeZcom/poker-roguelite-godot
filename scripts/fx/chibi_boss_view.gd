class_name PRChibiBossView
extends Control
## Model Quái / Boss Chibi port 1:1 từ drawChibiBoss trong HTML VFX Workbench (5.2 Art/VFX):
## Áo choàng đen phấp phới, giáp tối viền linh khí, lõi năng lượng đỏ rực, sừng quỷ, mắt đỏ phát sáng
## và hệ thống vết chém phát sáng lưu lại trên thân khi trúng đòn (persistent glowing scars).

var boss_scale := 1.45
var edge_color := Color(0.22, 0.74, 0.97)
var accent_color := Color(0.51, 0.55, 0.97)
var core_color := Color(1.0, 1.0, 1.0)

var _time := 0.0
var _flash_timer := 0.0
var _flinch_x := 0.0
var _flinch_y := 0.0
var _scars: Array = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func on_hit(hit_edge: Color = Color(0.22, 0.74, 0.97), scar_count: int = 1, power: float = 1.5) -> void:
	_flash_timer = 0.12
	_flinch_x = 6.0 + power * 7.5
	_flinch_y = randf_range(-5.5, 5.5)
	edge_color = hit_edge
	for _i in range(scar_count):
		_scars.append({
			"ox": randf_range(-28.0, 28.0),
			"oy": randf_range(-95.0, -25.0),
			"angle": randf_range(-1.2, 1.2),
			"len": 18.0 + power * 10.0,
			"life": 1.50,
			"col": hit_edge,
		})


func _process(delta: float) -> void:
	_time += delta
	_flinch_x = lerpf(_flinch_x, 0.0, clampf(delta * 12.0, 0.0, 1.0))
	_flinch_y = lerpf(_flinch_y, 0.0, clampf(delta * 12.0, 0.0, 1.0))
	if _flash_timer > 0.0:
		_flash_timer = maxf(0.0, _flash_timer - delta)
	var i := _scars.size() - 1
	while i >= 0:
		_scars[i]["life"] = float(_scars[i]["life"]) - delta
		if float(_scars[i]["life"]) <= 0.0:
			_scars.remove_at(i)
		i -= 1
	queue_redraw()


func _draw() -> void:
	var base := Vector2(size.x * 0.5 + _flinch_x, size.y * 0.92 + _flinch_y)
	var s := boss_scale
	var bob := sin(_time * 4.0) * 4.0
	var cape_wave := sin(_time * 5.6) * 10.0

	# Bóng dưới chân
	_draw_ellipse(base + Vector2(0, 5.0 * s), 58.0 * s, 14.0 * s, Color(0, 0, 0, 0.52))

	# Vòng hào quang tím/đỏ mờ quanh quái
	var aura_c := base + Vector2(0, -68.0 * s)
	draw_circle(aura_c, 115.0 * s, Color(accent_color.r, accent_color.g, accent_color.b, 0.10))
	draw_circle(aura_c, 74.0 * s, Color(accent_color.r, accent_color.g, accent_color.b, 0.16))

	draw_set_transform(base, 0.0, Vector2(s, s))

	# Áo choàng đen bay phấp phới
	var cape := PackedVector2Array([
		Vector2(-36, -86 + bob),
		Vector2(-52 + cape_wave, -38),
		Vector2(-46 + cape_wave, 2),
		Vector2(50 + cape_wave * 0.6, 2),
		Vector2(54, -38),
		Vector2(36, -86 + bob),
	])
	draw_colored_polygon(cape, Color(0.04, 0.04, 0.08))
	draw_polyline(PackedVector2Array([cape[0], cape[1], cape[2], cape[3], cape[4], cape[5], cape[0]]),
		Color(edge_color.r, edge_color.g, edge_color.b, 0.45), 1.6, true)

	# Thân giáp
	var torso_y := -40.0 + bob
	var body_fill := core_color if _flash_timer > 0.0 else Color(0.09, 0.09, 0.15)
	var torso := Rect2(-40, torso_y - 26, 80, 62)
	draw_rect(torso, body_fill)
	draw_rect(torso, edge_color, false, 2.4)

	# Lõi năng lượng đỏ rực trước ngực
	var core_p := Vector2(0, torso_y + 4)
	draw_circle(core_p, 18.0, Color(0.96, 0.25, 0.37, 0.35))
	draw_circle(core_p, 11.0, Color(0.96, 0.25, 0.37, 0.85))
	draw_circle(core_p, 5.5, core_color)

	# Đầu tròn + sừng quỷ
	var head_c := Vector2(0, torso_y - 50)
	var head_fill := core_color if _flash_timer > 0.0 else Color(0.15, 0.15, 0.17)
	draw_circle(head_c, 30.0, head_fill)
	draw_arc(head_c, 30.0, 0.0, TAU, 32, edge_color, 2.2, true)

	for side in [-1.0, 1.0]:
		var horn := PackedVector2Array([
			head_c + Vector2(side * 14.0, -22.0),
			head_c + Vector2(side * 28.0, -46.0),
			head_c + Vector2(side * 24.0, -14.0),
		])
		draw_colored_polygon(horn, accent_color)
		draw_polyline(PackedVector2Array([horn[0], horn[1], horn[2], horn[0]]), edge_color, 1.6, true)

	# Đôi mắt đỏ rực dữ tợn
	var eye_glow := Color(0.96, 0.25, 0.37, 0.40)
	var eye_col := Color(0.98, 0.28, 0.38)
	draw_circle(head_c + Vector2(-11, 0), 9.0, eye_glow)
	draw_circle(head_c + Vector2(11, 0), 9.0, eye_glow)
	draw_colored_polygon(PackedVector2Array([
		head_c + Vector2(-17, -5), head_c + Vector2(-5, 1), head_c + Vector2(-14, 5)
	]), eye_col)
	draw_colored_polygon(PackedVector2Array([
		head_c + Vector2(17, -5), head_c + Vector2(5, 1), head_c + Vector2(14, 5)
	]), eye_col)

	# Vết chém phát sáng lưu lại trên thân quái
	for sc in _scars:
		var a := clampf(float(sc["life"]) / 1.15, 0.0, 1.0)
		var ang := float(sc["angle"])
		var l := float(sc["len"])
		var d := Vector2(cos(ang), sin(ang)) * l
		var o := Vector2(float(sc["ox"]), float(sc["oy"]))
		var scol: Color = sc["col"]
		draw_line(o - d, o + d, Color(scol.r, scol.g, scol.b, a * 0.7), 8.0, true)
		draw_line(o - d, o + d, Color(1.0, 1.0, 1.0, a), 3.0, true)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_ellipse(center: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(22):
		var a := TAU * float(i) / 22.0
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, col)
