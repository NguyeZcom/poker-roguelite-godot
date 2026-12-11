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
var _flash_rect: ColorRect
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
