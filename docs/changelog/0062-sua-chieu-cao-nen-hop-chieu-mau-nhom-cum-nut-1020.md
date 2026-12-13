# 62. Sửa chiều cao nền Bảng Hợp Chiêu, đổi màu Bách Hoa / Linh Khí, Kích Thổ nâu đất & Cụm nút 840–1020 (2026-12-13)

## Yêu cầu
1. **Chiều cao nền Bảng Hợp Chiêu bị dài xuống đáy màn hình:** Tìm nguyên nhân và sửa dứt điểm cho nền ôm sát nội dung.
2. **Đổi màu nhóm Hợp Chiêu:** Đổi màu giữa **Linh Khí Quy Nguyên** và **Bách Hoa Tụ Hợp** cho nhau; chỉnh **Kích Thổ Sinh Cơ** sang tông **nâu đất** hơn cho đúng hệ Thổ.
3. **Chỉnh tọa độ dọc cụm nút dưới:** Đổi toàn bộ cụm nút trước đây canh `840..1000` sang **`840..1020`** (`h = 180`).

## Nguyên nhân & Thay đổi (`scripts/ui/main.gd`)
- **Nguyên nhân nền Hợp Chiêu quá dài:** Các `Label` tiêu đề nhóm (`group_lbl`) và dấu chấm đầu dòng (`dot`) được tạo qua `_label()` có `autowrap_mode = AUTOWRAP_WORD_SMART`. Khi `_combo_panel.reset_size()` chạy ở width=0 trước layout ngang, Godot tính chiều cao tối thiểu của label bị ngắt từng ký tự, đẩy chiều cao `PanelContainer` xuống tận đáy màn hình (~1000px).
- **Cách sửa dứt điểm:**
  - Tắt autowrap (`TextServer.AUTOWRAP_OFF`) cho toàn bộ `group_lbl` và `dot` trong `_combo_panel`.
  - Thêm `_fit_combo_panel_size()` + `call_deferred("_fit_combo_panel_size_deferred")` đặt `_combo_panel.size = Vector2(300.0, _combo_panel.get_combined_minimum_size().y)` và `size_flags_vertical = Control.SIZE_SHRINK_BEGIN`.
- **Đổi màu `GROUP_ICONS`** (đồng bộ cả Bảng Hợp Chiêu lẫn icon cụm combo trên đầu lá bài):
  - `kich_tho`: nâu đất ấm `Color(0.76, 0.52, 0.28)`.
  - `lien_kich`: giữ xanh lá `Color(0.32, 0.88, 0.48)`.
  - `bach_hoa`: xanh dương/cyan `Color(0.36, 0.82, 0.98)` (đổi từ Linh Khí).
  - `linh_khi`: hồng tím `Color(0.92, 0.48, 0.84)` (đổi từ Bách Hoa).
- **Cụm nút dưới (`y = 840..1020`, `h = 180`):**
  - Cụm Đổi bài (`A60–C240`, `w = 180, h = 180`): `_draw_button` / `_discard_button` cao `87`, `_redraw_button` cao `180`.
  - Cụm Thủ / Ra Chiêu (`O1680–P1860`, `w = 180, h = 180`): hàng 1 (`Chọn hết` | `Bỏ`) cao `56`, hàng 2 (`Thủ / Ra Chiêu`) cao `118`.

## Kiểm chứng
- Godot 4.8 headless `--import`: **EXIT 0**, 0 lỗi.
- `tests/run_tests.gd`: **61/61 PASS**.
- Smoke cảnh chính 30 frame (`--quit-after 30`): **EXIT 0**, 0 lỗi runtime.
- Kiểm tra thị giác trực tiếp trên Windows: chờ người dùng mở shortcut xem trực tiếp.
