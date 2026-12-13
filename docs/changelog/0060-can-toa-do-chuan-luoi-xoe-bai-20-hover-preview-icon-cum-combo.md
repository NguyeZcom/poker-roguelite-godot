## 60. Căn tọa độ chuẩn lưới (N1560-P1860, A60-C240, O1680-P1860), bài to + xòe đè 20%, hover preview + click phải chi tiết & icon cụm combo trên đầu lá (2026-12-13)

- **Yêu cầu của Ngài (11 mục dựa trên lưới tọa độ 120px):**
  1–3. Sửa lỗi tràn chiều dọc Bảng Hợp Chiêu, đặt chính xác trong `N1560–P1860` (`x=1560, w=300`), ẩn hẳn (`visible=false`) các chiêu 6 lá để bảng tự co giãn đều (không để khoảng trống lệch), phóng to tên nhóm combo (`18px`) và tăng khoảng cách giữa các nhóm (`14px`).
  4. Đảo thứ tự 3 nút góc phải trên thành `Hợp Chiêu — ? — ⚙` gọn trong `N1560–P1860`; bấm ra ngoài popup (`?`, `⚙`, Đá Cổ Ngữ, chi tiết lá bài) tự động đóng.
  5. Cụm 3 nút Đổi bài đặt chính xác `A60–C240` (`x=60, w=180`), dọc `840..1000` (`h=160`).
  6. Cụm 3 nút Thủ / Ra Chiêu đặt chính xác `O1680–P1860` (`x=1680, w=180`), dọc `840..1000` (`h=160`); đổi `"Đánh hết"` → `"Chọn hết"`.
  7. Kiểu xòe bài tăng `+10%` (`254×388`), lá sau đè lên ~20% diện tích lá trước (che góc phải dưới đúng tư thế cầm bài thật).
  8. Kiểu thẳng tăng `+15%` (`234×358`), hạ thấp chân bài xuống thêm `~30px`.
  9. Hover vào lá bài = tự tính preview combo như chọn bài + hiện tooltip thông tin lá (Công, sao, cổ ngữ/Tinh Thông); click chuột phải mở popup chi tiết lá bài.
  10. Bỏ dòng text mô tả thừa (`Chọn lá để Ra Chiêu...`, dòng phụ nền).
  11. Xóa chữ combo bên trong lá bài; thay bằng **icon cụm combo** hiện **phía trên đầu lá bài** (kích 2 chiêu cùng cụm hiện 2 icon gần nhau `3px`, giữa các cụm khác loại giãn `12px`, hover vào icon hiện tooltip liệt kê các chiêu đang kích của cụm đó).
- **Đã làm (`scripts/ui/main.gd`):** Triển khai trọn bộ 11 mục trên nhánh `feat/kiem-quyen-am-khi-act1`.
- **Đã kiểm chứng (Godot 4.8 headless):** `--import` PASS (0 lỗi), `tests/run_tests.gd` **61/61 PASS**, smoke cảnh chính `--quit-after 30` PASS (0 lỗi runtime).
- **Chưa kiểm chứng:** Chưa nhìn/rê chuột trực tiếp trên cửa sổ Windows (chờ Ngài mở shortcut test kiểm trực tiếp). Commit cục bộ, chưa push GitHub.
