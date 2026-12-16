# CHANGELOG 0076

| Ngày giờ | Tiêu đề | Trạng thái |
|---|---|---|
| 2026-12-13 | Yêu cầu triển khai cổ vật, cổ ngữ, icon Công | Đã xong (2026-12-16 13:55) |


### 1. Cổ vật Nhất Kích Tất Sát
- Nhất thức +30 Công, cộng cho mọi lá Nhất thức khi đeo cổ vật.
- Vào kho cổ vật: rơi/mua được, đeo vào ô cổ vật, kéo sắp xếp được, bấm xem đủ thông tin.
- Công cộng thêm phải hiện trong xem trước sát thương và trong Giáp khi lá Nhất thức được giữ lại.

### 2. Cổ vật Đòn Kết Liễu
- Ngũ thức +30 Công, cộng cho mọi lá Ngũ thức khi đeo cổ vật.
- Cùng yêu cầu kho, ô đeo, hiển thị như mục 1.

### 3. Icon Công
- Công biểu hiện bằng icon một cây Kiếm đơn, dùng tạm, vẽ lại sau.
- Thay mọi nơi hiển thị Công: lá bài, bảng Hợp Chiêu, xem trước sát thương, cổ vật, Tinh Thông Võ Học. Icon kèm số, không chữ viết tắt.

### 4. Bốn cổ vật nhóm Hợp Chiêu, 4 cấp, tên đổi theo cấp
- Thăng cấp khi nhặt trùng cổ vật cùng nhóm. Hệ số cộng vào mọi Hợp Chiêu thuộc nhóm đó. Số là tạm tính, chốt sau khi chơi thử, để trong dữ liệu cấu hình sửa được, không hardcode rải rác. Nguyên tắc của Ngài: tăng phải đủ lớn để đáng một ô cổ vật, +0,1 hay +1,0 là quá thấp.
- Kích Thổ Sinh Cơ: cấp 1 Mầm Tức Thổ +0,3; cấp 2 Thổ Khai Nguyên +0,5; cấp 3 Thổ Linh Tâm +0,8; cấp 4 Tức Nhưỡng +1,2.
- Liên Kích Khai Diệp: cấp 1 Nhất Diệp Khai Sơ +0,4; cấp 2 Diệp Vũ Liên Hoàn +0,6; cấp 3 Vạn Diệp Triều Tông +1,0; cấp 4 Thiên Diệp Tuyệt Diệt +1,5.
- Bách Hoa Tụ Hợp: cấp 1 Bách Hoa Khai Sơ +0,5; cấp 2 Bách Hoa Chi Vụ +0,8; cấp 3 Bách Hoa Sát Trận +1,2; cấp 4 Bách Hoa Tàn Diệt +1,8.
- Linh Khí Quy Nguyên: cấp 1 Căn Nguyên Sơ Khí +0,7; cấp 2 Tán Nguyên Chi Khí +1,1; cấp 3 Thiên Nguyên Chi Địa +1,6; cấp 4 Hỗn Nguyên Thần Công +2,4.
- Không dùng chữ Phù/Lệnh trong tên các cổ vật này.

### 5. Cổ ngữ Vạn Kiếp Bất Phục
- Chết sẽ sống lại với 1/4 máu tối đa, một lần, có hiệu ứng và ghi nhận đã dùng.
- Vào kho cổ ngữ bậc hiếm cao nhất.

### 6. Nghiệm thu
- Test tự động cho từng mục: cộng Công theo thức, cộng hệ số theo nhóm và cấp, thăng cấp đổi tên, hồi sinh 1/4 máu.
- Test toàn bộ đạt 100%.
- Ảnh giao diện có cổ vật mới đeo trên người.
- Báo cáo tiếng Việt phần chưa kiểm chứng bằng mắt/chuột trên Windows.
- Xong mục nào, sửa trạng thái đã xong kèm ngày giờ ở cả changelog tổng và changelog phụ.

### 7. Chốt tên và giới hạn bộ bài
- Tên nhóm sảnh chốt là Liên Thức Khai Điệp.
- Trần bộ bài 25 lá.
- Tối đa 2 lá Thần Thông trong bộ bài.
- Lá Thần Thông thứ hai ở tinh anh ngay trước Boss 2, là lựa chọn rủi ro có đường vòng tránh, không phải thưởng Boss tự động.
