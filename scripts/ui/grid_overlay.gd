class_name PRGridBackground
extends Control
## Lưới ô caro đánh tọa độ trên nền 1920x1080 giúp Ngài căn chỉnh bố cục UI trực quan.
## Ô lớn: 120x120 px (chia màn 1920x1080 thành đúng 16 cột A..P × 9 hàng 1..9).
## Ô phụ: 60x60 px (kẻ mờ ở giữa). Bật/tắt trong Cài đặt bánh răng.

const MAJOR_STEP := 120
const MINOR_STEP := 60
const COL_LETTERS := "ABCDEFGHIJKLMNOP"

var show_grid := true


func set_show_grid(enabled: bool) -> void:
	show_grid = enabled
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.62, 0.82, 0.58))
	if not show_grid:
		return

	var minor_color := Color(0.20, 0.38, 0.20, 0.16)
	var major_color := Color(0.14, 0.30, 0.14, 0.34)
	var checker_color := Color(0.56, 0.77, 0.52, 0.35)
	var label_color := Color(0.12, 0.24, 0.12, 0.72)

	# Tô caro nhẹ xen kẽ từng ô lớn 120x120.
	var cols := int(ceil(w / float(MAJOR_STEP)))
	var rows := int(ceil(h / float(MAJOR_STEP)))
	for r in range(rows):
		for c in range(cols):
			if (r + c) % 2 == 1:
				draw_rect(Rect2(c * MAJOR_STEP, r * MAJOR_STEP, MAJOR_STEP, MAJOR_STEP), checker_color)

	# Đường kẻ phụ 60px và chính 120px.
	var x := 0
	while x <= int(w):
		var is_major := (x % MAJOR_STEP) == 0
		draw_line(Vector2(x, 0), Vector2(x, h), major_color if is_major else minor_color, 1.5 if is_major else 1.0)
		x += MINOR_STEP

	var y := 0
	while y <= int(h):
		var is_major := (y % MAJOR_STEP) == 0
		draw_line(Vector2(0, y), Vector2(w, y), major_color if is_major else minor_color, 1.5 if is_major else 1.0)
		y += MINOR_STEP

	# Nhãn tọa độ cột (A..P + x) và hàng (1..9 + y) dùng font mặc định của Theme.
	var font := ThemeDB.fallback_font
	if font:
		for c in range(mini(cols, COL_LETTERS.length())):
			var cx := float(c * MAJOR_STEP) + 6.0
			var text := "%s (%d)" % [COL_LETTERS[c], c * MAJOR_STEP]
			draw_string(font, Vector2(cx, 15.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, label_color)
		for r in range(1, rows):
			var cy := float(r * MAJOR_STEP) + 15.0
			var text := "%d (%d)" % [r + 1, r * MAJOR_STEP]
			draw_string(font, Vector2(4.0, cy), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, label_color)
