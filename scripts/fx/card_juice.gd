class_name PRCardJuice
extends RefCounted
## Card / UI tween helpers. Always tween visual scale/rotation with a
## centre pivot; never fight container layout positions.
static func pop(control: Control, peak: float = 1.08, duration: float = 0.16) -> void:
	if not is_instance_valid(control) or not control.is_inside_tree():
		return
	control.pivot_offset = control.size * 0.5
	var tween := control.create_tween()
	tween.tween_property(control, "scale", Vector2.ONE * peak, duration * 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(control, "scale", Vector2.ONE, duration * 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
static func squash(control: Control, amount: float = 0.16) -> void:
	if not is_instance_valid(control) or not control.is_inside_tree():
		return
	control.pivot_offset = Vector2(control.size.x * 0.5, control.size.y)
	var tween := control.create_tween()
	tween.tween_property(control, "scale", Vector2(1.0 + amount, 1.0 - amount), 0.07)
	tween.tween_property(control, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
static func flip(container: Control) -> void:
	if not is_instance_valid(container) or not container.is_inside_tree():
		return
	container.pivot_offset = container.size * 0.5
	var tween := container.create_tween()
	tween.tween_property(container, "scale:x", 0.08, 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(container, "scale:x", 1.0, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
