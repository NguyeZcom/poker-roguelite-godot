# 0080 — [5.2 Art/VFX] Port 1:1 chuẩn HTML toàn bộ 15 chiêu VFX, Compositor màn hình, Hero/Boss animation & Rừng Trúc lò xo (2026-12-15)

- **Người thực hiện:** Agent 5.2 (Art & Animation, Audio, Music, SFX, VFX)
- **Nguồn tham chiếu 1:1:** `NguyeZ - IMG/Effect - VFX/m_o_ki_m_s_r_ng_tr_c_chibi_vfx_workbench.html` (`updateActiveSkill` dòng 2030–2451, `renderComposite` dòng 2562–2949, `drawChibiCatHero` & `drawChibiBoss`).
- **Tài liệu kỹ thuật kèm theo:** `NguyeZ - IMG/Effect - VFX/SPEC_CHUAN_VFX_CHO_GODOT.md` (đặc tả JSON `vfx_timeline_v1` cho Agent tạo animation HTML mới).

## 1. Hạng mục hoàn thiện (6 bước tuần tự — KHÔNG cắt gọt chi tiết)

1. **Screen-Space Compositor thật + Vỡ kính Polygon + Rừng Trúc lò xo (Step 1):**
   - `shaders/wuxia_compositor.gdshader`: 4 chế độ méo màn hình thật (`Passthrough`, `SplitScreen` tách đôi & trượt 2 nửa khung hình, `BlackHoleWarp` 11 vòng xoáy hút không gian, `SpiralRip` 9 lớp xoáy cắt + RGB Chromatic Aberration + Impact Frame trắng-đen + Letterbox điện ảnh).
   - `scripts/fx/polygon_shatter_layer.gd` (`PRPolygonShatterLayer`): chụp texture viewport thật, cắt thành 26–38 mảnh kính `Polygon2D` vỡ tung có `boost_shatter()` và 42 mảnh `flyingChunks` bay tán xạ.
   - `scripts/fx/bamboo_backdrop.gd` (`PRBambooBackdrop`): thêm vật lý lò xo `bend`/`bend_vel` và `push_bamboo_blast(origin_x, force, directional_right)` giúp cả 3 lớp trúc nghiêng bật mạnh theo đúng chấn động từng chiêu thức + Domain Shift 3 hệ.
   - `scripts/ui/grid_overlay.gd`: xóa hoàn toàn lưới sọc caro để Rừng Trúc hiển thị sạch 100%.

2. **Model Mèo Kiếm Sĩ Chibi & Boss Chibi có phản ứng 1:1 (Step 2):**
   - `scripts/fx/chibi_cat_hero.gd` (`PRChibiCatHero`): port đủ 4 tư thế (`idle/charge/leap/strike`), tàn ảnh `afterimages` (`spawn_afterimage()`), phóng kiếm tới `2.95×`, hiệu ứng tay xé rách không gian (`hand_tear` kèm 4–7 tia sét giật), tay tụ sấm sét (`hand_lightning` kèm 8 tia sét trời/đất), `set_palette()` và `reset_to_idle()`.
   - `scripts/fx/chibi_boss_view.gd` (`PRChibiBossView`): thêm giật lùi lò xo `_flinch_x/_flinch_y`, chớp trắng `_flash_timer` và `on_hit(hit_edge, scar_count, power)` in vết chém phát sáng lưu trên thân Boss `1.5s`.

