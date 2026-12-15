class_name PRPolygonShatterLayer
extends Node2D
## Hệ thống vỡ màn hình thật thành 26-38 mảnh kính đa giác (drawPolygonShatter)
## và 42 mảnh bay (flyingChunks) mang đúng ảnh màn hình thật bên trong mỗi mảnh!
## Port 1:1 từ HTML VFX Workbench (dòng 1696-1740, 2507-2530, 2821-2837).

var _shatter_active := false
var _shatter_t := 0.0
var _shatter_dur := 0.95
var _shatter_boost := 1.0
var _shatter_polys: Array = []
var _shatter_tex: Texture2D = null
var _shatter_core := Color.WHITE
var _shatter_edge := Color(0.22, 0.74, 0.97)
var _shatter_bg: ColorRect = null
var _poly_nodes: Array[Polygon2D] = []

var _chunks_active := false
var _chunks_t := 0.0
var _chunks_dur := 1.35
var _chunks: Array = []
var _chunk_nodes: Array[Polygon2D] = []
var _chunk_edge := Color(0.98, 0.80, 0.08)


func _ready() -> void:
	_shatter_bg = ColorRect.new()
	_shatter_bg.color = Color(0.004, 0.008, 0.024, 0.0)
	_shatter_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shatter_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_shatter_bg.visible = false
	add_child(_shatter_bg)


func _capture_screen_texture() -> Texture2D:
	var vp := get_viewport()
	if vp == null:
		return null
	var vp_tex := vp.get_texture()
	if vp_tex == null:
		return null
	var img := vp_tex.get_image()
	if img == null or img.is_empty():
		return null
	return ImageTexture.create_from_image(img)


## Vỡ màn hình thành `count` mảnh kính tam giác tỏa ra từ `(cx, cy)` mang ảnh thật bên trong!
func trigger_shatter(center: Vector2, count: int, max_r: float, boost: float,
		core_col: Color, edge_col: Color, duration: float = 0.95) -> void:
	_clear_shatter_nodes()
	_shatter_tex = _capture_screen_texture()
	_shatter_core = core_col
	_shatter_edge = edge_col
	_shatter_boost = boost
	_shatter_dur = maxf(0.2, duration)
	_shatter_t = 0.0
	_shatter_polys.clear()

	var vp_sz := get_viewport().get_visible_rect().size
	var tex_sz := _shatter_tex.get_size() if _shatter_tex != null else vp_sz
	var uv_scale := Vector2(tex_sz.x / maxf(1.0, vp_sz.x), tex_sz.y / maxf(1.0, vp_sz.y))

	for i in range(count):
		var a1 := (float(i) / float(count)) * TAU + randf_range(-0.075, 0.075)
		var a2 := (float(i + 1) / float(count)) * TAU + randf_range(-0.075, 0.075)
		var r1 := max_r * randf_range(0.65, 1.30)
		var r2 := max_r * randf_range(0.65, 1.30)
		var mid_a := (a1 + a2) * 0.5
		var p0 := center
		var p1 := center + Vector2(cos(a1) * r1, sin(a1) * r1)
		var p2 := center + Vector2(cos(a2) * r2, sin(a2) * r2)
		var local_pts := PackedVector2Array([Vector2.ZERO, p1 - center, p2 - center])
		var uv_pts := PackedVector2Array([p0 * uv_scale, p1 * uv_scale, p2 * uv_scale])

		var poly := Polygon2D.new()
		poly.polygon = local_pts
		poly.uv = uv_pts
		if _shatter_tex != null:
			poly.texture = _shatter_tex
		else:
			poly.color = Color(edge_col.r, edge_col.g, edge_col.b, 0.35)
		poly.position = center
		add_child(poly)
		_poly_nodes.append(poly)

		_shatter_polys.append({
			"cx": center.x, "cy": center.y,
			"ox": cos(mid_a) * randf_range(24.0, 68.0),
			"oy": sin(mid_a) * randf_range(24.0, 68.0),
			"rot": randf_range(-0.14, 0.14),
			"local_pts": local_pts,
		})

	_shatter_bg.size = vp_sz
	_shatter_bg.visible = true
	_shatter_active = true
	queue_redraw()


## Đẩy mạnh độ bung của mảnh kính đang có (cho Quyền 2 pha 2: boost 0.9 -> 1.65!).
func boost_shatter(new_boost: float, extend_dur: float = 0.95) -> void:
	if not _shatter_active:
		return
	_shatter_boost = new_boost
	_shatter_t = 0.0
	_shatter_dur = maxf(0.2, extend_dur)


