# 77. Tổng hợp phiên 2026-12-14: Tích hợp UI/Chibi Assets 5.2, Pip lá bài tây 1–5, Tự Chọn, Tooltip chính xác, Animation từng chiêu (×2), Lá bài thu nhỏ Chồng rút/bỏ, 1★ mặc định (+5/sao) & Cổ vật khởi đầu Bậc Thầy Võ Thuật (2026-12-14)

> **Gộp toàn bộ công việc phiên 2026-12-14 (Code 5.1 + Art/UI 5.2) vào duy nhất 1 changelog phụ này.**

## 1. Tích hợp UI Assets & Bộ Chibi Wuxia từ Agent 5.2
- **Tài nguyên mới đã import vào Godot 4.8:**
  - `assets/art/ui/suits/`: `suit_kiem.png`, `suit_quyen.png`, `suit_am_khi.png`.
  - `assets/art/ui/groups/`: 4 icon combo không khung (`group_kich_tho.png`, `group_lien_kich.png`, `group_bach_hoa.png`, `group_linh_khi.png`) — đã **lọc sạch hoàn toàn viền trắng li ti (defringe)** và reimport.
  - `assets/art/ui/resources/`, `assets/art/ui/items/`, `assets/art/ui/buttons/` (gồm `btn_thang_tien_green.png` màu xanh lá nổi bật), `assets/art/ui/panels/`.
  - `assets/art/characters/hero_chibi_swordsman.png` (Kiếm sĩ Chibi thay placeholder text).
  - `assets/art/ui/hud/hero_hud_avatar_bar_empty.png` (cụm HUD góc trái trên với thanh HP nằm trên thanh EXP).
- **Sửa sạch 3 lỗi vỡ giao diện trong `scripts/ui/main.gd`:**
  - Sửa lỗi gốc `_icon_rect()`: đặt `expand_mode = EXPAND_IGNORE_SIZE` & `stretch_mode = STRETCH_KEEP_ASPECT_CENTERED` **trước** khi gán `texture` & `size` để Godot không ép icon về `160×160`.
  - Cố định kích thước nút **Đổi bài** (`108×180`, icon `68×68`) và nút **Ra Chiêu / Thủ** (`180×178`, icon `72×72`) bằng `VBoxContainer` con (`clip_contents = true`), hết tràn đáy.
  - Bố trí gọn cụm HUD góc trái trên (`hud_root` + hàng tài nguyên + ô vật phẩm + cột Cổ Vật), hết chồng đè.

## 2. Thiết kế Lá bài tây 1–5, Mặc định 1★ (+5 Công/sao) & Lá bài thu nhỏ Chồng rút/bỏ
- **Bố cục pip phong cách lá bài tây (`_add_card_center_pips` trong `scripts/ui/main.gd`):**
  - Góc trái trên giữ 1 icon hệ chủ đạo (`36–40px`) dưới con số.
  - Lòng giữa lá bài thường (`Thức 1..5`): **1 giữa lớn**, **2 dọc**, **3 dọc**, **4 hình vuông 2×2**, **5 chữ X**.
  - Riêng lá **Thần Thông (`rank 0`)**: 1 icon cực to (`112–124px`, `btn_star.png`) nổi bật giữa lá bài.
- **Mặc định 1 sao khung trắng & `+5` Công mỗi sao vượt bậc (`scripts/core/deck.gd`, `scripts/ui/main.gd`):**
  - Tắt cờ random preview (`PREVIEW_RANDOM_STAR_TIERS := false`) → toàn bộ bài khởi đầu mặc định 1★ khung trắng; chỉ bài thưởng xịn / nâng cấp mới lên 2★–5★.
  - Thêm `STAR_BONUS_PER_TIER := 5` và `PRDeck.star_bonus_power(card)` cộng `(star_tier - 1) * 5` Công (`2★=+5`, `3★=+10`, `4★=+15`, `5★=+20`), hiển thị nhãn **`+5` / `+10` / ...** ở góc trên bên phải lá bài ngang hàng con số góc trái trên.
- **Icon Thăng tiến xanh lá (`btn_thang_tien_green.png`):**
  - Hiển thị lặp **N icon xanh lá liền kề nhau** cạnh thanh EXP, trên nút `Thăng tiến` và góc dưới bên phải lá bài theo số lần nâng cấp.
- **Chồng rút / Chồng bỏ hiển thị lá bài thu nhỏ thật (`_build_mini_card`, `110×168`):**
  - Dựng đầy đủ nền giấy, khung sao 1–5, số & icon góc trái trên, `+5/+10` sao góc trên phải, và pip bài tây thu nhỏ ở giữa (hover hiện Unified Tooltip đầy đủ).

