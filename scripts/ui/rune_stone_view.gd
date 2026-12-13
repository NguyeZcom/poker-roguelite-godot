class_name PRRuneStoneView
extends Control
## Biểu trưng Đá Cổ Ngữ lớn: vẽ khối đá cổ và các vết kiếm chém khắc trực tiếp lên đá.
## - Mỗi chúc phúc / cổ ngữ buff: 1 vết kiếm chém màu xanh lá cắt chéo góc.
## - Mỗi lời nguyền / debuff: 1 vết kiếm chém màu đỏ cắt chéo ngược.

var blessing_count := 0
var curse_count := 0


func set_counts(blessings: int, curses: int) -> void:
	blessing_count = maxi(0, blessings)
	curse_count = maxi(0, curses)
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w <= 4.0 or h <= 4.0:
		return

	# Khối đá cổ đa giác có chiều sâu + viền rêu nhẹ.
	var poly := PackedVector2Array([
		Vector2(w * 0.16, h * 0.08),
		Vector2(w * 0.78, h * 0.05),
		Vector2(w * 0.94, h * 0.24),
		Vector2(w * 0.90, h * 0.84),
		Vector2(w * 0.72, h * 0.96),
		Vector2(w * 0.18, h * 0.93),
		Vector2(w * 0.06, h * 0.74),
		Vector2(w * 0.08, h * 0.22),
	])
	draw_colored_polygon(poly, Color(0.32, 0.35, 0.33, 0.96))
	var inner := PackedVector2Array([
		Vector2(w * 0.20, h * 0.13),
		Vector2(w * 0.75, h * 0.10),
		Vector2(w * 0.88, h * 0.27),
		Vector2(w * 0.84, h * 0.80),
		Vector2(w * 0.69, h * 0.90),
		Vector2(w * 0.22, h * 0.87),
		Vector2(w * 0.12, h * 0.71),
		Vector2(w * 0.13, h * 0.25),
	])
	draw_colored_polygon(inner, Color(0.41, 0.44, 0.41, 0.95))
	var outline := poly.duplicate()
	outline.append(poly[0])
	draw_polyline(outline, Color(0.18, 0.21, 0.19, 1.0), 3.0, true)

	# Vết chém xanh lá (buff / chúc phúc): cắt chéo góc từ trái dưới lên phải trên.
	var max_b := mini(blessing_count, 8)
	for i in range(max_b):
		var t := float(i) * 14.0
		var p1 := Vector2(w * 0.16 + t * 0.6, h * 0.66 + t * 0.25)
		var p2 := Vector2(w * 0.56 + t * 0.55, h * 0.18 + t * 0.35)
		draw_line(p1, p2, Color(0.18, 0.78, 0.32, 0.45), 9.0, true)
		draw_line(p1, p2, Color(0.30, 0.95, 0.45, 0.98), 4.0, true)
		draw_line(p1, p2, Color(0.85, 1.0, 0.88, 0.95), 1.6, true)

	# Vết chém đỏ (debuff / lời nguyền): cắt chéo ngược từ trái trên xuống phải dưới.
	var max_c := mini(curse_count, 8)
	for i in range(max_c):
		var t := float(i) * 14.0
		var p1 := Vector2(w * 0.20 + t * 0.55, h * 0.22 + t * 0.30)
		var p2 := Vector2(w * 0.76 + t * 0.25, h * 0.72 + t * 0.18)
		draw_line(p1, p2, Color(0.85, 0.15, 0.15, 0.45), 9.0, true)
		draw_line(p1, p2, Color(0.98, 0.28, 0.25, 0.98), 4.0, true)
		draw_line(p1, p2, Color(1.0, 0.82, 0.78, 0.95), 1.6, true)
