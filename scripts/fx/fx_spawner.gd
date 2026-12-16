class_name PRFxSpawner
extends Node
## Autoload "Fx" — pooled particles + damage numbers, slash, flash,
## hit-stop, trauma shake. Gameplay code emits intent, Fx owns feel.
## Budgets (PC): <=24 pooled particle emitters, <=48 particles/burst,
## <=24 damage numbers alive. No texture assets required.

const PARTICLE_POOL_SIZE := 24
const DAMAGE_POOL_SIZE := 24

var settings := PRJuiceSettings.new()
var shake := PRScreenShake.new()
var hit_stop: PRHitStop
var _layer: CanvasLayer
var _root: Node2D
var _compositor_rect: ColorRect
var _compositor_mat: ShaderMaterial
var _shatter_layer: PRPolygonShatterLayer
var _wuxia_vfx: PRWuxiaVfxLayer
var _flash_rect: ColorRect
var _chromatic_pulse := 0.0
var _impact_timer := 0.0
var _impact_dur := 0.10
var _time_freeze_timer := 0.0
var _speedlines_amt := 0.0
var _letterbox_target := 0.0
var _letterbox_current := 0.0
var _comp_mode := 0
var _comp_spin := 0.0
var _comp_spin_spd := 0.0
var _comp_strength := 0.0
var _comp_fade_rate := 0.0
var _particles: Array[CPUParticles2D] = []
var _particle_cursor := 0
var _numbers: Array[PRDamageNumber] = []
var _number_cursor := 0
var _shake_targets: Array[Control] = []
var _shake_bases: Array[Vector2] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hit_stop = PRHitStop.new()
	add_child(hit_stop)
	_layer = CanvasLayer.new()
	_layer.layer = 90
	add_child(_layer)
	_root = Node2D.new()
	_layer.add_child(_root)
	# Tầng 1: Screen-Space Compositor thật (SplitScreen, BlackHoleWarp, SpiralRip, Chromatic, ImpactFrame, Letterbox)
	_compositor_rect = ColorRect.new()
	_compositor_rect.color = Color(0, 0, 0, 0)
	_compositor_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_compositor_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	var comp_shader := load("res://shaders/wuxia_compositor.gdshader") as Shader
	if comp_shader:
		_compositor_mat = ShaderMaterial.new()
		_compositor_mat.shader = comp_shader
		_compositor_mat.set_shader_parameter("mode", 0)
		_compositor_mat.set_shader_parameter("strength", 0.0)
		_compositor_rect.material = _compositor_mat
	_layer.add_child(_compositor_rect)
	# Tầng 2: Mảnh kính vỡ & mảnh bay mang ảnh màn hình thật (PolygonShatter / FlyingChunks)
	_shatter_layer = PRPolygonShatterLayer.new()
	_layer.add_child(_shatter_layer)
	# Tầng 3: Lớp vẽ VFX 15 chiêu Additive Glow nằm trên mặt biến dạng
	_wuxia_vfx = PRWuxiaVfxLayer.new()
	_layer.add_child(_wuxia_vfx)
	_flash_rect = ColorRect.new()
	_flash_rect.color = Color(1, 1, 1, 0)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_layer.add_child(_flash_rect)
	for i in range(PARTICLE_POOL_SIZE):
		var p := CPUParticles2D.new()
		p.emitting = false
		_root.add_child(p)
		_particles.append(p)
	for i in range(DAMAGE_POOL_SIZE):
		var n := PRDamageNumber.new()
		n.visible = false
		n.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_layer.add_child(n)
		_numbers.append(n)


