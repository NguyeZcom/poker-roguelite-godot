# 72. Thống nhất 1 kiểu Tooltip chuẩn Hợp Chiêu cho toàn bộ game & Tự co giãn chiều rộng ôm sát chữ (2026-12-13)

## Yêu cầu
- Thống nhất hiệu ứng hover của **Cổ vật và mọi thành phần khác** theo đúng kiểu tooltip của Bảng Hợp Chiêu (nền tối bo góc, viền vàng 2px, tiêu đề vàng, phụ đề/chỉ số/mô tả rõ nét), bỏ tooltip xám mặc định của hệ thống.
- Chiều rộng khung tooltip **tự co giãn ôm sát nội dung**, không còn khoảng trắng dư thừa bên phải.
- Bố cục tooltip chia **3 phân vùng bằng 2 đường kẻ ngang mỏng mờ (`1px`)**:
  1. Tiêu đề + tên nhóm.
  2. Mô tả & dòng ví dụ.
  3. Chỉ số Công / sát thương ở dưới cùng theo dạng **`⚔ 450 = 100 × 4.5`** (hoặc `⚔ 420 = (80 + 25) × 4.0` khi đang preview).

## Thay đổi (`scripts/ui/main.gd`)
- Xây dựng hàm dùng chung `_show_unified_tooltip(title, subtitle, stats, body, anchor, prefer_side)` + `_attach_hover_tooltip(...)` với `z_index = 90`:
  - Đo độ rộng thực tế từng dòng văn bản qua `get_theme_default_font().get_string_size()`: nếu tất cả các dòng ngắn hơn `360px` thì tắt autowrap (`AUTOWRAP_OFF`) và `custom_minimum_size = Vector2.ZERO` để khung ôm khít đúng dòng dài nhất; chỉ khi có dòng vượt quá `360px` mới bật wrap gọn trong `360px`.
  - Ẩn hẳn các dòng trống (`subtitle` / `stats` / `body`) để không thừa khoảng dọc.
  - Tự động chọn hướng đặt (`left` / `right` / `top` / `bottom`) và `clampf` trong khung `1920×1080`.
- Cập nhật `_button()` tắt `tooltip_text` hệ thống và tự động gắn `_attach_hover_tooltip()`.
- Áp dụng đồng bộ 100% cho: **Cổ vật** (ô có cổ vật & ô trống), **Bảng Hợp Chiêu**, **Icon preview giữa & đầu lá bài**, **Lá bài trên tay**, **Lá bài trong Chồng rút / Chồng bỏ**, **Vật phẩm sử dụng**, **Thanh EXP & 3 Tài nguyên**, **Đá Cổ Ngữ**, **các Checkbox trong ⚙**, và **toàn bộ các nút hành động**.

## Kiểm chứng
- Godot 4.8 headless `--import`: **EXIT 0**.
- `tests/run_tests.gd`: **63 passed, 0 failed**.
- Smoke cảnh chính 30 frame (`--quit-after 30`): **EXIT 0**, 0 lỗi runtime.
- Kiểm tra thị giác trực tiếp trên Windows: chờ người dùng mở shortcut test.
