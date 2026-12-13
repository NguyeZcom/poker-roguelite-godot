## 57. Thu gọn cụm nút trái dưới 30% & Bố cục cụm nút phải 2 hàng (2:1 / 3) tích hợp nút Thủ (2026-12-13)

- **Yêu cầu của Ngài:**
  1. Khu trái dưới: giảm chiều ngang cả 3 nút ở cụm chồng bài / đổi bài khoảng 30% tổng thể.
  2. Khu phải dưới: dựng layout 2 hàng — hàng 1 chia 2 cột tỉ lệ `2 : 1` (`Đánh tất cả` chiếm 2, `Bỏ chọn` chiếm 1); hàng 2 chiếm full 3 cột là nút `Ra Chiêu`, và khi chưa chọn lá bài nào thì chuyển thành nút **`Thủ`** (biến toàn bộ tay bài thành Giáp 1 lượt).
- **Đã làm (nhánh `feat/kiem-quyen-am-khi-act1`):**
  - `scripts/ui/main.gd`:
    - Cụm trái dưới thu ngang ~30% (từ `356px` xuống `250px`): cột 1 (`Bài rút` + `Bài bỏ` `86×68`), cột 2 (`Đổi bài` `152×144`).
    - Cụm phải dưới (`1558, 892`, rộng `338px`): `VBoxContainer` 2 hàng — hàng 1 chia tỉ lệ `2 : 1` (`Đánh tất cả` `220×52` | `Bỏ chọn` `110×52`), hàng 2 full `338×92`.
    - Khi `selected.is_empty()`: hàng 2 hiển thị **`🛡 Thủ · +X Giáp`**; bấm vào sẽ chạy `state.play_cards([])` (0 sát thương, nhận toàn bộ Giáp từ cả tay bài, phát VFX/SFX khiên, quái đánh trả và sang lượt mới).
  - `tests/run_tests.gd`: thêm test xác minh `play_cards([])` (Thủ) gây 0 sát thương và nhận đúng Giáp toàn tay bài.
- **Đã kiểm chứng (Godot 4.8 headless):** `--import` PASS (0 lỗi), `tests/run_tests.gd` **61/61 PASS**, smoke cảnh chính `--quit-after 30` PASS (0 lỗi runtime).
- **Chưa kiểm chứng:** Chưa nhìn trực tiếp bằng mắt trên cửa sổ Windows (chờ Ngài mở shortcut test). Commit cục bộ, chưa push GitHub.
