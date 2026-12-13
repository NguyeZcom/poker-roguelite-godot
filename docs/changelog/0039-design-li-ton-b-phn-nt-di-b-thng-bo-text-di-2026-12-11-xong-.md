## 39. Design lại toàn bộ phần nút dưới + bỏ thông báo text dài (2026-12-11, ĐÃ XONG — bản 20:38)


- Ngài gửi ảnh lúc 03:32, design lại toàn bộ phần nút Đổi bài / Chồng rút / Chồng bỏ / Đánh tất cả / Bỏ chọn và dòng thông báo giữa:
  1. Không mô tả text quá nhiều như mất giáp hay + lượt đổi, vì đó là thông số chỉ cần chơi 1 ván là biết. Tích hợp vào tooltip: chạm giữ/rê vào nút Đổi bài hay Giáp mới hiện lên thứ cần thiết. Bỏ dòng thông báo dài giữa màn hình như "Lượt 2 của Ngài (+2 lượt Đổi bài), Giáp hết hạn -16. Sắp tấn công • 22 sát thương."
  2. Chuyển các nút text thành icon, xếp chung 1 hàng: Chồng rút = icon lá bài (khung viền chữ nhật mờ, dấu + xanh lá góc phải dưới); Đổi bài vẫn giữ chữ và thêm icon 2 mũi tên xoay vòng quanh số, rê vào có hiệu ứng xoay kèm tooltip chú giải; Chồng bỏ giống Chồng rút nhưng chữ X đỏ thay cho + xanh. Tương tự bên phải cũng thế: Ra Chiêu, Đánh tất cả, Bỏ chọn cũng chuyển sang dạng icon gọn, xếp chung 1 hàng.
- Ảnh tham chiếu: workspace/user/media_library/image/Screenshot_2026-12-11-03-25-27-895_com.chrome.beta-edit.jpg
- Đã xong bản 20:38: cụm nút thành icon gọn một hàng mỗi bên (Chồng rút + xanh, Đổi bài giữ chữ + 2 mũi tên xoay, Chồng bỏ X đỏ; Ra Chiêu kèm số dmg, Đánh tất cả, Bỏ chọn); bỏ dòng thông báo dài giữa màn, thông tin +2 lượt Đổi bài / Giáp hết hạn chuyển vào tooltip. Lái thử desktop: Đánh tất cả hiện 71 dmg, sang Lượt 2 Đổi bài lên 4 lượt, không còn dòng thông báo dài. Chưa kiểm trực tiếp: chạm giữ 450ms hiện tooltip trên mobile (probe chỉ lái được hover/chạm thường).

