# 0082 — [5.2 Art/VFX] Port 1:1 Data-Driven toàn bộ 65 chiêu VFX (`Animation - v2.html` v1.4), 6 Lãnh Địa, Bloom HDR & Compositor 7 chế độ (2026-12-17)

- **Người thực hiện:** Agent 5.2 (Art & Animation, Audio, Music, SFX, VFX)
- **Nguồn chuẩn 1:1:** `NguyeZ - IMG/Effect - VFX/Animation - v2.html` (v1.4 · 8.468 dòng · 65 chiêu · 6 Lãnh Địa · 9 Bảng Màu · 60 loại VFX Event).
- **Ranh giới tuân thủ:** Không đụng `scripts/core/*`, `scripts/data/*`, `docs/CHANGELOG.md`, `docs/ideas.md`; chỉ thêm 3 hook VFX phụ trợ/quái không xâm lấn trong `scripts/ui/main.gd`.

## 1. Kiến trúc Data-Driven (`vfx_timeline_v1`) & Module hóa sạch sẽ

1. **Dữ liệu 65 chiêu chuẩn JSON:**
   - `data/vfx_skills_v1.json`: trích xuất 100% không mất dữ liệu từ `Animation - v2.html` gồm **9 bảng màu** (`jade`, `thunder`, `crimson`, `lotus`, `abyss`, `platinum`, `frost`, `ink`, `gold`), **7 Lãnh Địa** (`normal` + 6 domain) và trọn bộ **65 chiêu** (`19 Kiếm + 18 Quyền + 17 Ám Khí + 8 Phụ Trợ + 3 Quái/Boss`). Sau này chỉ cần thay file JSON mới xuất từ HTML là game tự cập nhật.
2. **6 Lãnh Địa & Rừng Trúc 2.0 (`scripts/fx/bamboo_backdrop.gd`):**
   - Nâng cấp đủ 7 bảng màu (`normal`, `sword_domain`, `fist_domain`, `hidden_domain`, `blade_domain`, `spell_domain`, `boss_domain`).
   - Port đủ kiến trúc nền (`_draw_pagoda_silhouette`, `_draw_sword_domain_blades`, Nhật Thực Huyết Nguyệt, Trận Pháp Thái Cực xoay trên bầu trời), vết nứt mặt đất (`add_ground_decal`), bụi đất (`spawn_ground_dust`) và chém đôi lá trúc (`slice_leaves_near`).
3. **AAA Screen-Space Compositor 7 chế độ & Bloom HDR:**
   - `shaders/wuxia_compositor.gdshader`: hỗ trợ đủ 7 chế độ (`Passthrough`, `SplitScreen`, `BlackHoleWarp`, `SpiralRip`, `LocalTwist`, `MultiDirRip`, `TimeFreeze`), **Impact Frame 3 pha** (Trắng-Đen → Đảo màu `difference` → Whiteout), **Manga Speedlines**, True RGB Chromatic, Letterbox — kèm mặt nạ `arena_clip_y = 0.67` bảo vệ tuyệt đối vùng lá bài & nút bấm bên dưới không bị méo hay che khuất.
   - `shaders/vfx_bloom.gdshader` + `scripts/fx/wuxia_vfx_layer.gd`: tách lớp vẽ VFX vào `SubViewport` riêng hòa trộn Bloom HDR 12-tap mà không làm nhòe chữ/lá bài.
4. **Module hóa 60 VFX Event Handlers:**
   - `scripts/fx/vfx_palette_util.gd`: 9 preset + `shift_hue` Chromatic động + 8 anchor (`hero`, `hero_sky`, `boss`, `boss_center`, `boss_sky`, `center`, `top_center`, `combo_table`) + random hitbox anti-cluster quanh Boss.
   - `scripts/fx/vfx_geometry_renderer.gd`: 20+ hiệu ứng hình học (`crescent`, `rift`, `ring`, `shockwave_ripple`, `sparks`, `wind_cone`, `lightning_bolt`, `lightning_gather`, `crackle_chain`, `projectile_volley`, `zigzag_volley`, `swarm_spiral_barrage`, `sky_rain`, `fan_3layer`, `nested_orbits`, `sky_pillar`, `sky_pillar_barrage`, `ground_fissure`, `ground_impale`, `claw_slash`).
   - `scripts/fx/vfx_advanced_renderer.gd`: 24+ hiệu ứng cao cấp (`buddha_palm`, `giant_sky_sword`, `caro_grid_slash`, `giant_overhead_cleave`, `bagua_array`, `pentagram_array`, `dragon_surge`, `dragon_scatter`, `phantom_shuriken_blitz`, `twin_palm_clap`, `horizontal_palm_barrage`, `talisman_seal`, `talisman_twist`, `tethered_fan_slashes`, `thunder_wall`, `spectral_chains`, `chain_seal`, `bamboo_vortex`, `ink_brush_slash`, `ink_slash`, `kanji_impact`, `shield_dome`, `heal_orbs`, `lotus_bloom`).
   - `scripts/fx/vfx_timeline_player.gd`: đọc `vfx_skills_v1.json`, bắn đúng mốc thời gian `t`, đồng bộ âm thanh va chạm, nối 19 Hợp Chiêu × 3 Hệ vào kho 45+ chiêu võ theo 5 bậc sức mạnh.
5. **Nối Phụ Trợ & Quái/Boss (`scripts/fx/fx_spawner.gd`, `scripts/ui/main.gd`):**
   - Giữ nguyên API `Fx.play_wuxia_skill_and_wait(...)`, thêm `Fx.play_wuxia_skill_by_id(...)` nối cho **Thủ** (`defend_shield_cast`), **Hồi máu** (`heal_lotus_bloom`) và **Quái/Boss tấn công** (`enemy_claw_strike` / `boss_heavy_slam`).

## 2. Kết quả nghiệm thu bắt buộc (Godot 4.8 Headless)
- `Godot_v4.8-stable_win64.exe --headless --path "." --import`: **EXIT 0** (0 lỗi).
- `tests/run_tests.gd`: **103 passed, 0 failed** (EXIT 0).
- Stress test headless toàn bộ **65/65 chiêu + 6/6 Lãnh Địa**: **`DOMAINS_RESULT: 6 / 6 PASS`**, **`VFX_65_SKILLS_RESULT: 65 / 65 PASS`** (EXIT 0, 0 lỗi parse/runtime/null).
- Smoke cảnh chính 30 frame (`--quit-after 30`): **EXIT 0** (0 lỗi runtime).
- **Cần Người dùng kiểm tra trực quan:** Mở `Play_Game.bat` trên Windows để duyệt tận mắt 65 chiêu VFX, Bloom HDR và 6 Lãnh Địa trong trận đấu.
