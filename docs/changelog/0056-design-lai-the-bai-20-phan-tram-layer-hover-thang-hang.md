## 56. Design lại hiển thị lá bài: +20% kích thước, 3 Kiếm đúng thứ tự & màu chất, layer dưới khung, tên hiện khi hover, xếp thẳng hàng đều & luật sao 1–5 (2026-12-13)

- **Yêu cầu của Ngài (6 mục kèm 2 ảnh chụp cận cảnh thẻ bài):**
  1. Kích thước bài hiển thị tăng `+20%`.
  2. Góc trái trên ghi đúng thứ tự **số trên, icon dưới** (`3` trên `⚔` dưới, như `3 Cơ`), số to hơn, cả số & icon dùng chung tông màu trung tính thấp của chất bài (không trùng màu tier Trắng/Xanh lá/Tím/Vàng/7 màu).
  3. Góc trái trên nằm **dưới layer khung viền bài**.
  4. Tên thẻ bài (ví dụ `Tam Thức - Kiếm`) **chỉ hiện khi hover** vào thẻ, có animation hiện/ẩn mượt mà.
  5. **Luật ghi nhớ vĩnh viễn:** Tier sao 1→5 mặc định mọi lá đều **1 sao**, chỉ khi nâng cấp lá nào thì lá đó mới lên sao (`card["star_tier"]`). Hiện tại tạm bật cờ `PREVIEW_RANDOM_STAR_TIERS = true` để hiển thị đủ 1–5 sao cho Ngài xem giao diện.
  6. Bỏ kiểu nghiêng ngả trồi sụt không đều giữa các lá bài; xếp các lá thẳng hàng đều tăm tắp.
- **Đã làm (nhánh `feat/kiem-quyen-am-khi-act1`):**
  - `scripts/core/deck.gd`: thêm `star_tier: 1` mặc định cho mọi lá; cập nhật màu mực trung tính thấp (`SUIT_COLORS`) & sắc nền giấy sáng dịu (`SUIT_BG_TINTS`) cho 3 vũ khí Kiếm/Quyền/Ám Khí; `card_full_name()` trả dạng `"Tam Thức - Kiếm"`.
  - `scripts/core/game_state.gd`: `apply_mastery_choice()` tự tăng `star_tier` lên 1 bậc (tối đa 5) khi nâng cấp lá bài.
  - `scripts/ui/main.gd`:
    - Tăng kích thước thẻ bài `+20%` từ `170×260` lên `204×312` (giữ nguyên tỉ lệ `472×722`).
    - Đảo thứ tự layer chuẩn: `nen-la-bai.png` → `khung-goc-trai-tren.png` + số to (`34px`) ở trên + icon vũ khí (`26px`) ở dưới (cùng màu chất) → `khung-1..5-sao-*.png` đè sắc nét lên mép → `khung-the-ten.png` ẩn mặc định, trượt+fade hiện ra khi hover (`_animate_card_banner`).
    - Đặt `rotation_degrees = 0.0` cho tất cả các lá đứng thẳng hàng đều nhau (khi chọn nhấc thẳng `-26px`).
    - Đặt cờ tạm `PREVIEW_RANDOM_STAR_TIERS := true` hiển thị đủ 1–5 sao trên tay để Ngài duyệt giao diện.
- **Đã kiểm chứng (Godot 4.8 headless):** `--import` PASS (0 lỗi), `tests/run_tests.gd` **60/60 PASS**, smoke cảnh chính `--quit-after 30` PASS (0 lỗi runtime).
- **Chưa kiểm chứng:** Chưa nhìn trực tiếp bằng mắt trên cửa sổ Windows (chờ Ngài mở shortcut test xem lại thẻ bài mới). Commit cục bộ, chưa push GitHub.
