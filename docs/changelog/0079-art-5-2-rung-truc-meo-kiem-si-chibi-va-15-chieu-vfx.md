# 79. [5.2 Art/VFX] Tích hợp cảnh nền Rừng Trúc, Model Mèo Kiếm Sĩ Chibi Nón Lá & Toàn bộ 15 chiêu VFX theo Hợp Chiêu (2026-12-15)

> **Phạm vi tác giả:** Agent **5.2 (Art & Animation / VFX)** — port trực tiếp từ `NguyeZ - IMG/Effect - VFX/m_o_ki_m_s_r_ng_tr_c_chibi_vfx_workbench.html` vào Godot 4.8.

## Nội dung đã thực hiện
1. **Xóa sạch nền sọc caro & Cảnh nền Rừng Trúc 3 lớp parallax (`scripts/fx/bamboo_backdrop.gd`, `scripts/ui/grid_overlay.gd`):**
   - Tắt hoàn toàn nền sọc caro trong `grid_overlay.gd` để cảnh nền Rừng Trúc hiển thị sạch sẽ 100%.
   - Bầu trời rừng trúc chuyển sắc, vầng trăng ngọc, dãy núi thủy mặc, 3 lớp thân trúc đung đưa theo gió (có đốt + lá), đèn lồng linh khí lơ lửng, lá trúc bay, mặt đất chiến trường + **Đổi Thiên Địa (Domain Shift)** cho Tuyệt Kỹ bậc 3 (`sword_domain`, `fist_domain`, `hidden_domain`).
2. **Model Mèo Kiếm Sĩ Chibi Nón Lá (`scripts/fx/chibi_cat_hero.gd`) & Model Quái / Boss Chibi (`scripts/fx/chibi_boss_view.gd`):**
   - Port 1:1 từ `drawChibiCatHero` và `drawChibiBoss` trong HTML Workbench: Boss có áo choàng đen phấp phới, giáp tối viền linh khí, lõi năng lượng đỏ, sừng quỷ, mắt đỏ rực và **vết chém phát sáng lưu lại trên thân khi trúng đòn** (`on_hit` / persistent glowing scars).
3. **Nâng cấp toàn bộ 15 chiêu VFX chuẩn HTML Workbench (`scripts/fx/wuxia_vfx_layer.gd` + `shaders/spatial_split.gdshader`):**
   - Dùng **`CanvasItemMaterial.BLEND_MODE_ADD` (Additive Glow)** giúp toàn bộ vệt chém, tia sét, phi tiêu, sóng xung kích và tia lửa phát sáng rực rỡ chuẩn anime như HTML.
   - Đủ hình học gốc HTML: vệt chém lưỡi liềm thuôn dày (tapered crescent), 22–170 tia lửa kéo vệt vận tốc cao, sóng xung kích mở rộng, 18 nhánh đứt gãy + đại nổ, Hố Đen hút 72 mảnh vỡ → nén nổ, 28–38 mảnh kính vỡ đa giác, Tường Lôi Quyền + sét trời, 64 phi đao mưa trời, 3 lớp cánh quạt phi tiêu `1→4→8`, và 3 đợt xoắn lồng `1→3→5`.
   - Sửa lỗi `_dominant_suit_for_line()` luôn ưu tiên hòa về `0` (Kiếm): khi hòa số lá giữa các hệ (vd `1 Kiếm + 1 Quyền`), chọn ngẫu nhiên đều giữa các hệ hòa để **Quyền** và **Ám Khí** xuất chiêu đầy đủ.
   - **Ngẫu nhiên vị trí hitbox trên thân quái** (`randf_range(-95..95, -88..52)`) cho từng combo & từng đòn phụ (không dồn 1 điểm); **kéo dài thời lượng VFX ×1.45** (`0.85s → 2.25s`) + nhịp nghỉ mượt giữa các đòn; **đủ 5 bảng màu biến hóa chromatic** (`platinum / crimson / thunder / abyss / lotus`) đồng bộ cả VFX, shader tách màn, khăn choàng/vũ khí Mèo và vết chém trên Boss.

## Kiểm chứng
- `godot --headless --path . --import`: **EXIT 0**.
- `godot --headless --path . -s res://tests/run_tests.gd`: **93 passed, 0 failed** (exit 0).
- Smoke cảnh chính 30 frame (`--quit-after 30`): **EXIT 0**, 0 lỗi parse/runtime.
