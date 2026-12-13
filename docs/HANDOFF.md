# HANDOFF — đọc file này trước

## NHIỆM VỤ BẮT BUỘC CHO AGENT CODE CHÍNH: đồng bộ main và triển khai cổ vật/cổ ngữ mới

> Ngài ra lệnh 2026-12-14: bàn và chốt xong, đẩy GitHub, thì agent code
> chính kéo về phải đọc hiểu và áp dụng. Không được để thiết kế nằm trên
> main còn nhánh code không biết.

1. **Merge main mới nhất vào nhánh đang làm** trước khi code tiếp. Main
   chứa mục 19–20 của `docs/he-thong-kiem-quyen-am-khi.md`, changelog
   0069–0070 và nhiệm vụ này. Nếu xung đột changelog, giữ cả hai phía,
   đánh số tiếp nối, không xóa mục của phía nào.
2. **Triển khai Nhất Kích Tất Sát** (Nhất thức +30 Công) và **Đòn Kết
   Liễu** (Ngũ thức +30 Công) thành cổ vật thật: vào kho cổ vật, rơi/mua
   được, đeo vào ô cổ vật, cộng Công cho mọi lá thuộc thức tương ứng,
   hiển thị trong xem trước sát thương và Giáp.
3. **Icon Công là một cây Kiếm đơn** dùng tạm, vẽ lại sau: thay mọi nơi
   hiển thị Công (lá bài, bảng Hợp Chiêu, xem trước sát thương, cổ vật,
   Tinh Thông) bằng icon Kiếm đơn kèm số.
4. **Triển khai 4 cổ vật nhóm Hợp Chiêu 4 cấp** đúng bảng tên và hệ số tạm
   tính ở mục 20: Thổ Mầm Tức Thổ → Tức Nhưỡng (+0,3/+0,5/+0,8/+1,2);
   Diệp Nhất Diệp Khai Sơ → Thiên Diệp Tuyệt Diệt (+0,4/+0,6/+1,0/+1,5);
   Hoa Bách Hoa Khai Sơ → Bách Hoa Tàn Diệt (+0,5/+0,8/+1,2/+1,8);
   Khí Căn Nguyên Sơ Khí → Hỗn Nguyên Thần Công (+0,7/+1,1/+1,6/+2,4).
   Tên hiển thị đổi theo cấp, hệ số cộng vào mọi Hợp Chiêu thuộc nhóm,
   thăng cấp khi nhặt trùng cổ vật cùng nhóm. Số là tạm tính, để trong
   dữ liệu cấu hình sửa được, không hardcode rải rác.
5. **Triển khai cổ ngữ Vạn Kiếp Bất Phục**: chết sống lại với 1/4 máu tối
   đa, một lần, có hiệu ứng và ghi nhận đã dùng, vào kho cổ ngữ bậc hiếm
   cao nhất.
6. **Nghiệm thu:** test tự động cho từng cổ vật/cổ ngữ trên (cộng Công,
   cộng hệ số theo nhóm và cấp, thăng cấp đổi tên, hồi sinh 1/4 máu),
   test toàn bộ đạt 100%, chụp ảnh giao diện có cổ vật mới đeo trên người,
   cập nhật changelog mục riêng và mục Mới nhất của HANDOFF này, báo cáo
   tiếng Việt cho Ngài phần nào chưa kiểm chứng bằng mắt/chuột trên Windows.
7. **Quy tắc đồng bộ từ nay:** mỗi phiên bắt đầu bằng kéo main mới nhất và
   đọc mục Mới nhất của HANDOFF; thiết kế mới trên main là nhiệm vụ triển
   khai, không phải tài liệu tham khảo. Bốc chỉ góp ý tưởng và chỉnh tài
   liệu, không đụng code; chỉ đẩy GitHub khi Ngài yêu cầu.


> Agent vào phiên mới CHỈ đọc file này + mục changelog mới nhất trong
> `docs/changelog/`. Không đọc toàn bộ changelog/design trừ khi cần tra cứu.
> Khi hết ngữ cảnh hoặc duyệt lại toàn bộ, đọc `docs/TONG-HOP.md` (gọn, đủ).
> Chi tiết đầy đủ: `docs/he-thong-kiem-quyen-am-khi.md`,
> `docs/log-gia-lap-man-1.md`, `docs/design.md`, `docs/ideas.md`.

