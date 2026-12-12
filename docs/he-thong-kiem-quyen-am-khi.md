# Hệ thống Kiếm / Quyền / Ám Khí — thảo luận 2026-12-12

> Ghi lại toàn bộ phần đã bàn về hệ thống bài mới, tính đến đoạn Ngài chốt
> "Chốt Kiếm, Quyền, Ám Khí". Đây là tài liệu thảo luận/thiết kế, CHƯA triển
> khai vào game. Chỉ triển khai khi Ngài ra lệnh Làm/Sửa.
> Phần vẽ ảnh thẻ bài đã bị xóa toàn bộ theo lệnh của Ngài, không ghi vào đây.

## 1. Bộ bài mới (thay hệ 4 chất × A–5 + Joker = 21 lá)

- **3 vũ khí thay 4 chất:** **Kiếm, Quyền, Ám Khí** — Ngài chốt nguyên văn:
  "Chốt Kiếm, Quyền, Ám Khí".
- Mỗi vũ khí có màu và biểu tượng riêng; màu trung tính, không quá nổi,
  không quá chìm, không dùng xám/trắng.
- **Nhất thức → Ngũ thức** thay A → 5.
- **Thần thông** thay Joker: lá wild, thay được mọi thức và mọi vũ khí,
  chức năng như Joker cũ.
