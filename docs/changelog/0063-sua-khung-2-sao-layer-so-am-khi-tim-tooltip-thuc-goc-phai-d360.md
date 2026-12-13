# 63. Sửa khung 2 sao, layer số lá bài, màu Ám Khí tím nhạt, tooltip Thức kèm ví dụ 1 dòng, góc phải trên N1560-P1800 & D360 (2026-12-13)

## Yêu cầu
1. **Lá bậc 2 (`khung-2-sao-xanh-la.png`):** Xóa cụm lá trúc ở góc trên bên trái và góc dưới bên phải (chỉ giữ trên-phải & dưới-trái).
2. **Layer số & icon lá bài:** Đưa số và icon vũ khí lên **trên** layer khung viền sao.
3. **Màu Ám Khí:** Đổi từ đen than chì sang **tím nhạt** (`Color(0.54, 0.38, 0.72)`).
4. **Tooltip Hợp Chiêu (14 chiêu):**
   - Dùng đúng khái niệm **"Thức"** (các Thức tạo thành 1 Chiêu), kèm dòng **(Ví dụ: ...)** có icon vũ khí (`⚔`, `✊`, `✦`) để người chơi hiểu ngay.
   - Giảm cỡ chữ tiêu đề (`23 → 20`), tắt autowrap tiêu đề và tăng nhẹ bề rộng ô tooltip (`336px` min desc / `364px` min panel) để kể cả tên chiêu dài nhất (`Tứ Tượng Bình Nguyên`, `Ngũ Khí Triều Nguyên`, `Lục Đạo Thiên Nguyên`) luôn nằm gọn **1 dòng**.
5. **Góc trên bên phải:**
   - Thu gọn 3 nút `Hợp Chiêu | ? | ⚙` nằm chính xác trong `N1560–P1800` (`134 + 5 + 48 + 5 + 48 = 240px`, cao `46px`, không dính đè nhau).
   - Hạ trần mép trên Bảng Hợp Chiêu xuống chính xác hàng **`2 120`** (`y = 120`).
6. **Nhân vật người chơi:** Dời sang phải, mép trái bắt đầu chính xác ở **`D 360`** (`x = 360`, đồng bộ tên, thanh HP, chữ HP, nhãn Giáp và Mèo kiếm sĩ).

## File đã sửa
- `assets/art/cards/khung-2-sao-xanh-la.png`
- `scripts/core/deck.gd`
- `scripts/data/combo_data.gd`
- `scripts/ui/main.gd`

## Kiểm chứng
- Godot 4.8 headless `--import` (reimport `khung-2-sao-xanh-la.png`): **EXIT 0**, 0 lỗi.
- `tests/run_tests.gd`: **61/61 PASS**.
- Smoke cảnh chính 30 frame (`--quit-after 30`): **EXIT 0**, 0 lỗi runtime.
- Kiểm tra thị giác ảnh `khung-2-sao-xanh-la.png` bằng `read_file`: sạch hoàn toàn 2 góc, giữ nguyên khung tre.
- Kiểm tra trực tiếp trên cửa sổ Windows: chờ người dùng mở shortcut xem trực tiếp.
