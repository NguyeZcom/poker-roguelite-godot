class_name PRVfxGeometryRenderer
extends Node2D
## Bộ dựng hình 20+ hiệu ứng VFX Hình Học (Part 6/10 của Animation - v2.html v1.4).
## Tách gọn thành module độc lập để VfxTimelinePlayer điều phối sạch sẽ.

var items: Array[Dictionary] = []
var sparks: Array[Dictionary] = []


func _ready() -> void:
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = mat


func clear_all() -> void:
	items.clear()
	sparks.clear()
	queue_redraw()


func has_active() -> bool:
	return not items.is_empty() or not sparks.is_empty()


func spawn_event(ev_type: String, ev: Dictionary, ctx: Dictionary, pal: Dictionary, world_time: float) -> bool:
	var col := PRVfxPaletteUtil.resolve_color(pal, ev, world_time, "edge")
	var core: Color = pal.get("core", Color.WHITE)
	var acc := PRVfxPaletteUtil.live_accent(pal, world_time)
	var dur := maxf(0.18, float(ev.get("duration", 0.55)))

	match ev_type:
		"sparks":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
			var cnt := mini(int(ev.get("count", 24)), 90)
			var spd := float(ev.get("speed", 1.0))
			for i in range(cnt):
				var ang := randf() * TAU
				var v := randf_range(160.0, 620.0) * spd
				var life := randf_range(0.20, 0.52)
				sparks.append({
					"x": pt.x, "y": pt.y, "vx": cos(ang) * v, "vy": sin(ang) * v,
					"life": life, "max_life": life,
					"w": randf_range(2.0, 4.8), "l": randf_range(16.0, 42.0),
					"col": core if i % 3 == 0 else (col if i % 3 == 1 else acc),
				})
			return true

		"crescent":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
			var ang := float(ev.get("angle", float(ctx.get("angle", 0.0))))
			items.append({
				"type": "crescent", "x": pt.x, "y": pt.y, "angle": ang,
				"r": float(ev.get("radius", 165.0)), "thick": float(ev.get("thickness", 30.0)),
				"life": dur, "max_life": dur, "col": col, "core": core,
			})
			return true

		"rift":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
			var ang := float(ev.get("angle", float(ctx.get("angle", 0.0))))
			items.append({
				"type": "rift", "x": pt.x, "y": pt.y, "angle": ang,
				"w": float(ev.get("width", 42.0)), "is_canyon": bool(ev.get("is_canyon", false)),
				"life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"ring":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
			items.append({
				"type": "ring", "x": pt.x, "y": pt.y, "r": 16.0,
				"max_r": float(ev.get("max_r", 240.0)), "lw": float(ev.get("lw", 8.0)),
				"life": dur, "max_life": dur, "col": col, "core": core,
			})
			return true

		"shockwave_ripple":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
			items.append({
				"type": "shockwave_ripple", "x": pt.x, "y": pt.y,
				"max_r": float(ev.get("max_r", 340.0)),
				"life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"wind_cone":
			var p_from := PRVfxPaletteUtil.resolve_anchor(String(ev.get("from", "hero")), ctx, ev)
			var p_to := PRVfxPaletteUtil.resolve_anchor(String(ev.get("to", "boss")), ctx, ev)
			var ang := (p_to - p_from).angle() + float(ev.get("angle_offset", 0.0))
			items.append({
				"type": "wind_cone", "x": p_to.x, "y": p_to.y, "angle": ang,
				"len": float(ev.get("length", 210.0)),
				"life": dur, "max_life": dur, "col": col, "core": core,
			})
			return true

		"lightning_bolt":
			var p_from := PRVfxPaletteUtil.resolve_anchor(String(ev.get("from", "boss_sky")), ctx, ev)
			var p_to := PRVfxPaletteUtil.resolve_anchor(String(ev.get("to", "boss")), ctx, ev)
			var cnt := mini(int(ev.get("count", 3)), 8)
			var jit := float(ev.get("jitter", 44.0))
			var w := float(ev.get("width", 5.5))
			for _i in range(cnt):
				items.append({
					"type": "lightning_bolt", "pts": _build_jagged(p_from, p_to, 9, jit),
					"w": w, "life": dur, "max_life": dur, "col": col, "core": core,
				})
			return true

		"lightning_gather":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "hero")), ctx, ev)
			var cnt := mini(int(ev.get("count", 6)), 10)
			var rad := float(ev.get("radius", 240.0))
			for _i in range(cnt):
				var a := randf() * TAU
				var start := pt + Vector2(cos(a), sin(a)) * randf_range(rad * 0.65, rad)
				items.append({
					"type": "lightning_bolt", "pts": _build_jagged(start, pt, 7, 28.0),
					"w": 4.2, "life": dur, "max_life": dur, "col": col, "core": core,
				})
			return true

		"crackle_chain":
			var p_from := PRVfxPaletteUtil.resolve_anchor(String(ev.get("from", "hero")), ctx, ev)
			var p_to := PRVfxPaletteUtil.resolve_anchor(String(ev.get("to", "boss")), ctx, ev)
			var cnt := mini(int(ev.get("count", 5)), 10)
			for i in range(cnt):
				var off := Vector2(randf_range(-40.0, 40.0), randf_range(-55.0, 55.0))
				items.append({
					"type": "lightning_bolt", "pts": _build_jagged(p_from, p_to + off, 10, 48.0),
					"w": 4.5, "life": dur, "max_life": dur, "col": col if i % 2 == 0 else acc, "core": core,
				})
			return true

		"projectile_volley":
			var p_from := PRVfxPaletteUtil.resolve_anchor(String(ev.get("from", "hero")), ctx, ev)
			var p_to := PRVfxPaletteUtil.resolve_anchor(String(ev.get("to", "boss")), ctx, ev)
			var cnt := mini(int(ev.get("count", 5)), 18)
			var spread := float(ev.get("spread_y", 95.0))
			var sh_ratio := float(ev.get("shuriken_ratio", 0.5))
			var sz := float(ev.get("size", 18.0))
			var projs: Array = []
			for i in range(cnt):
				var frac := (float(i) / maxf(1.0, float(cnt - 1))) - 0.5
				projs.append({
					"sx": p_from.x, "sy": p_from.y + frac * spread * 0.35,
					"tx": p_to.x + randf_range(-110.0, 110.0),
					"ty": p_to.y + frac * spread + randf_range(-35.0, 35.0),
					"delay": float(i) * 0.025,
					"shuriken": randf() < sh_ratio,
				})
			items.append({
				"type": "projectile_volley", "projs": projs, "size": sz,
				"t": 0.0, "life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"zigzag_volley":
			var p_from := PRVfxPaletteUtil.resolve_anchor(String(ev.get("from", "hero")), ctx, ev)
			var p_to := PRVfxPaletteUtil.resolve_anchor(String(ev.get("to", "boss")), ctx, ev)
			var cnt := mini(int(ev.get("count", 4)), 10)
			var bends := clampi(int(ev.get("bends", 3)), 2, 6)
			var paths: Array = []
			for i in range(cnt):
				var pts := PackedVector2Array([p_from])
				for b in range(1, bends):
					var f := float(b) / float(bends)
					var mid := p_from.lerp(p_to, f) + Vector2(randf_range(-120.0, 120.0), (1.0 if (b + i) % 2 == 0 else -1.0) * randf_range(95.0, 195.0))
					pts.append(mid)
				pts.append(p_to + Vector2(randf_range(-90.0, 90.0), randf_range(-75.0, 75.0)))
				paths.append({"pts": pts, "delay": float(i) * 0.05})
			items.append({
				"type": "zigzag_volley", "paths": paths,
				"t": 0.0, "life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"swarm_spiral_barrage":
			var p_from := PRVfxPaletteUtil.resolve_anchor(String(ev.get("from", "hero")), ctx, ev)
			var p_to := PRVfxPaletteUtil.resolve_anchor(String(ev.get("to", "boss")), ctx, ev)
			var cnt := mini(int(ev.get("count", 28)), 48)
			var darts: Array = []
			for i in range(cnt):
				darts.append({
					"phase": float(i) * 0.42, "amp": randf_range(55.0, 160.0),
					"delay": float(i) * 0.018, "tx_off": randf_range(-120.0, 120.0),
					"ty_off": randf_range(-90.0, 90.0),
				})
			items.append({
				"type": "swarm_spiral_barrage", "from": p_from, "to": p_to, "darts": darts,
				"t": 0.0, "life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"sky_rain":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
			var cnt := mini(int(ev.get("count", 36)), 55)
			var drops: Array = []
			for i in range(cnt):
				var tx := pt.x + randf_range(-240.0, 240.0)
				var ty := pt.y + randf_range(-110.0, 140.0)
				drops.append({
					"sx": tx - randf_range(120.0, 260.0), "sy": -40.0,
					"tx": tx, "ty": ty, "delay": float(i) * 0.016,
				})
			items.append({
				"type": "sky_rain", "drops": drops, "size": float(ev.get("size", 16.0)),
				"t": 0.0, "life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"fan_3layer":
			var gather := PRVfxPaletteUtil.resolve_anchor(String(ev.get("gather_at", "top_center")), ctx, ev)
			var p_to := PRVfxPaletteUtil.resolve_anchor(String(ev.get("to", "boss")), ctx, ev)
			var cnt := mini(int(ev.get("blade_count", 24)), 36)
			items.append({
				"type": "fan_3layer", "gather": gather, "to": p_to, "count": cnt,
				"t": 0.0, "life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"nested_orbits":
			var p_to := PRVfxPaletteUtil.resolve_anchor(String(ev.get("to", "boss")), ctx, ev)
			var waves := clampi(int(ev.get("waves", 4)), 2, 6)
			items.append({
				"type": "nested_orbits", "to": p_to, "waves": waves,
				"t": 0.0, "life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"sky_pillar":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
			items.append({
				"type": "sky_pillar", "x": pt.x, "y": maxf(pt.y, 520.0),
				"w": float(ev.get("width", 130.0)),
				"life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"sky_pillar_barrage":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
			var cnt := clampi(int(ev.get("count", 5)), 2, 9)
			var spread := float(ev.get("spread_x", 420.0))
			for i in range(cnt):
				var frac := (float(i) / maxf(1.0, float(cnt - 1))) - 0.5
				items.append({
					"type": "sky_pillar", "x": pt.x + frac * spread, "y": maxf(pt.y, 530.0),
					"w": 78.0, "delay": float(i) * 0.08, "t": 0.0,
					"life": dur, "max_life": dur, "col": col if i % 2 == 0 else acc, "core": core, "acc": acc,
				})
			return true

		"ground_fissure":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
			var length := float(ev.get("length", 480.0))
			var start := Vector2(pt.x - length * 0.5, 582.0)
			var end_p := Vector2(pt.x + length * 0.5, 582.0)
			items.append({
				"type": "ground_fissure", "pts": _build_jagged(start, end_p, 11, 22.0),
				"life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"ground_impale":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
			var cnt := clampi(int(ev.get("count", 9)), 3, 16)
			var spikes: Array = []
			for i in range(cnt):
				var frac := (float(i) / maxf(1.0, float(cnt - 1))) - 0.5
				spikes.append({
					"x": pt.x + frac * 340.0, "y": 588.0,
					"h": randf_range(170.0, 290.0), "w": randf_range(16.0, 28.0),
					"tilt": frac * 0.35 + randf_range(-0.1, 0.1),
				})
			items.append({
				"type": "ground_impale", "spikes": spikes,
				"t": 0.0, "life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"claw_slash":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "hero")), ctx, ev)
			items.append({
				"type": "claw_slash", "x": pt.x, "y": pt.y,
				"strikes": clampi(int(ev.get("strikes", 3)), 2, 5),
				"angle": float(ev.get("angle", -0.65)),
				"len": float(ev.get("length", 210.0)),
				"life": dur, "max_life": dur, "col": col, "core": core,
			})
			return true

	return false


func _build_jagged(a: Vector2, b: Vector2, segs: int, jitter: float) -> PackedVector2Array:
	var pts := PackedVector2Array([a])
	var dir := (b - a).normalized()
	var nrm := Vector2(-dir.y, dir.x)
	for i in range(1, segs):
		var f := float(i) / float(segs)
		var env := sin(f * PI)
		pts.append(a.lerp(b, f) + nrm * randf_range(-jitter, jitter) * env)
	pts.append(b)
	return pts


func step(dt: float) -> void:
	if items.is_empty() and sparks.is_empty():
		return

	var i: int = items.size() - 1
	while i >= 0:
		var it: Dictionary = items[i]
		it["t"] = float(it.get("t", 0.0)) + dt
		it["life"] = float(it["life"]) - dt
		if String(it["type"]) == "ring":
			var prog := 1.0 - clampf(float(it["life"]) / maxf(0.01, float(it["max_life"])), 0.0, 1.0)
			it["r"] = lerpf(16.0, float(it["max_r"]), 1.0 - pow(1.0 - prog, 2.5))
		if float(it["life"]) <= 0.0:
			items.remove_at(i)
		i -= 1

	var si: int = sparks.size() - 1
	while si >= 0:
		var sp: Dictionary = sparks[si]
		sp["x"] = float(sp["x"]) + float(sp["vx"]) * dt
		sp["y"] = float(sp["y"]) + float(sp["vy"]) * dt
		sp["vx"] = float(sp["vx"]) * (1.0 - minf(1.0, dt * 3.0))
		sp["vy"] = float(sp["vy"]) * (1.0 - minf(1.0, dt * 3.0)) + 160.0 * dt
		sp["life"] = float(sp["life"]) - dt
		if float(sp["life"]) <= 0.0:
			sparks.remove_at(si)
		si -= 1

	queue_redraw()


func _draw() -> void:
	for it in items:
		var t_name := String(it["type"])
		var max_l := maxf(0.01, float(it["max_life"]))
		var life := clampf(float(it["life"]), 0.0, max_l)
		var fade := life / max_l
		var prog := 1.0 - fade
		var col: Color = it["col"]
		var core: Color = it["core"]
		var acc: Color = it.get("acc", col)

		match t_name:
			"crescent":
				_draw_crescent(Vector2(float(it["x"]), float(it["y"])), float(it["angle"]), float(it["r"]), float(it["thick"]), fade, col, core)
			"rift":
				_draw_rift(Vector2(float(it["x"]), float(it["y"])), float(it["angle"]), float(it["w"]), bool(it["is_canyon"]), fade, col, core, acc)
			"ring":
				var pt := Vector2(float(it["x"]), float(it["y"]))
				var r := float(it["r"])
				var lw := float(it["lw"]) * fade
				draw_arc(pt, r, 0.0, TAU, 48, Color(col.r, col.g, col.b, fade * 0.85), maxf(1.5, lw * 1.6), true)
				draw_arc(pt, r, 0.0, TAU, 48, Color(core.r, core.g, core.b, fade), maxf(1.0, lw * 0.6), true)
			"shockwave_ripple":
				var pt := Vector2(float(it["x"]), float(it["y"]))
				var max_r := float(it["max_r"])
				for k in range(3):
					var p := clampf(prog * 1.25 - float(k) * 0.16, 0.0, 1.0)
					if p > 0.0:
						var rf := 1.0 - p
						draw_arc(pt, lerpf(24.0, max_r, p), 0.0, TAU, 48, Color(col.r, col.g, col.b, rf * 0.72), maxf(1.5, 11.0 * rf), true)
			"wind_cone":
				_draw_wind_cone(Vector2(float(it["x"]), float(it["y"])), float(it["angle"]), float(it["len"]), fade, col, core)
			"lightning_bolt":
				var pts: PackedVector2Array = it["pts"]
				var w := float(it["w"])
				if pts.size() >= 2:
					draw_polyline(pts, Color(col.r, col.g, col.b, fade * 0.55), w * 3.0, true)
					draw_polyline(pts, Color(core.r, core.g, core.b, fade), maxf(1.5, w * 0.85), true)
			"projectile_volley":
				_draw_projectiles(it, col, core, acc)
			"zigzag_volley":
				_draw_zigzag(it, col, core, acc, fade)
			"swarm_spiral_barrage":
				_draw_swarm(it, col, core, acc)
			"sky_rain":
				_draw_sky_rain(it, col, core, acc)
			"fan_3layer":
				_draw_fan_3layer(it, col, core, acc, prog, fade)
			"nested_orbits":
				_draw_nested_orbits(it, col, core, acc, prog, fade)
			"sky_pillar":
				var del := float(it.get("delay", 0.0))
				var el := float(it.get("t", 0.0)) - del
				if el >= 0.0:
					var pw := float(it["w"]) * (0.45 + 0.55 * sin(minf(1.0, prog * 2.2) * PI * 0.5)) * fade
					var px := float(it["x"])
					var py := float(it["y"])
					draw_rect(Rect2(px - pw * 0.9, 0.0, pw * 1.8, py), Color(col.r, col.g, col.b, fade * 0.36))
					draw_rect(Rect2(px - pw * 0.45, 0.0, pw * 0.9, py), Color(col.r, col.g, col.b, fade * 0.72))
					draw_rect(Rect2(px - pw * 0.2, 0.0, pw * 0.4, py), Color(core.r, core.g, core.b, fade * 0.95))
					draw_circle(Vector2(px, py), pw * 1.15, Color(col.r, col.g, col.b, fade * 0.48))
			"ground_fissure":
				var pts: PackedVector2Array = it["pts"]
				if pts.size() >= 2:
					draw_polyline(pts, Color(col.r, col.g, col.b, fade * 0.75), 18.0 * fade, true)
					draw_polyline(pts, Color(core.r, core.g, core.b, fade * 0.95), 6.0 * fade, true)
			"ground_impale":
				var rise := minf(1.0, prog * 3.8)
				for sp in (it["spikes"] as Array):
					var base := Vector2(float(sp["x"]), float(sp["y"]))
					var sh := float(sp["h"]) * rise
					var sw := float(sp["w"])
					draw_set_transform(base, float(sp["tilt"]), Vector2.ONE)
					var poly := PackedVector2Array([Vector2(-sw * 0.5, 0), Vector2(0, -sh), Vector2(sw * 0.5, 0)])
					draw_colored_polygon(poly, Color(col.r, col.g, col.b, fade * 0.78))
					draw_line(Vector2.ZERO, Vector2(0, -sh * 0.92), Color(core.r, core.g, core.b, fade), 3.0)
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			"claw_slash":
				var pt := Vector2(float(it["x"]), float(it["y"]))
				var ang := float(it["angle"])
				var length := float(it["len"])
				var st := int(it["strikes"])
				draw_set_transform(pt, ang, Vector2.ONE)
				for k in range(st):
					var oy := (float(k) - float(st - 1) * 0.5) * 26.0
					var p0 := Vector2(-length * 0.5, oy)
					var p1 := Vector2(length * 0.5, oy)
					draw_line(p0, p1, Color(col.r, col.g, col.b, fade * 0.82), 12.0 * fade)
					draw_line(p0, p1, Color(core.r, core.g, core.b, fade), 4.0 * fade)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	for sp in sparks:
		var sf := clampf(float(sp["life"]) / maxf(0.01, float(sp["max_life"])), 0.0, 1.0)
		var p := Vector2(float(sp["x"]), float(sp["y"]))
		var v := Vector2(float(sp["vx"]), float(sp["vy"]))
		var d := v.normalized() if v.length_squared() > 1.0 else Vector2.RIGHT
		var sc: Color = sp["col"]
		draw_line(p, p - d * float(sp["l"]) * sf, Color(sc.r, sc.g, sc.b, sf), float(sp["w"]) * sf)


func _draw_crescent(pt: Vector2, ang: float, r: float, thick: float, fade: float, col: Color, core: Color) -> void:
	draw_set_transform(pt, ang, Vector2.ONE)
	var segs := 20
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for i in range(segs + 1):
		var f := float(i) / float(segs)
		var a := lerpf(-1.25, 1.25, f)
		var w := sin(f * PI) * thick * fade
		outer.append(Vector2(cos(a) * (r + w * 0.5), sin(a) * (r + w * 0.5)))
		inner.append(Vector2(cos(a) * (r - w * 0.5), sin(a) * (r - w * 0.5)))
	inner.reverse()
	var poly := PackedVector2Array()
	poly.append_array(outer)
	poly.append_array(inner)
	if poly.size() >= 3:
		draw_colored_polygon(poly, Color(col.r, col.g, col.b, fade * 0.78))
		draw_arc(Vector2.ZERO, r, -1.15, 1.15, 20, Color(core.r, core.g, core.b, fade), maxf(2.0, thick * 0.28 * fade), true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_rift(pt: Vector2, ang: float, w: float, is_canyon: bool, fade: float, col: Color, core: Color, acc: Color) -> void:
	var half_l := 1250.0 if is_canyon else 520.0
	draw_set_transform(pt, ang, Vector2.ONE)
	var hw := w * fade
	draw_line(Vector2(-half_l, 0), Vector2(half_l, 0), Color(acc.r, acc.g, acc.b, fade * 0.38), hw * 2.2)
	draw_line(Vector2(-half_l, 0), Vector2(half_l, 0), Color(col.r, col.g, col.b, fade * 0.85), hw)
	draw_line(Vector2(-half_l, 0), Vector2(half_l, 0), Color(core.r, core.g, core.b, fade), maxf(2.0, hw * 0.36))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_wind_cone(pt: Vector2, ang: float, length: float, fade: float, col: Color, core: Color) -> void:
	draw_set_transform(pt, ang, Vector2.ONE)
	var w := length * 0.42 * (1.2 - fade * 0.3)
	var poly := PackedVector2Array([Vector2(length * 0.35, 0), Vector2(-length, -w), Vector2(-length, w)])
	draw_colored_polygon(poly, Color(col.r, col.g, col.b, fade * 0.42))
	draw_line(Vector2(-length, -w * 0.6), Vector2(length * 0.35, 0), Color(core.r, core.g, core.b, fade * 0.9), 4.0 * fade)
	draw_line(Vector2(-length, w * 0.6), Vector2(length * 0.35, 0), Color(core.r, core.g, core.b, fade * 0.9), 4.0 * fade)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_shuriken(pos: Vector2, rot: float, sz: float, col: Color, core: Color, alpha: float) -> void:
	draw_set_transform(pos, rot, Vector2.ONE)
	for k in range(4):
		var a := float(k) * PI * 0.5
		var p1 := Vector2(cos(a), sin(a)) * sz
		var p2 := Vector2(cos(a + 0.45), sin(a + 0.45)) * (sz * 0.36)
		var p3 := Vector2(cos(a - 0.45), sin(a - 0.45)) * (sz * 0.36)
		draw_colored_polygon(PackedVector2Array([Vector2.ZERO, p2, p1, p3]), Color(col.r, col.g, col.b, alpha))
	draw_circle(Vector2.ZERO, sz * 0.22, Color(core.r, core.g, core.b, alpha))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_projectiles(it: Dictionary, col: Color, core: Color, acc: Color) -> void:
	var t := float(it["t"])
	var dur := maxf(0.15, float(it["max_life"]))
	var sz := float(it["size"])
	for p in (it["projs"] as Array):
		var el := t - float(p["delay"])
		if el < 0.0:
			continue
		var prog := clampf(el / (dur * 0.65), 0.0, 1.0)
		var s := Vector2(float(p["sx"]), float(p["sy"]))
		var e := Vector2(float(p["tx"]), float(p["ty"]))
		var cur := s.lerp(e, prog)
		var prev := s.lerp(e, maxf(0.0, prog - 0.22))
		var a := 1.0 - maxf(0.0, (prog - 0.85) / 0.15)
		draw_line(prev, cur, Color(acc.r, acc.g, acc.b, a * 0.55), 5.0)
		if bool(p["shuriken"]):
			_draw_shuriken(cur, t * 22.0, sz, col, core, a)
		else:
			draw_line(prev, cur, Color(core.r, core.g, core.b, a), 3.5)


func _draw_zigzag(it: Dictionary, col: Color, core: Color, acc: Color, fade: float) -> void:
	var t := float(it["t"])
	for p in (it["paths"] as Array):
		if t < float(p["delay"]):
			continue
		var pts: PackedVector2Array = p["pts"]
		if pts.size() >= 2:
			draw_polyline(pts, Color(acc.r, acc.g, acc.b, fade * 0.45), 14.0 * fade, true)
			draw_polyline(pts, Color(col.r, col.g, col.b, fade * 0.88), 6.0 * fade, true)
			draw_polyline(pts, Color(core.r, core.g, core.b, fade), 2.5 * fade, true)


func _draw_swarm(it: Dictionary, col: Color, core: Color, acc: Color) -> void:
	var t := float(it["t"])
	var dur := maxf(0.2, float(it["max_life"]))
	var s: Vector2 = it["from"]
	var e: Vector2 = it["to"]
	var dir := (e - s).normalized()
	var nrm := Vector2(-dir.y, dir.x)
	for d in (it["darts"] as Array):
		var el := t - float(d["delay"])
		if el < 0.0:
			continue
		var prog := clampf(el / (dur * 0.72), 0.0, 1.0)
		var target := e + Vector2(float(d["tx_off"]), float(d["ty_off"]))
		var wave := sin(prog * PI * 3.0 + float(d["phase"])) * float(d["amp"]) * sin(prog * PI)
		var cur := s.lerp(target, prog) + nrm * wave
		var a := sin(prog * PI)
		_draw_shuriken(cur, t * 24.0 + float(d["phase"]), 15.0, col if int(float(d["phase"]) * 10.0) % 2 == 0 else acc, core, a)


func _draw_sky_rain(it: Dictionary, col: Color, core: Color, acc: Color) -> void:
	var t := float(it["t"])
	var dur := maxf(0.2, float(it["max_life"]))
	for d in (it["drops"] as Array):
		var el := t - float(d["delay"])
		if el < 0.0:
			continue
		var prog := clampf(el / (dur * 0.55), 0.0, 1.0)
		var s := Vector2(float(d["sx"]), float(d["sy"]))
		var e := Vector2(float(d["tx"]), float(d["ty"]))
		var cur := s.lerp(e, prog)
		var tail := s.lerp(e, maxf(0.0, prog - 0.18))
		if prog < 1.0:
			draw_line(tail, cur, Color(col.r, col.g, col.b, 0.85), 5.0)
			draw_line(tail, cur, Color(core.r, core.g, core.b, 0.95), 2.0)
		else:
			var pf := clampf(1.0 - (el - dur * 0.55) / 0.45, 0.0, 1.0)
			if pf > 0.0:
				draw_arc(e, 32.0 * (1.2 - pf * 0.4), 0.0, TAU, 16, Color(acc.r, acc.g, acc.b, pf * 0.8), 3.0 * pf, true)


func _draw_fan_3layer(it: Dictionary, col: Color, core: Color, acc: Color, prog: float, fade: float) -> void:
	var gather: Vector2 = it["gather"]
	var to_p: Vector2 = it["to"]
	var cnt := int(it["count"])
	var fire_prog := clampf((prog - 0.42) / 0.58, 0.0, 1.0)
	for i in range(cnt):
		var layer := i % 3
		var frac := float(i) / maxf(1.0, float(cnt - 1)) - 0.5
		var ang := frac * 2.1 - PI * 0.5
		var rad := 115.0 + float(layer) * 58.0
		var home := gather + Vector2(cos(ang), sin(ang)) * rad
		var pos := home.lerp(to_p, fire_prog * fire_prog)
		var rot := (to_p - pos).angle() if fire_prog > 0.05 else ang
		var c := col if layer == 0 else (acc if layer == 1 else core)
		draw_set_transform(pos, rot, Vector2.ONE)
		var blade := PackedVector2Array([Vector2(-24, 0), Vector2(0, -6), Vector2(28, 0), Vector2(0, 6)])
		draw_colored_polygon(blade, Color(c.r, c.g, c.b, fade * 0.92))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_nested_orbits(it: Dictionary, col: Color, core: Color, acc: Color, prog: float, fade: float) -> void:
	var pt: Vector2 = it["to"]
	var waves := int(it["waves"])
	var t := float(it["t"])
	for w in range(waves):
		var r := (120.0 + float(w) * 78.0) * (1.0 - prog * 0.55)
		var dir := 1.0 if w % 2 == 0 else -1.0
		var c := col if w % 2 == 0 else acc
		draw_arc(pt, r, 0.0, TAU, 40, Color(c.r, c.g, c.b, fade * 0.65), 3.0, true)
		var n := 6 + w * 2
		for k in range(n):
			var a := t * (3.2 + float(w) * 0.8) * dir + float(k) * (TAU / float(n))
			_draw_shuriken(pt + Vector2(cos(a), sin(a)) * r, a * 2.0, 16.0, c, core, fade * 0.95)