- Bộ bài: **16 lá = Nhất–Ngũ thức × 3 vũ khí + 1 Thần thông**.
- Chỉ số lá bài là **Lực Chiến**: Nhất thức 1, Nhị thức 2, Tam thức 3,
  Tứ thức 4, Ngũ thức 5 (Ngài: "nhất thức thì 1 điểm, ngũ thì 5 cho dễ
  hình dung"). Thần thông Lực Chiến 6 là đề xuất của Bốc, **chưa chốt**.
- Hệ quả cấu trúc: Ngũ Quý không thể xuất hiện (tối đa 4 lá cùng thức:
  3 vũ khí + Thần thông); Thùng 5 và Thùng Phá Sảnh nhập làm một (5 lá cùng
  vũ khí tự động là Nhất–Ngũ); Mậu Thầu không xuất hiện trong tay đủ 5 lá,
  chỉ là phương án dự phòng khi đánh 1 lá.

## 2. Hợp Chiêu (combo)

- Thuật ngữ chốt: **Hợp Chiêu**. "Liên chiêu" bị Ngài bác vì gây hiểu lầm.
  Ngài: "Hợp Chiêu, sau đó ghi Hợp Chiêu gồm các tổ hợp nào là đủ, để người
  chơi nhận ra các Hợp Chiêu chính là những nhóm các chiêu thức, gọi tên
  thôi, bỏ chữ nhóm" — bỏ chữ "nhóm", mỗi cụm chỉ gọi tên.
- Chỉ số Hợp Chiêu phải dựa trên xác suất xuất hiện: càng hiếm càng mạnh
  (Ngài: "chỉ số phải dựa trên xác suất xuất hiện, càng thấp thì tất nhiên
  càng mạnh").
- Bảng Hợp Chiêu phải mô tả từng chiêu, ghi tương đương poker, xếp theo cụm
  như bảng Joker cũ cho dễ hiểu.
- Tên Ngài đã đặt:
  - Cụm **Song Kích Hợp Bích**, cụm **Khí Đồng Nguyên** (Ngài bác "Tam Khí
    Đồng Nguyên" vì không liên quan đến 2 chiêu), cụm **Bách Hoa Tụ Hợp**.
  - **Tứ Tượng Bình Nguyên** = Thùng 4 (Flush 4).
  - **Ngũ Khí Triều Nguyên** = Thùng Phá Sảnh (Straight Flush).
  - **Tam Hoa Tụ Đỉnh** = Sám Cô (Three of a Kind).
  - **Tam Hoa Song Đỉnh** = Cù Lũ (Full House).
  - **Tứ Hoa Hợp Tụ** = Tứ Quý (Four of a Kind).
- Tên Bốc đề xuất, **chưa chốt**: cụm Ngũ Thức Liên Hoàn; Đơn Kích / Song
  Kích / Nhị Song Kích (Ngài viết "Đơn Chiêu -> Song Kích... đổi tương tự",
  Bốc hiểu là Đơn Kích/Song Kích/Nhị Song Kích và đã hỏi lại, chưa có trả
  lời); Tứ Liên Thức (Sảnh 4), Ngũ Liên Thức (Sảnh 5).

## 3. Xác suất xuất hiện (tính trên toàn bộ 4.368 tay 5 lá từ bộ 16)

Thần thông wild tối ưu cho từng Hợp Chiêu; tính cả chồng lấn (Hợp Chiêu cao
kích hoạt luôn Hợp Chiêu thấp chứa trong nó).

| Hợp Chiêu | Tương đương poker | Số tay | Xác suất |
|---|---|---:|---:|
| Song Kích | One Pair | 4.125 / 4.368 | 94,44% |
| Tứ Liên Thức | Straight 4 | 1.863 / 4.368 | 42,65% |
| Nhị Song Kích | Two Pair | 1.830 / 4.368 | 41,90% |
| Tam Hoa Tụ Đỉnh | Three of a Kind | 1.290 / 4.368 | 29,53% |
| Ngũ Liên Thức | Straight 5 | 648 / 4.368 | 14,84% |
| Tứ Tượng Bình Nguyên | Flush 4 | 468 / 4.368 | 10,71% |
| Tam Hoa Song Đỉnh | Full House | 210 / 4.368 | 4,81% |
| Tứ Hoa Hợp Tụ | Four of a Kind | 60 / 4.368 | 1,37% |
| Ngũ Khí Triều Nguyên | Straight Flush | 18 / 4.368 | 0,41% |

- Đơn Kích: 0% trong tay đủ 5 lá.
- Thần thông xuất hiện trong 31,25% số tay.
- Ít nhất 1 Hợp Chiêu: 100%; ít nhất 2: 79,40%; **ít nhất 3: 34,48%**;
  ít nhất 4: 22,18%; đúng 5: 4,60%.
- Tỉ lệ kích hoạt theo cụm: Song Kích Hợp Bích 94,44%, cụm sảnh 42,65%,
  Bách Hoa Tụ Hợp 29,53%, Khí Đồng Nguyên 10,71%.
- Cảnh báo cân bằng: Tam Hợp kích hoạt ở mốc 3+ Hợp Chiêu sẽ nổ trong
  34,48% tay đầu, thường xuyên hơn nhiều so với bộ 4 chất cũ.

## 4. Điểm / hệ số Hợp Chiêu (Bốc đề xuất, CHƯA chốt)

Mô phỏng trên 4.368 tay: sát thương trung bình khoảng 186, trung vị khoảng
134, tối đa khoảng 1.912 (chưa tính cổ vật/cổ ngữ/Tam Hợp/chí mạng).

| Hợp Chiêu | Điểm | Hệ số | Sát thương TB khi kích hoạt | Đóng góp kỳ vọng/tay |
|---|---:|---:|---:|---:|
| Đơn Kích | 10 | ×1,0 | dự phòng | — |
| Song Kích | 18 | ×1,5 | 38 | 32 |
| Tứ Liên Thức | 26 | ×1,9 | 75 | 22 |
| Nhị Song Kích | 30 | ×2,0 | 84 | 19 |
| Tam Hoa Tụ Đỉnh | 42 | ×2,3 | 123 | 36 |
| Ngũ Liên Thức | 48 | ×2,7 | 175 | 26 |
| Tứ Tượng Bình Nguyên | 54 | ×2,9 | 198 | 21 |
| Tam Hoa Song Đỉnh | 84 | ×3,8 | 383 | 13 |
| Tứ Hoa Hợp Tụ | 132 | ×5,2 | 764 | 11 |
| Ngũ Khí Triều Nguyên | 192 | ×6,8 | 1.425 | 6 |

Nhận định của Bốc: thứ tự độ hiếm khớp thứ tự sức mạnh; Tam Hoa Tụ Đỉnh có
đóng góp kỳ vọng cao nhất, sẽ là trục build chính nên cổ vật Bách Hoa Tụ Hợp
cần cẩn thận; Ngũ Khí Triều Nguyên là đòn nổ jackpot, không nên buff thêm.

## 5. Công thức sát thương (giữ nguyên nguyên tắc cũ)

**Sát thương mỗi Hợp Chiêu = (Điểm Hợp Chiêu + tổng Lực Chiến các lá trong
Hợp Chiêu) × Hệ số Hợp Chiêu**, cộng dồn mọi Hợp Chiêu kích hoạt trong một
lượt đánh. Lá bài được tính một lần cho mỗi Hợp Chiêu nó thuộc về; chỉ lá
nằm trong Hợp Chiêu mới tính Lực Chiến.

## 6. Việc còn treo, chưa chốt

- Tên Đơn Kích / Song Kích / Nhị Song Kích và cụm Ngũ Thức Liên Hoàn.
- Bảng điểm/hệ số Hợp Chiêu ở mục 4.
- Thần thông Lực Chiến 6 hay giá trị khác.
- Giáp: đề xuất Giáp = tổng Lực Chiến lá giữ lại × 2 để bù Lực Chiến nhỏ
  hơn hệ cũ — chưa chốt. Giáp vẫn chỉ tồn tại 1 lượt.
- Tam Ngư Song Bội (mảnh vỡ) +50% / (hoàn chỉnh) ×2: Ngài đề xuất bậc mảnh
  vỡ và hỏi đồng nhất +% hay ×; Bốc đề xuất dùng × cho sát thương cuối
  (×1,5 / ×2 / ×3 / ×4 / ×5), +% dành cho chỉ số cộng dồn như tỉ lệ chí
  mạng. Chưa rõ "Tam Ngư" thay "Tam Hợp" hay là lỗi gõ — chưa có trả lời.
- Mốc kích hoạt Tam Hợp 3+ hay 4+ Hợp Chiêu (bản dựng hiện dùng 3+).
- Thuật ngữ phụ Bốc đề xuất, chưa chốt: Sinh Lực (HP), Bạo Kích (chí mạng),
  Phá Giáp, Đan Dược (vật phẩm tiêu hao), Chiến Lợi Phẩm, Võ Học Toàn Thư,
  Trùm Ải. Thuật ngữ cũ bỏ: Cơ/Rô/Chuồn/Bích, Át, Joker, chất bài, điểm lá
  bài, Thùng 5, Ngũ Quý.