func _process(delta: float) -> void:
	if _compositor_mat != null:
		if _chromatic_pulse > 0.0:
			_chromatic_pulse = maxf(0.0, _chromatic_pulse - delta * 3.5)
			_compositor_mat.set_shader_parameter("chromatic_pulse", _chromatic_pulse * settings.effective_shake())
		if _impact_timer > 0.0:
			_impact_timer = maxf(0.0, _impact_timer - delta)
			var iphase := 0.0
			if _impact_timer > 0.0 and not settings.reduce_flash:
				iphase = clampf((1.0 - _impact_timer / maxf(0.01, _impact_dur)) * 3.0, 0.05, 2.99)
			_compositor_mat.set_shader_parameter("impact_phase", iphase)
		if _time_freeze_timer > 0.0:
			_time_freeze_timer = maxf(0.0, _time_freeze_timer - delta)
			_compositor_mat.set_shader_parameter("time_freeze_amt", clampf(_time_freeze_timer * 2.5, 0.0, 1.0))
		if _speedlines_amt > 0.0:
			_speedlines_amt = maxf(0.0, _speedlines_amt - delta * 2.2)
			_compositor_mat.set_shader_parameter("speedlines_amt", _speedlines_amt)
		if absf(_letterbox_current - _letterbox_target) > 0.0005:
			_letterbox_current = lerpf(_letterbox_current, _letterbox_target, clampf(delta * 8.0, 0.0, 1.0))
			_compositor_mat.set_shader_parameter("letterbox_ratio", _letterbox_current)
		if _comp_mode > 0:
			if _comp_spin_spd != 0.0:
				_comp_spin += delta * _comp_spin_spd
				_compositor_mat.set_shader_parameter("spin_angle", _comp_spin)
			if _comp_fade_rate > 0.0:
				_comp_strength = maxf(0.0, _comp_strength - delta * _comp_fade_rate)
				_compositor_mat.set_shader_parameter("strength", _comp_strength * settings.effective_shake())
				if _comp_strength <= 0.005:
					clear_compositor()

	if _shake_targets.is_empty() or shake.trauma <= 0.0:
		return
	var offset := shake.update(delta) * settings.effective_shake()
	for i in range(_shake_targets.size()):
		if is_instance_valid(_shake_targets[i]):
			_shake_targets[i].position = _shake_bases[i] + offset


## Main registers background/actors so shake moves the world, not HUD text.
func register_shake_targets(targets: Array[Control]) -> void:
	_shake_targets = targets.duplicate()
	_shake_bases.clear()
	for t in _shake_targets:
		_shake_bases.append(t.position)


func burst(at: Vector2, kind: String, amount: int = 28) -> void:
	if _particles.is_empty():
		return
	var p := _particles[_particle_cursor]
	_particle_cursor = (_particle_cursor + 1) % _particles.size()
	PRElementalParticles.configure(p, kind, amount)
	p.global_position = at
	p.restart()
	p.emitting = true


func damage_number(at: Vector2, amount: int, color: Color = Color.WHITE,
		font_size: int = 44, is_crit: bool = false) -> void:
	if _numbers.is_empty():
		return
	var n := _numbers[_number_cursor]
	_number_cursor = (_number_cursor + 1) % _numbers.size()
	n.setup(amount, color, font_size, is_crit)
	n.position = at + Vector2(randf_range(-36.0, 36.0), randf_range(-18.0, 18.0))
	n.visible = true
	n.pivot_offset = Vector2(60, 30)
	n.scale = Vector2.ONE * (1.35 if is_crit else 1.0)
	var tween := n.create_tween()
	tween.set_parallel(true)
	tween.tween_property(n, "position:y", n.position.y - 130.0, 0.85) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(n, "scale", Vector2.ONE, 0.28) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(n, "modulate:a", 0.0, 0.35).set_delay(0.5)
	tween.chain().tween_callback(func() -> void:
		n.visible = false
		n.modulate = Color.WHITE)


func slash(at: Vector2, color: Color = Color(1.0, 0.95, 0.75, 0.95),
		arc_scale: float = 1.0) -> void:
	var trail := PRSlashTrail.new()
	trail.arc_color = color
	trail.position = at
	trail.scale = Vector2.ONE * arc_scale
	trail.rotation_degrees = randf_range(-14.0, 14.0)
	_root.add_child(trail)
	var tween := trail.create_tween()
	tween.set_parallel(true)
	tween.tween_property(trail, "scale", Vector2.ONE * arc_scale * 1.25, 0.18)
	tween.tween_property(trail, "modulate:a", 0.0, 0.22)
	tween.chain().tween_callback(trail.queue_free)


func screen_flash(color: Color = Color.WHITE, peak_alpha: float = 0.22) -> void:
	var alpha := peak_alpha * settings.effective_flash()
	if alpha <= 0.01:
		return
	_flash_rect.color = Color(color, alpha)
	var tween := _flash_rect.create_tween()
	tween.tween_property(_flash_rect, "color:a", 0.0, 0.22)


