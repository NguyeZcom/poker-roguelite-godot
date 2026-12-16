# 0081 — [5.2 Art/UI] Đánh số đặt tên trọn bộ `F - 01`, lắp khung HUD đồng–trúc có vòng Level & 4 icon Hợp Chiêu đồng size (2026-12-17)

- **Người thực hiện:** Agent 5.2 (Art & Animation, Audio, Music, SFX, VFX)
- **Nguồn tách gốc:** `NguyeZ - IMG/Frame/F - 01/` (giữ nguyên toàn bộ file gốc, xuất bản sao đánh số rõ mục đích sang `NguyeZ - IMG/Frame/F - 01_DaDatTen/`).

## 1. Hạng mục hoàn thiện

1. **Sao chép, đánh số `01` → `24` & đặt tên quản lý tại `NguyeZ - IMG/Frame/F - 01_DaDatTen/`:**
   - `01_hud_khung_avatar_hp_exp_level.png` ← `002 (1).png` (khung HUD góc trái trên).
   - `02_group_kich_tho.png` ← `003 (2).png`, `03_group_lien_kich.png` ← `003 (3).png`, `04_group_bach_hoa.png` ← `003 (4).png`, `05_group_linh_khi.png` ← `003 (1).png`.
   - `06_suit_kiem_draft.png`, `07_suit_quyen_draft.png`, `08_suit_am_khi_draft.png` ← `002 (2..4).png` (bản nháp chưa chốt, chưa ghi đè lên `assets/art/ui/suits/`).
   - `09..24` ← `001 (2..17).png` (8 nút UI, 3 icon tài nguyên, 5 icon Đan Dược).

2. **Chuẩn hóa kích thước đồng nhất & nạp vào game (`assets/art/ui/`):**
   - **4 icon Hợp Chiêu (`assets/art/ui/groups/group_*.png`):** Cắt sát alpha bbox rồi chuẩn hóa cùng khung vuông `256×256` RGBA, căn chính tâm, tỉ lệ lấp đầy đồng nhất `88%` (`225px` cạnh dài nhất) để 4 biểu tượng cân đối tuyệt đối khi đặt cạnh nhau.
   - **16 icon nút/tài nguyên/đan dược (`assets/art/ui/{buttons,resources,items}/`):** Chuẩn hóa đồng nhất `128×128` RGBA căn chính tâm (`86%`).
   - **Khung HUD (`assets/art/ui/hud/hero_hud_avatar_bar_empty.png`):** Cắt sạch phần lề alpha thừa phía trên (`1616×471`), lắp vào `scripts/ui/main.gd` tại `(12, 8)` kích thước `420×122`:
     - Vòng tròn trái: nền tối tròn + Avatar Kiếm sĩ Chibi.
     - 2 rãnh giữa: thanh HP (trên) và thanh EXP (dưới) đặt lọt lòng dưới viền đồng–trúc.
     - Vòng tròn phải: thêm `_mastery_level_badge` hiển thị trực tiếp **Level Tinh Thông Võ Học** (`0..10`) kèm tooltip.
     - Dời cụm Giáp & nút Thăng tiến sang `x = 442` và dòng Tài nguyên xuống `y = 128` để không đè khung HUD.

## 2. Kết quả kiểm chứng (Godot 4.8 Headless)
- `--import`: **EXIT 0** (0 lỗi).
- `tests/run_tests.gd`: **103 passed, 0 failed** (EXIT 0).
- Smoke cảnh chính 30 frame: **EXIT 0** (0 lỗi).
## 3. Cập nhật chốt 3 icon Vũ khí kiểu bài tây (`Kiem.png`, `Quyen.png`, `Am Khi.png`)
- Đã cắt sát alpha bbox (xử lý phần lệch dưới của `Am Khi.png`), đổ đặc màu mực trùng số lá bài giữ nguyên 100% kích thước gốc (`312×621`, `345×445`, `391×392`), lưu bản quản lý `06..08` trong `F - 01_DaDatTen/` và lắp trực tiếp vào `assets/art/ui/suits/suit_{kiem,quyen,am_khi}.png`.
- Căn pip giữa đúng tâm `(0.50, 0.50)`, đổi lá `3` xếp chéo như `5`, dời số/icon góc phải `+5px`, thu nhỏ icon góc & pip giữa `-15%`.

## 4. Tinh chỉnh bố cục HUD, Máu quái trên cùng, Bản đồ, Intent & Icon combo
- Bỏ dải nền đen cắt ngang dưới các lá bài trong `bamboo_backdrop.gd` (chuyển thành gradient đất rừng mượt liền mạch).
- Xuất `assets/art/ui/hud/hero_avatar_logo.png` (`256×256` cắt tròn, lật gương trục dọc từ `NguyeZ - IMG/ChatGPT c.png` để ánh mắt nhìn sang phải) lắp vào vòng tròn Avatar HUD; tạm ẩn tên nhân vật người chơi trên đầu Mèo.
- Dời thanh máu quái lên đỉnh giữa (`680×36`), chia 4 đoạn bằng 3 vạch mờ mỗi `25%`, ghi tên quái trực tiếp trong ống máu (`Tên · HP / MaxHP`).
- Rút gọn nút Bản đồ thành `🗺 Ải 1`; rút gọn đòn sắp tới trên đầu quái thành `⚔ 64` (rê chuột/bấm hiện tooltip chi tiết đầy đủ).
- Phóng to `+50%` icon combo preview giữa màn hình (`52×52` → `78×78`).
- Đổi biểu tượng đại diện hệ Kiếm trong tooltip/bộ bài sang **kiếm đơn `🗡`** (`deck.gd`, `combo_data.gd`, `relics.gd`), giữ nguyên **kiếm đôi `⚔`** cho Tấn công / Công / Sát thương.
- Kiểm chứng Godot 4.8: `--import` EXIT 0, `tests/run_tests.gd` **103 passed / 0 failed**, smoke 30 frame EXIT 0.
