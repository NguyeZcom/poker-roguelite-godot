# 77. Tổng hợp phiên 2026-12-14: Tích hợp UI/Chibi Assets 5.2, Pip lá bài tây 1–5, Tự Chọn, Tooltip chính xác, Animation từng chiêu (×2), Khung 0★ sơ khai mặc định (+5/sao), Sạch từ Poker & Cổ vật khởi đầu Bậc Thầy Võ Thuật (2026-12-14)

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

## 2. Thiết kế Lá bài tây 1–5, Mặc định 0★ sơ khai (+5 Công/sao) & Lá bài thu nhỏ Chồng rút/bỏ
- **Bố cục pip phong cách lá bài tây (`_add_card_center_pips` trong `scripts/ui/main.gd`):**
  - Góc trái trên **LUÔN LUÔN giữ đúng số Thức gốc (`1..5`, Thần Thông là `10`)** + 1 icon hệ chủ đạo (`36–40px`) ở dưới; tuyệt đối không cộng dồn bonus vào con số góc trái trên (cả lá bài chính lẫn lá thu nhỏ).
  - Lòng giữa lá bài thường (`Thức 1..5`): **1 giữa lớn**, **2 dọc**, **3 dọc**, **4 hình vuông 2×2**, **5 chữ X**.
  - Riêng lá **Thần Thông (`rank 0`)**: 1 icon cực to (`112–124px`, `btn_star.png`) nổi bật giữa lá bài.
- **Mặc định 0 sao sơ khai & `+5` Công mỗi sao (`assets/art/cards/khung-0-sao-so-khai.png`, `scripts/core/deck.gd`, `scripts/core/game_state.gd`, `scripts/core/rewards.gd`, `scripts/ui/main.gd`):**
  - Thiết kế mới `khung-0-sao-so-khai.png` (`472×722`) giản lược từ khung 1★ trắng: bỏ hoàn toàn 4 hoa văn góc và bảng sao trên đầu, giữ viền gỗ mộc tối giản cho lá bài sơ khai bậc 0★.
  - Tắt cờ random preview (`PREVIEW_RANDOM_STAR_TIERS := false`), đặt `star_tier = 0` mặc định cho toàn bộ lá khởi đầu (`PRDeck.make_card`); chỉ bài thưởng xịn / nâng cấp mới lên 1★–5★.
  - `STAR_BONUS_PER_TIER := 5`: `PRDeck.star_bonus_power(card)` cộng `clampi(star_tier, 0, 5) * 5` Công (`0★=+0`, `1★=+5`, `2★=+10`, ..., `5★=+25`) và `PRDeck.card_extra_power(card)` xuất nhãn **`+5` / `+10` / ...** ở góc trên bên phải lá bài ngang hàng con số Thức góc trái trên.
- **Icon Thăng tiến xanh lá (`btn_thang_tien_green.png`):**
  - Hiển thị lặp **N icon xanh lá liền kề nhau** cạnh thanh EXP, trên nút `Thăng tiến` và góc dưới bên phải lá bài theo số lần nâng cấp.
- **Chồng rút / Chồng bỏ hiển thị lá bài thu nhỏ thật (`_build_mini_card`, `110×168`):**
  - Dựng đầy đủ nền giấy, khung sao 0–5, số Thức gốc & icon góc trái trên, `+5/+10` bonus góc trên phải, và pip bài tây thu nhỏ ở giữa (hover hiện Unified Tooltip đầy đủ).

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
  - Đồng bộ chuẩn màu **cả icon PNG lẫn text** cho 4 nhóm: **Kích Thổ** nâu đất, **Liên Kích Khai Diệp** xanh lá (giữ nguyên), **Bách Hoa** xanh dương/cyan (`group_bach_hoa.png` đổi sang hoa xanh dương), **Linh Khí** tím (`group_linh_khi.png` đổi sang xoáy tím). Tiêu đề khi hover vào Hợp Chiêu / nhóm Hợp Chiêu đổi đúng theo màu của nhóm đó thay vì màu cam cố định.