func hit_flash(control: Control, color: Color = Color.WHITE) -> void:
	if not is_instance_valid(control) or settings.reduce_flash:
		PRCardJuice.squash(control)
		return
	var shader := load("res://shaders/hit_flash.gdshader") as Shader
	if shader == null:
		return
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("flash_color", color)
	mat.set_shader_parameter("flash", 1.0)
	var previous := control.material
	control.material = mat
	var tween := control.create_tween()
	tween.tween_method(func(v: float) -> void:
		mat.set_shader_parameter("flash", v), 1.0, 0.0, 0.16)
	tween.tween_callback(func() -> void:
		if is_instance_valid(control):
			control.material = previous)
	PRCardJuice.squash(control)


func _to_screen_uv(pos: Vector2) -> Vector2:
	var vp_sz := get_viewport().get_visible_rect().size
	if vp_sz.x <= 1.0 or vp_sz.y <= 1.0:
		return Vector2(0.5, 0.42)
	return Vector2(clampf(pos.x / vp_sz.x, 0.05, 0.95), clampf(pos.y / vp_sz.y, 0.05, 0.65))


func set_compositor_split(target: Vector2, cut_angle: float, strength_val: float,
		core: Color, edge: Color, accent: Color, fade_rate: float = 1.6) -> void:
	if _compositor_mat == null:
		return
	_comp_mode = 1
	_comp_strength = strength_val
	_comp_fade_rate = fade_rate
	_comp_spin_spd = 0.0
	_compositor_mat.set_shader_parameter("mode", 1)
	_compositor_mat.set_shader_parameter("center_uv", _to_screen_uv(target))
	_compositor_mat.set_shader_parameter("angle", cut_angle)
	_compositor_mat.set_shader_parameter("strength", strength_val * settings.effective_shake())
	_compositor_mat.set_shader_parameter("core_color", core)
	_compositor_mat.set_shader_parameter("edge_color", edge)
	_compositor_mat.set_shader_parameter("accent_color", accent)


func set_compositor_blackhole(target: Vector2, strength_val: float, spin_spd: float,
		core: Color, edge: Color, fade_rate: float = 0.0) -> void:
	if _compositor_mat == null:
		return
	_comp_mode = 2
	_comp_strength = strength_val
	_comp_spin = 0.0
	_comp_spin_spd = spin_spd
	_comp_fade_rate = fade_rate
	_compositor_mat.set_shader_parameter("mode", 2)
	_compositor_mat.set_shader_parameter("center_uv", _to_screen_uv(target))
	_compositor_mat.set_shader_parameter("strength", strength_val * settings.effective_shake())
	_compositor_mat.set_shader_parameter("core_color", core)
	_compositor_mat.set_shader_parameter("edge_color", edge)


func set_compositor_spiral_rip(target: Vector2, strength_val: float, spin_spd: float,
		core: Color, edge: Color, fade_rate: float = 1.1) -> void:
	if _compositor_mat == null:
		return
	_comp_mode = 3
	_comp_strength = strength_val
	_comp_spin = 0.0
	_comp_spin_spd = spin_spd
	_comp_fade_rate = fade_rate
	_compositor_mat.set_shader_parameter("mode", 3)
	_compositor_mat.set_shader_parameter("center_uv", _to_screen_uv(target))
	_compositor_mat.set_shader_parameter("strength", strength_val * settings.effective_shake())
	_compositor_mat.set_shader_parameter("core_color", core)
	_compositor_mat.set_shader_parameter("edge_color", edge)


func set_compositor_local_twist(target: Vector2, radius_px: float, spin_dir_val: float,
		duration: float, core: Color, edge: Color) -> void:
	if _compositor_mat == null:
		return
	_comp_mode = 4
	_comp_strength = 1.0
	_comp_spin = 0.0
	_comp_spin_spd = 4.2 * spin_dir_val
	_comp_fade_rate = 1.0 / maxf(0.25, duration)
	_compositor_mat.set_shader_parameter("mode", 4)
	_compositor_mat.set_shader_parameter("center_uv", _to_screen_uv(target))
	_compositor_mat.set_shader_parameter("twist_radius", clampf(radius_px / 1080.0, 0.08, 0.45))
	_compositor_mat.set_shader_parameter("spin_dir", spin_dir_val)
	_compositor_mat.set_shader_parameter("strength", 1.0 * settings.effective_shake())
	_compositor_mat.set_shader_parameter("core_color", core)
	_compositor_mat.set_shader_parameter("edge_color", edge)


