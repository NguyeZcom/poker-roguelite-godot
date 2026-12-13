## 54. Nâng cấp UI 7 mục: cụm nút 2 cột trái/phải, Đá Cổ Ngữ vết chém, tắt nhạc mặc định, asset thẻ bài 5.2, toggle Hợp Chiêu & đổi bài chọn lọc (2026-12-13)

- **Yêu cầu của Ngài (7 mục kèm ảnh chụp màn hình):**
  1. `Đánh tất cả`, `Ra Chiêu!`, `Bỏ chọn` nằm chung cụm 2 cột canh giữa bên phải; `Ra Chiêu!` to nhất, cao tối thiểu ×2 hai nút kia.
  2. Cụm bên trái gồm 3 nút xếp 2 cột 2 hàng: cột 1 hàng 1 (trái trên) = Bài rút, cột 1 hàng 2 (trái dưới) = Bài bỏ; cột 2 chiếm 2 hàng = `Đổi bài`, chiều ngang gấp 1,5–2 lần cột 1.
  3. Đá Cổ Ngữ to hơn, là biểu trưng chúc phúc/nguyền: buff = 1 vết chém xanh lá, debuff/nguyền = 1 vết chém đỏ.
  4. Mặc định tắt nhạc nền cho tới khi Ngài tự làm nhạc.
  5. Thẻ bài khi chọn không sai lệch/phình kích thước; lắp luôn bộ asset thẻ bài mới từ 5.2 (`2afe873c-14ba-411b-b2bb-ffb7ab350c06`).
  6. Có nút toggle bật/tắt hiển thị Bảng Hợp Chiêu; rê chuột vào từng combo trong Bảng Hợp Chiêu phải hiện tooltip mô tả rõ ràng.
  7. Khi Đổi bài, chỉ chạy hiệu ứng thay đổi ở đúng các lá bài được đổi; lá không đổi đứng yên hoàn toàn.
- **Đã làm (nhánh `feat/kiem-quyen-am-khi-act1`):**
  - Copy 8 file PNG thẻ bài sạch từ `NguyeZ - IMG/Card/` vào `assets/art/cards/` (`nen-la-bai.png`, `khung-1..5-sao-*.png`, `khung-goc-trai-tren.png`, `khung-the-ten.png`).
  - Tạo `scripts/ui/rune_stone_view.gd` (`PRRuneStoneView`) vẽ khối Đá Cổ Ngữ `168×168` với vết kiếm chém xanh lá phát sáng cho từng buff/chúc phúc và vết chém đỏ chéo ngược cho từng lời nguyền.
  - Cập nhật `scripts/audio/audio_manager.gd`: đặt `_music_slider = 0.0` và tắt mặc định bus `Music` + `Ambience` khi khởi động (slider Cài đặt cũng để `0.0`).
  - Cập nhật `scripts/core/game_state.gd`: lưu `last_redrawn_indices` để UI biết chính xác lá nào vừa đổi.
  - Cập nhật `scripts/ui/main.gd`:
    - Cụm nút phải dưới (`1476, 896`): cột 1 (`Đánh tất cả` + `Bỏ chọn` `158×68`), cột 2 (`Ra Chiêu!` `246×146`, cao > ×2).
    - Cụm nút trái dưới (`24, 896`): cột 1 (`Bài rút` trên + `Bài bỏ` dưới `124×68`), cột 2 (`Đổi bài` `216×146`, ngang ≈ 1,74× cột 1).
    - Thẻ bài `170×260` (đúng tỉ lệ `472×722` của asset 5.2), giữ nguyên `scale = 1.0` khi chọn (chỉ nhấc thẳng lên `-24px` + sáng viền nhẹ, tắt hiệu ứng phóng to khi hover/select).
    - Thêm nút toggle `📜 Hợp Chiêu` góc phải trên bật/tắt `_combo_panel` và `_combo_tooltip_panel` có viền rõ nét hiện bên trái bảng khi rê chuột vào từng dòng Hợp Chiêu.
    - `_on_redraw_pressed()` chỉ chạy `PRCardJuice.flip(...)` lên đúng các lá trong `state.last_redrawn_indices`.
- **Đã kiểm chứng (Godot 4.8 headless):** `--import` PASS (0 lỗi script/asset), `tests/run_tests.gd` **57/57 PASS**, smoke cảnh chính `--quit-after 30` PASS (0 lỗi runtime).
- **Chưa kiểm chứng:** Chưa nhìn trực tiếp bằng mắt trên cửa sổ Windows (chờ Ngài mở shortcut test kiểm trực tiếp). Commit cục bộ, chưa push GitHub.
