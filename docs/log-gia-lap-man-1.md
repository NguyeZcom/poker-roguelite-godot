# Log giả lập cân bằng màn 1 — 2026-12-13

> Tài liệu kiểm chứng đi kèm `docs/he-thong-kiem-quyen-am-khi.md` mục 13–18.
> Chỉ màn 1; màn 2 và 3 thiết kế sau khi màn 1 chơi thử và có log thật.

## Phương pháp

- Xác suất Hợp Chiêu bộ gốc 16 lá: đếm thật toàn bộ số tay, 4.368 tay 5 lá
  và 8.008 tay 6 lá, Thần thông biến hóa tối ưu. Không ước lượng.
- Bộ bài lớn hơn 16 lá: mô phỏng 60.000 tay ngẫu nhiên, sai số dưới 0,5%.
- Sát thương màn 1: giả lập 20.000 tay mỗi kịch bản đầu, 4.000–8.000 tay
  các kịch bản sau. Thần thông một thân phận duy nhất mỗi lượt, hệ thống
  thử mọi thân phận và chọn tổng sát thương cao nhất. Bảng điểm mục 13.
- Đổi bài mù đúng luật: người chơi chọn lá bỏ trước khi rút, không nhìn
  trước lá sắp rút. Mô hình đổi khi tay yếu, bỏ lá Công thấp nhất không
  phải Thần thông.
- Lần chạy đầu tiên có lỗi mô hình: cho người chơi nhìn trước lá sắp rút,
  sát thương bị thổi phồng khoảng gấp ba (trung vị 304 thay vì 134). Lần
  chạy đó bị loại bỏ, không dùng số liệu của nó ở bất cứ đâu.

## Xác suất Hợp Chiêu, bộ gốc 16 lá, đếm thật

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

Số Hợp Chiêu cốt lõi kích hoạt đồng thời trung bình: 2,41 ở 5/5; 3,09 ở
rút 6 dùng 5; 3,79 ở 6/6.

## Bộ bài 25 lá theo số Thần thông, tay 6/6, mô phỏng 60.000 tay

| Hợp Chiêu | 1 Thần thông | 2 Thần thông | 3 Thần thông |
|---|---:|---:|---:|
| Song Kích Hợp | 73,72% | 78,80% | 83,28% |
| Tam Kích Liên Hợp | 11,19% | 17,58% | 23,30% |
| Ngũ Liên Thức | 21,64% | 30,49% | 39,46% |
| Tam Hoa Tụ Đỉnh | 55,17% | 64,92% | 71,91% |
| Tứ Hoa Hợp Tụ | 9,87% | 15,77% | 21,87% |
| Ngũ Khí Triều Nguyên | 1,08% | 2,49% | 4,93% |
| Lục Đạo Thiên Nguyên | 0,14% | 0,29% | 0,54% |

Kết luận: 2 Thần thông là điểm ngọt; 3 Thần thông bắt đầu vỡ cân bằng, lá
thứ ba chỉ qua nguyền rủa. Thần thông thứ hai ở tinh anh ngay trước Boss 2.

## Sát thương người chơi màn 1 mỗi lượt, đổi bài mù

| Kịch bản | Trung bình | Trung vị | Yếu p10 | Mạnh p90 | Cực mạnh p99 |
|---|---:|---:|---:|---:|---:|
| Nền, không đổi bài | 106 | 73 | 19 | 229 | 526 |
| Đổi bài mù 2 lần/lượt khi tay yếu | 170 | 134 | 64 | 381 | 547 |
| Đổi 4 lần tích lũy | 222 | 171 | 73 | 419 | 547 |
| Cuối màn 1 đầy đủ: bài thưởng, Tinh Thông, cổ vật/cổ ngữ +15%, mua sắm | 225 | 166 | 77 | 482 | 642 |

Đổi bài là nguồn sức mạnh lớn nhất màn 1: 2 lần đổi mỗi lượt nâng trung vị
73 lên 134, cắt tay yếu p10 từ 19 lên 64. Trần tích lũy 8 lần là kho dự trữ
xả vào Boss 1.

## Nguyên run màn 1 và thang số suy ra

Giả lập nguyên run 5 quái thường + 2 tinh anh + Boss 1: tổng sát thương
người chơi nhận khoảng 3.500–4.500 HP với sát thương quái thường 60–120,
tinh anh 150–220, Boss 1 200–280 mỗi lượt. Một trận tinh anh trung vị mất
khoảng 966 HP, Boss 1 khoảng 1.982 HP nếu đánh tay không, vì trận kéo dài
6–9 lượt và màn 1 tung hết tay nên Giáp bằng 0.

Ngài chốt: không giảm sát thương quái; cân bằng bằng hồi máu, item, cổ ngữ
và bài thưởng; máu người chơi chốt tạm **2001 HP**. Hệ hồi máu/chắn cần bù
khoảng 1.500–2.500 HP trong màn 1: trại hồi 30%, phần thưởng hồi 150–250,
item đan hồi 300/đan Giáp 200, cổ ngữ chúc phúc hồi máu 10–20% sát thương
của lá (gây 5.000 hồi 500–750).

Máu quái màn 1 suy ra từ sát thương trung vị có đổi bài, mục tiêu quái
thường 3–4 lượt, tinh anh 6–8 lượt, Boss 10–14 lượt:

- Quái thường: 400–550 HP.
- Tinh anh: 900–1.200 HP.
- Boss 1: 1.600–2.200 HP.

## Giới hạn của log này

- Cổ vật/cổ ngữ mô phỏng bằng buff phẳng +15% sát thương, chưa có kho cổ
  vật/cổ ngữ thật.
- Phần thưởng bài mô phỏng bằng thêm 3 lá tốt; mua sắm mô phỏng bằng cộng
  Công một lá. Chưa mô phỏng kinh tế vàng đầy đủ.
- Chưa mô phỏng ý định quái, cơ chế Boss, item dùng trong trận theo thời
  điểm tối ưu, hay người chơi thật chọn lá giữ làm Giáp.
- Số liệu là nền để chơi thử và chỉnh, không phải cân bằng cuối.
