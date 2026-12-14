# 79. [5.2 Art] Bộ asset Chibi Wuxia (Kiếm sĩ, HUD HP trên EXP, nút UI to) & Vẽ mới 4 icon combo không khung viền (2026-12-14)

> **Phạm vi tác giả:** Agent **5.2 (Art & Animation / UI Assets)**. Ghi rõ toàn bộ file đã tạo/sửa và các mục đang chờ Agent **5.1 (Code)** xử lý để hai bên không chồng chéo.

## 1. Tài nguyên đồ họa đã tách / vẽ mới & import Godot 4.8

1. **Vẽ mới 4 icon nhóm Hợp Chiêu — KHÔNG khung viền vuông (`160×160`, căn trọng tâm 1:1, chừa biên thoáng 8%):**
   - Khắc phục triệt để lỗi lệch chân / cắt mép dưới và lỗi **double viền** khi lồng vào badge màu của game.
   - `assets/art/ui/groups/group_kich_tho.png` — **Kích Thổ Sinh Cơ** (nham thạch đất nâu + vòng khí vàng).
   - `assets/art/ui/groups/group_lien_kich.png` — **Liên Kích Khai Diệp** (lá ngọc xanh + luồng gió lục).
   - `assets/art/ui/groups/group_bach_hoa.png` — **Bách Hoa Tụ Hợp** (hoa đào 5 cánh hồng + cánh hoa bay).
   - `assets/art/ui/groups/group_linh_khi.png` — **Linh Khí Quy Nguyên** (xoáy linh khí lam ngọc).
2. **Nhân vật Kiếm sĩ Chibi:**
   - `assets/art/characters/hero_chibi_swordsman.png` (`486×470`, nền trong suốt, tách từ `Chibi Wuxia RPG UI Asset Sheet.png`).
3. **Cụm HUD Avatar + Ống HP (trên) & Ống EXP (dưới) góc trái trên:**
   - `assets/art/ui/hud/hero_hud_avatar_bar.png` (`626×248`, bản gốc tách sạch khỏi dải cuộn giấy dưới).
   - `assets/art/ui/hud/hero_hud_avatar_bar_empty.png` (`626×248`, rãnh EXP đã làm tối rỗng để lồng `ProgressBar` động 0→100%).
   - `assets/art/ui/hud/hero_hp_exp_bar.png` (`396×130`, bản chỉ thanh HP/EXP).
   - Tọa độ chuẩn trong khung `626×248`: rãnh **HP trên** `x=0.478..0.903, y=0.298..0.395`; rãnh **EXP dưới** `x=0.478..0.882, y=0.423..0.520`.
4. **Cập nhật bộ nút UI & tài nguyên sang phong cách Chibi Wuxia nét hơn:**
   - `assets/art/ui/buttons/`: `btn_attack.png`, `btn_redraw.png`, `btn_help.png`, `btn_settings.png`, `btn_chest.png`, `btn_play.png`, `btn_pause.png`, `btn_star.png`, `btn_plus.png`, `btn_minus.png`, `btn_confirm.png`, `btn_cancel.png`, **`btn_thang_tien_green.png`** (màu xanh lá nổi bật đồng bộ viền Chibi).
   - `assets/art/ui/resources/`: `res_gold.png`, `res_than_vat.png`, `res_linh_hon.png`.
   - `assets/art/ui/items/`: `item_dan_hoi_mau.png`.

## 2. Chỉnh sửa tạm trên `scripts/ui/main.gd` (để Ngài xem trực tiếp trên game)
- Nạp thêm `"hero_chibi"` và `"hud_hero_bar"` trong `_load_ui_textures()`.
- Dời thanh HP người chơi từ trên đầu nhân vật lên **góc trái trên, nằm TRÊN ống EXP** bên trong `hud_root` (`14, 6, 380×150`), dời `_resource_box` sang `(174, 108)`, `_consumable_box` xuống `(24, 162)`, cột Cổ Vật xuống `y=244/280`.
- Thay placeholder text `"🐱 Mèo kiếm sĩ"` bằng `TextureRect` hiển thị `hero_chibi_swordsman.png` bên trong `_cat_label` (`340, 324, 250×242`, giữ nguyên shake/lunge).
- Tăng kích thước icon nút hành động: `btn_redraw` lên **`68×68`**, `btn_attack` lên **`72×72`**.

## 3. Các mục CODE còn lại — Bàn giao cho Agent 5.1 (chưa sửa)
1. **Tooltip Hợp Chiêu:** tăng chiều cao icon combo trong Unified Tooltip cao hơn một chút xíu so với tổng chiều cao 2 dòng tiêu đề bên cạnh (~`56×56`–`62×62` px).
2. **Thẻ bài mặc định bậc 1 & nâng cấp `+5` góc phải:** đặt `PREVIEW_RANDOM_STAR_TIERS := false` (mọi lá mặc định bậc 1 khung trắng); lá nâng cấp mới lên bậc 2 (khung xanh lá); phần thưởng chọn bài mới sau trận là thẻ đã nâng cấp (`star_tier = 2`, `bonus_points += 5`); góc trái trên giữ nguyên số Thức gốc (`1..5`), góc phải trên hiện `+5` (không gộp thành `6`).
3. **Căn lề số + icon góc trái trên lá bài:** dời lên trên `10px` và sang trái `10px` (`corner_x -= 10`, `corner_y -= 10`).

## Kiểm chứng
- `godot --headless --path . --import`: **EXIT 0**, 0 lỗi.
- `godot --headless --path . -s res://tests/run_tests.gd`: **PASS** (exit 0).
- Smoke cảnh chính 30 frame (`--quit-after 30`): **EXIT 0**, 0 lỗi runtime.
