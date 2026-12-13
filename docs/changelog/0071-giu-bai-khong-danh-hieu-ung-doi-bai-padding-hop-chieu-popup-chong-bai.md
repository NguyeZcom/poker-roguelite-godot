# 71. Giữ bài không đánh qua lượt, hiệu ứng đổi bài chọn lọc, padding đáy Hợp Chiêu +20px & Popup Chồng rút / Chồng bỏ (2026-12-13)

## Yêu cầu
1. **Giữ lại bài không đánh qua lượt sau:** Các lá không đánh (ví dụ để dành Thần Thông) giữ nguyên trên tay qua lượt sau, chỉ lá đã đánh mới vào chồng bỏ và lượt sau rút bù cho đủ `hand_limit`.
2. **Hiệu ứng đổi bài chọn lọc rõ ràng:** Chỉ chạy hiệu ứng đổi bài rõ rệt trên đúng các lá vừa đổi (thu gọn trượt xuống → bung lá mới rơi vào kèm chớp sáng), các lá giữ nguyên đứng im tuyệt đối không bị dựng lại hay nhấp nháy.
3. **Bảng chi tiết Hợp Chiêu:** Thêm padding lề dưới `+20px` (`content_margin_bottom: 8 → 28`) để khung nền không dính sát dòng text cuối.
4. **Hoàn thiện Chồng rút / Chồng bỏ & Option xem bài còn lại:**
   - Bấm `▭+N` mở popup **Chồng rút** (xếp theo hệ vũ khí & Thức, không lộ thứ tự rút kế tiếp); bấm `▭✕M` mở popup **Chồng bỏ** (hiện danh sách các lá đã bỏ/đã đánh). Bấm ra ngoài khung tự đóng.
   - Thêm tùy chọn trong Cài đặt (`⚙`): **"Cho phép xem bài còn lại trong Chồng rút"** (`state.allow_view_draw_pile`).

## Thay đổi
- `scripts/core/game_state.gd`:
  - Trong `resolve_player_action()`: chỉ đưa các lá đã đánh vào `discard_pile`, giữ nguyên các lá không đánh trong `hand`.
  - Thêm `allow_view_draw_pile := true`.
- `scripts/ui/main.gd`:
  - Tăng `panel_style.content_margin_bottom = 28` cho `_combo_panel`.
  - Tách `_build_card_slot()` và viết lại `_on_redraw_pressed()` thay thế tại chỗ chỉ đúng các slot trong `last_redrawn_indices` kèm animation 2 nhịp rõ ràng (thu/trượt lá cũ → bung/chớp sáng lá mới), không đụng vào các lá không đổi.
  - Thêm `_pile_panel`, `_toggle_pile_panel()`, `_refresh_pile_panel()`, nối sự kiện bấm cho `_draw_button` & `_discard_button`, thêm checkbox `"Cho phép xem bài còn lại trong Chồng rút"` trong `_build_settings_panel()` và đóng khi click ngoài trong `_input()`.
- `tests/run_tests.gd`:
  - Thêm 2 unit test kiểm tra giữ nguyên tay bài khi Thủ và giữ lại lá Thần Thông qua lượt sau khi đánh một phần tay bài (**63/63 PASS**).

## Ghi chú đồng bộ Git
- Đã kéo `origin/main` mới nhất (ghi nhận commit `37e750d` — docs `0069–0070` của Bốc về 2 cổ vật theo Thức, 4 cổ vật nhóm Hợp Chiêu 4 cấp và Vạn Kiếp Bất Phục), đánh số changelog này là **`0071`** để không trùng.

## Kiểm chứng
- Godot 4.8 headless `--import`: **EXIT 0**.
- `tests/run_tests.gd`: **63 passed, 0 failed**.
- Smoke cảnh chính 30 frame (`--quit-after 30`): **EXIT 0**, 0 lỗi runtime.
- Kiểm tra thị giác trực tiếp trên Windows: chờ người dùng mở shortcut test.
