# 65. Chỉnh tọa độ Đá Cổ Ngữ (A60 / 6 660), cụm Ra Chiêu/Thủ (7 780..1020) & 3 nút góc phải trên N1560–P1860 (2026-12-13)

## Yêu cầu & Thay đổi (`scripts/ui/main.gd`)
1. **Đá Cổ Ngữ:** Dời sang mép trái **`A 60`** (`x = 60`), mép trên **`6 660`** (`y = 660`), giữ nguyên kích thước `168×168` thẳng cột phía trên cụm Đổi bài.
2. **Góc phải dưới — Cụm Ra Chiêu / Thủ (`O1680–P1860`):**
   - Dời mép trên cụm (hàng `Chọn hết | Bỏ`) lên đúng **`7 780`** (`y = 780..1020`, `h = 240`).
   - Mở rộng chiều cao nút **Ra Chiêu / Thủ** lên **`178px`** (`180×178`) bù trọn khoảng trống phía dưới.
3. **Góc trên bên phải — Cụm 3 nút `📜 Hợp Chiêu | ? | ⚙`:**
   - Dàn chiều ngang chính xác từ **`N 1560`** đến mép phải chạm **`P 1860`** (tổng **`300px`**, khớp khít chiều rộng Bảng Hợp Chiêu ở dưới): `Hợp Chiêu` (`188px`) + `6px` + `?` (`50px`) + `6px` + `⚙` (`50px`) = `300px`.
4. **Quái (Enemy):**
   - Cạnh trái dời sang **`J 1080`** đến cạnh phải **`M 1440`** (`w = 360px` khớp khít thanh HP quái); nhãn Giáp ở `1448`; vùng hình quái căn giữa trục `1080..1440` với `clip_contents = false` để quái to / Boss có thể tràn viền tự nhiên ra 2 bên trái/phải.

## Kiểm chứng
- Godot 4.8 headless `--import`: **EXIT 0**.
- `tests/run_tests.gd`: **61/61 PASS**.
- Smoke cảnh chính 30 frame (`--quit-after 30`): **EXIT 0**, 0 lỗi runtime.
- Kiểm tra thị giác trực tiếp trên Windows: chờ người dùng mở shortcut xem trực tiếp.