## Mới nhất: 2026-12-13, cổ vật nhóm Hợp Chiêu và Vạn Kiếp Bất Phục

- 4 cổ vật tăng hệ số theo nhóm Hợp Chiêu, 4 cấp thăng tiến, tên theo cấp
  ở mục 20 file hệ thống; hệ số tạm tính Thổ tới +1,2, Diệp +1,5, Hoa
  +1,8, Khí +2,4 ở cấp 4, chốt số sau. Cổ ngữ Vạn Kiếp Bất Phục: chết
  sống lại 1/4 máu. Kèm Nhất Kích Tất Sát, Đòn Kết Liễu, icon Công Kiếm đơn.
- Bốc chỉ góp ý tưởng và chỉnh tài liệu, không đụng code; chỉ đẩy GitHub
  khi Ngài yêu cầu.

## Trước đó: 2026-12-13, cổ vật mới và icon Công

- Thêm 2 cổ vật: **Nhất Kích Tất Sát** (Nhất thức +30 Công) và **Đòn Kết
  Liễu** (Ngũ thức +30 Công), cộng cho mọi lá thuộc thức tương ứng.
- Công biểu hiện bằng icon một cây Kiếm đơn, dùng tạm, vẽ lại sau.
- Phân vai: Bốc chỉ góp ý tưởng và chỉnh tài liệu, không đụng code; người
  code chính triển khai. PR số 3 (changelog 0053–0068) đang mở, chưa merge.

## Trước đó: 2026-12-13, cân bằng màn 1, máu 2001

- Máu người chơi chốt tạm **2001 HP**. Chỉ bàn màn 1; màn 2–3 thiết kế sau.
- Bảng điểm 14 Hợp Chiêu đã lên số theo xác suất, mạo hiểm cao thưởng cao
  (Đơn Kích 5×1,0 … Lục Đạo Thiên Nguyên 250×8,0). Một bảng cả game.
- Thần thông Công 10, một thân phận duy nhất mỗi lượt, tự biến thành lá tạo
  combo mạnh nhất. Giáp = tổng Công lá giữ lại ×2, ×3 sau Boss 1, ×5 sau
  Boss 2; số nhỏ là chủ ý hai hướng build. Đổi bài +2/lượt, tích lũy tối
  đa 8, sửa bởi cổ ngữ/lời nguyền/cổ vật; chúc phúc gộp vào cổ ngữ.
- Kinh nghiệm Tinh Thông: ống 100/120/150/190/240/300/370/450/540/650,
  tối đa cấp 10; quái 20, tinh anh 60, sự kiện 30, Boss 80; màn 1 đánh 5
  quái + 2 tinh anh đủ 2 cấp. Tỉ lệ Thần thông bể thưởng 0,5%/2%/5%.
- Log giả lập màn 1 ở `docs/log-gia-lap-man-1.md`: đổi bài là nguồn sức
  mạnh lớn nhất (trung vị 73 → 134 với 2 đổi/lượt → 166 cuối màn đầy đủ).
  Máu quái màn 1: thường 400–550, tinh anh 900–1.200, Boss 1 1.600–2.200.
  Sát thương quái giữ nguyên 60–120/150–220/200–280, cân bằng bằng hồi
  máu, item, cổ ngữ, bài thưởng. Cổ ngữ chúc phúc hồi máu 10–20% sát
  thương của lá.
- Chưa triển khai hệ mới vào game. Chỉ làm khi Ngài ra lệnh Làm/Sửa.
- Repo vẫn public (Ngài lỡ để public, tự Ngài đổi Private). PC Windows là
  bản chỉnh chính; Web chỉ xuất khi Ngài yêu cầu.

## Quy tắc tài liệu từ 2026-12-13

- Mỗi thay đổi một file changelog riêng trong `docs/changelog/`, đánh số
  tiếp nối, cập nhật `docs/CHANGELOG-INDEX.md` và mục "Mới nhất" ở file này.
- Không dồn thêm vào `docs/changelog.md` siêu dài nữa; file đó là lưu trữ
  lịch sử đến mục 52.
- `docs/TONG-HOP.md` là bản tổng hợp gọn toàn bộ thiết kế hiện hành, cập
  nhật khi có chốt mới, để duyệt lại khi hết ngữ cảnh.
