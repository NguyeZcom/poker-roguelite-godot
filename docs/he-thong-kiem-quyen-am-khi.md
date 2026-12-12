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

---

# Bổ sung thảo luận chiều 2026-12-12 (Ngài đã duyệt đẩy GitHub)

## 7. Chỉ số Công, Thần thông, trần bộ bài

- Chỉ số lá bài gọi là **Công** (bỏ "Lực Chiến"): Nhất thức Công 1 đến Ngũ
  thức Công 5.
- **Thần thông Công 10**, lá wild tự biến hóa theo tổ hợp sát thương cao
  nhất khi được chọn; người chơi không thao tác; có hiệu ứng chuyển đổi.
- Khởi đầu 16 lá gồm 1 Thần thông; **trần bộ bài 25 lá**.
- Thần thông tối đa 2 lá thường; **lá thứ hai nằm ở tinh anh ngay trước
  Boss 2** (lựa chọn rủi ro, có đường vòng tránh); lá thứ ba chỉ qua
  nguyền rủa. Mô phỏng 60.000 tay 6/6, bộ 25 lá cân bằng: 1 Thần thông
  Ngũ Khí Triều Nguyên 1,08%, Tứ Hoa Hợp Tụ 9,87%; 2 Thần thông 2,49% và
  15,77%; 3 Thần thông 4,93% và 21,87% (bắt đầu vỡ cân bằng).
- Kho lưu trữ không tính vào trần bộ bài; chỉ chỉnh sửa ở trại.
- Phần thưởng thường thêm lá bài; kèm bỏ qua lấy vàng, xóa bài, thay thế
  bài. Thêm lá trùng làm Bách Hoa Tụ Hợp mạnh lên, Liên Kích Khai Diệp yếu
  đi vì thức bị loãng, Thần thông bị pha loãng theo cỡ bộ bài.

## 8. Tiến trình ba màn: rút bài / dùng bài

| Giai đoạn | Rút | Dùng tối đa |
|---|---:|---:|
| Màn 1, trước Boss 1 | 5 | 5/5 |
| Qua Boss 1, màn 2 | 6 | 5/6 (lá giữ lại làm Giáp) |
| Qua Boss 2, màn 3 | 6 | 6/6 |
| Qua Boss 3 | — | Thắng game, không thưởng |

Trần cuối 6/6, bỏ lá thứ 7. Một bảng điểm Hợp Chiêu duy nhất dùng cả game,
không tách theo giai đoạn. Tam Hợp: mốc kích hoạt nâng lên 4 Hợp Chiêu sau
Boss 2 kèm cơ chế nguyền rủa, sát thương tăng tương ứng; giải nguyền tăng
thêm sát thương (chi tiết nguyền rủa thiết kế sau). Giáp ở 6/6 tính sau.

Xác suất Hợp Chiêu, bộ gốc 16 lá, đếm thật toàn bộ số tay (4.368 tay 5 lá,
8.008 tay 6 lá), Thần thông biến hóa tối ưu:

| Hợp Chiêu | 5/5 | 6/6 |
|---|---:|---:|
| Song Kích | 94,44% | 100% |
| Song Kích Hợp | 41,90% | 75,05% |
| Tam Kích Liên Hợp | — | 13,49% |
| Tứ Liên Thức | 42,65% | 62,71% |
| Ngũ Liên Thức | 14,84% | 38,44% |
| Tam Hoa Tụ Đỉnh | 29,53% | 48,08% |
| Tam Hoa Song Đỉnh | 4,81% | 21,10% |
| Tứ Hoa Hợp Tụ | 1,37% | 4,12% |
| Tam Hoa Song Linh | — | 0,87% |
| Hoa Hợp Song Tụ | — | 0,75% |
| Tứ Tượng Bình Nguyên | 10,71% | 27,57% |
| Ngũ Khí Triều Nguyên | 0,41% | 2,29% |
| Lục Đạo Thiên Nguyên | — | 0,04% |

## 9. Bốn nhóm Hợp Chiêu theo vòng đời (không ghi chữ "Cụm")

- **Kích Thổ Sinh Cơ** (mầm sống từ đất, tổ hợp đôi): Đơn Kích, Song Kích,
  Song Kích Hợp, Tam Kích Liên Hợp (3 đôi).
- **Liên Kích Khai Diệp** (cây mở lá phát triển, thức liên tiếp): Tứ Liên
  Thức, Ngũ Liên Thức. (Tên hai chiêu này là đề xuất của Bốc, chưa chốt
  đổi thành Tứ/Ngũ Liên Kích.)
- **Bách Hoa Tụ Hợp** (nở hoa, nhiều lá cùng thức): Tam Hoa Tụ Đỉnh, Tam
  Hoa Song Đỉnh, Tứ Hoa Hợp Tụ, Tam Hoa Song Linh (3+3), Hoa Hợp Song Tụ
  (4+2).