- **Chuẩn hóa 100% Hệ Võ Thuật — xóa sạch từ ngữ Poker còn sót:**
  - Thay toàn bộ tàn dư Poker trong mã nguồn (`scripts/data/blessings.gd`: `"Mậu Thầu"` → `"Đơn Kích"`; `scripts/core/damage_calculator.gd`: `"Thùng 4"` → `"Tứ Tượng Bình Nguyên"`; `scripts/core/hand_evaluator.gd`: `"Tứ Quý / Hai Đôi"` → `"Tứ Hoa Hợp Tụ / Song Kích Hợp"`).
- **Animation chọn bài mượt, Chuỗi đếm số giãn cách đều (×2), Chém từng phát & Hiệu ứng Cổ Vật bồi kèm combo:**
  - Trượt mượt lá bài lên/xuống (`0.24s`) khi chọn/bỏ chọn (`_apply_selection_animations()`, không `queue_free()` gây chớp tắt) + pop-in icon combo mượt (`0.26–0.28s`).
  - Mỗi khi bấm **`Ra Chiêu!`** (luôn chạy bất kể bật hay tắt `"Tự tính sát thương"`): chạy `_play_per_combo_attack_sequence()` lần lượt từ trái sang phải qua từng Hợp Chiêu — đếm số giãn cách đều **10 nấc trong `0.5s`** (tốc độ ×2) → **nháy sáng Cổ Vật bồi kèm combo** (`_pulse_matching_relics()` đã sửa khớp đúng toàn bộ `kind` thật của `PRRelics`: `combo_mult`, `group_mult`, `combo_points_all`, `card_category_points`; `_pulse_relic_node()` phóng to nảy `1.28×`, chớp vàng rực, nổ hạt `Fx.burst(center, "gold", 16)` + chữ buff bay lên như `+50% Sát thương!`, `×2 Tam Hợp!`, `+0.5×`, `+5 Công`, `+5 Điểm`) → Hero lao lên **chém quái 1 phát đúng sát thương chiêu đó** (tụt máu/giáp quái từng nhát) → reset về `0` rồi mới sang chiêu tiếp theo.

- **Hợp Chiêu mới `Ngũ Hoa Bách Hợp` (`scripts/data/combo_data.gd`, `scripts/core/hand_evaluator.gd`):**
  - Combo 5 lá cùng Thức (tính cả Thần Thông biến thành cùng Thức), thuộc nhóm **Bách Hoa Tụ Hợp** (`140 × 5.5`, `requires_six = false`), tự cộng dồn đầy đủ các chiêu nhỏ hơn chứa trong nó (`Tứ Hoa Hợp Tụ`, `Tam Hoa Tụ Đỉnh`, `Song Kích Hợp`, `Song Kích`).
- **Cổ Vật mới `Cổ Vật Lưu Chuyển` (`co_vat_doi_bai` trong `scripts/data/relics.gd`, `scripts/core/game_state.gd`):**
  - Bậc Xanh lá: mỗi lượt cộng thêm **+1 lần đổi bài** (`effective_redraw_gain_per_turn()`).
- **Tăng tỉ lệ ra lá `1 sao` ở thưởng chọn bài (`scripts/core/rewards.gd`):**
  - Màn 1 thường: `50%` ra lá `1★`; Màn 2+: `56%` `1★` / `12%` `2★`; Tinh anh/Boss: `60%` `1★` / `20%` `2★`. Phần 3 thưởng chọn bài hiển thị trực tiếp lá bài thu nhỏ `_build_mini_card` kèm nhãn sao & Công.
- **Tinh chỉnh vị trí số trên lá bài (`scripts/ui/main.gd`):**
  - Số Thức & icon góc trái trên dời **lên trên `15px` và sang trái `15px`** để ôm sát góc.
  - Nhãn `+5` / `+10`... góc trên phải lá có sao dời **sang trái `15px`**, giữ nguyên chiều ngang (`y`).
