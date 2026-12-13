# 67. Sắp xếp icon preview yếu trái → mạnh phải, khung icon vuông 1:1 & bỏ dấu `-` trong ví dụ tooltip (2026-12-13)

## Yêu cầu & Thay đổi
1. **Thứ tự icon trong cùng nhóm Hợp Chiêu (`scripts/ui/main.gd`):** Sắp xếp theo `PRComboData.DISPLAY_ORDER` (yếu bên trái → mạnh bên phải, trùng thứ tự từ trên xuống dưới của Bảng Hợp Chiêu; ví dụ Tam Hoa nằm bên trái Tứ Hoa) cho cả thanh preview giữa lẫn icon trên đầu lá bài.
2. **Khung icon hình vuông 1:1 (`scripts/ui/main.gd`):** Khóa `SIZE_SHRINK_CENTER` theo cả 2 trục để không bị `HBoxContainer` kéo dãn thành hình chữ nhật; thanh preview giữa `48×48` bo góc `8px`, trên đầu lá bài `28×28` bo góc `6px`.
3. **Bỏ dấu `-` trong ví dụ chi tiết (`scripts/data/combo_data.gd`):** Thay toàn bộ dấu `-` bằng khoảng trắng rộng (3–4 dấu cách) giữa các lá trong cùng nhóm và `|` giữa 2 nhóm lá khác nhau để tránh hiểu nhầm thành dấu trừ (ví dụ `(Ví dụ: 4⚔    4✊    4✦    4⚔)`).

## Kiểm chứng
- Godot 4.8 headless `--import` PASS · `tests/run_tests.gd` **61/61 PASS** · smoke 30 frame PASS.
- Kiểm tra thị giác trực tiếp trên cửa sổ Windows: chờ người dùng mở shortcut xem trực tiếp.
