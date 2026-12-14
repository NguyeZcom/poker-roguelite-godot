# 77. Tích hợp UI Assets 5.2, sửa 3 lỗi vỡ layout, bố cục pip lá bài tây 1–5, icon Thăng tiến xanh lá, hover nhóm Hợp Chiêu & nút Tự Chọn (2026-12-14)

## Yêu cầu (Handoff 5.2 + Quy tắc pip lá bài tây)
1. **Sửa sạch 3 lỗi vỡ giao diện từ đợt gắn thử UI assets 5.2 (`scripts/ui/main.gd`):**
   - Sửa lỗi gốc trong `_icon_rect()`: đặt `expand_mode = EXPAND_IGNORE_SIZE` và `stretch_mode = STRETCH_KEEP_ASPECT_CENTERED` **trước** khi gán `texture` & `size` để Godot không ép icon về kích thước gốc `160×160`.
   - Cố định nút **Đổi bài** (`108×180`) và nút **Ra Chiêu / Thủ** (`180×178`) bằng `VBoxContainer` con (`clip_contents = true`), hết tràn đáy khung.
   - Tách bạch 3 dòng góc trái trên (`exp_row` y=14, `_resource_box` y=46 căn giữa dọc, `_consumable_box` y=88), hết đè lên nhau.
2. **Bố cục icon lá bài phong cách lá bài tây (Playing Cards):**
   - Góc trái trên vẫn giữ 1 icon hệ vũ khí chủ đạo (`36–40px`) ngay dưới con số.
   - Lòng giữa lá bài thường (`Thức 1..5`): xếp đúng số icon theo chuẩn bài tây (**1 giữa lớn**, **2 dọc**, **3 dọc**, **4 hình vuông 2×2**, **5 chữ X quincunx**) nằm gọn trong vùng an toàn không đè viền/số.
   - Riêng lá **Thần Thông** (`rank 0`): 1 icon cực to (`112–124px`, `btn_star.png`) ở chính giữa lá bài.
3. **Icon Thăng tiến xanh lá (`btn_thang_tien_green.png`):**
   - Hiển thị lặp **N icon xanh lá liền kề nhau** cạnh thanh EXP (theo cấp Tinh Thông), trên nút `Thăng tiến` (theo số điểm chờ dùng) và ở góc dưới bên phải lá bài (theo số lần lá bài đã được thăng tiến).
4. **Hover vào tiêu đề nhóm Hợp Chiêu & icon nhóm to rõ nét:**
   - Tăng icon nhóm trên Bảng Hợp Chiêu lên `28×28`, gắn Unified Tooltip giới thiệu chi tiết nhóm (ý nghĩa, đặc trưng, danh sách chiêu) kèm icon nhóm `34×34` ngay đầu tooltip.
   - Thanh preview giữa: badge `52×52`, icon nhóm `44×44`.
5. **Phóng to icon skill/combo trên đầu lá bài thêm >30%:**
   - Tăng badge từ `28×28` → **`38×38`**, icon bên trong `24×24` → **`32×32`**, nâng `icon_bar` lên `y = -46` để không đè viền trên lá bài.
6. **Đổi nút `"Chọn hết"` → `"Tự Chọn"` (`find_optimal_selection()`):**
   - Duyệt toàn bộ tập con hợp lệ trên tay bài (`1..min(play_limit, hand.size())`), ưu tiên: (1) Tổng sát thương cao nhất, (2) Giáp giữ lại cao nhất, (3) Ít lá đánh hơn để giữ bài cho lượt sau.

## File đã thêm / sửa
- `assets/art/ui/**` (UI icon & panel assets từ 5.2, đã reimport đầy đủ).
- `scripts/core/game_state.gd`: thêm `find_optimal_selection()`.
- `scripts/ui/main.gd`: tích hợp & sửa toàn bộ 6 mục trên.
- `tests/run_tests.gd`: thêm unit test cho `find_optimal_selection()` (**64/64 PASS**).

## Kiểm chứng
- Godot 4.8 headless `--import`: **EXIT 0**, 0 lỗi.
- `tests/run_tests.gd`: **64 passed, 0 failed**.
- Smoke cảnh chính 30 frame (`--quit-after 30`): **EXIT 0**, 0 lỗi parse/runtime.
- Kiểm tra thị giác trực tiếp trên cửa sổ Windows: chờ người dùng mở shortcut test.