- **Hiện lá bài vừa được Cổ Ngữ nâng cấp & Làm mới toàn bộ UI + Nhịp Thăng tiến Võ học (`scripts/core/game_state.gd`, `scripts/ui/main.gd`):**
  - `apply_blessing()` trả về thông tin lá bài bị tác động (`Hồi Nguyên`, `Lá Nguyên Tố`, `Song Thần Thông`) và mở ngay popup `_show_blessing_card_popup()` hiển thị lá bài phóng to `1.36×` + nổ hạt vàng.
  - Giao diện **Thăng Tiến Võ Học** (`_rebuild_mastery_panel()`) chuyển sang **lưới lá bài thu nhỏ phân nhóm theo hệ vũ khí & Thức** giống hệt Chồng rút / Chồng bỏ, bấm trực tiếp vào lá bài để chọn.
  - **Nhắc nhở khi lên cấp & Khóa nhịp dùng:** Khi lên cấp EXP sẽ thông báo nhắc rõ ràng; Thăng tiến Võ học **chỉ mở quyền sử dụng ở giai đoạn sau khi nhận thưởng và hạ gục Boss** (`_can_use_mastery_now`), kèm nút **`Bỏ qua (để dành lượt sau) → Mở bản đồ`** để người chơi tích điểm tăng dồn ở các ải sau.

- **Chí mạng riêng lẻ từng đòn đánh (`scripts/core/damage_calculator.gd`, `scripts/core/game_state.gd`, `scripts/ui/main.gd`):**
  - Tung xúc xắc chí mạng độc lập cho từng Hợp Chiêu (`crit_flags: Array[bool]`), lưu `line["is_crit"]` & `line["final_damage"]` riêng từng đòn; khi chém từng nhát chỉ nhát nào chí mạng mới nổ hiệu ứng/âm thanh chí mạng.
- **Đồng bộ 100% style toàn bộ Popup & sửa lỗi dọc chữ Thăng tiến (`scripts/ui/main.gd`):**
  - Tạo `_apply_unified_popup_style()` (nền tối viền vàng bo góc `10px`) áp dụng thống nhất cho mọi popup: Chọn phần thưởng, Chọn màn chơi/Bản đồ, Thăng tiến Võ học, Chồng rút/bỏ, Cài đặt, Võ Học Toàn Thư, Đá Cổ Ngữ, Chi tiết lá bài và Popup Cổ Ngữ.
  - Sửa lỗi dọc chữ tiêu đề trong `_rebuild_mastery_panel()` (`AUTOWRAP_OFF` + `SIZE_EXPAND_FILL` cho tiêu đề, `ScrollContainer` và `HFlowContainer`).
- **Dấu `+` xanh thanh EXP (`scripts/ui/main.gd`):**
  - Ẩn hoàn toàn khi chưa lên cấp (`pending_mastery_points == 0`); khi lên cấp mới hiện **1 dấu `+` lớn (`32×32`)** nằm thẳng hàng cùng trục dọc `x = 400` với icon Giáp.

- **Làm lại hoàn toàn màn hình Phần thưởng 3 chỉ mục lớn + Đổi lại phần thưởng (mặc định 3 lượt) & Tăng độ khó Boss ×4 HP (`scripts/data/enemies.gd`, `scripts/core/game_state.gd`, `scripts/ui/main.gd`):**
  - Màn hình **Chiến Lợi Phẩm** chia thành **3 chỉ mục lớn** (`_reward_view = "index"`): (1) Nhận Vàng ngay (dùng icon đồng xu `res_gold.png` thay chữ "Vàng" ở mọi nơi), (2) Chọn Chúc Phúc (mở **3 khối block xếp ngang** Cổ Ngữ / Hồi Máu / Tăng Máu Tối Đa + hàng nút Đổi lại & Bỏ qua phần thưởng icon đồng xu `+30`), (3) Chọn 1 Lá (mở **3 lá cỡ to `176×268`**, hover hiện thêm **`Đã có X bài Thức này | Y bài hệ này trong bộ bài`**, kèm nút **`Xem bộ bài | X/25`**, nút **Đổi lại** icon đổi bài mặc định `3` lượt, và **Bỏ qua phần thưởng** icon đồng xu `+30`).
  - **Tăng mạnh độ khó & Hiệu chỉnh dmg qua giả lập 40 runs (đạt chuẩn `20.0%` tỉ lệ thắng Màn 1):** Giữ nguyên Boss 1 `Vua Gà Gáy Sớm` = **`7.600 HP`** (`×4`, dmg `192–250`), Tinh anh `Nấm Chúa` = **`3.400 HP`** (dmg `142–188`), Quái thường `Slime / Hiệp Sĩ / Phù Thủy` = **`1.200 / 1.450 / 1.650 HP`** (dmg `78–126`), kèm scale tăng dần theo cột bản đồ (`+9%` HP / `+5%` dmg mỗi ải) & Màn chơi. Kết quả giả lập 40 runs trên engine thật: **8/40 thắng (20.0%)**, vào Boss còn TB `1.282 HP`, hạ Boss trong TB `11.63` lượt còn lại TB `324 HP`.

