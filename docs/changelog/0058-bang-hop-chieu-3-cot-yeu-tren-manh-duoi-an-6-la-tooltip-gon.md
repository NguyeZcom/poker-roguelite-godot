## 58. Thiết kế lại Bảng Hợp Chiêu 3 cột (yếu trên mạnh dưới, ẩn combo 6 lá chừa chỗ) & Tooltip gọn sạch (2026-12-13)

- **Yêu cầu của Ngài (kèm ảnh tooltip cũ):**
  - Tooltip hover: dòng 1 tên chiêu (size lớn), dòng 2 tên nhóm Hợp Chiêu (size nhỏ), cả 2 có chỗ icon phía trước; bỏ chữ "Điểm"/"Hệ số"/"Công thức", chỉ ghi `số × số`; dùng từ "chiêu thức" (không dùng "thức" rời), không ghi dấu `+`, tách mô tả thành nhiều dòng (ví dụ `4 cùng chiêu thức` / `2 cùng chiêu thức khác`).
  - Bảng Hợp Chiêu: giữ nguyên vị trí 4 nhóm, đảo ngược thứ tự bên trong mỗi nhóm (**yếu ở trên → mạnh ở dưới**, Đơn Kích hàng 1, Song Kích hàng 2...); bỏ chữ `(6 lá)` và **ẩn hoàn toàn các combo 6 lá** cho tới khi mở lá thứ 6 nhưng **chừa sẵn khoảng trống đáy mỗi nhóm** để hiện vào sau này; cách khoảng rõ giữa các nhóm; canh lề chuẩn 3 cột (`Tên chiêu | Công | Hệ số`).
- **Đã làm (nhánh `feat/kiem-quyen-am-khi-act1`):**
  - `scripts/data/combo_data.gd`: đảo `DISPLAY_ORDER` sang yếu → mạnh trong từng nhóm; viết lại toàn bộ mô tả ngắn nhiều dòng dùng "chiêu thức", bỏ dấu `+`.
  - `scripts/ui/main.gd`:
    - Dựng lại `_build_combo_table()` canh lề chuẩn 3 cột (`Tên chiêu` căn trái `204px` | `Công` căn phải `54px` | `Hệ số` căn phải `62px`), có khoảng tách `10px` giữa 4 nhóm, bỏ nhãn `(6 lá)`.
    - Trong `_refresh_combo_highlights()`: khi `state.play_limit < 6`, ẩn dòng 6 lá bằng `modulate.a = 0` + `MOUSE_FILTER_IGNORE` để giữ nguyên khoảng trống đáy nhóm cho giai đoạn 6 lá.
    - Dựng lại `_combo_tooltip_panel` đúng 4 tầng: `◈ Tên chiêu` (`23px`), `◇ Tên nhóm` (`15px`), `số × số` (`20px`), và mô tả nhiều dòng gọn sạch.
- **Đã kiểm chứng (Godot 4.8 headless):** `--import` PASS (0 lỗi), `tests/run_tests.gd` **61/61 PASS**, smoke cảnh chính `--quit-after 30` PASS (0 lỗi runtime).
- **Chưa kiểm chứng:** Chưa nhìn trực tiếp bằng mắt trên cửa sổ Windows (chờ Ngài mở shortcut test). Commit cục bộ, chưa push GitHub.
