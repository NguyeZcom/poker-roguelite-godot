class_name PRHitStop
extends Node
## Hit-stop: slow Engine.time_scale briefly, restore with a timer that
## ignores time scale. Duration scales with combo count / damage / crit.
var _active := false
var _previous_scale := 1.0
static func duration_for(combo_count: int, damage: int, is_crit: bool) -> float:
	var d := 0.035 + 0.012 * float(maxi(0, combo_count - 1))
	d += clampf(float(damage) / 4000.0, 0.0, 0.05)
	if is_crit:
		d += 0.035
	return clampf(d, 0.03, 0.16)
func play(combo_count: int, damage: int, is_crit: bool) -> void:
	if _active:
		return
	_active = true
	_previous_scale = Engine.time_scale
	Engine.time_scale = 0.05
	var timer := get_tree().create_timer(duration_for(combo_count, damage, is_crit), true, false, true)
	timer.timeout.connect(restore)
func restore() -> void:
	Engine.time_scale = _previous_scale
	_active = false
func is_active() -> bool:
	return _active