- **Hoàn thiện 7 tinh chỉnh cuối ngày (`scripts/data/blessings.gd`, `scripts/data/relics.gd`, `scripts/core/rewards.gd`, `scripts/core/game_state.gd`, `scripts/ui/main.gd`):**
  - Rút gọn mô tả `Cổ Ngữ Hồi Nguyên` chỉ ghi `"(có thể nâng cấp)"`, không lộ thông số cấp sau.
  - Tăng phần thưởng **Máu tối đa vĩnh viễn** lên **`100–250`** tùy độ khó (`Quái thường 100–160`, `Tinh anh 165–215`, `Boss 220–250`).
  - Phóng to `+10%` 3 lá bài thưởng (`194×296`, scale `1.76×`).
  - Tăng tốc đếm số sát thương gấp đôi thêm lần nữa (`0.5s` → **`0.25s`** / chiêu).
  - Chuyển `+10 điểm` mọi combo từ Cổ Ngữ sang Cổ Vật **`Cổ Vật Tụ Lực`** (`co_vat_cong_hop_chieu`: `"+10 điểm Công cho tất cả các Hợp Chiêu."`); Bảng Hợp Chiêu cập nhật động điểm Công & Hệ số theo Cổ vật/Cổ ngữ/Lời nguyền (tăng đổi **xanh lá**, giảm đổi **đỏ**, hover hiển thị chi tiết `20 (10+10)`).
  - Mặc định **TẮT** `"Tự tính sát thương"` (`auto_damage_preview = false`); lưu & đọc tự động toàn bộ cấu hình (tự tính sát thương, xem chồng rút, kiểu xòe bài, lưới caro, chế độ đổi bài, giảm rung/chớp, âm lượng Music/SFX) vào **`user://settings.cfg`**.
  - **Sửa triệt để bug ngắt chuỗi combo giữa chừng (3 combo mới đánh 2 phát thì drop):** Chặn `_update_preview_and_highlights()` khi `_combat_busy == true` (trước đó rê chuột qua lá bài lúc đang đánh làm xóa sạch `_preview_badges_in_order` giữa vòng `for` gây drop đòn) + sao chép cục bộ danh sách `sequence` và ghi dòng `seq_hits=X/Y dealt=A/B` vào **`user://combat_debug.log`**.

  - **Chốt thang HP Màn 1 (`501 → 751 → 1.201 → 2.001 → 3.001 Tinh anh → 2.501 → 7.501 Boss`, dao động `±50 / ±100 / ±200`) & Cơ chế Boss khóa ngẫu nhiên 1 Hợp Chiêu mỗi lượt (`scripts/data/enemies.gd`, `scripts/core/game_state.gd`, `scripts/ui/main.gd`):**
    - Quái khởi đầu Ải 1 giữ nhẹ `501 ± 50 HP`, tăng tiến dần theo cột bản đồ lên `751 ± 50` → `1.201 ± 100` → `2.001 ± 100` → `2.501 ± 100`, Tinh anh `3.001 ± 200 HP`, Boss 1 `7.501 ± 200 HP`.
    - Boss mỗi lượt tự động khóa ngẫu nhiên 1 Hợp Chiêu đang mở (trừ `Đơn Kích`, đổi sang chiêu khác lượt trước) — hiện dấu `🔒` đỏ + nền đỏ sậm trên Bảng Hợp Chiêu, Tooltip và Intent Boss.
    - Kết quả giả lập 40 runs trên engine thật: **11/40 thắng (`27.5%` — đúng dải 10–30%)**, vào Boss còn TB `1.402 HP` với `3.00` Cổ vật & `2.08` Cổ ngữ, hạ Boss trong TB `12.64` lượt còn lại TB `380 HP` (min `27 HP`).

  - **Nâng cấp Ultimate Thần Thông, Luật Thăng Tiến lv 5/8/10, Cổ Vật sáng từ lúc chọn bài & UI Phần thưởng 2 dòng (`assets/art/cards/nen-than-thong-ultimate.png`, `scripts/core/deck.gd`, `scripts/core/game_state.gd`, `scripts/core/rewards.gd`, `scripts/ui/main.gd`):**
    - Thiết kế riêng nền Ultimate thủy mặc Bát Quái vàng kim **`nen-than-thong-ultimate.png`** (`472×722`) cho lá **Thần Thông**; mặc định từ đầu là **2★** (nâng tối đa 3 lần → 5★); bỏ số `10` góc trái trên và đưa thẳng tổng Công (`10`, `30`...) vào chính tâm Bát Quái giữa lá bài.
    - Sửa bug Tinh anh cộng thừa +1 điểm Thăng tiến khiến lv 1 có 2 điểm; áp luật giới hạn `can_mastery_card()`: bài thường chỉ áp được khi `star_tier <= mastery_level` (lv 1 áp 0–1★), **Thần Thông chỉ nâng được ở mốc Võ học Cấp `5 / 8 / 10`**.
    - Giao diện Thăng Tiến Võ Học Bước 2 nâng lên **3 khối block ngang** giống chọn Chúc Phúc; toàn bộ nút đáy Phần thưởng & Thăng tiến viết **2 dòng chia cột rộng rãi**; câu chữ hover bài thưởng chuẩn hóa thành `Đã có trong bộ bài:\nX Lá bài <Nhất..Ngũ> Thức.\nY Lá bài hệ <Vũ khí>.`.
    - Hồi máu (`150–250`) và Tăng máu tối đa (`100–250` theo độ khó) dùng **xác suất ngẫu nhiên đều** mỗi trận.
    - **Cổ vật kích hoạt sáng viền vàng rực + nảy nhẹ NGAY TỪ LÚC CHỌN BÀI** (`_update_active_relic_highlights()`, gồm `Bậc Thầy Võ Thuật` và mọi cổ vật khớp combo); **hover vào Cổ vật đang đeo hoặc Cổ ngữ chọn thưởng** lập tức làm sáng & hiển thị số thay đổi trực tiếp trên **Bảng Hợp Chiêu**.

  - **Hoàn thiện đủ 16 Hợp Chiêu (tách `Ngũ Khí Triều Nguyên` = 5 lá cùng Vũ khí & thêm `Hỗn Nguyên Diệt Thế` = 5 lá cùng Vũ khí đủ Thức 1–5) + Bốc ngẫu nhiên cân bằng 3 khối Chúc Phúc (`scripts/data/combo_data.gd`, `scripts/core/hand_evaluator.gd`, `scripts/core/rewards.gd`, `scripts/ui/main.gd`):**
    - Sửa **`Ngũ Khí Triều Nguyên`** (`70 × 3.5`) thành đúng **5 lá cùng Vũ khí** (bất kỳ Thức nào, giúp tay bài 5 lá cùng hệ tự chọn đủ cả 5 lá).
    - Thêm **`Hỗn Nguyên Diệt Thế`** (`130 × 5.2`) cho **5 lá cùng Vũ khí đủ Thức 1 đến 5** (cộng dồn đủ cả 5 chiêu chứa trong nó). Đủ 100% 16 Hợp Chiêu trên 4 nhóm.
    - Bảng **Chọn Chúc Phúc** không còn cố định Hồi máu + Tăng máu tối đa mà bốc ngẫu nhiên xác suất cân bằng 3 khối từ toàn bộ bể (`tất cả Cổ Ngữ chưa sở hữu` + `Hồi máu` + `Tăng máu tối đa`).

  - **Dọn sạch toàn bộ các mục còn sót từ đầu phiên (`scripts/ui/main.gd`, `scripts/core/hand_evaluator.gd`, `docs/ideas.md`):**
    - Thêm animation sáng viền xanh ngọc + nảy cho **Đá Cổ Ngữ** (`_update_active_blessing_highlight`) ngay từ lúc chọn bài khi có Cổ Ngữ kích hoạt.
    - Hover vào Cổ vật đang đeo hoặc Cổ ngữ thưởng hiện thẳng phần cộng thêm **`(+10)` / `(+0.5)`** ngay trên dòng Bảng Hợp Chiêu.
    - Đồng bộ dời tọa độ số góc trái trên & `+5` cho lá bài thu nhỏ (`_build_mini_card`); bấm ngoài popup tự tắt cho cả `_map_panel` & `_blessing_card_popup`; thay sạch chữ `"vàng"` còn sót ở Chợ đen/Cửa hàng bằng biểu tượng `🪙`; sửa `"14 Hợp Chiêu"` → `"16 Hợp Chiêu"`; đổi sạch toàn bộ tên hàm nội bộ còn dính chữ Poker trong `hand_evaluator.gd` và tiêu đề `docs/ideas.md` sang thuần Võ Thuật.

  - **Nối bộ 4 nền Ultimate Thần Thông tiến hóa 2★–5★ của 5.2 & Thêm thống kê Sát thương cao nhất cuối trận (`scripts/core/game_state.gd`, `scripts/ui/main.gd`):**
    - Nạp `bg_wild_2..5` (`nen-than-thong-tier-2..5.png`, chuẩn alpha mask `nen-la-bai.png` không lem 1px) và dùng `_wild_bg_texture_for_card(card)` cho cả lá bài trên tay lẫn lá bài thu nhỏ để nền Thần Thông tự tiến hóa theo bậc sao `2★ → 3★ → 4★ → 5★`.
    - Ghi nhận `battle_max_turn_damage`, `battle_max_hit_damage` (`battle_max_hit_combo_name`) & `run_max_turn_damage` / `run_max_hit_damage`, hiển thị nổi bật ngay đầu bảng **Chiến Lợi Phẩm** cuối trận thắng (và khi thua trận).

  - **Triển khai hoàn tất 7 hạng mục Ý tưởng 5 (`scripts/data/relics.gd`, `scripts/data/combo_data.gd`, `scripts/core/hand_evaluator.gd`, `scripts/ui/main.gd`, `tests/run_tests.gd`):**
    1. **Giao diện đầy đủ + Unified Tooltip cho mọi nút bản đồ (`_node_panel`):** Dựng đầy đủ panel tương tác nền tối viền vàng cho **Sự kiện** (2 sự kiện nhiều lựa chọn kèm tooltip lợi/hại), **Cửa hàng** (4 Đan dược + 1 Cổ vật có icon, giá `🪙` và tooltip chi tiết), **Chợ đen** (3 lá bài thu nhỏ có tooltip đếm lá cùng Thức/hệ trong bộ bài), **Trại nghỉ** (Nghỉ ngơi `+30% HP` hoặc Thiền định `+45 EXP`), **Rương** (mở nhận Cổ vật bằng Acquire Popup) và **Tượng võ học** (`+1 điểm Thăng tiến` kèm nút mở Thăng tiến ngay).
    2. **Thăng tiến Võ học mở bất cứ lúc nào NGOÀI giao tranh (`_is_outside_combat`):** Người chơi có thể bấm nút `+` trên thanh EXP để nâng cấp ngay sau khi lên cấp ở Sự kiện / Tượng võ học / Trại nghỉ / sau nhận thưởng (và vẫn có thể bỏ qua để dành).
    3. **Chuẩn hóa mô tả `Bậc Thầy Võ Thuật`:** Xuống dòng tách bạch 2 đoạn (`"Tinh thông mọi loại võ thuật nhưng luôn trong trạng thái cuồng chiến.\nKhi cả 5 Lá bài đều được sử dụng trong Hợp Chiêu, sát thương cuối tăng 50%."`).
    4. **Tối ưu layout 6 lá bài (Màn 2–3):** Tự động co size khi `hand.size() >= 6` (`198×304` thẳng / `216×330` xòe quạt, tỉ lệ pip & chữ co đồng bộ qua `sz_scale`, căn giữa `x = 270..1650`), hoàn toàn không đè lên cụm `Đổi bài` trái hay cụm `Tự Chọn / Bỏ / Ra Chiêu` phải.
    5. **Popup trực quan khi nhận vật phẩm / Cổ vật / bài mới (`_show_acquire_popup`):** Hiển thị khung viền vàng/tím/xanh ngọc kèm icon, tên, phân loại và mô tả chi tiết mỗi khi mua/nhận Đan dược, Cổ vật (Cửa hàng, Rương, Tinh anh, Boss), lá bài mới (Chợ đen) hoặc điểm Thăng tiến (Tượng/Sự kiện).
    6. **Thêm Hợp Chiêu 6 lá `Vạn Hoa Phần Thiên`** (`van_hoa_phan_thien`, nhóm Bách Hoa Tụ Hợp, 6 lá cùng Thức, `220 × 7.0`).
    7. **Thêm 2 Hợp Chiêu 6 lá tối thượng nhóm Linh Khí Quy Nguyên:** **`Lục Nguyên Thôn Thiên`** (`luc_nguyen_thon_thien`, 5 lá Thùng Phá Sảnh + 1 Thần Thông = `999 × 10.0`) và **`Lục Nguyên Song Thần`** (`luc_nguyen_song_than`, 4 lá cùng vũ khí khác Thức + 2 Thần Thông tạo Thùng Phá Sảnh 6 lá = `3456 × 12.0`, thay thế bản 1 Thần Thông không cộng dồn chồng). Tổng cộng **19 Hợp Chiêu**.

  - **Đợt chỉnh sửa 2026-12-16 — Tạm loại nguyên tố, Nâng cấp Cổ vật toàn cục, Sao bài +10, Cổ ngữ +10 & Sửa 2 lỗi kẹt 0 HP / skip map (`scripts/core/deck.gd`, `scripts/data/blessings.gd`, `scripts/data/relics.gd`, `scripts/data/enemies.gd`, `scripts/core/damage_calculator.gd`, `scripts/core/game_state.gd`, `scripts/core/rewards.gd`, `scripts/ui/main.gd`, `docs/ideas.md`, `tests/run_tests.gd`):**
    - Tạm loại hiệu ứng **Nguyên tố Băng / Hỏa / Lôi** khỏi gameplay (bỏ bài thưởng nguyên tố, đòn nguyên tố của quái, `Lá Nguyên Tố`, `Ấn Nguyên Tố`, `Nguyền Đòn Nguyên Tố`, giữ lại thành Ý tưởng 3 trong `docs/ideas.md`); giữ nguyên Cổ ngữ hồi máu & Giáp.
    - Nâng mỗi bậc sao lá bài từ `+5` lên **`+10` Công** (`STAR_BONUS_PER_TIER = 10`).
    - Phân tách rõ **Cổ ngữ** (khắc lên 1 lá bài hoặc máu/giáp, thêm `Cổ Ngữ Cường Công +10` & `Cổ Ngữ Phá Quân +15`, bỏ `sanh_mult`) và **Cổ vật** (toàn cục + **có nâng cấp cấp độ** qua `relic_levels` & `add_or_upgrade_relic`).
    - Bổ sung đủ **4 Cổ vật Hệ Số cho 4 Nhóm Hợp Chiêu** (`+1 → +4`, 4 cấp), **5 Cổ vật Công theo Thức** (Thức 1 & 5 `+20..+50`, Thức 2 & 4 `+15..+50`, Thức 3 `+10..+50`), **5 Cổ vật Hệ Số theo Thức** (`+1 → +4`), **3 Cổ vật Công & 3 Cổ vật Hệ Số theo Hệ Võ** (`+10..+50` / `+1 → +4`).
    - Sửa triệt để lỗi **kẹt quái 0 HP không chết** (kiểm tra `enemy_hp <= 0` ngay sau `resolve_enemy_turn()` cả trong `game_state.gd` và `main.gd`) và lỗi **chọn map bỏ qua trận đang đánh** (thêm `_can_travel_on_map()` khóa click ải khi đang giao tranh / chưa xong thưởng).
    - Dọn sạch các ý tưởng đã triển khai hoàn tất khỏi `docs/ideas.md`.

## Kiểm chứng
- Godot 4.8 headless `--import`: **EXIT 0**, 0 lỗi.
- `tests/run_tests.gd`: **100 passed, 0 failed** (bổ sung 7 unit test cho Cổ vật 4 nhóm/Thức/Hệ võ nâng cấp, Cổ ngữ +10, loại nguyên tố khỏi pool và phòng vệ 0 HP).
- Smoke cảnh chính 30 frame (`--quit-after 30`): **EXIT 0**, 0 lỗi parse/runtime.
- Kiểm tra thị giác & nhịp chuột trực tiếp trên Windows: chờ người dùng kiểm chứng qua shortcut.