func set_compositor_multi_rip(target: Vector2, dirs: int, strength_val: float,
		duration: float, core: Color, edge: Color) -> void:
	if _compositor_mat == null:
		return
	_comp_mode = 5
	_comp_strength = strength_val
	_comp_spin = 0.0
	_comp_spin_spd = 0.0
	_comp_fade_rate = strength_val / maxf(0.25, duration)
	_compositor_mat.set_shader_parameter("mode", 5)
	_compositor_mat.set_shader_parameter("center_uv", _to_screen_uv(target))
	_compositor_mat.set_shader_parameter("rip_dirs", clampi(dirs, 3, 12))
	_compositor_mat.set_shader_parameter("strength", strength_val * settings.effective_shake())
	_compositor_mat.set_shader_parameter("core_color", core)
	_compositor_mat.set_shader_parameter("edge_color", edge)


func trigger_time_freeze(duration_sec: float = 0.9) -> void:
	_time_freeze_timer = maxf(_time_freeze_timer, duration_sec)
	if _compositor_mat != null:
		_compositor_mat.set_shader_parameter("time_freeze_amt", 1.0)


func trigger_camera_action(zoom_val: float = 1.0, roll_deg: float = 0.0, speedlines_val: float = 0.0) -> void:
	if speedlines_val > 0.0:
		_speedlines_amt = maxf(_speedlines_amt, clampf(speedlines_val, 0.0, 1.0))
		if _compositor_mat != null:
			_compositor_mat.set_shader_parameter("speedlines_amt", _speedlines_amt)
	if absf(zoom_val - 1.0) > 0.02 or absf(roll_deg) > 0.5:
		shake.add_trauma(0.14)


func clear_compositor() -> void:
	_comp_mode = 0
	_comp_strength = 0.0
	_comp_spin_spd = 0.0
	_comp_fade_rate = 0.0
	if _compositor_mat != null:
		_compositor_mat.set_shader_parameter("mode", 0)
		_compositor_mat.set_shader_parameter("strength", 0.0)


func trigger_impact_frame(duration_sec: float = 0.11) -> void:
	if settings.reduce_flash:
		return
	_impact_dur = maxf(0.06, duration_sec)
	_impact_timer = maxf(_impact_timer, _impact_dur)
	if _compositor_mat != null:
		_compositor_mat.set_shader_parameter("impact_phase", 0.35)


func trigger_chromatic_pulse(strength_val: float = 1.0) -> void:
	_chromatic_pulse = maxf(_chromatic_pulse, strength_val)
	if _compositor_mat != null:
		_compositor_mat.set_shader_parameter("chromatic_pulse", _chromatic_pulse * settings.effective_shake())


func set_letterbox(px_height: float) -> void:
	var vp_h := maxf(1.0, get_viewport().get_visible_rect().size.y)
	_letterbox_target = clampf(px_height / vp_h, 0.0, 0.12)


func trigger_polygon_shatter(center: Vector2, count: int, max_r: float, boost: float,
		core: Color, edge: Color, duration: float = 0.95) -> void:
	if is_instance_valid(_shatter_layer):
		_shatter_layer.trigger_shatter(center, count, max_r, boost, core, edge, duration)


func boost_polygon_shatter(new_boost: float, extend_dur: float = 0.95) -> void:
	if is_instance_valid(_shatter_layer):
		_shatter_layer.boost_shatter(new_boost, extend_dur)


func trigger_flying_chunks(center: Vector2, count: int, edge: Color,
		push_right: bool = true, duration: float = 1.45) -> void:
	if is_instance_valid(_shatter_layer):
		_shatter_layer.trigger_flying_chunks(center, count, edge, push_right, duration)


func register_wuxia_actors(hero: Node, boss: Node, backdrop: Node) -> void:
	if is_instance_valid(_wuxia_vfx):
		_wuxia_vfx.bind_actors(self, hero, boss, backdrop)


func set_vfx_speed(mult: float) -> void:
	if is_instance_valid(_wuxia_vfx):
		_wuxia_vfx.speed_multiplier = clampf(mult, 0.5, 3.0)


## Kích hoạt đích danh 1 trong 65 chiêu VFX từ vfx_skills_v1.json (dùng cho Thủ, Hồi máu, Boss...).
func play_wuxia_skill_by_id(skill_id: String, origin: Vector2, boss_center: Vector2, is_crit: bool = false) -> Dictionary:
	if is_instance_valid(_wuxia_vfx):
		return _wuxia_vfx.start_skill_by_id(skill_id, origin, boss_center, is_crit)
	return {}


