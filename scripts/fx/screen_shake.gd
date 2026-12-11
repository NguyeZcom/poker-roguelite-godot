class_name PRScreenShake
extends RefCounted
## Trauma-based shake: add trauma on hit, offset = max * trauma^2 * noise,
## trauma decays linearly. Pure logic -> testable headless.
var trauma := 0.0
var max_offset := 26.0
var decay_per_second := 1.6
var _rng := RandomNumberGenerator.new()
func _init() -> void:
	_rng.seed = 20261211
func add_trauma(amount: float) -> void:
	trauma = clampf(trauma + amount, 0.0, 1.0)
func update(delta: float) -> Vector2:
	if trauma <= 0.0:
		return Vector2.ZERO
	var strength := trauma * trauma
	var offset := Vector2(_rng.randf_range(-1.0, 1.0), _rng.randf_range(-1.0, 1.0)) * max_offset * strength
	trauma = maxf(0.0, trauma - decay_per_second * delta)
	return offset
func reset() -> void:
	trauma = 0.0
