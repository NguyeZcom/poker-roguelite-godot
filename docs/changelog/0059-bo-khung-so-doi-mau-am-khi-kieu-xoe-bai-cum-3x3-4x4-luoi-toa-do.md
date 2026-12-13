## 59. Bỏ khung bọc số lá bài, đổi màu Ám Khí, thêm kiểu Xòe bài trong ⚙, tỉ lệ cụm 3×3 vs 4×4 & lưới caro tọa độ (2026-12-13)

- **Yêu cầu của Ngài (8 mục kèm ảnh 5 lá bài):**
  1–4. Bỏ khung bọc số góc trái trên, phóng to số & icon vũ khí và dịch xuống + sang phải lọt hẳn vào lòng thẻ bài (không dính viền khung).
  5. Đổi màu Ám Khí sang màu khác hẳn Kiếm để phân biệt tức thì.
  6. Thêm kiểu xòe bài hình quạt (lá to hơn nữa) kèm tùy chọn bật/tắt trong Cài đặt (`⚙`).
  7. Thu gọn cụm phải dưới theo tỉ lệ: cụm trái (Đổi bài) = `3×3`, cụm phải (Đánh/Bỏ/Thủ/Ra Chiêu) = `4×4`.
  8. Tạo ảnh nền chia ô caro đánh tọa độ để Ngài tính bố cục giao diện dễ dàng.
- **Đã làm (nhánh `feat/kiem-quyen-am-khi-act1`):**
  - `scripts/core/deck.gd`: đổi màu **Ám Khí** sang **đen mực than chì** `Color(0.14, 0.14, 0.16)` (tách biệt 100% với Kiếm lam thép `Color(0.14, 0.36, 0.62)` và Quyền nâu đất `Color(0.60, 0.25, 0.14)`).
  - `scripts/ui/grid_overlay.gd` (`PRGridBackground`): nền lưới ô caro 1920×1080 chia 16×9 ô lớn (`120×120 px`, cột `A..P`, hàng `1..9`) và đường phụ `60 px`, kèm nút bật/tắt trong Cài đặt `⚙` (mặc định bật).
  - `scripts/ui/main.gd`:
    - Bỏ hoàn toàn `khung-goc-trai-tren.png` trên lá bài; phóng to số (`44px`/`50px`) và icon vũ khí (`34px`/`40px`), đặt dịch vào trong (`x=24..28, y=34..38`) không đụng viền khung 1–5 sao.
    - Thêm tùy chọn `Kiểu xòe bài hình quạt (lá to hơn)` trong Cài đặt `⚙`: chế độ xòe dùng lá `230×352`, cong parabol đối xứng (`d*d*9.0`) & góc nghiêng đều (`d*5°`).
    - Cụm trái dưới đúng tỉ lệ `3×3` (`162×162` tại `24, 894`), cụm phải dưới đúng tỉ lệ `4×4` (`216×216` tại `1680, 840`), cùng đáy `y=1056`.
- **Đã kiểm chứng (Godot 4.8 headless):** `--import` PASS (0 lỗi), `tests/run_tests.gd` **61/61 PASS**, smoke cảnh chính `--quit-after 30` PASS (0 lỗi runtime).
- **Chưa kiểm chứng:** Chưa nhìn trực tiếp bằng mắt trên cửa sổ Windows (chờ Ngài mở shortcut test). Commit cục bộ, chưa push GitHub.
