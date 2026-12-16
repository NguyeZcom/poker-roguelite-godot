## 74. Đồng bộ main bắt buộc và nhiệm vụ triển khai cổ vật/cổ ngữ mới (2026-12-14)

- Ngài phê bình việc không đồng bộ: thiết kế cổ vật/cổ ngữ mục 19–20 nằm
  trên main từ commit 37e750d nhưng nhánh PR số 3 chưa kéo về, chưa triển
  khai.
- HANDOFF nay có mục NHIỆM VỤ BẮT BUỘC ở đầu file cho agent code chính:
  merge main vào nhánh đang làm, triển khai Nhất Kích Tất Sát, Đòn Kết
  Liễu, icon Công Kiếm đơn, 4 cổ vật nhóm Hợp Chiêu 4 cấp đúng tên và hệ
  số tạm tính, cổ ngữ Vạn Kiếp Bất Phục hồi sinh 1/4 máu, kèm nghiệm thu
  test 100% và ảnh giao diện.
- Quy tắc đồng bộ từ nay: mỗi phiên kéo main mới nhất, đọc mục Mới nhất
  của HANDOFF; thiết kế mới trên main là nhiệm vụ triển khai.
- Bình luận nhiệm vụ này thẳng vào PR số 3 để agent code chính nhận việc.
