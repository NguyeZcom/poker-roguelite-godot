# 81. Lá bài thu nhỏ Chồng rút/bỏ, khóa Thần Thông thứ 2 ở thưởng thường, đếm số x2, bỏ khung + lọc viền trắng icon combo, mặc định 1 sao (+5 Công/sao) (2026-12-14)

## Yêu cầu & Thay đổi
1. **Chồng bài bỏ / còn hiển thị lá bài thu nhỏ (`scripts/ui/main.gd`):**
   - Thêm `_build_mini_card(card)` (`110×168`) dựng lá bài thu nhỏ đầy đủ (nền giấy, khung sao 1–5, số & icon góc trái trên, `+5/+10` sao góc trên phải, pip lá bài tây thu nhỏ ở giữa hoặc icon sao Thần Thông), giữ nguyên Unified Tooltip khi hover.
2. **Sửa lỗi lá Thần Thông thứ 2 rơi ở phần thưởng thường (`scripts/core/rewards.gd`, `scripts/data/blessings.gd`, `scripts/core/game_state.gd`):**
   - Bỏ tỉ lệ rơi Thần Thông ngẫu nhiên khỏi `PRRewards.generate_card_options()` và gắn `"elite_boss2_only": true` cho cổ ngữ `song_than_thong` (theo changelog `0076` mục 7: lá Thần Thông thứ 2 chỉ xuất hiện ở Tinh anh trước Boss 2, không rơi ở thưởng thường).
   - Thêm `PRGameState.count_than_thong()` ép trần tối đa **2 lá Thần Thông** trong toàn bộ bài + kho lưu trữ.
   - Bổ sung cơ hội bài thưởng xịn hơn (`2★` / `3★`) khi đánh Tinh anh / Boss / Màn cao.
3. **Tăng tốc độ đếm số lên ×2 (`scripts/ui/main.gd`):**
   - Trong `_play_per_combo_attack_sequence()`: giảm thời gian đếm 10 nấc đều từ `1.0s` xuống **`0.5s`** (`0.05s`/nấc).
4. **Sửa 4 vấn đề của Icon Combo (`assets/art/ui/groups/group_*.png`, `scripts/ui/main.gd`):**
   - Phóng to icon trên Tooltip thêm >30% (`34×34 → 46×46`).
   - Bỏ hoàn toàn khung viền hình chữ nhật ở **tất cả** icon combo (cả thanh preview giữa `52×52` lẫn trên đầu lá bài `38×38`).
   - Lọc sạch viền trắng li ti (defringe) trên cả 4 ảnh `group_kich_tho.png`, `group_lien_kich.png`, `group_bach_hoa.png`, `group_linh_khi.png` và reimport vào Godot.
   - Sửa đúng màu nhóm: **Kích Thổ** nâu đất, **Liên Kích** xanh dương/cyan, **Bách Hoa** xanh lá, **Linh Khí** tím.
5. **Mặc định tier 1 (khung trắng 1 sao) & `+5` Công mỗi sao (`scripts/core/deck.gd`, `scripts/ui/main.gd`):**
   - Tắt hẳn cờ preview tạm (`PREVIEW_RANDOM_STAR_TIERS := false`) → mọi lá khởi đầu đều là khung trắng 1 sao.
   - Thêm `STAR_BONUS_PER_TIER := 5` và `PRDeck.star_bonus_power(card)` cộng `(star_tier - 1) * 5` Công vào `card_power(card)` (`2★ = +5`, `3★ = +10`, `4★ = +15`, `5★ = +20`), hiển thị nhãn **`+5` / `+10` / `+15` / `+20`** ở góc trên bên phải lá bài ngang hàng con số góc trái trên.

## Kiểm chứng
- Godot 4.8 headless `--import` (đã reimport 4 `group_*.png`): **EXIT 0**.
- `tests/run_tests.gd`: **66 passed, 0 failed** (thêm 2 unit test kiểm tra thưởng thường không rơi Thần Thông & trần tối đa 2 Thần Thông + test `+5` Công từ 2★).
- Smoke cảnh chính 30 frame (`--quit-after 30`): **EXIT 0**, 0 lỗi runtime.
- Kiểm tra thị giác trực tiếp trên Windows: chờ người dùng mở shortcut test.