## Kích hoạt đúng 1 trong 45 chiêu võ hiệp 1:1 theo Hợp Chiêu × Hệ (không chặn luồng).
func play_wuxia_skill(combo_id: String, dominant_suit: int, origin: Vector2,
		boss_center: Vector2, backdrop: Node = null, is_crit: bool = false) -> Dictionary:
	var info := PRWuxiaVfxLayer.pick_skill_for_combo(combo_id, dominant_suit)
	if is_instance_valid(_wuxia_vfx):
		if backdrop != null and _wuxia_vfx._backdrop == null:
			_wuxia_vfx._backdrop = backdrop
			_wuxia_vfx._fx = self
		var pal := _wuxia_vfx.start_skill(info, origin, boss_center, is_crit)
		info["edge_color"] = pal.get("edge", Color(0.22, 0.74, 0.97))
		info["accent_color"] = pal.get("accent", Color(0.51, 0.55, 0.97))
	return info


## Chạy trọn vẹn toàn bộ các pha của chiêu 1:1 và đồng bộ callback on_impact(hit_pos) đúng khoảnh khắc đòn cuối chạm quái.
func play_wuxia_skill_and_wait(combo_id: String, dominant_suit: int, origin: Vector2,
		boss_center: Vector2, backdrop: Node = null, is_crit: bool = false,
		on_impact: Callable = Callable()) -> Dictionary:
	var fired := {"done": false}
	var hit_cb := func(is_finisher: bool, _power: float, hit_pos: Vector2) -> void:
		if is_finisher and not bool(fired["done"]):
			fired["done"] = true
			if on_impact.is_valid():
				on_impact.call(hit_pos)
	if is_instance_valid(_wuxia_vfx) and on_impact.is_valid():
		_wuxia_vfx.boss_hit.connect(hit_cb)
	var info := play_wuxia_skill(combo_id, dominant_suit, origin, boss_center, backdrop, is_crit)
	if is_instance_valid(_wuxia_vfx) and _wuxia_vfx.is_playing():
		await _wuxia_vfx.skill_finished
	if is_instance_valid(_wuxia_vfx) and _wuxia_vfx.boss_hit.is_connected(hit_cb):
		_wuxia_vfx.boss_hit.disconnect(hit_cb)
	if not bool(fired["done"]) and on_impact.is_valid():
		fired["done"] = true
		on_impact.call(boss_center + Vector2(randf_range(-160.0, 160.0), randf_range(-120.0, 110.0)))
	return info


## One call for a landed play: slash + burst + numbers + shake + hit-stop.
## lines = damage_calculator lines; total = total_before_shield.
func combat_hit(at: Vector2, lines: Array, total: int, combo_count: int,
		is_crit: bool, tam_hop_multiplier: int, elements: Array) -> void:
	slash(at, Color(1.0, 0.85, 0.45, 0.95) if is_crit else Color(1.0, 0.95, 0.75, 0.95),
		1.0 + 0.12 * float(combo_count))
	burst(at, "hit", 24 + combo_count * 6)
	for element in elements:
		burst(at + Vector2(randf_range(-70, 70), randf_range(-50, 50)),
			String(element), 30)
	if tam_hop_multiplier > 1:
		burst(at, "tam_hop", 48)
		screen_flash(Color(1.0, 0.85, 0.45), 0.16 + 0.04 * float(tam_hop_multiplier))
	var shown := 0
	for line in lines:
		if shown >= 4:
			break
		damage_number(at + Vector2(-120 + shown * 80, -190 - shown * 34),
			int(round(float(line["damage"]))), Color(1.0, 0.92, 0.65), 36)
		shown += 1
	damage_number(at + Vector2(-40, -280), total,
		Color(1.0, 0.45, 0.30) if is_crit else Color.WHITE,
		64 if is_crit or combo_count >= 3 else 52, is_crit)
	shake.add_trauma(clampf(0.16 + 0.09 * float(combo_count)
		+ (0.22 if is_crit else 0.0), 0.0, 0.85))
	hit_stop.play(combo_count, total, is_crit)


func shield_block(at: Vector2, absorbed: int) -> void:
	if absorbed <= 0:
		return
	burst(at, "shield", 22)
	damage_number(at + Vector2(-30, -170), absorbed, Color(0.55, 0.88, 1.0), 40)


func reward_burst(at: Vector2) -> void:
	burst(at, "confetti", 48)
	burst(at + Vector2(0, 60), "coin", 32)
