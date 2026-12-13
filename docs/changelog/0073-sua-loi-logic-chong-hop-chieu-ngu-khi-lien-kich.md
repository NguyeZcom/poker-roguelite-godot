# 73. Sửa lỗi logic chồng Hợp Chiêu cho Linh Khí Quy Nguyên & Liên Kích Khai Diệp (2026-12-13)

## Vấn đề phát hiện
- Theo quy chuẩn cộng dồn của hệ thống (`docs/he-thong-kiem-quyen-am-khi.md` mục 3), **Hợp Chiêu bậc cao phải kích hoạt luôn các Hợp Chiêu bậc thấp chứa trong nó** (như Bách Hoa Tụ Hợp & Kích Thổ Sinh Cơ đã làm).
- Tuy nhiên trong `scripts/core/hand_evaluator.gd`, 2 nhóm **Linh Khí Quy Nguyên** và **Liên Kích Khai Diệp** bị sót `elif` và cờ `replaced_sanh5 = true` từ luật Poker 52 lá cũ, làm cho **Ngũ Khí Triều Nguyên** (`1..5` cùng vũ khí) chỉ kích 1 chiêu duy nhất, bị chặn mất **Tứ Tượng Bình Nguyên**, **Ngũ Liên Thức** và **Tứ Liên Thức** (tương tự với **Ngũ Liên Thức** không kích **Tứ Liên Thức** và **Lục Đạo Thiên Nguyên** không kích **Ngũ Khí / Tứ Tượng**).

## Thay đổi
- `scripts/core/hand_evaluator.gd`:
  - Bỏ `elif` và cờ `replaced_sanh5`; chuyển sang các điều kiện `if` độc lập để bậc cao kích đủ mọi bậc thấp chứa trong nó.
  - Thêm `_straight_flush5_indices(cards, by_suit)` tìm đúng 5 lá cùng vũ khí đủ Thức `1..5` có tổng Công cao nhất (chuẩn cả khi cầm 6 lá).
- `tests/run_tests.gd`:
  - Cập nhật unit test xác nhận `1⚔ 2⚔ 3⚔ 4⚔ + Thần thông(10→5⚔)` kích đủ **4 Hợp Chiêu** (Ngũ Khí `540` + Tứ Tượng `129.6` + Ngũ Liên Thức `110` + Tứ Liên Thức `52.5` = **`832`**).

## Kiểm chứng
- Godot 4.8 headless `--import`: **EXIT 0**.
- `tests/run_tests.gd`: **63 passed, 0 failed**.
- Smoke cảnh chính 30 frame (`--quit-after 30`): **EXIT 0**.
