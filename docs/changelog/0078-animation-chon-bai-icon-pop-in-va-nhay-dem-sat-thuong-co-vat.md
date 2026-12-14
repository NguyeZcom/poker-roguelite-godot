# 78. Nâng ống chi tiết dmg (y=548), animation chọn bài & pop-in icon combo mượt, chuỗi nhảy đếm sát thương trái→phải kèm nháy sáng Cổ Vật (2026-12-14)

## Yêu cầu & Thay đổi (`scripts/ui/main.gd`)
1. **Nâng ống chi tiết sát thương (`_preview_box`):** Đẩy lên `y = 548` (tăng thêm `32px` khoảng thoáng phía trên hàng icon combo của các lá bài đang nâng lên).
2. **Animation mượt khi chọn / bỏ chọn bài & chống chớp tắt icon combo:**
   - Thêm `_apply_selection_animations()` (dùng cho click chọn bài, nút `Tự Chọn`, nút `Bỏ`): trượt mượt từng lá lên/xuống (`0.16s`, `TRANS_BACK`) + chuyển ánh sáng viền mượt mà, **không phá hủy dựng lại cả tay bài**.
   - Lưu chữ ký combo (`_last_preview_sig`, `_last_card_combo_sigs`) chống vẽ lại khi combo không đổi; khi có icon combo mới xuất hiện chạy animation pop-in mượt (`scale 0.35 → 1.0`, `alpha 0 → 1`, stagger nhẹ `0.025–0.03s`).
3. **Chuỗi nhảy đếm sát thương từ trái qua phải khi TẮT `"Tự tính sát thương"` (`_play_sequential_damage_tally`):**
   - Lúc chọn bài hiển thị icon combo + `⚔ ?`.
   - Khi bấm `Ra Chiêu!`: con số ở ô `⚔` bắt đầu từ `0`, lần lượt đi qua từng icon combo từ trái sang phải (icon phóng to `1.28×` + sáng vàng + bật số `+dmg` trên đầu icon, tổng sát thương nhảy đếm mượt `0 → c1 → c1+c2 → ...`).
   - Đồng thời kiểm tra `_pulse_matching_relics()`: mọi **Cổ Vật** đang ảnh hưởng tới combo / nhóm / hệ / lá đó sẽ **nháy sáng vàng & nảy `1.18×`** ở cột Cổ Vật bên trái.
   - Nếu kích **Tam Hợp (`×2..×5`)** hoặc **Chí mạng**, cổ vật Tam Hợp nháy sáng + tổng sát thương nhảy vọt lên con số cuối trước khi Mèo lao chém quái.

## Kiểm chứng
- Godot 4.8 headless `--import`: **EXIT 0**, 0 lỗi.
- `tests/run_tests.gd`: **64 passed, 0 failed**.
- Smoke cảnh chính 30 frame (`--quit-after 30`): **EXIT 0**, 0 lỗi runtime.
- Kiểm tra cảm giác animation trực tiếp trên Windows: chờ người dùng mở shortcut test (tắt `"Tự tính sát thương"` trong `⚙` để xem chuỗi nhảy đếm).
