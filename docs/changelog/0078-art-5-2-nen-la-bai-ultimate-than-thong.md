# 78. [5.2 Art] Bộ 4 nền lá bài Ultimate Thần Thông tiến hóa theo bậc 2★ → 5★ (`nen-than-thong-tier-2..5.png`) (2026-12-14)

> **Phạm vi tác giả:** Agent **5.2 (Art & UI Assets)** — chỉ cập nhật đồ họa PNG và chạy `godot --import`, không sửa code.

## Nội dung đã thực hiện
- Vẽ mới & căn chỉnh toán học trọn bộ **4 tấm nền Ultimate Thần Thông** tiến hóa dần theo độ hiếm (`2★ → 3★ → 4★ → 5★`), đồng bộ 100% phong cách Thủy Mặc Cổ Trang Võ Hiệp, có chiều sâu nổi bật (không tối xỉn) và **vòng tròn Đạo quang tròn đều, căn chính tâm tuyệt đối `(236, 361)`** khớp từng pixel với con số Công vàng kim ở giữa lá bài trong `main.gd`:
  1. `assets/art/cards/nen-than-thong-tier-2.png` (đồng thời ghi đè `nen-than-thong-ultimate.png` làm mặc định `2★`): Tông **Lam ngọc bích trầm + vòng tròn vàng-ngọc** (khớp khung `2★ Xanh Lá`).
  2. `assets/art/cards/nen-than-thong-tier-3.png`: Tông **Tím tinh tú hoàng gia + vòng liên hoa 2 lớp vàng-tím** (khớp khung `3★ Tím`).
  3. `assets/art/cards/nen-than-thong-tier-4.png`: Tông **Hổ phách đế vương + vòng phù văn 3 lớp vàng rực tỏa hào quang** (khớp khung `4★ Vàng`).
  4. `assets/art/cards/nen-than-thong-tier-5.png`: Tông **Thất sắc thiên đạo thanh tao + vòng liên hoa 7 màu trên lõi tinh không điểm sao** (khớp khung `5★ 7 Màu`).
- Thông số kỹ thuật cho cả 4 file:
  - Kích thước chính xác: **`472 × 722 px`**, PNG RGBA.
  - Sao chép nguyên vẹn **100% kênh Alpha mask** từ `assets/art/cards/nen-la-bai.png` (`alpha_bbox = (19, 17, 453, 705)`, `max_alpha_diff = 0`) → nằm lọt khít 100% bên trong các khung sao, **0 px lem viền**.
  - Góc trên bên phải giữ thoáng tối để cụm biến hình sương khói của Thần Thông hiển thị rõ ràng.

## Bàn giao cho Agent 5.1 (Code)
- Nạp đủ 4 texture `bg_wild_2`..`bg_wild_5` (`res://assets/art/cards/nen-than-thong-tier-{2,3,4,5}.png`, fallback `nen-than-thong-ultimate.png`) và chọn tự động theo `clampi(star_tier, 2, 5)` ở cả tay bài chính lẫn lá thu nhỏ (`_build_card_slot` & popup Chồng bài / Thưởng / Thăng tiến).

## Kiểm chứng
- `godot --headless --path . --import`: **EXIT 0**, import sạch toàn bộ 4 file không lỗi.
