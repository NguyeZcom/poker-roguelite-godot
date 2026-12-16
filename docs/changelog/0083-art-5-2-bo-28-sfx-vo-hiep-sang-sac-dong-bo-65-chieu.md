# 0083 — [5.2 Audio] Bộ 28+ SFX Võ Hiệp Sáng Sắc Tươi Tắn & Đồng bộ tự động toàn bộ 65 chiêu (`VfxTimelinePlayer`) (2026-12-17)

- **Người thực hiện:** Agent 5.2 (Art & Animation, Audio, Music, SFX, VFX)
- **Định hướng chất âm:** Tươi tắn, sáng sắc, trong trẻo — tinh tinh đồng xu, leng keng sắt thép va chạm, xoẹt cắt gió cao tần gọn sắc, chuông ngũ cung đàn tranh, kính pha lê vỡ lanh canh; loại bỏ hoàn toàn tiếng *bụp / bộp / cụp* trầm đục.

## 1. Hạng mục hoàn thiện
1. **Bộ tổng hợp 28+ SFX sáng sắc (`scripts/audio/wuxia_sfx_synth.gd`):**
   - Tách riêng 8 bộ tổng hợp thuần GDScript WAV (`_crisp_slash` high-pass lọc sạch ù trầm, `_steel_clang` FM kim loại phi điều hòa leng keng, `_coin_ting` 2 nốt tinh-tinh, `_pentatonic_arpeggio` ngũ cung đàn tranh/chuông gió, `_crystal_shatter` kính pha lê vỡ lanh canh, `_electric_crackle` sét nổ giòn tanh tách, `_bright_whoosh` gió lướt sáng thoáng, `_bright_bell` chuông đồng sáng ngân).
   - Nâng cấp toàn bộ SFX cũ (`ui_hover`, `ui_click`, `card_select`, `card_flip`, `coin`, `slash`, `hit`, `crit`, `shield`, `heal`, `tam_hop`, `reward`) và bổ sung đủ **28 mã SFX** theo 7 nhóm (`charge_qi`, `charge_thunder`, `dash_whoosh`, `afterimage_pop`, `sword_slash`, `ink_brush`, `space_rift`, `greatsword_slam`, `grid_cut`, `fist_boom`, `thunder_clap`, `sky_pillar_beam`, `temple_bell`, `palm_thud`, `twin_clap`, `kunai_throw`, `zigzag_snap`, `orbit_lock`, `fan_saw_spin`, `chain_rattle`, `rune_gong`, `talisman_flutter`, `talisman_twist`, `dragon_roar`, `earth_shatter`, `shield_hum`, `shield_crack`, `heal_chime`, `domain_shift`, `hitstop_bass`, `glass_shatter`, `time_stop`, `taiko_drum`, `boss_hit`).
2. **Hỗ trợ tăng cao độ theo chuỗi (`scripts/audio/audio_manager.gd`):**
   - Nạp toàn bộ thư viện `PRWuxiaSfxSynth.build_all()` vào `_streams` và mở rộng `play_sfx(..., pitch_override)` với jitter nhẹ `±5%` chống cảm giác máy khâu.
3. **Đồng bộ tự động vào 65 chiêu (`scripts/fx/vfx_timeline_player.gd`):**
   - Ánh xạ từng `event.type` trong `vfx_skills_v1.json` sang đúng `sfx_id` tại thời điểm `t` kèm cooldown chống rè và tăng cao độ mượt (`+5.5%` mỗi đòn trong chuỗi liên kích).

## 2. Kết quả kiểm chứng (Godot 4.8 Headless)
- `--import`: **EXIT 0** (0 lỗi).
- `tests/run_tests.gd`: **103 passed, 0 failed** (`EXIT 0`).
- Smoke cảnh chính 30 frame: **EXIT 0** (0 lỗi).
- Stress test **65/65 chiêu + 6/6 Lãnh Địa + 28 SFX**: **65/65 PASS**, **6/6 PASS** (`EXIT 0`, 0 lỗi).
- **Cần Người dùng nghe kiểm tra trực tiếp:** Mở `Play_Game.bat` và bật âm lượng SFX trong `⚙` để nghe thử chất âm tươi sắc trong trận đánh.
