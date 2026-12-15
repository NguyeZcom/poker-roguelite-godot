class_name PRGridBackground
extends Control
## Đã tắt hoàn toàn nền sọc caro theo yêu cầu Ngài để cảnh nền Rừng Trúc hiển thị sạch sẽ.
## Giữ class & hàm `set_show_grid()` để tương thích ngược với cài đặt hiện có trong `main.gd`.

var show_grid := false


func set_show_grid(_enabled: bool) -> void:
	show_grid = false
	queue_redraw()


func _draw() -> void:
	pass
