class_name PRVfxAdvancedRenderer
extends Node2D
## Bộ dựng hình 24+ hiệu ứng VFX Cao Cấp (Part 7/10 của Animation - v2.html v1.4).
## Bao gồm: buddha_palm, giant_sky_sword, caro_grid_slash, giant_overhead_cleave,
## bagua_array, pentagram_array, dragon_surge, dragon_scatter, phantom_shuriken_blitz,
## twin_palm_clap, horizontal_palm_barrage, talisman_seal, talisman_twist,
## tethered_fan_slashes, thunder_wall, spectral_chains, chain_seal, bamboo_vortex,
## ink_brush_slash, ink_slash, kanji_impact, shield_dome, heal_orbs, lotus_bloom.

var items: Array[Dictionary] = []
var _font: Font = null


func _ready() -> void:
	_font = ThemeDB.fallback_font
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = mat


func clear_all() -> void:
	items.clear()
	queue_redraw()


func has_active() -> bool:
	return not items.is_empty()


func spawn_event(ev_type: String, ev: Dictionary, ctx: Dictionary, pal: Dictionary, world_time: float) -> bool:
	var col := PRVfxPaletteUtil.resolve_color(pal, ev, world_time, "edge")
	var core: Color = pal.get("core", Color.WHITE)
	var acc := PRVfxPaletteUtil.live_accent(pal, world_time)
	var dur := maxf(0.22, float(ev.get("duration", 0.95)))

	match ev_type:
		"buddha_palm":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
			items.append({
				"type": "buddha_palm", "x": pt.x, "y": pt.y,
				"size": float(ev.get("size", 260.0)), "t": 0.0,
				"life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"giant_sky_sword":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
			items.append({
				"type": "giant_sky_sword", "x": pt.x, "y": pt.y,
				"h": float(ev.get("height", 640.0)), "w": float(ev.get("width", 145.0)),
				"t": 0.0, "life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"caro_grid_slash":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
			var counts: Array = ev.get("counts", [1, 2, 4, 8])
			items.append({
				"type": "caro_grid_slash", "x": pt.x, "y": pt.y,
				"counts": counts, "wave_delay": float(ev.get("wave_delay", 0.22)),
				"bw": float(ev.get("box_w", 460.0)), "bh": float(ev.get("box_h", 340.0)),
				"t": 0.0, "life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"giant_overhead_cleave":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
			items.append({
				"type": "giant_overhead_cleave", "x": pt.x, "y": pt.y,
				"t": 0.0, "life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"bagua_array":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
			items.append({
				"type": "bagua_array", "x": pt.x, "y": pt.y,
				"r": float(ev.get("radius", 210.0)), "t": 0.0,
				"life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"pentagram_array":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
			items.append({
				"type": "pentagram_array", "x": pt.x, "y": pt.y,
				"r": float(ev.get("radius", 220.0)), "flat": bool(ev.get("flat", false)),
				"spin_dir": float(ev.get("spin_dir", 1.0)), "t": 0.0,
				"life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"dragon_surge":
			var p_from := PRVfxPaletteUtil.resolve_anchor(String(ev.get("from", "hero")), ctx, ev)
			var p_to := PRVfxPaletteUtil.resolve_anchor(String(ev.get("to", "boss")), ctx, ev)
			items.append({
				"type": "dragon_surge", "from": p_from, "to": p_to,
				"scale": float(ev.get("scale", 1.0)), "arc_amp": float(ev.get("arc_amp", 120.0)),
				"t": 0.0, "life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"dragon_scatter":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
			var cnt := clampi(int(ev.get("count", 4)), 2, 6)
			var rad := float(ev.get("radius", 340.0))
			for i in range(cnt):
				var a := float(i) * (TAU / float(cnt)) + randf_range(-0.2, 0.2)
				items.append({
					"type": "dragon_surge", "from": pt, "to": pt + Vector2(cos(a), sin(a)) * rad,
					"scale": 0.72, "arc_amp": 75.0,
					"t": 0.0, "life": dur, "max_life": dur, "col": col if i % 2 == 0 else acc, "core": core, "acc": acc,
				})
			return true

		"phantom_shuriken_blitz":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
			items.append({
				"type": "phantom_shuriken_blitz", "x": pt.x, "y": pt.y,
				"t": 0.0, "life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"twin_palm_clap":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
			items.append({
				"type": "twin_palm_clap", "x": pt.x, "y": pt.y,
				"size": float(ev.get("size", 210.0)), "t": 0.0,
				"life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"horizontal_palm_barrage":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
			var orig: Vector2 = ctx.get("origin", Vector2(490.0, 445.0))
			var cnt := clampi(int(ev.get("count", 10)), 4, 16)
			var palms: Array = []
			for i in range(cnt):
				palms.append({
					"delay": float(i) * 0.055, "oy": randf_range(-110.0, 110.0),
					"sz": randf_range(58.0, 96.0),
				})
			items.append({
				"type": "horizontal_palm_barrage", "from": orig, "to": pt, "palms": palms,
				"t": 0.0, "life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"talisman_seal":
			var p_from := PRVfxPaletteUtil.resolve_anchor(String(ev.get("from", "hero")), ctx, ev)
			var p_to := PRVfxPaletteUtil.resolve_anchor(String(ev.get("to", "boss")), ctx, ev)
			items.append({
				"type": "talisman_seal", "from": p_from, "to": p_to,
				"count": clampi(int(ev.get("count", 8)), 3, 16),
				"t": 0.0, "life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"talisman_twist":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
			items.append({
				"type": "talisman_twist", "x": pt.x, "y": pt.y,
				"count": clampi(int(ev.get("count", 10)), 4, 18),
				"r": float(ev.get("radius", 180.0)), "sz": float(ev.get("size", 32.0)),
				"t": 0.0, "life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"tethered_fan_slashes":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
			items.append({
				"type": "tethered_fan_slashes", "x": pt.x, "y": pt.y,
				"blades": clampi(int(ev.get("blades", 6)), 3, 12),
				"spin_spd": float(ev.get("spin_speed", 7.0)),
				"t": 0.0, "life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"thunder_wall":
			var p_from := PRVfxPaletteUtil.resolve_anchor(String(ev.get("from", "hero")), ctx, ev)
			var p_to := PRVfxPaletteUtil.resolve_anchor(String(ev.get("to", "boss")), ctx, ev)
			items.append({
				"type": "thunder_wall", "from": p_from, "to": p_to,
				"t": 0.0, "life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"spectral_chains", "chain_seal":
			var p_from := PRVfxPaletteUtil.resolve_anchor(String(ev.get("from", "hero")), ctx, ev)
			var p_to := PRVfxPaletteUtil.resolve_anchor(String(ev.get("to", ev.get("at", "boss"))), ctx, ev)
			items.append({
				"type": "spectral_chains", "from": p_from, "to": p_to,
				"t": 0.0, "life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"bamboo_vortex":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
			items.append({
				"type": "bamboo_vortex", "x": pt.x, "y": pt.y,
				"t": 0.0, "life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"ink_brush_slash", "ink_slash":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
			items.append({
				"type": "ink_brush_slash", "x": pt.x, "y": pt.y,
				"angle": float(ev.get("angle", -0.45)), "len": float(ev.get("length", 420.0)),
				"w": float(ev.get("width", 42.0)),
				"t": 0.0, "life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"kanji_impact":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "boss")), ctx, ev)
			items.append({
				"type": "kanji_impact", "x": pt.x, "y": pt.y,
				"char": String(ev.get("char", "TRẢM")), "size": int(ev.get("size", 110)),
				"t": 0.0, "life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"shield_dome":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "hero")), ctx, ev)
			items.append({
				"type": "shield_dome", "x": pt.x, "y": pt.y,
				"r": float(ev.get("radius", 135.0)), "cracked": bool(ev.get("cracked", false)),
				"t": 0.0, "life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"heal_orbs":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "hero")), ctx, ev)
			var cnt := clampi(int(ev.get("count", 14)), 6, 24)
			var orbs: Array = []
			for i in range(cnt):
				orbs.append({
					"ang": float(i) * (TAU / float(cnt)), "r": float(ev.get("radius", 140.0)) * randf_range(0.5, 1.15),
					"y_off": randf_range(-20.0, 90.0), "sz": randf_range(7.0, 14.0),
				})
			items.append({
				"type": "heal_orbs", "x": pt.x, "y": pt.y, "orbs": orbs,
				"t": 0.0, "life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

		"lotus_bloom":
			var pt := PRVfxPaletteUtil.resolve_anchor(String(ev.get("at", "hero")), ctx, ev)
			items.append({
				"type": "lotus_bloom", "x": pt.x, "y": pt.y,
				"r": float(ev.get("radius", 130.0)), "petals": clampi(int(ev.get("petals", 10)), 6, 16),
				"t": 0.0, "life": dur, "max_life": dur, "col": col, "core": core, "acc": acc,
			})
			return true

	return false


func step(dt: float) -> void:
	if items.is_empty():
		return
	var i: int = items.size() - 1
	while i >= 0:
		var it: Dictionary = items[i]
		it["t"] = float(it["t"]) + dt
		it["life"] = float(it["life"]) - dt
		if float(it["life"]) <= 0.0:
			items.remove_at(i)
		i -= 1
	queue_redraw()


func _draw() -> void:
	for it in items:
		var t_name := String(it["type"])
		var max_l := maxf(0.01, float(it["max_life"]))
		var life := clampf(float(it["life"]), 0.0, max_l)
		var fade := life / max_l
		var prog := 1.0 - fade
		var t := float(it["t"])
		var col: Color = it["col"]
		var core: Color = it["core"]
		var acc: Color = it.get("acc", col)

		match t_name:
			"buddha_palm":
				_draw_buddha_palm(Vector2(float(it["x"]), float(it["y"])), float(it["size"]), prog, fade, col, core, acc)
			"giant_sky_sword":
				_draw_giant_sky_sword(Vector2(float(it["x"]), float(it["y"])), float(it["w"]), float(it["h"]), prog, fade, col, core, acc)
			"caro_grid_slash":
				_draw_caro_grid(it, t, fade, col, core, acc)
			"giant_overhead_cleave":
				_draw_overhead_cleave(Vector2(float(it["x"]), float(it["y"])), prog, fade, col, core)
			"bagua_array":
				_draw_bagua(Vector2(float(it["x"]), float(it["y"])), float(it["r"]), t, fade, col, core, acc)
			"pentagram_array":
				_draw_pentagram(Vector2(float(it["x"]), float(it["y"])), float(it["r"]), bool(it["flat"]), float(it["spin_dir"]), t, fade, col, core, acc)
			"dragon_surge":
				_draw_dragon(it["from"], it["to"], float(it["scale"]), float(it["arc_amp"]), prog, fade, col, core, acc)
			"phantom_shuriken_blitz":
				_draw_phantom_blitz(Vector2(float(it["x"]), float(it["y"])), prog, fade, t, col, core, acc)
			"twin_palm_clap":
				_draw_twin_palm_clap(Vector2(float(it["x"]), float(it["y"])), float(it["size"]), prog, fade, col, core, acc)
			"horizontal_palm_barrage":
				_draw_palm_barrage(it, t, col, core, acc)
			"talisman_seal":
				_draw_talisman_seal(it, prog, fade, t, col, core, acc)
			"talisman_twist":
				_draw_talisman_twist(Vector2(float(it["x"]), float(it["y"])), int(it["count"]), float(it["r"]), float(it["sz"]), t, fade, col, core, acc)
			"tethered_fan_slashes":
				_draw_tethered_fans(Vector2(float(it["x"]), float(it["y"])), int(it["blades"]), float(it["spin_spd"]), t, fade, col, core, acc)
			"thunder_wall":
				_draw_thunder_wall(it["from"], it["to"], prog, fade, t, col, core, acc)
			"spectral_chains":
				_draw_spectral_chains(it["from"], it["to"], prog, fade, col, core, acc)
			"bamboo_vortex":
				_draw_bamboo_vortex(Vector2(float(it["x"]), float(it["y"])), t, fade, col, core, acc)
			"ink_brush_slash":
				_draw_ink_slash(Vector2(float(it["x"]), float(it["y"])), float(it["angle"]), float(it["len"]), float(it["w"]), fade, col, core, acc)
			"kanji_impact":
				_draw_kanji(Vector2(float(it["x"]), float(it["y"])), String(it["char"]), int(it["size"]), prog, fade, col, core)
			"shield_dome":
				_draw_shield_dome(Vector2(float(it["x"]), float(it["y"])), float(it["r"]), bool(it["cracked"]), t, fade, col, core, acc)
			"heal_orbs":
				_draw_heal_orbs(it, prog, fade, t, col, core, acc)
			"lotus_bloom":
				_draw_lotus_bloom(Vector2(float(it["x"]), float(it["y"])), float(it["r"]), int(it["petals"]), prog, fade, col, core, acc)


func _draw_palm_shape(center: Vector2, sz: float, rot: float, col: Color, core: Color, alpha: float) -> void:
	draw_set_transform(center, rot, Vector2.ONE)
	var r := sz * 0.34
	draw_circle(Vector2.ZERO, r * 1.45, Color(col.r, col.g, col.b, alpha * 0.25))
	draw_circle(Vector2.ZERO, r, Color(col.r, col.g, col.b, alpha * 0.85))
	draw_circle(Vector2.ZERO, r * 0.62, Color(core.r, core.g, core.b, alpha * 0.85))
	for i in range(5):
		var a := lerpf(-1.15, 1.15, float(i) / 4.0) - PI * 0.5
		var flen := sz * (0.48 if i == 2 else (0.42 if i == 1 or i == 3 else 0.34))
		var p1 := Vector2(cos(a), sin(a)) * (r * 0.72)
		var p2 := Vector2(cos(a), sin(a)) * (r * 0.72 + flen)
		draw_line(p1, p2, Color(col.r, col.g, col.b, alpha * 0.9), sz * 0.12)
		draw_line(p1, p2, Color(core.r, core.g, core.b, alpha * 0.8), sz * 0.05)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_buddha_palm(pt: Vector2, sz: float, prog: float, fade: float, col: Color, core: Color, acc: Color) -> void:
	var drop := minf(1.0, prog * 2.4)
	var pos := Vector2(pt.x, lerpf(pt.y - 420.0, pt.y, drop * drop))
	draw_arc(pt, sz * (0.65 + prog * 0.9), 0.0, TAU, 48, Color(acc.r, acc.g, acc.b, fade * 0.55), 5.0, true)
	_draw_palm_shape(pos, sz * (1.35 - drop * 0.25), 0.0, col, core, fade)


func _draw_giant_sky_sword(pt: Vector2, w: float, h: float, prog: float, fade: float, col: Color, core: Color, acc: Color) -> void:
	var plunge := minf(1.0, prog * 2.8)
	var tip_y := lerpf(-80.0, pt.y + 80.0, plunge * plunge)
	var top_y := tip_y - h
	var blade := PackedVector2Array([
		Vector2(pt.x - w * 0.35, top_y), Vector2(pt.x + w * 0.35, top_y),
		Vector2(pt.x + w * 0.28, tip_y - h * 0.18), Vector2(pt.x, tip_y),
		Vector2(pt.x - w * 0.28, tip_y - h * 0.18),
	])
	draw_colored_polygon(blade, Color(col.r, col.g, col.b, fade * 0.72))
	draw_line(Vector2(pt.x, top_y), Vector2(pt.x, tip_y), Color(core.r, core.g, core.b, fade), w * 0.16)
	draw_line(Vector2(pt.x - w * 1.1, top_y + h * 0.16), Vector2(pt.x + w * 1.1, top_y + h * 0.16), Color(acc.r, acc.g, acc.b, fade * 0.9), 18.0 * fade)


func _draw_caro_grid(it: Dictionary, t: float, fade: float, col: Color, core: Color, acc: Color) -> void:
	var pt := Vector2(float(it["x"]), float(it["y"]))
	var bw := float(it["bw"])
	var bh := float(it["bh"])
	var wd := float(it["wave_delay"])
	var counts: Array = it["counts"]
	for w_i in range(counts.size()):
		if t < float(w_i) * wd:
			continue
		var n := clampi(int(counts[w_i]), 1, 16)
		var c := col if w_i % 2 == 0 else acc
		for k in range(n):
			var f := (float(k) + 0.5) / float(n) - 0.5
			var a0 := pt + Vector2(f * bw, -bh * 0.55)
			var a1 := pt + Vector2(f * bw, bh * 0.55)
			var b0 := pt + Vector2(-bw * 0.55, f * bh)
			var b1 := pt + Vector2(bw * 0.55, f * bh)
			draw_line(a0, a1, Color(c.r, c.g, c.b, fade * 0.75), 5.5)
			draw_line(a0, a1, Color(core.r, core.g, core.b, fade), 2.0)
			draw_line(b0, b1, Color(c.r, c.g, c.b, fade * 0.75), 5.5)
			draw_line(b0, b1, Color(core.r, core.g, core.b, fade), 2.0)


func _draw_overhead_cleave(pt: Vector2, prog: float, fade: float, col: Color, core: Color) -> void:
	var sweep := lerpf(-2.2, 0.85, minf(1.0, prog * 2.2))
	for k in range(6):
		var c := PRVfxPaletteUtil.shift_hue(col, float(k) * 55.0, 0.75)
		var r := 240.0 + float(k) * 34.0
		draw_arc(pt + Vector2(-120.0, 40.0), r, sweep - 0.9, sweep, 28, Color(c.r, c.g, c.b, fade * 0.82), 18.0 * fade, true)
	draw_arc(pt + Vector2(-120.0, 40.0), 310.0, sweep - 0.7, sweep, 28, Color(core.r, core.g, core.b, fade), 8.0 * fade, true)


func _draw_bagua(pt: Vector2, r: float, t: float, fade: float, col: Color, core: Color, acc: Color) -> void:
	draw_set_transform(pt, t * 1.1, Vector2.ONE)
	draw_arc(Vector2.ZERO, r, 0.0, TAU, 48, Color(col.r, col.g, col.b, fade * 0.85), 5.0, true)
	draw_arc(Vector2.ZERO, r * 0.78, 0.0, TAU, 48, Color(acc.r, acc.g, acc.b, fade * 0.75), 3.0, true)
	draw_arc(Vector2.ZERO, r * 0.34, 0.0, TAU, 32, Color(core.r, core.g, core.b, fade * 0.9), 3.5, true)
	for i in range(8):
		var a := float(i) * (TAU / 8.0)
		var dir := Vector2(cos(a), sin(a))
		var tan_v := Vector2(-dir.y, dir.x)
		for row in range(3):
			var rr := r * (0.83 + float(row) * 0.055)
			var mid := dir * rr
			draw_line(mid - tan_v * 18.0, mid + tan_v * 18.0, Color(core.r, core.g, core.b, fade * 0.85), 3.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_pentagram(pt: Vector2, r: float, flat: bool, spin_dir: float, t: float, fade: float, col: Color, core: Color, acc: Color) -> void:
	var sy := 0.36 if flat else 1.0
	draw_set_transform(pt, 0.0, Vector2(1.0, sy))
	var rot := t * 1.6 * spin_dir
	draw_arc(Vector2.ZERO, r, 0.0, TAU, 48, Color(col.r, col.g, col.b, fade * 0.88), 5.0, true)
	draw_arc(Vector2.ZERO, r * 0.88, 0.0, TAU, 48, Color(acc.r, acc.g, acc.b, fade * 0.65), 2.5, true)
	var verts: Array[Vector2] = []
	for i in range(5):
		var a := rot + float(i) * (TAU / 5.0) - PI * 0.5
		verts.append(Vector2(cos(a), sin(a)) * r * 0.92)
	for i in range(5):
		var p1 := verts[i]
		var p2 := verts[(i + 2) % 5]
		draw_line(p1, p2, Color(col.r, col.g, col.b, fade * 0.85), 6.0)
		draw_line(p1, p2, Color(core.r, core.g, core.b, fade), 2.2)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_dragon(p_from: Vector2, p_to: Vector2, sc: float, amp: float, prog: float, fade: float, col: Color, core: Color, acc: Color) -> void:
	var dir := (p_to - p_from).normalized()
	var nrm := Vector2(-dir.y, dir.x)
	var segs := 20
	var pts := PackedVector2Array()
	var head_p := clampf(prog * 1.35, 0.0, 1.0)
	for i in range(segs):
		var f := clampf(head_p - float(i) * 0.032, 0.0, 1.0)
		var wave := sin(f * PI * 3.5 - prog * 10.0) * amp * sin(f * PI)
		pts.append(p_from.lerp(p_to, f) + nrm * wave)
	if pts.size() >= 2:
		draw_polyline(pts, Color(col.r, col.g, col.b, fade * 0.55), 34.0 * sc * fade, true)
		draw_polyline(pts, Color(acc.r, acc.g, acc.b, fade * 0.82), 18.0 * sc * fade, true)
		draw_polyline(pts, Color(core.r, core.g, core.b, fade), 7.5 * sc * fade, true)
		var head := pts[0]
		draw_circle(head, 24.0 * sc * fade, Color(core.r, core.g, core.b, fade))
		draw_circle(head + dir * 10.0 * sc, 7.0 * sc, Color(1.0, 0.95, 0.4, fade))


func _draw_phantom_blitz(pt: Vector2, prog: float, fade: float, t: float, col: Color, core: Color, acc: Color) -> void:
	for i in range(6):
		var a := float(i) * (TAU / 6.0) + 0.3
		var d := Vector2(cos(a), sin(a))
		var p1 := pt - d * 360.0
		var p2 := pt + d * 360.0
		var c := col if i % 2 == 0 else acc
		draw_line(p1, p2, Color(c.r, c.g, c.b, fade * 0.72), 12.0 * fade)
		draw_line(p1, p2, Color(core.r, core.g, core.b, fade), 4.0 * fade)
		var pos := p1.lerp(p2, clampf(prog * 1.6 - float(i) * 0.06, 0.0, 1.0))
		draw_circle(pos, 18.0 * fade, Color(core.r, core.g, core.b, fade))
	draw_arc(pt, 160.0 * (0.4 + prog * 0.8), 0.0, TAU, 36, Color(col.r, col.g, col.b, fade * 0.7), 6.0 * fade, true)
	var _unused := t


func _draw_twin_palm_clap(pt: Vector2, sz: float, prog: float, fade: float, col: Color, core: Color, acc: Color) -> void:
	var clap := minf(1.0, prog * 2.5)
	var off := lerpf(320.0, 24.0, clap * clap)
	_draw_palm_shape(pt + Vector2(-off, 0), sz, PI * 0.5, col, core, fade)
	_draw_palm_shape(pt + Vector2(off, 0), sz, -PI * 0.5, acc, core, fade)
	if clap >= 0.9:
		draw_arc(pt, sz * (0.5 + (prog - 0.35) * 1.8), 0.0, TAU, 40, Color(core.r, core.g, core.b, fade), 10.0 * fade, true)


func _draw_palm_barrage(it: Dictionary, t: float, col: Color, core: Color, acc: Color) -> void:
	var p_from: Vector2 = it["from"]
	var p_to: Vector2 = it["to"]
	var dur := maxf(0.2, float(it["max_life"]))
	for p in (it["palms"] as Array):
		var el := t - float(p["delay"])
		if el < 0.0:
			continue
		var prog := clampf(el / (dur * 0.55), 0.0, 1.0)
		var pos := p_from.lerp(p_to, prog) + Vector2(0, float(p["oy"]) * (0.3 + prog * 0.7))
		var a := sin(prog * PI)
		_draw_palm_shape(pos, float(p["sz"]), PI * 0.5, col if int(float(p["sz"])) % 2 == 0 else acc, core, a)


func _draw_talisman_card(pos: Vector2, rot: float, sz: float, col: Color, core: Color, alpha: float) -> void:
	draw_set_transform(pos, rot, Vector2.ONE)
	var hw := sz * 0.35
	var hh := sz * 0.75
	draw_rect(Rect2(-hw, -hh, hw * 2.0, hh * 2.0), Color(0.98, 0.86, 0.38, alpha * 0.90))
	draw_rect(Rect2(-hw, -hh, hw * 2.0, hh * 2.0), Color(col.r, col.g, col.b, alpha), false, 2.5)
	draw_line(Vector2(0, -hh * 0.65), Vector2(0, hh * 0.65), Color(0.92, 0.18, 0.22, alpha), 3.0)
	draw_line(Vector2(-hw * 0.5, -hh * 0.2), Vector2(hw * 0.5, -hh * 0.2), Color(core.r, core.g, core.b, alpha), 2.2)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_talisman_seal(it: Dictionary, prog: float, fade: float, t: float, col: Color, core: Color, acc: Color) -> void:
	var p_from: Vector2 = it["from"]
	var p_to: Vector2 = it["to"]
	var cnt := int(it["count"])
	for i in range(cnt):
		var a := float(i) * (TAU / float(cnt)) + t * 2.2
		var dest := p_to + Vector2(cos(a), sin(a)) * 135.0
		var pos := p_from.lerp(dest, minf(1.0, prog * 2.2))
		_draw_talisman_card(pos, a + PI * 0.5, 34.0, col if i % 2 == 0 else acc, core, fade)


func _draw_talisman_twist(pt: Vector2, cnt: int, r: float, sz: float, t: float, fade: float, col: Color, core: Color, acc: Color) -> void:
	for i in range(cnt):
		var a := t * 4.5 + float(i) * (TAU / float(cnt))
		var rr := r * (0.45 + 0.55 * fade)
		_draw_talisman_card(pt + Vector2(cos(a), sin(a)) * rr, a + PI * 0.5, sz, col if i % 2 == 0 else acc, core, fade)


func _draw_tethered_fans(pt: Vector2, blades: int, spin_spd: float, t: float, fade: float, col: Color, core: Color, acc: Color) -> void:
	for i in range(blades):
		var a := t * spin_spd + float(i) * (TAU / float(blades))
		var tip := pt + Vector2(cos(a), sin(a)) * 220.0
		draw_line(pt, tip, Color(acc.r, acc.g, acc.b, fade * 0.55), 3.0)
		draw_arc(tip, 36.0, a - 1.1, a + 1.1, 14, Color(col.r, col.g, col.b, fade * 0.9), 10.0 * fade, true)
		draw_arc(tip, 36.0, a - 0.9, a + 0.9, 14, Color(core.r, core.g, core.b, fade), 3.5 * fade, true)


func _draw_thunder_wall(p_from: Vector2, p_to: Vector2, prog: float, fade: float, t: float, col: Color, core: Color, acc: Color) -> void:
	var x := lerpf(p_from.x, p_to.x + 120.0, minf(1.0, prog * 1.4))
	draw_rect(Rect2(x - 65.0, 40.0, 130.0, 560.0), Color(col.r, col.g, col.b, fade * 0.32))
	for k in range(5):
		var bx := x + (float(k) - 2.0) * 24.0
		var pts := PackedVector2Array()
		for s in range(9):
			var sy := 40.0 + float(s) * 68.0
			pts.append(Vector2(bx + sin(t * 28.0 + float(s * 3 + k)) * 22.0, sy))
		draw_polyline(pts, Color(acc.r, acc.g, acc.b, fade * 0.75), 9.0 * fade, true)
		draw_polyline(pts, Color(core.r, core.g, core.b, fade), 3.2 * fade, true)


func _draw_spectral_chains(p_from: Vector2, p_to: Vector2, prog: float, fade: float, col: Color, core: Color, acc: Color) -> void:
	var reach := minf(1.0, prog * 2.4)
	for k in range(4):
		var off := Vector2(0.0, (float(k) - 1.5) * 65.0)
		var s := p_from + off * 0.4
		var e := s.lerp(p_to + off, reach)
		draw_line(s, e, Color(col.r, col.g, col.b, fade * 0.75), 8.0 * fade)
		draw_line(s, e, Color(core.r, core.g, core.b, fade), 3.0 * fade)
		for seg in range(1, 8):
			var lp := s.lerp(e, float(seg) / 8.0)
			draw_arc(lp, 9.0, 0.0, TAU, 10, Color(acc.r, acc.g, acc.b, fade * 0.9), 2.5, true)


func _draw_bamboo_vortex(pt: Vector2, t: float, fade: float, col: Color, core: Color, acc: Color) -> void:
	for k in range(6):
		var r := 70.0 + float(k) * 34.0
		var a0 := t * (5.0 + float(k) * 0.7) + float(k)
		draw_arc(pt, r, a0, a0 + 2.4, 24, Color(col.r, col.g, col.b, fade * 0.72), 6.0 * fade, true)
		draw_arc(pt, r, a0 + 0.3, a0 + 1.8, 16, Color(core.r, core.g, core.b, fade * 0.85), 2.5 * fade, true)
	for j in range(14):
		var a := t * 7.5 + float(j) * (TAU / 14.0)
		var pos := pt + Vector2(cos(a) * 180.0, sin(a) * 110.0)
		draw_circle(pos, 6.0 * fade, Color(acc.r, acc.g, acc.b, fade))


func _draw_ink_slash(pt: Vector2, ang: float, length: float, w: float, fade: float, col: Color, core: Color, acc: Color) -> void:
	draw_set_transform(pt, ang, Vector2.ONE)
	var poly := PackedVector2Array([
		Vector2(-length * 0.55, 0), Vector2(-length * 0.15, -w * 0.55 * fade),
		Vector2(length * 0.55, 0), Vector2(-length * 0.15, w * 0.55 * fade),
	])
	draw_colored_polygon(poly, Color(col.r, col.g, col.b, fade * 0.88))
	draw_line(Vector2(-length * 0.5, 0), Vector2(length * 0.5, 0), Color(acc.r, acc.g, acc.b, fade * 0.9), maxf(2.0, w * 0.25 * fade))
	draw_line(Vector2(-length * 0.4, 0), Vector2(length * 0.4, 0), Color(core.r, core.g, core.b, fade), maxf(1.5, w * 0.10 * fade))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_kanji(pt: Vector2, ch: String, sz: int, prog: float, fade: float, col: Color, core: Color) -> void:
	if _font == null or ch == "":
		return
	var sc := lerpf(1.45, 1.0, minf(1.0, prog * 4.5))
	var fsz := int(round(float(sz) * 0.50 * sc))
	var t_sz := _font.get_string_size(ch, HORIZONTAL_ALIGNMENT_CENTER, -1, fsz)
	var pos := Vector2(pt.x - t_sz.x * 0.5, pt.y + t_sz.y * 0.32)
	draw_string(_font, pos + Vector2(3, 3), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, Color(col.r, col.g, col.b, fade * 0.85))
	draw_string(_font, pos, ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, Color(core.r, core.g, core.b, fade))


func _draw_shield_dome(pt: Vector2, r: float, cracked: bool, t: float, fade: float, col: Color, core: Color, acc: Color) -> void:
	draw_circle(pt, r, Color(col.r, col.g, col.b, fade * 0.18))
	draw_arc(pt, r, 0.0, TAU, 48, Color(col.r, col.g, col.b, fade * 0.88), 5.5, true)
	draw_arc(pt, r * 0.88, t * 1.4, t * 1.4 + PI * 1.4, 32, Color(core.r, core.g, core.b, fade * 0.8), 2.8, true)
	if cracked:
		for k in range(4):
			var a := float(k) * 1.45 + 0.4
			draw_line(pt + Vector2(cos(a), sin(a)) * (r * 0.25), pt + Vector2(cos(a), sin(a)) * r, Color(acc.r, acc.g, acc.b, fade), 3.2)


func _draw_heal_orbs(it: Dictionary, prog: float, fade: float, t: float, col: Color, core: Color, acc: Color) -> void:
	var pt := Vector2(float(it["x"]), float(it["y"]))
	for o in (it["orbs"] as Array):
		var a := float(o["ang"]) + t * 3.2
		var r := float(o["r"]) * (1.0 - prog * 0.65)
		var pos := pt + Vector2(cos(a) * r, sin(a) * r * 0.45 + float(o["y_off"]) - prog * 140.0)
		var sz := float(o["sz"])
		draw_circle(pos, sz * 1.9, Color(col.r, col.g, col.b, fade * 0.35))
		draw_circle(pos, sz, Color(acc.r, acc.g, acc.b, fade * 0.85))
		draw_circle(pos, sz * 0.48, Color(core.r, core.g, core.b, fade))


func _draw_lotus_bloom(pt: Vector2, r: float, petals: int, prog: float, fade: float, col: Color, core: Color, acc: Color) -> void:
	var open := minf(1.0, prog * 2.2)
	var rr := r * open
	draw_circle(pt, rr * 0.65, Color(col.r, col.g, col.b, fade * 0.24))
	for i in range(petals):
		var a := float(i) * (TAU / float(petals)) + prog * 0.6
		draw_set_transform(pt, a, Vector2.ONE)
		var poly := PackedVector2Array([
			Vector2.ZERO, Vector2(rr * 0.45, -rr * 0.24), Vector2(rr, 0), Vector2(rr * 0.45, rr * 0.24),
		])
		var c := col if i % 2 == 0 else acc
		draw_colored_polygon(poly, Color(c.r, c.g, c.b, fade * 0.65))
		draw_line(Vector2.ZERO, Vector2(rr * 0.9, 0), Color(core.r, core.g, core.b, fade * 0.8), 2.2)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
