class_name PRDamageNumber
extends Label
## Floating damage number, pooled by PRFxSpawner.
static func format_amount(amount: int, is_crit: bool = false) -> String:
	return ("CHÍ MẠNG %d!" % amount) if is_crit else str(amount)
func setup(amount: int, color: Color, font_size: int, is_crit: bool = false) -> void:
	text = format_amount(amount, is_crit)
	add_theme_font_size_override("font_size", font_size)
	add_theme_color_override("font_color", color)
	add_theme_color_override("font_outline_color", Color(0.12, 0.06, 0.02, 0.9))
	add_theme_constant_override("outline_size", 8)
	modulate = Color.WHITE
	scale = Vector2.ONE