## 3. Nút `"Tự Chọn"`, Luật Thần Thông (Tối đa 2 lá) & Cổ vật khởi đầu `Bậc Thầy Võ Thuật`
- **Đổi nút `"Chọn hết"` → `"Tự Chọn"` (`PRGameState.find_optimal_selection()`):**
  - Duyệt toàn bộ tập con hợp lệ trên tay bài (`1..min(play_limit, hand.size())`), ưu tiên: (1) Sát thương cao nhất → (2) Giáp giữ lại cao nhất → (3) Ít lá đánh hơn.
- **Khóa rơi Thần Thông ngẫu nhiên ở thưởng thường (`scripts/core/rewards.gd`, `scripts/data/blessings.gd`, `scripts/core/game_state.gd`):**
  - Theo changelog `0076` mục 7: bỏ tỉ lệ rơi Thần Thông ngẫu nhiên ở thưởng thường, gắn `"elite_boss2_only": true` cho cổ ngữ `song_than_thong` (lá Thần Thông thứ 2 chỉ xuất hiện ở Tinh anh trước Boss 2) và ép trần tối đa **2 lá Thần Thông** trong bộ bài (`count_than_thong()`).
  - Bổ sung tỉ lệ thưởng lá bài xịn hơn (`2★` / `3★`) ở Tinh anh / Boss / Màn cao.
- **Cổ vật khởi đầu mặc định — `Bậc Thầy Võ Thuật` (`scripts/data/relics.gd`, `scripts/core/damage_calculator.gd`, `scripts/core/game_state.gd`):**
  - Đeo sẵn ngay khi `new_run()` (`relic_ids = ["bac_thay_vo_thuat"]`).
  - Khi đánh đủ `>= 5` lá và **tất cả các lá đã đánh đều nằm trong Hợp Chiêu** (không tính Đơn Kích): tăng **+50% sát thương cuối**, hiện `(+50%)` trên thanh preview và nháy sáng cổ vật ở cột trái khi đánh.

## 4. Tooltip chính xác từng pixel, Bỏ khung Icon Combo, Màu nhóm & Animation Giao tranh từng chiêu (×2)
- **Diệt tận gốc lỗi tràn dọc & dính size cũ của Unified Tooltip (`scripts/ui/main.gd`):**
  - Tự ngắt dòng thủ công (`_wrap_text_lines()` ở `360px`) + luôn giữ `AUTOWRAP_OFF`.
  - Tính kích thước chính xác từng khối đang hiển thị (`_compute_exact_tooltip_size()`) + bộ đếm `_tooltip_seq` chống callback cũ đè hover mới.
  - Phóng to icon trên Tooltip lên **`46×46`** (>+30%).
- **Icon Combo không khung & Màu nhóm chuẩn:**
  - Bỏ hoàn toàn khung viền hình chữ nhật ở **tất cả** icon combo: thanh preview giữa `52×52` (nâng lên `y = 548`), trên đầu lá bài `38×38` (`y = -46`, >+30%), Bảng Hợp Chiêu `28×28` kèm hover vào tiêu đề nhóm mở Unified Tooltip giới thiệu chi tiết.
  - Đồng bộ chuẩn màu **cả icon PNG lẫn text** cho 4 nhóm: **Kích Thổ** nâu đất, **Liên Kích Khai Diệp** xanh lá (giữ nguyên), **Bách Hoa** xanh dương/cyan (`group_bach_hoa.png` đổi sang hoa xanh dương), **Linh Khí** tím (`group_linh_khi.png` đổi sang xoáy tím).
- **Animation chọn bài mượt & Chuỗi đếm số giãn cách đều (×2) + Chém từng phát theo từng chiêu:**
  - Trượt mượt lá bài lên/xuống (`0.24s`) khi chọn/bỏ chọn (`_apply_selection_animations()`, không `queue_free()` gây chớp tắt) + pop-in icon combo mượt (`0.26–0.28s`).
  - Mỗi khi bấm **`Ra Chiêu!`** (luôn chạy bất kể bật hay tắt `"Tự tính sát thương"`): chạy `_play_per_combo_attack_sequence()` lần lượt từ trái sang phải qua từng Hợp Chiêu — đếm số giãn cách đều **10 nấc trong `0.5s`** (tốc độ ×2), nháy sáng Cổ Vật có ảnh hưởng (kể cả `Bậc Thầy Võ Thuật` & `Tam Hợp`) → Hero lao lên **chém quái 1 phát đúng sát thương chiêu đó** (tụt máu/giáp quái từng nhát) → reset về `0` rồi mới sang chiêu tiếp theo.

## Kiểm chứng
- Godot 4.8 headless `--import`: **EXIT 0**, 0 lỗi.
- `tests/run_tests.gd`: **68 passed, 0 failed** (bao gồm test mới cho `find_optimal_selection()`, thưởng không rơi Thần Thông, trần 2 Thần Thông, `+5` Công/sao, và `Bậc Thầy Võ Thuật` +50%).
- Smoke cảnh chính 30 frame (`--quit-after 30`): **EXIT 0**, 0 lỗi parse/runtime.
- Kiểm tra thị giác & nhịp chuột trực tiếp trên Windows: chờ người dùng kiểm chứng qua shortcut.