3. **Port 1:1 toàn bộ 15 chiêu đa pha + Hitbox ngẫu nhiên + Bảng màu 5 sắc (Steps 3–5):**
   - `scripts/fx/wuxia_vfx_layer.gd` (`PRWuxiaVfxLayer`): viết lại hoàn toàn theo state-machine đa pha khớp từng mốc thời gian HTML cho đủ 15 chiêu:
     - **Kiếm (5):** `sword_basic_1`, `sword_basic_2`, `sword_triple_cleave`, `sword_canyon_burst` (SplitScreen), `sword_5hit_spiral` (SpiralRip + Domain Shift).
     - **Quyền (5):** `fist_basic_1`, `fist_basic_2`, `fist_blackhole` (BlackHoleWarp), `fist_glass_shatter` (PolygonShatter 26–38 mảnh), `fist_thunder_blast` (HandLightning + FlyingChunks + Domain Shift).
     - **Ám Khí (5):** `hidden_basic_1`, `hidden_basic_2`, `hidden_sky_puncture`, `hidden_fan_3layer`, `hidden_nested_orbits` (Quỹ đạo lồng nhau + Domain Shift).
   - Hitbox trúng Boss ngẫu nhiên mỗi nhát (`_rand_boss_pt`), nhịp `speed_multiplier := 1.25` mượt mà, biến hóa bảng màu đủ 5 sắc (`_palette_for`).

4. **Đồng bộ Combat `Fx` & `main.gd` (Step 6):**
   - `scripts/fx/fx_spawner.gd`: thêm `register_wuxia_actors(hero, boss, backdrop)`, `set_vfx_speed(mult)`, `play_wuxia_skill(...)` và `play_wuxia_skill_and_wait(...)`.
   - `scripts/ui/main.gd`: đăng ký 3 actor (`_hero_view`, `_boss_view`, `_bamboo_bg`) và nối `await Fx.play_wuxia_skill_and_wait(...)` trong `_play_sequential_damage_tally` + sửa tie-breaker `_dominant_suit_for_line` chọn ngẫu nhiên khi hòa chất vũ khí để ra đủ 3 hệ Kiếm / Quyền / Ám Khí.

## 2. Kết quả kiểm chứng (Godot 4.8 Headless)

- `Godot_v4.8-stable_win64.exe --headless --path "." --import`: **EXIT 0** (0 lỗi).
- `Godot_v4.8-stable_win64.exe --headless --path "." -s res://tests/run_tests.gd`: **93 passed, 0 failed** (EXIT 0).
- Smoke cảnh chính 30 frame (`--quit-after 30`): **EXIT 0** (0 lỗi script/shader).
- Stress test runtime 15/15 chiêu VFX (`start_skill` + bước `_process` trọn vòng đời Hero/Boss/Rừng Trúc): **15 / 15 finished cleanly** (EXIT 0, 0 lỗi).
- **Còn lại cần Người dùng kiểm chứng trực quan:** Mở `Play_Game.bat` trên Windows để duyệt tận mắt hiệu ứng hình ảnh, nhịp độ và độ mượt cả 15 chiêu trong trận đánh.

## 3. Tinh chỉnh theo phản hồi (tốc độ +20% & đồng bộ âm thanh va chạm)
- Tăng tốc toàn bộ 15 chiêu VFX nhanh hơn **+20%** (`speed_multiplier`: `1.25` → `1.50` trong `wuxia_vfx_layer.gd`, và đồng tốc `×1.20` cho mảnh kính vỡ / `flyingChunks` trong `polygon_shatter_layer.gd`).
- Đồng bộ SFX **đúng từng frame va chạm Boss** ngay trong `_hit_boss()` (`wuxia_vfx_layer.gd`) theo đúng 3 hệ Kiếm / Quyền / Ám Khí + tiếng `crit`/`loi` cho đòn kết liễu, bỏ hoàn toàn tiếng `slash` phát sớm và `hit` phát trễ trong `main.gd`.
- Nối callback `on_impact` qua signal `boss_hit` trong `fx_spawner.gd` & `main.gd` để số sát thương, chớp quái và tụt thanh máu/giáp bật ra đúng khoảnh khắc đòn cuối chạm Boss.
- Kẹp biên độ sóng khăn choàng trong `chibi_cat_hero.gd` để loại bỏ hoàn toàn cảnh báo triangulation polygon khi vung mạnh.