- **Linh Khí Quy Nguyên** (hấp thụ linh khí, cùng vũ khí; thay tên Khí
  Đồng Nguyên): Tứ Tượng Bình Nguyên, Ngũ Khí Triều Nguyên, Lục Đạo Thiên
  Nguyên (6 lá cùng vũ khí, cần Thần thông).

Tổng 14 Hợp Chiêu. Bốn chiêu Tam Kích Liên Hợp, Tam Hoa Song Linh, Hoa Hợp
Song Tụ, Lục Đạo Thiên Nguyên chỉ xuất hiện khi tung đủ 6 lá.

## 10. Tinh Thông Võ Học (thay hệ chúc phúc)

- Kinh nghiệm tích lũy qua mỗi trận chiến; đầy thanh nhận 1 **Tinh Thông
  Võ Học**; chọn 1 lá bài để thăng tiến, mở 3 lựa chọn ngẫu nhiên, chọn 1
  khắc vĩnh viễn lên lá đó.
- Sự kiện và tinh anh cho thẳng Tinh Thông dùng ngay, không ảnh hưởng thanh
  kinh nghiệm.
- Kho lựa chọn (Ngài liệt kê): tăng Công trực tiếp (ví dụ Tam thức Ám Khí
  Công 3 +20 = 23); Thuật thức chuyển đổi (lá đóng vai nhiều hệ, ví dụ 2
  Kiếm đồng thời tính là 2 Quyền); Tinh thông võ học Kiếm/Quyền/Ám Khí tách
  3 loại, tăng Công theo vũ khí; Tinh thông thuật thức, tăng Công theo
  thức; Phù phép Bảo hộ (lá trong ≥2 Hợp Chiêu, sát thương tạo Giáp 10%,
  nâng cấp được, tỉ lệ tính sau); Hấp Tinh Đại Pháp (lá trong ≥3 Hợp Chiêu,
  sát thương hồi máu 10%, nâng cấp được); Nhất Thức Vạn Tinh (×3 Công cơ
  bản, nâng cấp được).
- Chi tiết đường cong kinh nghiệm, trần thăng tiến mỗi lá, tích trữ điểm:
  tính sau.

## 11. Bản đồ ba màn

- Màn 1: **9 nút**. Màn 2: **12 nút**. Màn 3: **15 nút**. Tổng 36 nút.
- Ít nhất **3 đường chính**; nút có **ngã rẽ 3–4 nhánh**; mỗi nhánh khác
  loại nút, không lựa chọn giả; đường được giao nhau ở trại/thương nhân,
  không hội tụ toàn bộ về một nút trước Boss.
- Tinh anh luôn tùy chọn, không chặn đường duy nhất: mỗi màn ít nhất 1 tinh
  anh trên bản đồ; tối đa màn 1 là 2, màn 2 là 3, màn 3 là 4.
- Sự kiện nhét trên đường đi, xen giữa nút chiến đấu, không chiếm đường
  riêng.
- Phân bố một đường đi:
  - Màn 1: quái thường 4–5, tinh anh 1, sự kiện 1, Chợ đen 1, trại 1,
    Boss 1. (3 trận thường là quá ít.)
  - Màn 2: quái thường 5–6, tinh anh 1–3, sự kiện 1, Chợ đen 1, Cửa hàng
    1, trại 1, Boss 2. Tinh anh giữ Thần thông thứ hai ngay trước Boss 2.
  - Màn 3: quái thường 6–7, tinh anh 1–4, sự kiện 2, Chợ đen 1, Cửa hàng
    1, tượng võ học hoặc luyện võ trường 1, trại 1, Boss 3.
- Tổng một run: khoảng 15–18 trận thường, 3–8 tinh anh tùy chọn, 4–5 sự
  kiện, 3 Boss.

## 12. Chợ đen và Cửa hàng

- **Chợ đen** (thương nhân): chỉ bán bài và nâng cấp bài — lá bài thường,
  lá bài hiếm, xóa bài, thay thế bài, nâng cấp trực tiếp một lá bài bằng
  vàng. Không bán item, không bán cổ vật.
- **Cửa hàng**: chỉ bán item và cổ vật — vật phẩm tiêu hao, cổ vật trang
  bị, vật phẩm giải nguyền ở màn 3. Không bán bài.
- Nút phi chiến đấu khác: trại (hồi máu, chỉnh kho lưu trữ, trước Boss),
  rương (cổ vật/vàng/bài, thường sau tinh anh hoặc đường rủi ro), tượng võ
  học (Tinh Thông trực tiếp hoặc đổi máu lấy thăng tiến), luyện võ trường
  (trận khó tùy chọn lấy kinh nghiệm Tinh Thông).
- Kinh tế: vàng từ trận thường, tinh anh, rương, bỏ qua phần thưởng bài;
  chi vào mua bài, xóa bài (giá tăng dần), thay thế bài, item, cổ vật.