## 42 mảnh đa giác thật của màn hình bay văng về phía phải (cho Quyền 3 Lôi Ngục Phá Thiên!).
func trigger_flying_chunks(center: Vector2, count: int, edge_col: Color,
		push_right: bool = true, duration: float = 1.45) -> void:
	_clear_chunk_nodes()
	var tex := _capture_screen_texture()
	_chunk_edge = edge_col
	_chunks_dur = maxf(0.25, duration)
	_chunks_t = 0.0
	_chunks.clear()

	var vp_sz := get_viewport().get_visible_rect().size
	var tex_sz := tex.get_size() if tex != null else vp_sz
	var uv_scale := Vector2(tex_sz.x / maxf(1.0, vp_sz.x), tex_sz.y / maxf(1.0, vp_sz.y))

	for i in range(count):
		var sx := center.x + randf_range(-vp_sz.x * 0.26, vp_sz.x * 0.26)
		var sy := center.y + randf_range(-vp_sz.y * 0.36, vp_sz.y * 0.36)
		var sz := randf_range(26.0, 74.0)
		var sides := 3 + (randi() % 3)
		var local_pts := PackedVector2Array()
		var uv_pts := PackedVector2Array()
		for s in range(sides):
			var ang := (float(s) / float(sides)) * TAU + randf_range(0.0, 0.45)
			var lp := Vector2(cos(ang) * sz, sin(ang) * sz)
			local_pts.append(lp)
			uv_pts.append((Vector2(sx, sy) + lp) * uv_scale)

		var poly := Polygon2D.new()
		poly.polygon = local_pts
		poly.uv = uv_pts
		if tex != null:
			poly.texture = tex
		else:
			poly.color = Color(edge_col.r, edge_col.g, edge_col.b, 0.45)
		poly.position = Vector2(sx, sy)
		add_child(poly)
		_chunk_nodes.append(poly)

		_chunks.append({
			"cx": sx, "cy": sy,
			"dx": 0.0, "dy": 0.0,
			"vx": randf_range(380.0, 1080.0) if push_right else randf_range(-380.0, 380.0),
			"vy": randf_range(-280.0, 280.0),
			"rot": 0.0, "rot_spd": randf_range(-5.0, 5.0),
			"local_pts": local_pts,
		})

	_chunks_active = true
	queue_redraw()


func _process(delta: float) -> void:
	if not _shatter_active and not _chunks_active:
		return
	var dt := delta * 1.20

	if _shatter_active:
		_shatter_t += dt
		var fade := clampf(1.0 - (_shatter_t / _shatter_dur), 0.0, 1.0)
		if fade <= 0.01:
			_clear_shatter_nodes()
			_shatter_active = false
		else:
			var sc := fade * _shatter_boost
			_shatter_bg.color = Color(0.004, 0.008, 0.024, clampf(fade * 0.92, 0.0, 0.92))
			for i in range(mini(_poly_nodes.size(), _shatter_polys.size())):
				var p: Dictionary = _shatter_polys[i]
				var node := _poly_nodes[i]
				node.position = Vector2(float(p["cx"]) + float(p["ox"]) * sc, float(p["cy"]) + float(p["oy"]) * sc)
				node.rotation = float(p["rot"]) * sc
				node.modulate.a = clampf(fade * 1.4, 0.0, 1.0)

	if _chunks_active:
		_chunks_t += dt
		var cfade := clampf(1.0 - (_chunks_t / _chunks_dur), 0.0, 1.0)
		if cfade <= 0.01:
			_clear_chunk_nodes()
			_chunks_active = false
		else:
			for i in range(mini(_chunk_nodes.size(), _chunks.size())):
				var ch: Dictionary = _chunks[i]
				ch["dx"] = float(ch["dx"]) + float(ch["vx"]) * dt
				ch["dy"] = float(ch["dy"]) + float(ch["vy"]) * dt
				ch["rot"] = float(ch["rot"]) + float(ch["rot_spd"]) * dt
				var node := _chunk_nodes[i]
				node.position = Vector2(float(ch["cx"]) + float(ch["dx"]), float(ch["cy"]) + float(ch["dy"]))
				node.rotation = float(ch["rot"])
				node.modulate.a = clampf(cfade * 1.5, 0.0, 1.0)

	queue_redraw()


func _draw() -> void:
	# Vẽ viền phát sáng cho từng mảnh kính vỡ & mảnh bay
	if _shatter_active:
		var fade := clampf(1.0 - (_shatter_t / _shatter_dur), 0.0, 1.0)
		var sc := fade * _shatter_boost
		var edge_c := Color(_shatter_edge.r, _shatter_edge.g, _shatter_edge.b, fade * 0.78)
		var core_c := Color(_shatter_core.r, _shatter_core.g, _shatter_core.b, fade * 0.95)
		for p in _shatter_polys:
			var pos := Vector2(float(p["cx"]) + float(p["ox"]) * sc, float(p["cy"]) + float(p["oy"]) * sc)
			var rot := float(p["rot"]) * sc
			var lpts: PackedVector2Array = p["local_pts"]
			var wpts := PackedVector2Array()
			for lp in lpts:
				wpts.append(pos + lp.rotated(rot))
			wpts.append(wpts[0])
			draw_polyline(wpts, edge_c, 6.5, true)
			draw_polyline(wpts, core_c, 2.8, true)

	if _chunks_active:
		var cfade := clampf(1.0 - (_chunks_t / _chunks_dur), 0.0, 1.0)
		var border_c := Color(_chunk_edge.r, _chunk_edge.g, _chunk_edge.b, cfade * 0.92)
		for ch in _chunks:
			var pos := Vector2(float(ch["cx"]) + float(ch["dx"]), float(ch["cy"]) + float(ch["dy"]))
			var rot := float(ch["rot"])
			var lpts: PackedVector2Array = ch["local_pts"]
			var wpts := PackedVector2Array()
			for lp in lpts:
				wpts.append(pos + lp.rotated(rot))
			wpts.append(wpts[0])
			draw_polyline(wpts, border_c, 3.6, true)


func _clear_shatter_nodes() -> void:
	for n in _poly_nodes:
		if is_instance_valid(n):
			n.queue_free()
	_poly_nodes.clear()
	_shatter_polys.clear()
	if is_instance_valid(_shatter_bg):
		_shatter_bg.visible = false


func _clear_chunk_nodes() -> void:
	for n in _chunk_nodes:
		if is_instance_valid(n):
			n.queue_free()
	_chunk_nodes.clear()
	_chunks.clear()
