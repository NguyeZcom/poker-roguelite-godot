# Poker Roguelite — Nhật ký chỉnh sửa (Changelog)

Game: Hội Bài Thủ Rừng Nấm — Poker Roguelite, web game chơi trên trình duyệt.
Artifact: `poker-roguelite`
Ngày bắt đầu: 2026-12-10
Nguyên tắc làm việc: bàn trước, làm sau. Phác hoạ trước, duyệt hướng rồi mới làm vào game.

---

## 1. Yêu cầu gốc (2026-12-10)

- Web game hoàn chỉnh, single-page, HTML5/CSS/TypeScript hoặc React + Tailwind + Web Audio, animation mượt.
- Thể loại roguelite đánh bài Poker rút gọn, bối cảnh tươi sáng, hài hước.
- 1 run ngắn: khoảng 3–4 màn đấu + boss, nhịp nhanh, giao diện trực quan, công thức sát thương minh bạch từng bước, kiểm soát RNG tốt.
- Kiến trúc tách bạch để dễ bổ sung Trang bị / Bùa hộ mệnh & Nâng cấp bộ bài về sau: `handEvaluator`, `damageCalculator`, `gameState`, `UI` tách riêng.
- Bối cảnh: hội bài thủ đi dẹp loạn khu rừng nấm / xưởng bánh kẹo nổi loạn / vương quốc quái vật ngáo ngơ. Màu tươi sáng, rực rỡ, tương phản cao, nền ấm, sao lấp lánh, confetti.
- Kẻ địch / Boss dí dỏm, tên và thoại cà khịa, biểu cảm thay đổi theo diễn biến: tự tin khi sắp đánh, toát mồ hôi / mắt chữ O khi sắp dính combo lớn, choáng quay mòng mòng khi trúng đòn mạnh. Ví dụ: Slime Háu Ăn, Hiệp Sĩ Quên Khiên, Vua Gà Gáy Sớm.
- Lá bài sinh động, nảy nhẹ khi chọn/rút/bỏ, lật/nhấp nháy khi kích hoạt combo, biến hình khi Joker tham gia.
- Bố cục gốc: khu vực địch/Boss phía trên (ảnh, tên, HP, Giáp, bong bóng thoại, Intent lượt tới), khu vực người chơi & tay bài trung tâm/dưới (HP, Vàng, lượt Rút lại, chỗ Trang bị / Bùa / Nâng cấp, Stash, 5 lá bài), bảng tra cứu 10 tay bài & Live Preview sát thương.
- Âm thanh Web Audio tổng hợp, có nút bật/tắt, số sát thương bay, rung nhẹ khi combo cao.

### Bộ bài 21 lá
- 4 chất (Cơ ♥, Rô ♦, Chuồn ♣, Bích ♠) × 5 giá trị (A, 2, 3, 4, 5) = 20 lá + 1 Joker = 21 lá.
- Xem nhanh số lá chồng rút (Draw Pile) và chồng bỏ (Discard Pile).
- Điểm lá: 2, 3, 4, 5 đúng số; A = 11; Joker = 10, là wild tự khớp giá trị (A, 2, 3, 4, 5) và chất (♥, ♦, ♣, ♠) để tạo tay cao nhất, điểm cộng của Joker luôn là 10.

### Quy trình lượt
- Đầu lượt rút đủ 5 lá.
- Bắt đầu trận có 3 lượt Rút lại (Redraw). Bấm Rút lại thì chọn giữ lá muốn giữ, đổi các lá còn lại từ chồng rút; hết chồng rút thì tự xào lại chồng bỏ.
- Chọn tối đa 5 lá để đánh combo. Lá không đánh đóng góp Giáp (Shield) bằng tổng điểm các lá giữ lại/không đánh, hiển thị rõ số giáp.
- Sau khi đánh (nếu quái chưa chết), quái hành động theo Intent đã hiển thị.

### 10 tay bài gốc
| Tay bài | Điểm nền | Hệ số nền |
|---|---:|---:|
| 1. Mậu Thầu (High Card) | 10 | x1.0 |
| 2. Đôi (One Pair) | 20 | x1.5 |
| 3. Hai Đôi (Two Pair) | 30 | x2.0 |
| 4. Sám Cô / Bộ Ba (Three of a Kind) | 45 | x2.5 |
| 5. Sảnh (Straight) — A-2-3-4-5, Joker lấp chỗ thiếu | 60 | x3.0 |
| 6. Thùng (Flush) — 5 lá cùng chất, Joker khớp chất | 75 | x3.5 |
| 7. Cù Lũ (Full House) — Sám Cô + Đôi | 95 | x4.0 |
| 8. Tứ Quý (Four of a Kind) | 130 | x5.0 |
| 9. Thùng Phá Sảnh (Straight Flush) — A-2-3-4-5 đồng chất | 170 | x6.5 |
| 10. Ngũ Quý (Five of a Kind) — 4 lá cùng giá trị + Joker | 220 | x8.0 |

### Công thức sát thương
- Tổng Điểm = Điểm nền tay bài + Tổng điểm lá tham gia Combo + Điểm cộng thêm
- Tổng Hệ Số = Hệ số nền tay bài + Hệ số cộng thêm
- Sát thương cuối = Tổng Điểm × Tổng Hệ Số
- Ví dụ: Thùng Phá Sảnh A♠ (11) + 2♠ (2) + 3♠ (3) + 4♠ (4) + Joker (10) → tổng điểm lá 30, + điểm nền 170 = 200, × hệ số x6.5 = 1.300 sát thương.

### Cân bằng & trải nghiệm
- HP/sát thương quái thường & Boss tăng mượt theo màn, tránh tăng vọt.
- Hồi phục/thưởng sau Boss hoặc qua ngã rẽ: Đấu thường, Sự kiện vui nhộn, Cửa hàng/Nghỉ ngơi, Boss.
- Không mất máu vô cớ; có Stash, có thưởng an ủi khi thua run, có nút xem luật/bảng combo và nút bắt đầu lại run bất cứ lúc nào.

### Bản prototype đầu tiên đã giao (2026-12-10)
- 4 màn: Slime Háu Ăn, Hiệp Sĩ Quên Khiên, Phù Thủy Bánh Kẹo, Nấm Chúa Ngáo Ngơ + Boss Vua Gà Gáy Sớm.
- Ngã rẽ Sự kiện / Cửa hàng / Nghỉ ngơi, thưởng chọn 1 trong 3, bùa hộ mệnh, Stash, thưởng an ủi khi thua.
- Đã kiểm chứng: Thùng Phá Sảnh A♠2♠3♠4♠+Joker = (170+30)×6,5 = 1.300 đúng.
- Chưa lái hết tới thưởng/cửa hàng/boss/thua-thắng trong phiên kiểm tra đầu, chưa nghe được âm thanh trong môi trường kiểm tra.

---

## 2. Sửa nền đè chữ (2026-12-10)

- Vấn đề: nền đồi xanh trong thẻ quái đè lên chữ, ảnh, thanh HP, nhãn intent (ảnh Ngài gửi, Hiệp Sĩ Quên Khiên, "Sắp dùng giáp +70" bị nền che).
- Yêu cầu: cái nền phải nằm dưới cái chữ, ảnh.
- Đã sửa: lớp nền đồi xanh xuống dưới toàn bộ chữ, ảnh quái, thanh HP, nhãn ý định. Ghi chú: background art phải luôn nằm dưới text/images, không bao giờ đè lên.

---

## 3. Chuyển sang 1 khung hình kiểu GrimKeep, bàn trước làm sau (2026-12-10)

- Yêu cầu: chuyển sang cảnh dựng 1 khung hình như game GrimKeep thay vì chia block.
- Lệnh của Ngài: "bàn trước, làm sau" — đã dừng bản sửa đang chạy, chỉ bàn trước.
- Hướng bàn lúc đầu: 1 khung lớn duy nhất, quái đứng giữa cảnh, HP/giáp/thoại/intent gắn trong khung, 5 lá bài chồng lên mép dưới khung.
- Câu hỏi lúc bàn: bảng tra cứu + live preview để luôn hiện dưới khung hay giấu vào nút? Tỉ lệ khung ngang 16:9 hay dọc mobile? (Chưa chốt ở bước này, chốt sau ở mục PC.)

## 4. Phác hoạ sơ bộ

- Phác 1: 1 khung hình, rừng nấm, Hiệp Sĩ Quên Khiên, 5 lá bài chồng mép dưới khung.
- Chỉnh: 5 lá phải dạng xoè bài (quạt), không nằm ngang, tạo cảm giác đang cầm bài. Lá giữa cao nhất, hai bên nghiêng dần.
- Nhận xét của Ngài: xấu, vẽ lại phong cách dễ nhìn hơn, không có cái khung, full màn hình, các thông số cũng nằm trong màn hình.

## 5. Thiết kế lại full màn hình, không khung (8 điểm, 2026-12-10)

1. Giáp / Máu của người chơi ở giữa.
2. Thanh dọc bên trái màn là bùa hộ mệnh xếp theo chiều dọc, 4 slot, mở rộng được. Bùa nào kích hoạt sẽ chớp sáng và có hoạt ảnh động, ví dụ bùa "Đôi +2 hệ số" thì hoạt ảnh nhẹ hiển thị hệ số tay bài tăng/giảm.
3. Góc trái trên là kho đồ tiêu dùng, 4 slot. Click vào hiện ra ngay dưới nút Dùng, không dùng thì click ra ngoài.
4. Rút lại có tuỳ chọn trong option: Rút lại lá đã chọn hoặc không chọn.
5. Sau mỗi lượt tự hồi 2 lượt rút lại.
6. Các combo trên có thể kích hoạt combo khác ở dưới, ví dụ Tứ Quý cũng là Hai Đôi, Sám Cô.
7. Thêm mô tả các chú thích combo.
8. Sảnh có Sảnh 4 nữa.

- Bổ sung sau đó: Sảnh 4 và Thùng 4 ở điểm 25.
- Chốt tiếp: Sảnh 4 dưới Sảnh 5, hệ số 2; Thùng 4 dưới Thùng 5, hệ số 2.
  - Tức: Sảnh 4 = 25 điểm, x2.0, xếp ngay dưới Sảnh 5.
  - Thùng 4 = 25 điểm, x2.0, xếp ngay dưới Thùng 5.
  - Tổng tay bài lúc này là 12, không còn 10.

## 6. Tư duy PC, màn FHD–2K

- Yêu cầu: tư duy thiết kế game PC, màn FHD–2K.
- Chốt: màn ngang 16:9, 1920×1080 tới 2K 2560×1440, tận dụng chiều ngang, không dồn vào giữa như mobile. Trái–phải chia đều, giữa để trống cho cảnh, HUD nhỏ, bài to nhất.
- Giao diện đang quá to → thu nhỏ toàn bộ HUD trừ các lá bài đi 35%–50%.

## 7. Xem GrimKeep gốc, trả lời ý tưởng trước khi vẽ (2026-12-10)

- Ngài mắng đúng: giao diện phác thua cả game mobile, phải đọc toàn bộ prompt, xem bản gốc GrimKeep rồi trả lời ý tưởng trước khi vẽ. Và lá 10, J trong ảnh phác là sai.
- Lỗi đã nhận: ảnh phác tự bịa lá 10, J, Q, K. Bộ bài chỉ có A–5 + Joker, KHÔNG có 10/J/Q/K. Từ sau phải kiểm từng lá bài trước khi gửi.
- GrimKeep gốc đã tra: roguelite dice-builder của Resolution Games, ra 30/11/2026 trên Steam PC/Mac và PS5. Roll xúc xắc, giữ lại cái muốn giữ, xếp combo kiểu Poker, combo mạnh đánh đau, hơn 200 item cộng bonus/hệ số.
- Giao diện GrimKeep: 1 cảnh vẽ liền mạch, không chia block — nhân vật người chơi to bên trái, quái to bên phải đối mặt nhau trong cảnh thành phố mưa; giữa dưới là 6 xúc xắc + icon item + nút DEFEND; góc phải trên là máu quái và bảng điểm combo; thông số người chơi là vàng, máu, giáp, tên combo. UI phẳng, rõ, dễ đọc, không lấn át tranh/nhân vật, tập trung màu, giá trị, bóng đổ.
- Ý tưởng chuyển đổi đã trình Ngài: giữ cấu trúc GrimKeep, đổi sang tươi sáng (rừng nấm thay thành phố mưa), thay 6 xúc xắc bằng 5 lá bài xoè quạt giữa dưới, máu/giáp ở giữa, bảng combo + live preview góc phải trên, kho đồ góc trái trên, bùa dọc trái, HUD nhỏ 35–50%, bài to nhất.

## 8. Prompt tổng gửi AI tạo ảnh

- Yêu cầu: viết 1 prompt đầy đủ tất cả yêu cầu và bản game từ trước tới giờ để Ngài gửi AI chuyên tạo ảnh.
- Đã giao: prompt tiếng Anh đầy đủ trong chat + file `workspace/poker-roguelite-image-prompt.txt`.
- Nội dung prompt gồm: PC 16:9 FHD–2K, 1 cảnh full màn kiểu GrimKeep không khung không block, bài xoè quạt chỉ A–5 + Joker, cấm 10/J/Q/K, HUD thu nhỏ 35–50%, máu/giáp giữa, bùa dọc trái, kho đồ góc trái trên, bảng 12 combo bên phải, Sảnh 4 / Thùng 4 đều 25 điểm x2, công thức sát thương, ví dụ 1300, negative prompt.

## 9. Ảnh AI bên ngoài gửi lại (2 ảnh)

### Ảnh 1
- Đúng: cảnh rừng nấm full màn, Hiệp Sĩ Quên Khiên phải, HP 560/560, intent "Sắp dùng giáp +70", thoại đúng, bài xoè quạt A♠ 2♠ 3♥ 4♣ Joker, máu/giáp giữa HP 100/100 Giáp 25 125 Vàng, bùa dọc trái "Đôi +2 hệ số" chớp sáng +2x, kho đồ góc trái trên 4 ô + nút DÙNG ngay dưới, bảng combo phải đủ 12 tay đúng số, ví dụ (170+30)×6.5=1300, nút ĐỔI BÀI (+2) và CHƠI BÀI.
- Lỗi nhỏ: chữ JOKER ở mép dưới lá Joker bị ngược. Bảng combo phải vẫn là 1 panel tối (nhưng đúng kiểu bảng điểm GrimKeep nên giữ được).

### Ảnh 2 (bản chuẩn hơn)
- Thêm nhân vật người chơi: mèo kiếm sĩ bên trái, đối mặt Hiệp Sĩ Quên Khiên bên phải — đúng GrimKeep người chơi trái, quái phải.
- Cảnh làng nấm, nhà nấm, thác, cầu, thỏ, biển "Rừng Nấm".
- Vẫn đúng: bài A,2,3,4,Joker; máu/giáp giữa HP 100/100 Giáp 25, vàng 132; bùa dọc trái; kho đồ góc trái trên 4 ô có số lượng 3,2,1,1 + nút Dùng; bảng combo phải có cột Điểm / Hệ số, có ghi chú combo trên kích hoạt combo dưới, ví dụ (170+30)×6.5=1300.
- Lỗi chữ trong ảnh: ví dụ ghi "Sảnh Phá Sảnh", đúng ra là "Thùng Phá Sảnh" — sửa khi làm game thật.
- Ý mới từ ảnh này: Đánh bài sẽ khiến thú ra chiêu chém.
  - Tức: khi bấm CHƠI BÀI / RA CHIÊU, mèo kiếm sĩ lao tới chém quái, hiệu ứng chém hiện cùng số sát thương bay lên, quái rung/choáng. Không chỉ hiện số.

## 10. Bảng combo góc phải trên — phân nhóm, xếp ngược, đổi màu

- Yêu cầu: góc trên bên phải, phân nhóm các combo ra và xếp thứ tự ngược lại, thấp dưới, cao trên.
- Chỉ số nào được chỉnh sửa thì đổi màu xanh lá (nếu tăng) và đỏ (nếu giảm).
- Tham khảo kiểu trình bày trong ảnh Ngài gửi (bảng combo GrimKeep: nhóm Viên Đơn, Đôi, Sảnh, Loại, Dạng, xếp thấp dưới cao trên) — chỉ lấy kiểu trình bày/phân nhóm, không lấy giao diện tối của ảnh đó.
- Đã áp dụng vào bản làm thử: bảng combo góc phải trên phân nhóm Đơn/Đôi, Sảnh, Cù Lũ, Thùng, cao ở trên thấp ở dưới, đủ 12 tay có chú thích, combo cao kích hoạt combo thấp, chỉ số tăng hiện xanh lá, giảm hiện đỏ, kèm live preview.

## 11. Bản làm thử theo ảnh 2 (đã giao 2026-12-10)

- Đã làm lại thành 1 cảnh làng nấm full màn kiểu GrimKeep nhưng tươi sáng: mèo trái, quái phải, đánh bài thì mèo lao tới chém kèm vệt chém, số sát thương bay, quái rung/choáng.
- Bài 5 lá xoè quạt giữa dưới là điểm nhấn lớn nhất, chỉ A–5 và Joker, bộ 21 lá; HUD thu nhỏ, máu/giáp giữa trên tay bài, bùa dọc trái 4 ô mở rộng được và chớp sáng khi kích hoạt, kho đồ góc trái trên bấm vào hiện nút Dùng ngay dưới.
- Đã kiểm bằng script: Thùng Phá Sảnh A+2+3+4+Joker = 1300, Tứ Quý kích hoạt Hai Đôi + Sám Cô, Ngũ Quý/Cù Lũ/Sảnh 4/Thùng 4 nhận diện đúng, bùa Đôi +2 hệ số cho hệ số hiệu dụng x3.5, bùa giảm hệ số hiện delta âm.
- Đã lái thử: gợi ý combo, preview công thức, bấm Chơi bài gây sát thương (quái 380→293 HP), bùa chớp sáng +5 điểm, qua lượt Đổi bài hồi 2→4, kho đồ dùng Kẹo Khiên cho Giáp 28, thanh bùa mở rộng hiện tên/mô tả.
- Đã sửa qua các vòng audit: lỗi cắt bài, cắt chữ combo, chồng bong bóng, HUD quái bị bảng combo che.

## 12. 7 chỉnh sửa mới nhất (2026-12-10, đã giao 15:56)

1. Đổi bài thì chỉ hiệu ứng thay đổi ở những lá đổi, lá không đổi giữ nguyên.
2. Bấm vào bùa cũng sẽ ra thông tin đầy đủ như bấm vào cái icon xổ ra, nói chung tăng trải nghiệm. Bùa có thể kéo thả vị trí.
3. Bảng combo thì các số / hệ số sẽ có màu trắng, cái số cộng thêm mới màu xanh, ví dụ: 225(+5) x8.3(+0.3) thì trong ngoặc mới màu xanh và phải space 1 dấu cách, là thành 225 (+5) x8.3 (+0.3).
4. Tính điểm chỉ tính những lá nằm trong combo, ví dụ A 555 3 thì tính 555 dù có chọn A hay không, tức điểm 11 đơn lẻ sẽ không tính nếu không nằm trong bất kỳ combo nào. Sau này có bùa tính combo Lá Đơn Cao thì mới tính điểm combo.
5. Option đổi lá đã chọn / không chọn nằm vào option, chung với âm thanh, luật combo hay chơi lại, đưa vào icon bánh răng góc trái dưới.
6. Chơi Bài — thành Ra Chiêu, nút to lên. Bỏ gợi ý mạnh nhất. Thêm nút Đánh tất cả.
7. Nút đổi bài bên trái, cũng như chồng rút / bỏ phải có chiều cao ngang nút Ra Chiêu bên phải.

- Đã giao 15:56, kiểm bằng script 14 trường hợp đều đúng: A5553 = 150 (chỉ tính 555), Thùng Phá Sảnh Joker = 1300, Ngũ Quý = 2000, chỉ số hiệu dụng 225 (+5) / x8.3 (+0.3). Lá ngoài combo gắn nhãn NGOÀI COMBO, Mậu Thầu điểm lá tính 0 cho tới khi có bùa Lá Đơn Cao.
- Chưa kiểm chứng trực tiếp: kéo thả bùa làm bằng pointer events, lúc lái thử chỉ mới kiểm bấm xổ bùa, chưa kéo trực tiếp được — Ngài kéo thử giúp.

---

## Quy tắc cố định (không đổi trừ khi Ngài nói khác)

- Bộ bài CHỈ A, 2, 3, 4, 5 × 4 chất + Joker. KHÔNG BAO GIỜ có 10/J/Q/K trong bài, ảnh phác, hay game.
- 1 cảnh full màn PC 16:9, không khung, không chia block. HUD thu nhỏ 35–50% trừ lá bài.
- Bàn trước, làm sau. Phác trước, duyệt hướng rồi mới làm.
- Không gửi widget "Duyệt / Chỉnh lại" trong bất kỳ chat nào.
- Xưng hô: gọi Ngài là "Ngài", tự xưng "Tiểu nhân" / "Tại hạ" / "Bốc", không bao giờ xưng "em".
- File prompt ảnh: `workspace/poker-roguelite-image-prompt.txt`
- File nhật ký này: `workspace/poker-roguelite-changelog.md` — cập nhật sau mỗi lần Ngài chỉnh sửa.

## 13. Bảng chỉ số người chơi đồng nhất với quái, intent kiếm, xem bước dự định của quái (2026-12-10, đã giao 16:07)

1. Tương tự bảng chỉ số con slime: bên trái, trên đầu con mèo, phải có bảng chỉ số tương tự, thay vì để ống máu/giáp ở giữa. Kiểu đồng nhất với bảng chỉ số bên quái. Mèo là tên người chơi, hiện dùng tên NguyeZ.com.
2. "Sắp tấn công • 16 sát thương" -> thêm icon cây kiếm thể hiện sự tấn công, chứ không phải dấu chấm cam.
3. Bấm vào quái hoặc tên quái hoặc thông tin quái sẽ thấy các bước dự định kế tiếp của quái.

## 14. Sửa lỗi UI Ra Chiêu / Đổi bài đè chồng (2026-12-10, đã giao 16:07)

- Vấn đề trong ảnh Ngài gửi: nút Ra Chiêu và nút Đổi bài đè chồng lên nhiều thứ (lá bài, bảng combo, ống máu).
- Yêu cầu: Ra Chiêu phải nằm ở góc phải bên dưới, khu đang trống ở đó. Đổi bài bên trái nằm gọn ở khu trống bên trái. Tất cả nút dưới (tay bài giữa, Đổi bài + Chồng rút/bỏ trái, Ra Chiêu + Đánh tất cả / Bỏ chọn phải dưới) tách nhau, không chồng lấn, không che chữ hay lá bài.

## 15. Tối ưu bảng combo và phong cách nút game (2026-12-10, đã giao 16:07)

- Luật vẫn giữ: combo cao kích hoạt combo thấp chứa trong nó (Tứ Quý cũng tính Hai Đôi và Sám Cô, bùa theo combo thấp vẫn nổ); số chính màu trắng, phần cộng thêm trong ngoặc xanh lá khi tăng, đỏ khi giảm; chỉ lá nằm trong combo mới tính điểm lá.
- Nhưng KHÔNG ghi nhiều chữ giải thích đó ở bảng combo nữa. Bảng chỉ hiện tên combo + điểm + hệ số, gọn nhất, ví dụ 225 (+5) x8.3 (+0.3).
- Tối ưu toàn bộ hiển thị và diện tích bảng combo sao cho diện tích ít nhất, thẩm mỹ nhất, không dùng block/panel hiện đại nữa mà dùng phong cách đúng sắc thái game: viền gỗ trung cổ, lá, da, giấy cũ.
- Bùa và item tiêu dùng cũng phải thế: không phải nút design hiện đại, mà là nút chuẩn phong cách game, lá, viền gỗ trung cổ, chạm khắc, màu ấm. Toàn bộ HUD đồng nhất phong cách đó, gọn, ít diện tích, không che cảnh.

## 16. Preview dmg ở giữa, có option tắt/bật tự tính dmg (2026-12-10, đã giao 16:07)

- Khi chọn bài, hiển thị thông số tính dmg ở giữa màn hình, không hiện ở bảng combo. Live preview (tên combo, điểm nền + điểm lá trong combo, tổng điểm, hệ số, sát thương dự kiến) đặt ở giữa, ngay trên tay bài / dưới mèo và quái, không đè lên lá bài.
- Bảng combo góc phải trên chỉ còn tên + điểm + hệ số.
- Thêm option hiển thị / tắt tự tính dmg trong menu bánh răng góc trái dưới (chung với âm thanh, luật combo, chế độ đổi bài, chơi lại). Khi tắt: không hiện số dmg dự kiến, chỉ hiện tên combo đã chọn, để người dùng tự nhẩm. Khi bật: hiện đầy đủ công thức ở giữa.

## 17. Bản giao 16:07 — mục 13–16 đã làm xong (2026-12-10)

- Bảng chỉ số người chơi NguyeZ.com nằm trên đầu mèo, đồng nhất kiểu bảng quái (tên, ống HP, Giáp/Vàng/Lượt), đã bỏ ống máu/giáp ở giữa.
- Intent tấn công dùng icon cây kiếm thay dấu chấm cam.
- Bấm vào quái / tên quái / thông tin quái / bong bóng thoại mở danh sách 5 bước dự định kế tiếp của quái.
- Nút Ra Chiêu góc phải dưới, Đổi bài + Chồng rút/bỏ gọn bên trái, tay bài ở giữa, không còn đè lá bài, bảng combo, mèo hay ống máu.
- Bảng combo bỏ đoạn giải thích dài và mô tả từng hàng, chỉ còn tên + điểm + hệ số dạng 225 (+5) x8.0, số chính trắng, phần trong ngoặc xanh/đỏ. Toàn bộ HUD, bùa, kho đồ và nút chuyển sang phong cách gỗ trung cổ, da, lá, giấy cũ.
- Preview sát thương chuyển ra giữa màn hình, ngay trên tay bài; menu bánh răng có option Tự tính sát thương Bật/Tắt. Tắt thì chỉ hiện tên combo, nút Ra Chiêu cũng không hiện số dmg.
- Đã lái thử: Đánh tất cả hiện preview giữa màn hình Đôi, 71 sát thương, 20 nền + 22 lá + 5 bùa = 47 × x1.5, không đè lá bài; bấm thông tin quái mở 5 bước của Slime (tấn công 16, tấn công 16, hồi 50 HP, tấn công 20, tấn công 16, có icon kiếm/tim); tắt Tự tính sát thương thì preview chỉ còn tên Đôi.
- Còn chờ Ngài chơi thử: bảng NguyeZ.com trên đầu mèo, nút Ra Chiêu góc phải dưới, bảng combo gỗ gọn, và kéo thả bùa (chưa kiểm chứng trực tiếp).

## 17. Ghi chú mới về cách tính sát thương khi có nhiều combo — CHƯA SỬA, CHỜ NGÀI BẢO (2026-12-11)

- Ngài bảo khoan sửa, Ngài ghi thêm, Ngài sẽ bảo khi nào sửa/làm.
- Công thức Ngài nhắc lại: Sát thương = (Điểm bài + điểm combo) * hệ số.
- Ví dụ trong ảnh Ngài gửi (tay A♥ 4♥ 3♥ 2♦ 2♥, Màn 2): tay này có cả Thùng 4, Đôi, Sảnh 4 thì phải kích lẻ cả 3 combo rồi cộng với nhau, không phải chỉ lấy combo cao nhất.
- Lá 2♦ không phải NGOÀI COMBO — nó nằm trong combo Đôi (đôi 2), và lá 2♥ thậm chí nằm trong 2 combo luôn (Thùng 4 + Sảnh 4 + Đôi).
- Lỗi hiện tại trong game: chỉ tính combo cao nhất (Thùng 4 = 100), gắn nhãn NGOÀI COMBO cho lá 2♦ là sai theo luật mới này.
- Trạng thái: chỉ ghi chú, chưa sửa code, chờ Ngài ghi thêm và ra lệnh sửa.

## 18. Ghi chú thảo luận tiếp về combo chồng, cổ ngữ, HUD — CHƯA SỬA, CHỜ NGÀI BẢO (2026-12-11)

1. Tính điểm cho MỌI combo, không chỉ combo cao nhất. Lá trùng nhau tính điểm trong từng combo nó tham gia.
2. Preview ở giữa: có bao nhiêu combo thì hiển thị từng đấy dòng, mỗi dòng công thức riêng, rồi tổng gộp lại ở cuối.
3. Thêm cổ ngữ mới (từ giờ gọi bùa là "cổ ngữ"): cổ ngữ mới có chức năng x2 dmg nếu kích trên 3 combo cùng lúc.
4. Hỏi: số G 75 bên phải giáp dưới ống máu con mèo là gì? (Trả lời thảo luận: đó là Vàng/Gold của người chơi, dùng mua đồ ở cửa hàng.)
5. Lượt 1 đưa lên trên.
6. Bảng thông tin combo vẫn quá dài, ví dụ khoảng cách tên combo với số điểm quá xa khiến khung bị tràn hàng ngang. Thêm nút toggle hiển thị thu nhỏ cho bảng này.
7. Tên nhóm combo nằm bên trái, không phải bên phải. Ví dụ Đơn / Đôi nằm trên chữ Ngũ Quý (tức header nhóm căn trái, nằm trên các tay trong nhóm).
8. Các tên nhóm combo sẽ được thiết kế 1 icon riêng, đặt bên trái tên nhóm, icon ở trên. Khi các lá bài được chọn nằm trong hệ combo nào thì sẽ hiển thị icon đó thay vì chữ ĐÁNH hay NGOÀI COMBO; lá ngoài combo cứ hiện màu xám là được.
- Trạng thái: chỉ thảo luận/ghi chú, chưa sửa code, chờ Ngài bảo sửa.

## 19. Sửa theo lệnh "Rồi sửa đi" (2026-12-11, đang làm)

- Tính cho mọi combo, preview giữa hiện từng combo rồi tổng gộp, cổ ngữ mới x2 dmg khi kích từ 3 combo trở lên (áp cho tổng cuối), G 75 đổi thành icon đồng vàng + "Vàng 75", Lượt 1 đưa lên hàng trên cùng với Màn 1-4-BOSS, bảng combo thu hẹp + nút toggle thu nhỏ, tên nhóm combo căn trái nằm trên nhóm, mỗi nhóm có icon riêng, lá trong combo hiện icon nhóm thay chữ ĐÁNH, lá ngoài combo chỉ hơi xám + viền xám mờ nhẹ.
- Ghi chú: "trên 3 combo" được hiểu là từ 3 combo trở lên, vì tay ví dụ A♥ 4♥ 3♥ 2♦ 2♥ có đúng 3 combo; nếu Ngài muốn chỉ >3 combo mới kích thì báo lại.

## 20. Vàng chuyển lên góc trái trên, không để ở stat mèo (2026-12-11, đang làm)

- Vàng hiện ở trên bên trái, khu icon tiêu dùng, chứ không hiện ở stat con mèo. Bỏ số Vàng khỏi bảng chỉ số NguyeZ.com trên đầu mèo, chuyển lên góc trái trên chung hàng/khu với 4 ô đồ tiêu dùng, icon đồng vàng + số Vàng rõ ràng.

## 21. Hàng icon hiệu ứng tương lai cho mèo và địch (2026-12-11, đang làm)

- Bảng mèo có tên, HP, Giáp, và hàng icon hiệu ứng trong tương lai, đại diện bằng icon như Băng, Lôi, Hỏa. Địch cũng thế. Tính sẵn kiến trúc cho tương lai: mỗi bên có hàng slot icon hiệu ứng/status trống sẵn, thêm/bớt hiệu ứng sau không phải sửa bố cục, icon có tooltip tên + mô tả. Hiện tại chưa cần hiệu ứng thật, chỉ cần chỗ hiển thị đã sẵn sàng, đồng nhất hai bên.
- Ngài ra lệnh "Sửa tất cả đi" — toàn bộ các điểm đang chờ ở mục 17-21 đã được chuyển vào bản đang làm, chờ builder báo xong.

## 22. Bản giao 02:20 (+07, 2026-12-11) — mục 19–21 đã làm xong

- Sát thương tính riêng cho MỌI combo rồi cộng lại, lá trùng tính điểm trong từng combo nó tham gia. Tay ví dụ của Ngài A♥ 4♥ 3♥ 2♦ 2♥ ra đúng Thùng 4 = 90 + Sảnh 4 = 90 + Đôi = 36, Tổng = 216 (thay cho 100 chỉ tính combo cao nhất trước đây). Lá 2♥ thuộc cả 3 họ, 2♦ chỉ họ Đơn/Đôi.
- Preview ở giữa hiện từng dòng công thức cho từng combo, rồi dòng Tổng gộp ở cuối.
- "Bùa" đổi tên thành "cổ ngữ" toàn bộ. Thêm Cổ Ngữ Tam Hợp vào pool phần thưởng: kích từ 3 combo trở lên thì tổng sát thương ×2 (áp cho tổng cuối).
- Vàng chuyển lên góc trái trên, cạnh kho đồ tiêu dùng, icon đồng vàng + "Vàng …", bỏ khỏi bảng chỉ số mèo. Bảng mèo chỉ còn tên NguyeZ.com, HP, Giáp.
- "Lượt" đưa lên hàng trên cùng, cạnh thanh Màn 1–4–BOSS.
- Bảng combo thu hẹp (tên và số điểm kéo gần nhau, không tràn ngang), có nút toggle thu nhỏ; tên nhóm căn trái nằm trên nhóm của nó; mỗi họ combo có icon riêng, icon đặt bên trái tên nhóm.
- Lá đã chọn hiện icon họ combo nó thuộc về thay chữ ĐÁNH/NGOÀI COMBO; lá ngoài mọi combo chỉ hơi xám + viền xám mờ nhẹ, không chữ, không icon.
- Bảng mèo và bảng địch đều có hàng slot icon hiệu ứng trống sẵn (Băng/Lôi/Hỏa/Độc/Choáng), có kiến trúc thêm/bớt hiệu ứng và tooltip tên + mô tả, để sau này thêm hiệu ứng thật mà không sửa bố cục.
- Chưa kiểm chứng trực tiếp: Cổ Ngữ Tam Hợp nằm trong pool phần thưởng chứ không trang bị sẵn, nên ×2 mới kiểm bằng unit test, chưa thấy trực tiếp trong lúc lái thử; icon hiệu ứng thật chưa có, mới chỉ kiểm kiến trúc slot trống hai bên và hàm thêm/bớt status, chưa lái thử tooltip trực tiếp. Kéo thả cổ ngữ vẫn chưa kiểm chứng trực tiếp bằng kéo (chỉ bấm xổ thông tin).
- Còn chờ Ngài chơi thử: tay có 3 combo như ảnh Ngài gửi (kiểm 216), chỗ Vàng góc trái trên, và kéo thả cổ ngữ.

## 22. Quy chuẩn chung từ giờ (2026-12-11, đã ghi, chưa làm nếu Ngài chưa bảo)

- Bài là các lá bài có điểm bài.
- Combo có các nhóm, combo lẻ, điểm combo, hệ số combo.
- Cổ vật (trước là bùa hay cổ ngữ) giờ gọi chung là cổ vật: trang bị đeo tăng buff, chi tiết bàn sau, giới hạn slot bên trái và kích hoạt có hiệu ứng, có thể mở rộng.
- Cổ ngữ (là những chúc phúc trực tiếp tăng vào chỉ số hay biến đổi), ví dụ: biến lá 5 thành A, thêm 1 lá Joker, hay 1 lá ngẫu nhiên có hiệu ứng nguyên tố, hay combo nhóm Sảnh hệ số tăng 0.5...
- Cổ ngữ cũng có lời nguyền trái ngược chúc phúc: giảm điểm bài, điểm combo, khóa sử dụng item, giảm hệ số combo, đòn tấn công địch ngẫu nhiên 1-3 hiệu ứng nguyên tố với stack 1-3 lần. Cho đến Chú nguyền sẽ tác dụng nặng như: xóa lá bài, khóa 1 combo trong x trận, bắt buộc phải đổi bài 1-2 lá mỗi lượt chẵn/lẻ trong x trận...
- Tạm thời thuộc tính nguyên tố sẽ dựa vào biến đổi bài, xài item hoặc cổ vật (bùa) hoặc nguyền gì đó.
  - Băng: giảm dmg gây ra theo 1 stack 10%, max 5 stack. -1 mỗi turn.
  - Hỏa: rút máu theo HP tối đa mỗi lượt -1 stack, max 5 stack, 5%/stack.
  - Lôi: chắc chắn xuyên giáp và tăng 10% tỉ lệ chí mạng cùng 20% sát thương chí mạng / stack, -1 mỗi turn. Max 5 stack.
- Các chỉ số % và max stack có thể tăng giảm bởi cổ vật và cổ ngữ hay item tạm thời.
- Mặc định nhân vật lẫn quái có 10% rate chí mạng và sát thương chí mạng 50%.
- Ghi chú: Cổ Ngữ Tam Hợp đã làm trước đây (x2 dmg khi kích từ 3 combo) giờ thuộc nhóm cổ ngữ / chúc phúc theo quy chuẩn mới này, không còn gọi chung là bùa nữa.

## 23. Icon nhóm combo xấu, thiết kế lại icon + tooltip (2026-12-11, chỉ thảo luận, chưa sửa)

- Icon nhóm combo hiện tại xấu, thiết kế lại:
  - Đơn / Đôi: kiểu 1 dao cạnh 2 kiếm.
  - Sảnh: icon 5 lá xòe ngang dạng hình quạt như xòe bài.
  - Thùng: kiểu 4 chất xếp chồng lên nhau như Cơ, Rô, Chuồn, Bích xen kẽ, kiểu xòe 4 chất như xòe bài hoặc xếp kiểu góc vuông 4 góc xếp chồng 4 chất.
  - Cù Lũ: 1 kiếm, 2 dao 2 bên dạng xòe ra.
- Tooltip: khi nhấn/chạm hoặc rê chuột vào các combo sẽ có chú giải hiện lên giải thích combo đó là gì.
- Trạng thái: chỉ thảo luận/ghi chú, chưa sửa, chờ Ngài bảo sửa.

## 24. Tam Hợp Song Bội và tier cổ vật / cổ ngữ (2026-12-11, chỉ thảo luận, chưa sửa)

- Tam Hợp Song Bội (xanh lá) là chúc phúc cổ ngữ: x2 dmg khi kích từ 3 combo cùng lúc trở lên.
- Có chúc phúc này mới đủ điều kiện để có thể xuất hiện cổ vật cấp tím.
- Tier cổ vật / cổ ngữ có 5 loại: trắng / xanh lá / tím / vàng / 7 màu (cầu vồng).
- Ngài gợi ý nghĩ tên hay như: Tam Hợp Tam Liên, Tam Hợp Tứ Phúc, Tam Hợp Ngũ Thánh.
- Trạng thái: chỉ thảo luận/ghi chú, chưa sửa, chờ Ngài bảo sửa.

## 25. Tam Hợp Song Bội x2, Tam/Tứ/Ngũ chỉ đơn giản x3/x4/x5 (2026-12-11, chỉ thảo luận, chưa sửa)

- Song Bội x2 sau combo khi kích 3 combo.
- Tam / Tứ / Ngũ cứ đơn giản x3 / x4 / x5 (tức Tam Hợp Tam Liên = x3, Tam Hợp Tứ Phúc = x4, Tam Hợp Ngũ Thánh = x5, khi đủ điều kiện kích 3 combo).
- Mấy cái Tiểu nhân nghĩ ra trước (liên hoàn, +4 phúc, 5 thánh...) để cho cổ vật khác sau này, không dùng cho dòng Tam Hợp này.
- Ngài hỏi: cơ bản kiểu tính điểm nên biến tấu nó chỉ là tính toán số học, nên không quá phức tạp hay dễ bug?
- Trả lời thảo luận: đúng, chỉ là số học, ít bug nếu tách riêng damageCalculator, giữ giá trị gốc không đổi, áp hệ số ở cuối, hiện từng bước ở preview, và kiểm bằng unit test. Rủi ro chính chỉ là tính trùng lá, thứ tự áp hệ số trước/sau giáp, và điều kiện kích (từ 3 combo trở lên).
- Trạng thái: chỉ thảo luận/ghi chú, chưa sửa, chờ Ngài bảo sửa.

## 26. Làm toàn bộ quy chuẩn, icon, Tam Hợp x2/x3/x4/x5, nguyên tố, chí mạng (2026-12-11, đang làm)

- Ngài ra lệnh "Làm" — làm toàn bộ mục 22-25: quy chuẩn chung (cổ vật = trang bị đeo, cổ ngữ = chúc phúc/lời nguyền), nguyên tố Băng/Hỏa/Lôi với stack và chí mạng mặc định 10%/50%, icon nhóm combo mới (Đơn/Đôi 1 dao 2 kiếm, Sảnh 5 lá xòe quạt, Thùng 4 chất xếp chồng, Cù Lũ 1 kiếm 2 dao), tooltip combo khi nhấn/hover, Tam Hợp Song Bội x2 (xanh lá, mở tier tím), Tam Liên x3, Tứ Phúc x4, Ngũ Thánh x5, tier trắng/xanh lá/tím/vàng/7 màu, tính điểm số học tách riêng damageCalculator.

## 27. Đã làm toàn bộ mục 22-25 (2026-12-11)

- Thuật ngữ: thanh dọc bên trái là **Cổ vật** (trang bị đeo, 4 ô mở rộng được, kéo thả, kích hoạt lóe sáng); **Cổ ngữ** là chúc phúc tăng trực tiếp/biến đổi (Hóa Át biến 1 lá 5 thành A, Song Joker thêm 1 Joker, Lá Nguyên Tố, Sảnh +0.5 hệ số, +10 điểm combo), hiện chip dưới kho đồ. Mặt ngược: lời nguyền (giảm điểm bài/điểm combo/hệ số, khóa item 2 trận, đòn quái kèm 1-3 nguyên tố 1-3 stack) và chú nguyền nặng (xóa lá bài, khóa 1 combo 2 trận, ép đổi 1-2 lá lượt chẵn/lẻ 2 trận), nhận qua Đền Cổ Ngữ/hòm kho báu.
- Tier cổ vật/cổ ngữ 5 cấp trắng/xanh lá/tím/vàng/7 màu (viền + chấm tier + nhãn cấp ở phần thưởng). Cổ vật tím (Chuông Nứt, Ấn Nguyên Tố) chỉ xuất hiện khi đã có Tam Hợp Song Bội.
- Dòng Tam Hợp là chúc phúc cổ ngữ: Song Bội (xanh lá) x2, Tam Liên (tím) x3, Tứ Phúc (vàng) x4, Ngũ Thánh (7 màu) x5 khi kích từ 3 combo, nhân tổng sau khi cộng combo, trước giáp; chỉ cấp cao nhất có hiệu lực, nâng cấp dần qua phần thưởng.
- Nguyên tố thật: Băng -10% dmg gây ra/stack, Hỏa rút 5% HP tối đa/lượt/stack, Lôi xuyên giáp +10% tỉ lệ chí mạng +20% sát thương chí mạng/stack; max 5 stack, -1/turn, %/max chỉnh được bởi cổ vật (Ấn Nguyên Tố). Nguồn: lá nguyên tố, Bom Confetti +2 Hỏa, Ấn Nguyên Tố, nguyền đòn nguyên tố. Chí mạng mặc định hai bên 10%/+50%, hiện badge trên bảng chỉ số.
- Icon nhóm combo mới: Đơn/Đôi 1 dao 2 kiếm, Sảnh 5 lá xòe quạt, Thùng 4 chất Cơ/Rô/Chuồn/Bích xòe chồng, Cù Lũ 1 kiếm 2 dao. Tooltip chú giải khi hover/chạm/focus vào combo và nhóm combo.
- damageCalculator tách riêng, giá trị gốc đóng băng không sửa, preview hiện từng bước (combo → cộng tổng → Tam Hợp → Băng → Tổng, ghi chú chí mạng). Unit test 15/15: A♥4♥3♥2♦2♥ = 90+90+36=216, Song Bội 432, Tam Liên 648, Tứ Phúc 864, Ngũ Thánh 1080, Băng x2 → 173, khóa Thùng 4 → 126.
- Chưa lái trực tiếp trong gameplay: nhận Tam Hợp cấp cao/tím, dính nguyền/chú nguyền, tick Hỏa/Băng/Lôi qua nhiều turn (mới kiểm bằng unit test + code + tooltip/preview qua probe).

## 27. Ý tưởng để dành, chưa làm — Mèo bị dọa thiến, unlock Mèo Thái Giám (2026-12-11)

- Ý tưởng Ngài ghi để sau moi ra dùng, chưa làm ngay.
- Mèo bị dọa thiến nếu không cứu thế giới được.
- Trong lần chơi thua thứ 3, mèo sẽ bị thiến và unlock Mèo Thái Giám — nhân vật mới.
- Mèo Thái Giám: chỉ số ban đầu HP giảm, nhưng được Cổ Vật Quỳ Hoa Bảo Điển.
- Chi tiết nghĩ sau.

## 28. Ghi chú về giáp từ lá không đánh — CHƯA SỬA, CHỜ NGÀI CHỐT (2026-12-11)

- Ngài ghi: "Bài ko đánh, +giáp nhưng turn sau không biến mất"
- Tiểu nhân hiểu: lá không đánh cho Giáp trong lượt đó, nhưng Giáp đó sang turn sau không biến mất — đang hỏi / báo đây có phải là lỗi không.
- Luật đang hiểu: Giáp từ lá không đánh chỉ tồn tại trong lượt đó, sang đầu lượt sau thì biến mất / reset về 0, trừ khi có cổ vật/cổ ngữ giữ giáp.
- Trạng thái: chỉ ghi chú/thảo luận, chưa sửa, chờ Ngài chốt là Giáp phải biến mất sau 1 lượt hay được giữ lại.

## 29. Giáp chỉ 1 turn, sau này mở rộng bằng cổ vật/cổ ngữ (2026-12-11, chỉ thảo luận, chưa sửa)

- Chốt: Giáp chỉ tồn tại 1 turn, sang lượt sau biến mất / reset.
- Sau này có thể mở rộng bằng cổ vật / cổ ngữ / item:
  - Tăng hệ số giáp (ví dụ lá không đánh cho Giáp x1.5, x2...).
  - Giữ được Giáp trong x turn (Giáp không biến mất ngay, giữ lại 2-3 turn...).
  - Bắt đầu với x Giáp đầu turn (vào lượt là có sẵn Giáp, không cần giữ lá).
- Trạng thái: chỉ thảo luận/ghi chú, chưa sửa, chờ Ngài bảo sửa.

## 30. Sửa Giáp chỉ 1 turn (2026-12-11, ĐÃ XONG)

- Ngài ra lệnh "Sửa" — sửa ngay: Giáp từ lá không đánh chỉ tồn tại 1 turn, sang đầu lượt sau biến mất / reset về 0, không cộng dồn.
- Tính sẵn kiến trúc để sau này cổ vật / cổ ngữ / item mở rộng: tăng hệ số giáp, giữ Giáp trong x turn, bắt đầu với x Giáp đầu turn. Hiện tại mặc định chỉ 1 turn.
- Đã xong, đã lái thử trực tiếp trên mobile: chọn 1 lá 2♦, preview Giáp +31 · 1 lượt; Ra Chiêu, quái đánh 16 bị Giáp chặn hết, HP vẫn 120/120; sang Lượt 2 bảng mèo về Giáp 0, thông báo "Giáp hết hạn -15".

## 31. Phần thưởng sau mỗi trận + chọn tuyến đường cây rẽ nhánh (2026-12-11, ĐÃ XONG)

- Ngài ra lệnh "Làm luôn".
- Đã xong: unit test 47/47 đúng; sinh map 300 lần, lộ trình 5–6 tới 7–8 trận, đủ 8 loại nút, không nút mồ côi. Lái thử: thắng Slime, màn thưởng hiện đúng 3 phần, chọn Hóa Át, +45 vàng, chọn 1 trong 3 lá 5♦ / 2♣ Băng / 4♠, quay lại map mở 2 nhánh nút 2. Chưa lái trực tiếp tới rương/tượng/thương nhân/campaign/tinh anh/Boss (chỉ kiểm qua code/unit test/capture map); cân bằng số trận/vàng chỉnh sau theo ý Ngài.
- Phần thưởng sau mỗi trận thắng:
  - 3 phần thưởng thông thường.
  - Cộng 1 lựa chọn cổ ngữ hoặc hồi máu hay tăng máu (chọn 1 trong các lựa chọn này).
  - Cộng x vàng.
  - Cộng 1 lá bài mới.
  - Có thể skip phần thưởng để nhận thêm vàng.
- Chọn tuyến đường dạng cây rẽ nhánh hàng ngang roguelite:
  - Map dạng cây rẽ nhánh, đi ngang, tầm 10-12 nút là xong map.
  - Các node tạm có: quái, quái tinh anh, event, thương nhân, campaign, rương (cổ vật), tượng (cổ ngữ).
  - Các node khác sẽ ghi sau.
  - Cân đối sao cho một lộ trình có tầm 5-7 trận đánh gì đó, sẽ chỉnh sau.
  - Người chơi chọn nhánh đi qua các node, đánh xong node này mới tới node tiếp theo, tới cuối map thì gặp boss / hoàn thành map.

## 32. Bổ sung: 1 lá bài mới là chọn 1 trong 3 lá (2026-12-11)

- Ngài bổ sung: 1 lá bài mới là chọn 1 trong 3 lá — hiện 3 lá để người chơi chọn 1 lá, không phải tự động nhận 1 lá.
- Đã gửi bổ sung này vào bản đang làm (phần thưởng sau mỗi trận + map rẽ nhánh).

## 33. Bổ sung loại Cổ vật theo lá / chất / combo (2026-12-11)

- Ngài bổ sung: Cổ vật có loại như tăng x điểm cho lá / lá cao (4 5) / lá thấp (2 3) / lá A / lá chẵn lẻ / theo chất / theo combo...
- Ví dụ: tăng điểm cho lá cao 4-5, lá thấp 2-3, lá A, lá chẵn, lá lẻ, lá theo từng chất ♥ ♦ ♣ ♠, và cổ vật tăng điểm/hệ số theo từng combo.
- Đã gửi bổ sung này vào bản đang làm.

## 34. Ghi chú rõ: lá lẻ không gồm A (2026-12-11)

- Ngài bổ sung: lá lẻ ghi chú rõ là không gồm A.
- Chốt: lá lẻ là 3 và 5, không gồm A. Lá chẵn là 2 và 4. Lá A tính riêng, không tính là lá lẻ hay lá chẵn.
- Đã gửi bổ sung này vào bản đang làm.

## 35. Tạo Excel phân tab Cổ ngữ / Cổ vật / Lá bài mới (2026-12-11, ĐÃ XONG)

- Ngài ra lệnh: sáng tạo hay biến tấu gì về cổ ngữ, cổ vật, lá bài mới thì phải có note riêng cho từng loại, tách hẳn ra, cái nào của Ngài thì ghi ở trên, của Tiểu nhân thì ghi dưới, sau dễ biên tập. Tốt nhất tạo 1 file Excel phân tab từng loại.
- Đã xong file `poker-roguelite-co-ngu-co-vat-la-bai.xlsx`, 5 tab: 00_Hướng dẫn, Cổ ngữ (24 dòng), Cổ vật (29 dòng), Lá bài mới (17 dòng), Lời nguyền - Chú nguyền (23 dòng). Mỗi tab phần trên là của Ngài, phần dưới là của Tiểu nhân, ghi rõ nguồn; có cột Tier, hiệu ứng, điều kiện, Nguồn, trạng thái, Quyết định của Ngài (Giữ/Sửa/Xóa/Để dành) và ghi chú biên tập. Số liệu phần Tiểu nhân ghi rõ là số tạm.
- Ghi chú: tin nhắn báo xong lúc 20:06 +07 chỉ mô tả bằng chữ, chưa kèm file đính kèm — file chưa tới tay Ngài trong chat đó. File được gửi lại kèm theo trong lần nhắn sau (03:43 ngày 11/12).

## 36. Sửa giao diện mobile theo ảnh 03:10 (2026-12-11, ĐÃ XONG — bản 20:27)

- Ngài gửi ảnh mobile, 3 ý sửa:
  1. Giao diện mobile chưa tối ưu, bị chồng chéo nhiều, khung cổ vật bị lồi ra, thực tế không cần khung bọc cổ vật. Slot chưa có cổ vật làm mờ tí, không nổi bật quá, item cũng tương tự. Bỏ khung bọc cổ vật, slot trống mờ nhạt.
  2. Cổ ngữ dạng hòn đá, bấm vào ra danh sách chúc phúc / nguyền, mỗi cái khắc lên đá 1 vạch xanh lá / đỏ, cắt chéo góc hay đè lên kiểu vết kiếm chém chứ không phải vạch vạch.
  3. Giao diện mobile dời quái lên tí, máu và giáp chung 1 hàng, ví dụ có 20 giáp thì số 20 icon khiên bên phải ống máu, không để giáp chiếm 1 dòng riêng. Buff/debuff nguyên tố cũng ngay dưới bên phải ống máu và chỉ hiện khi bị dính, không có ô chờ sẵn. Các chỉ số chí mạng, tỉ lệ, sát thương chí mạng, phá giáp không hiển thị bên ngoài, bấm vào nhân vật mới thấy.
- Ảnh tham chiếu: workspace/user/media_library/image/Screenshot_2026-12-11-03-10-11-609_com.chrome.beta.jpg
- Đã xong bản 20:27: bỏ khung bọc cổ vật, slot trống mờ nhạt; cổ ngữ thành hòn đá, bấm mở danh sách, vết chém xanh lá cho chúc phúc / đỏ cho nguyền; Giáp gom cùng hàng phải ống máu, nguyên tố chỉ hiện khi dính, chí mạng/phá giáp chỉ hiện khi bấm vào nhân vật. Lái thử mobile: Giáp 28 cùng hàng máu, đá cổ ngữ mở danh sách, thắng trận đầu nhận Hóa Át thấy vết chém xanh lá. Chưa lái trực tiếp: vết chém đỏ của nguyền và icon nguyên tố khi dính thật.

## 37. Lỗi logic icon combo: lá thuộc 2 combo phải hiện 2 icon (2026-12-11, ĐÃ XONG — bản 20:27)

- Ngài gửi ảnh lúc 03:19, chỉ ra: lá A ở giữa phải đúng 2 combo thì phải hiện 2 icon như lá A bìa trái, có lỗ hổng logic.
- Chốt: lá bài thuộc bao nhiêu combo thì phải hiện đủ bấy nhiêu icon nhóm combo trên lá đó, không được chỉ hiện 1 icon. Lá A♥ ở giữa thuộc 2 combo thì phải hiện 2 icon, giống lá A♠ bìa trái.
- Đã gửi sửa vào bản đang làm.
- Ảnh tham chiếu: workspace/user/media_library/image/Screenshot_2026-12-11-03-09-10-838_com.chrome.beta-edit.jpg
- Đã xong bản 20:27: lá thuộc bao nhiêu combo hiện đủ bấy nhiêu icon; unit test tay A♠ 3♣ A♥ 4♣ 2♠, cả hai lá A đều có icon Đôi + Sảnh.

## 38. Vẽ lại icon Đơn / Đôi: 2 kiếm ngắn chéo nhau (2026-12-11, ĐÃ XONG — bản 20:27)

- Ngài bổ sung: icon Đơn / Đôi vẽ lại, 2 kiếm ngắn chéo nhau, hiện tại nó hơi giống kiếm 3 của Cù Lũ.
- Chốt: icon Đơn / Đôi mới là 2 kiếm ngắn chéo nhau, rõ ràng khác với icon Cù Lũ là 1 kiếm 2 dao 2 bên xòe ra.
- Đã xong bản 20:27: icon Đôi đã vẽ lại thành 2 kiếm ngắn chéo nhau, lái thử thấy khác rõ Cù Lũ.

## 39. Design lại toàn bộ phần nút dưới + bỏ thông báo text dài (2026-12-11, ĐÃ XONG — bản 20:38)

- Ngài gửi ảnh lúc 03:32, design lại toàn bộ phần nút Đổi bài / Chồng rút / Chồng bỏ / Đánh tất cả / Bỏ chọn và dòng thông báo giữa:
  1. Không mô tả text quá nhiều như mất giáp hay + lượt đổi, vì đó là thông số chỉ cần chơi 1 ván là biết. Tích hợp vào tooltip: chạm giữ/rê vào nút Đổi bài hay Giáp mới hiện lên thứ cần thiết. Bỏ dòng thông báo dài giữa màn hình như "Lượt 2 của Ngài (+2 lượt Đổi bài), Giáp hết hạn -16. Sắp tấn công • 22 sát thương."
  2. Chuyển các nút text thành icon, xếp chung 1 hàng: Chồng rút = icon lá bài (khung viền chữ nhật mờ, dấu + xanh lá góc phải dưới); Đổi bài vẫn giữ chữ và thêm icon 2 mũi tên xoay vòng quanh số, rê vào có hiệu ứng xoay kèm tooltip chú giải; Chồng bỏ giống Chồng rút nhưng chữ X đỏ thay cho + xanh. Tương tự bên phải cũng thế: Ra Chiêu, Đánh tất cả, Bỏ chọn cũng chuyển sang dạng icon gọn, xếp chung 1 hàng.
- Ảnh tham chiếu: workspace/user/media_library/image/Screenshot_2026-12-11-03-25-27-895_com.chrome.beta-edit.jpg
- Đã xong bản 20:38: cụm nút thành icon gọn một hàng mỗi bên (Chồng rút + xanh, Đổi bài giữ chữ + 2 mũi tên xoay, Chồng bỏ X đỏ; Ra Chiêu kèm số dmg, Đánh tất cả, Bỏ chọn); bỏ dòng thông báo dài giữa màn, thông tin +2 lượt Đổi bài / Giáp hết hạn chuyển vào tooltip. Lái thử desktop: Đánh tất cả hiện 71 dmg, sang Lượt 2 Đổi bài lên 4 lượt, không còn dòng thông báo dài. Chưa kiểm trực tiếp: chạm giữ 450ms hiện tooltip trên mobile (probe chỉ lái được hover/chạm thường).

## 40. Nguyên tắc chung: tối ưu diện tích, icon tả, không lạm dụng text, dễ hiểu, chú thích đầy đủ (2026-12-11)

- Ngài bổ sung: nói chung phải tối ưu diện tích, dùng icon tả, không lạm dụng text, nhưng phải dễ hiểu và chú thích đầy đủ.
- Chốt: mọi nút/icon đều gọn, ít chữ, nhưng mỗi icon đều có tooltip chú thích đầy đủ khi chạm giữ/rê chuột vào, để người mới chơi vẫn hiểu được.
- Đã gửi bổ sung này vào bản đang làm, đã xong bản 20:38 cùng mục 39: mọi icon đều có tooltip chú thích đầy đủ.

## 41. Góc phải trên có dấu ? mở sách bách khoa toàn thư (2026-12-11, ĐÃ XONG khung — bản 20:38)

- Ngài bổ sung: góc trên bên phải có dấu chấm hỏi, dạng như wiki, bấm vào mở ra quyển sách như bách khoa toàn thư, có các thẻ tag ở trên phân nhóm các loại chú thích, diễn giải, hướng dẫn.
- Chi tiết các thẻ tag và nội dung trong sách sẽ bàn sau. Hiện tại chỉ cần làm khung: dấu ? góc phải trên, bấm vào mở sách, có các thẻ tag ở trên để phân nhóm.
- Đã xong khung bản 20:38: dấu ? góc phải trên cạnh bánh răng, bấm mở sách Bách Khoa Toàn Thư với thẻ tag Hướng dẫn / Combo / Cổ vật / Cổ ngữ / Nguyên tố / Bản đồ & thưởng, nội dung tạm lấy từ dữ liệu sẵn có. Chi tiết thẻ tag và nội dung trong sách chờ Ngài bàn sau.

## 42. Tích hợp hiệu ứng hạt Effekseer thật (2026-12-11, ĐÃ XONG)

- Ngài ra lệnh: "tích hợp thử các hiệu ứng xịn xò vào con game thẻ bài poker xem" (sau khi bàn về Effekseer).
- Đã tích hợp runtime Effekseer WebGL 1.80.8 + WASM + đủ 16 hiệu ứng `.efk` thật, vendor hẳn vào game (không load từ link ngoài lúc chơi): chém (suzuki/sword + ribbon sword), trúng đòn (hit_eff, ToonHit), chí mạng (LightningStrike), Hỏa (FireBall), Băng (MagicCold), Lôi (MagicThunder), hồi máu (MagicHeal2), Giáp (Barrior01), cổ ngữ/buff (PowerUp, aura), chém lửa (Sword_Ember), chém ánh trăng (Sword_Moonlight), combo lớn/Tam Hợp (PhantasmMeteor), thắng trận (Benediction).
- Hiệu ứng được xuất bằng Effekseer Editor 1.80.8 chính thức (`-cui -in ... -e ...`). Bài học khi xuất: phải đặt `XDG_RUNTIME_DIR` và dùng đường dẫn tuyệt đối, nếu không editor xuất ra file rỗng 820 byte không có texture. Mỗi `.efk` đã kiểm: header `SKFE`, có tham chiếu texture UTF-16, mọi texture/model đi kèm đều đủ. Gói asset: `~/workspace/poker-roguelite-fx/` (effekseer-bundle.zip, README.md ghi bảng hiệu ứng → sự kiện).
- Cách nối: 1 canvas WebGL trong suốt phủ kín màn hình, `pointer-events: none`, không chặn click; camera trực giao theo màn hình; móc vào vòng lặp rAF sẵn có; nạp lười khi vào trận đầu tiên; tối đa 6 hiệu ứng cùng lúc; tab ẩn dừng cập nhật. Dự phòng: máy không có WebGL thì game vẫn chơi trọn trận bằng chém CSS, chỉ ghi log console.
- Không đổi layout, luật, công thức sát thương, lá bài, HUD. Không public lại (link public vẫn giữ bản cũ cho tới khi Ngài yêu cầu).
- Đã lái thử trực tiếp: Ra Chiêu thấy vệt chém + tia lửa tại quái, HP quái giảm đúng; chí mạng 71→107 thấy cột sét tím LightningStrike + ToonHit vàng nổ trên mèo, bài/HUD vẫn đọc rõ; dùng Bánh hồi máu thấy MagicHeal2; thắng Slime thấy quả cầu vàng Benediction giữa màn; Barrier/PowerUp/aura/meteor đã xem frame. Unit test damageCalculator 50/50, không lỗi console, không tràn ngang mobile.
- Chưa kiểm chứng trực tiếp: (1) vệt tối của Ribbon/Sword_Ember/Sword_Moonlight gần như tàng hình trên nền sáng với blend screen (đã thử tăng scale/màu) — phần nhìn thấy của đòn chém hiện do sword + hit + nguyên tố/meteor gánh, Ngài chơi thử xem vệt chém có cần rõ hơn không; (2) FireBall/MagicCold/MagicThunder mới kiểm cô lập từng hiệu ứng, chưa gặp tự nhiên trong trận (trận test chưa có lá nguyên tố/bom).
- Lưu ý: gói zip gửi builder bị proxy chặn 403 nên builder dùng thẳng gói trong workspace và tự bổ sung 2 file material của ToonHit mà gói zip thiếu (file `.efkmat` không nằm trong danh sách texture đã kiểm).

## 43. Mở rộng sang Godot + GitHub, PC trước (2026-12-11)

- Ngài chốt: mở rộng game ra chuẩn Godot; Ngài không biết code và không quan tâm chọn bản nào, ưu tiên ổn định, mới, tối ưu; PC trước; làm chung qua GitHub (không phải Drive), bên làm chung là một agent khác.
- Đã chọn Godot 4.8 stable (bản stable mới nhất ngày 2026-12-11, bản standard GDScript, không cần .NET/C#), PC Windows trước, màn thiết kế 1920x1080 co giãn tới 2560x1440.
- Đã dựng project tại `~/workspace/poker-roguelite-godot/`: project.godot, cảnh chính, scripts/core (deck, hand_evaluator, damage_calculator, status_effects, game_state, map_generator, rewards), scripts/data (combo_data, relics, blessings, enemies — phần của Ngài ở trên, đề xuất của Tiểu nhân ở dưới, ghi rõ nguồn), scripts/ui/main.gd (khung giao diện PC chơi được, art placeholder), docs/ (design, changelog, ideas tách riêng, Excel cổ ngữ/cổ vật/lá mới, COLLABORATING.md), tests/run_tests.gd, README.md tiếng Việt, .gitignore/.gitattributes, preset export Windows.
- Logic đã port: bộ bài 21 lá A-5 + Joker, 12 combo chồng, Tam Hợp x2/x3/x4/x5, giáp 1 lượt, nguyên tố Băng/Hỏa/Lôi, chí mạng 10%/+50%, đổi bài +2/lượt, map rẽ nhánh 11 nút lộ trình 5-7 trận, thưởng 3 phần chọn 1 trong 3 lá mới, cổ vật theo lá cao/thấp/A/chẵn/lẻ (không gồm A)/chất/combo, tier trắng/xanh lá/tím/vàng/7 màu, cổ vật tím cần Tam Hợp Song Bội.
- Đã kiểm thật bằng Godot 4.8 stable headless tải về máy: import project không lỗi, unit test 38/38 đúng (216, 432/648/864/1080, Thùng Phá Sảnh 1300, giáp hết hạn, lá lẻ không gồm A, map 50 lần), cảnh chính chạy headless 10 frame không lỗi. Test còn bắt và đã sửa lỗi chọn lá sảnh: ưu tiên lá cùng chất thùng để 2♥ nằm trong cả 3 nhóm như ví dụ của Ngài.
- Chưa kiểm chứng: chơi trực tiếp bằng chuột trên Windows, export Windows thật (chưa tải export templates), art/âm thanh thật (hiện placeholder), cân bằng số.
- GitHub chưa kết nối nên chưa push. Project đã init git tại chỗ, sẵn sàng push khi GitHub được kết nối; tên repo đề xuất: `poker-roguelite-godot`. File zip dự phòng: `~/workspace/poker-roguelite-godot.zip`.

## 44. Đẩy project Godot lên GitHub — CHƯA PUSH ĐƯỢC, chờ Ngài tạo repo trống (2026-12-11)

- Ngài đã nối GitHub (tài khoản NguyeZcom) và bảo "tiếp".
- Đã kiểm: get_me đúng NguyeZcom; repo `poker-roguelite-godot` chưa tồn tại (search 0 kết quả, get_file_contents 404).
- Đã thử tạo repo riêng tư `poker-roguelite-godot` qua GitHub connector: bị từ chối 403 "Resource not accessible by integration" — GitHub App của Muse không có quyền tạo repo mới chưa được chọn.
- Việc Ngài cần làm trên GitHub: tạo repo riêng tư tên đúng `poker-roguelite-godot`, để trống hoàn toàn (không tick README/.gitignore/license), rồi vào cài đặt GitHub App meta-muse-ai chọn repo này (hoặc All repositories), xong nhắn "tiếp" để Tiểu nhân push snapshot lên nhánh main.
- Khi push: snapshot UTF-8 gồm toàn bộ project trừ file nhị phân `docs/co-ngu-co-vat-la-bai.xlsx` (Excel tham chiếu, vẫn giữ trong project local/zip; design.md/changelog.md/ideas.md vẫn lên repo), trừ `.godot/`, `.git/`, file zip.
- Project local: `~/workspace/poker-roguelite-godot/`, zip dự phòng `~/workspace/poker-roguelite-godot.zip`, test Godot headless 38/38 đã qua ở mục 43.

## 45. Ngài tạo repo GitHub (lỡ để public) — push project Godot (2026-12-11)

- Ngài đã làm cả 2 mục: tạo repo `poker-roguelite-godot` trên GitHub và chọn repo trong cài đặt GitHub App meta-muse-ai. Ngài báo lỡ để **public** thay vì Private.
- Đã kiểm qua GitHub connector: tài khoản NguyeZcom, repo `NguyeZcom/poker-roguelite-godot` tồn tại, `private: false` (public), default branch `main`, repo trống hoàn toàn (GitHub trả 409 "Git Repository is empty" khi đọc nội dung/commit — không có README/commit ban đầu).
- Push snapshot project Godot 4.8 lên nhánh `main`: 42 file UTF-8, loại trừ file nhị phân `docs/co-ngu-co-vat-la-bai.xlsx` (snapshot chỉ nhận UTF-8; Excel vẫn giữ trong project local/zip, `docs/design.md`/`docs/changelog.md`/`docs/ideas.md` vẫn lên repo), loại trừ `.git/`, `.godot/`, zip và sync metadata.
- Repo URL: https://github.com/NguyeZcom/poker-roguelite-godot
- Tiểu nhân không tự đổi visibility. Nếu Ngài muốn chuyển sang Private: vào repo → Settings → General → kéo xuống Danger Zone → Change repository visibility → Change to private. Lưu ý repo đang public thì ai có link cũng xem/clone được; mời agent bên kia làm chung thì vào Settings → Collaborators → Add people.
- Kết quả push + commit SHA ghi bổ sung ở mục 46 sau khi GitHub xác nhận.

## 46. Push GitHub thành công (2026-12-11)

- Repo: https://github.com/NguyeZcom/poker-roguelite-godot — hiện **public** (Ngài lỡ để public thay vì Private; Tiểu nhân không tự đổi visibility).
- Push snapshot 42 file UTF-8 (204.702 byte) lên nhánh `main`, GitHub xác nhận commit `8ea856b75d7fc6dc45d0653aa9235f3117f78306` ("Godot 4.8 PC-first project: core logic, UI frame, docs, tests"). Trước đó provider tự tạo "Initial commit" `3fca1cfadbcc9f7c6ad2e90e3f916ecdffe88994` để khởi tạo repo trống; README tạo tự động đã được README của project thay thế (kích thước đọc lại trên GitHub 6.151 byte, khớp local; `project.godot` 1.353 byte, khớp local).
- Loại trừ khỏi snapshot: `docs/co-ngu-co-vat-la-bai.xlsx` (nhị phân), `.git/`, `.godot/`, zip, sync metadata. Excel vẫn giữ trong project local/zip.
- Sync record đã ghi tại `~/workspace/poker-roguelite-godot.muse-github-snapshot-sync.json` (ngoài source dir, không lên repo).
- Mục 46 này ghi ở changelog ngoài + bản copy `docs/changelog.md` trong project local, sẽ lên repo ở lần push tiếp theo.
- Đổi sang Private nếu Ngài muốn: repo → Settings → General → Danger Zone → Change repository visibility → Change to private. Mời agent bên kia: Settings → Collaborators → Add people (repo public thì ai cũng xem/clone được, nhưng muốn đẩy code trực tiếp vẫn cần được mời làm collaborator).

## 47. Nâng cấp animation / VFX / đồ hoạ / audio / music / SFX chuyên nghiệp cho Godot (2026-12-11)

- Ngài ra lệnh: "Có Godot thì tìm skill nâng cấp animation, hiệu ứng, đồ hoạ, effect, audio, music sfx. vfx lên tầm cao mới, chuyên nghiệp".
- Đã tạo skill tái sử dụng `~/workspace/custom-skills/godot_game_juice/SKILL.md`: nguyên tắc juice (anticipation → impact → follow-through), hit-stop, trauma shake, hit flash, squash/stretch, hạt pooled, vệt chém, số sát thương, palette nguyên tố, shader, animation bài/mèo/quái/UI, audio bus/ducking/nhạc adaptive/SFX variation, ngân sách hiệu năng PC, accessibility giảm rung/chớp, pipeline asset và checklist kiểm tra. Nghiên cứu từ nguồn công khai (game feel checklist Godot 4, audio-design bus/ducking/adaptive, Effekseer MIT + docs Godot 4); pack trả phí chỉ ghi làm lựa chọn, không copy/vendor.
- Đã triển khai lớp juice đầu tiên vào project Godot: autoload `Fx` (pool 24 emitter + 24 số dmg, hit-stop theo combo/dmg/chí mạng, trauma shake, flash, slash arc vẽ bằng code, burst Hỏa/Băng/Lôi/khiên/hồi/vàng/confetti/Tam Hợp), `scripts/fx/` (screen_shake, hit_stop, damage_number, slash_trail, elemental_particles, card_juice, ui_pop, juice_settings), shader `shaders/` (hit_flash, outline_glow, foil_shine, elemental_tint), autoload `AudioMan` native AudioServer (bus Music/SFX/UI/Ambience/Voice, ducking, nhạc adaptive stem nền + stem chiến đấu, SFX pool 16 pitch/volume variation, slider map sang dB). Âm thanh placeholder là tone/noise/nhạc vòng nguyên bản tạo bằng code, không nhạc bản quyền, không file nhị phân; FMOD/Wwise ghi làm lựa chọn sau, native trước cho ổn định/license.
- Nối vào trận: Ra Chiêu mèo lao chém, vệt chém + hạt + số dmg từng combo/tổng, quái flash/squash, rung + hit-stop, VFX nguyên tố, Tam Hợp burst/flash/duck nhạc, giáp chắn, quái đánh trả, thắng trận confetti/vàng, hồi máu/giáp, đổi bài lật bài, chọn bài nhấc, nút pop + SFX UI. Cài đặt bánh răng: giảm rung, giảm chớp, slider Nhạc/SFX, chế độ Đổi bài, tự tính sát thương.
- Tài liệu repo: `docs/JUICE_VFX_AUDIO.md` (kế hoạch, bảng addon/license, pipeline art/animation/audio, việc tiếp theo cho agent làm chung: art thật, Effekseer MIT, nhạc/SFX thật chuẩn -24 LUFS, capture kiểm cảm giác, export Windows). README thêm mục Juice/VFX/Audio.
- Kiểm thật Godot 4.8 headless: import không lỗi, test 49/49 (38 logic cũ + 11 juice/audio: shake decay/cap, hit-stop scale/restore, palette, ngân sách hạt 48, bus audio, slider dB, pool, accessibility), cảnh chính 30 frame exit 0. Chưa kiểm cảm giác nhìn/nghe thật (headless không nghe/nhìn được), art/nhạc thật vẫn placeholder, chưa chơi chuột Windows/export.
- Push GitHub repo NguyeZcom/poker-roguelite-godot nhánh main theo snapshot UTF-8, loại trừ Excel nhị phân/.godot/.git/zip/sync record; không có binary mới (audio procedural bằng code). Kết quả push + commit ghi bổ sung sau khi GitHub xác nhận.

## 48. Push lớp juice/VFX/audio lên GitHub thành công (2026-12-11)

- Repo https://github.com/NguyeZcom/poker-roguelite-godot nhánh main, commit `7ed7945b9a68685d8e6f47a6a6815cecf734fca3` ("Professional juice layer: Fx VFX, shaders, native audio, settings, docs, tests 49/49"), 71 file UTF-8. Remote trước push vẫn ở `8ea856b`, không xung đột.
- Loại trừ snapshot: `docs/co-ngu-co-vat-la-bai.xlsx` nhị phân, `.godot/`, `.git/`, zip, sync record. Không có binary audio/image mới.
- Mục 48 này ở changelog ngoài + bản copy docs/changelog.md local, sẽ lên repo ở lần push tiếp theo.

## 49. Thử xuất bản Godot Web — PC chỉnh chính, web chỉ khi Ngài yêu cầu (2026-12-12)

- Ngài ra lệnh: "Thử nhập bản web. Bản PC sẽ chỉnh chính và khi yêu cầu mới làm bản web, ko thì vẫn PC riêng".
- Quy tắc chốt: PC Windows là bản chỉnh chính (mọi sửa/cân bằng/art/VFX/audio làm và kiểm trên PC trước); bản Web chỉ xuất khi Ngài yêu cầu rõ ràng, không tự xuất/public web sau mỗi lần sửa PC.
- Đã tải Godot 4.8 stable Linux + export templates 4.8 chính thức về máy Tiểu nhân (`~/workspace/tools/godot-4.8/`), cài template Web vào `~/.local/share/godot/export_templates/4.8.stable/`.
- Thêm preset **Web** vào `export_presets.cfg` (preset Windows Desktop giữ nguyên): single-threaded `variant/thread_support=false` để không cần header COOP/COEP cross-origin isolation, renderer GL Compatibility sẵn có, canvas resize policy 2, xuất ra `build/web/index.html` (thư mục build đã trong .gitignore).
- Kiểm trước khi xuất: import headless không lỗi, test **49/49 PASS**.
- Xuất thành công: `build/web/` gồm index.html 5,4 KB, index.js 277 KB, index.pck 110 KB, index.wasm 31 MB (gzip ~9,5 MB), audio worklet + icon. `GODOT_THREADS_ENABLED = false` xác nhận trong index.html. Phục vụ thử bằng `python3 -m http.server` tại chỗ: index.html/wasm/pck/js đều trả 200 đúng kích thước.
- Đóng gói chơi thử: `~/workspace/your_files/poker-roguelite-web-build/hoi-bai-thu-rung-nam-web-2026-12-12.zip` (9,4 MB) kèm HUONG-DAN-CHOI.txt (giải nén → `python -m http.server 8000` → http://localhost:8000; không mở file://).
- Không nhúng được vào artifact/space Muse cho chơi trực tiếp trong chat: wasm 31 MB + nhiều file phụ (pck, worklet) vượt giới hạn artifact; không public lên internet/GitHub Pages vì Ngài chỉ bảo thử xuất web, PC vẫn chính. Muốn link chơi online phải Ngài duyệt host riêng.
- README thêm mục "Quy tắc PC chính / Web theo yêu cầu".
- Chưa kiểm chứng trực tiếp: chơi thật trên trình duyệt (máy Tiểu nhân không có Chromium headless để lái), cảm giác juice/VFX trên web, âm thanh sau lần bấm đầu (autoplay policy), hiệu năng mobile yếu với bản single-threaded.
- Chưa push GitHub đợt này (preset Web + README + mục 49 đang ở local, chờ Ngài bảo mới push; build/ không lên repo).

## 50. Đồng bộ thảo luận hệ thống Kiếm / Quyền / Ám Khí lên GitHub (2026-12-12)

- Ngài ra lệnh đồng bộ lên GitHub toàn bộ phần đã bàn về hệ thống Kiếm,
  Quyền, Ám Khí từ phiên chat 13:14 đến đoạn Ngài chốt "Chốt Kiếm, Quyền,
  Ám Khí"; phần vẽ ảnh thẻ bài xóa toàn bộ.
- Đã thêm `docs/he-thong-kiem-quyen-am-khi.md`: bộ bài 16 lá (Nhất–Ngũ thức
  × Kiếm/Quyền/Ám Khí + Thần thông wild), Lực Chiến 1–5, thuật ngữ Hợp
  Chiêu (bỏ "Liên chiêu", bỏ chữ "nhóm"), tên cụm/chiêu Ngài đã đặt
  (Song Kích Hợp Bích, Khí Đồng Nguyên, Bách Hoa Tụ Hợp, Tứ Tượng Bình
  Nguyên, Ngũ Khí Triều Nguyên, Tam Hoa Tụ Đỉnh, Tam Hoa Song Đỉnh, Tứ Hoa
  Hợp Tụ), bảng xác suất trên 4.368 tay, bảng điểm/hệ số đề xuất chưa chốt,
  công thức sát thương cộng dồn, danh sách việc còn treo chưa chốt.
- Đã xóa toàn bộ file vẽ ảnh thẻ bài ở máy Tiểu nhân theo lệnh Ngài; không
  có ảnh nào trong đợt đồng bộ này.
- Hệ thống mới vẫn ở mức thảo luận/thiết kế, chưa triển khai vào game; chỉ
  triển khai khi Ngài ra lệnh Làm/Sửa.

## 51. Hệ thống Kiếm/Quyền/Ám Khí: tiến trình 3 màn, Tinh Thông Võ Học, bản đồ (2026-12-12)

- Ngài ra lệnh đẩy GitHub toàn bộ phần đã bàn chiều 2026-12-12.
- Bổ sung vào `docs/he-thong-kiem-quyen-am-khi.md` mục 7–12: chỉ số Công
  (bỏ Lực Chiến), Thần thông Công 10 tự biến hóa theo tổ hợp sát thương cao
  nhất, trần bộ bài 25 lá, Thần thông thứ hai ở tinh anh ngay trước Boss 2,
  lá thứ ba chỉ qua nguyền rủa, kho lưu trữ không tính trần và chỉ sửa ở
  trại.
- Tiến trình: màn 1 rút 5 dùng 5/5; qua Boss 1 rút 6 dùng 5/6; qua Boss 2
  rút 6 dùng 6/6, Tam Hợp mốc 4 kèm nguyền rủa; qua Boss 3 thắng game,
  không thưởng. Một bảng điểm Hợp Chiêu duy nhất cả game.
- Bốn nhóm Hợp Chiêu theo vòng đời, không ghi chữ "Cụm": Kích Thổ Sinh Cơ,
  Liên Kích Khai Diệp, Bách Hoa Tụ Hợp, Linh Khí Quy Nguyên; 14 Hợp Chiêu
  gồm Tam Kích Liên Hợp, Tam Hoa Song Linh, Hoa Hợp Song Tụ, Lục Đạo Thiên
  Nguyên chỉ ở 6/6; bảng xác suất đếm thật 5/5 và 6/6.
- Tinh Thông Võ Học thay chúc phúc: kinh nghiệm mỗi trận, đầy thanh chọn
  1 lá thăng tiến với 3 lựa chọn ngẫu nhiên; sự kiện/tinh anh cho thẳng
  không ảnh hưởng thanh kinh nghiệm; kho lựa chọn theo danh sách của Ngài.
- Bản đồ: màn 1 9 nút, màn 2 12 nút, màn 3 15 nút; ít nhất 3 đường chính,
  ngã rẽ 3–4 nhánh; tinh anh tùy chọn tối đa 2/3/4 theo màn; sự kiện nhét
  trên đường đi; màn 1 quái thường 4–5.
- Chợ đen chỉ bán bài và nâng cấp bài; Cửa hàng chỉ bán item và cổ vật.
- Vẫn là thiết kế/thảo luận, chưa triển khai vào game.

## 52. Bảng điểm, Giáp, đổi bài, kinh nghiệm, cân bằng màn 1, máu 2001 (2026-12-13)

- Ngài ra lệnh soạn hết tất cả và đẩy GitHub; máu người chơi chốt tạm 2001 HP.
- Bổ sung `docs/he-thong-kiem-quyen-am-khi.md` mục 13–18: bảng điểm 14 Hợp
  Chiêu theo tỉ lệ xác suất, mạo hiểm cao thưởng cao (Đơn Kích 5×1,0 đến
  Lục Đạo Thiên Nguyên 250×8,0); Thần thông một thân phận duy nhất mỗi
  lượt; Giáp = tổng Công lá giữ lại ×2 mặc định, ×3 sau Boss 1, ×5 sau
  Boss 2, số nhỏ là chủ ý hai hướng build; đổi bài +2/lượt, tích lũy tối
  đa 8, sửa được bởi cổ ngữ/lời nguyền/cổ vật, chúc phúc gộp vào cổ ngữ.
- Kinh nghiệm Tinh Thông: ống 100/120/150/190/240/300/370/450/540/650, tối
  đa cấp 10; nguồn quái 20, tinh anh 60, sự kiện 30, Boss 80; màn 1 đánh
  5 quái + 2 tinh anh đủ lên 2 cấp. Tỉ lệ Thần thông bể thưởng 0,5%/2%/5%
  theo màn. Nguyền rủa và kinh tế bàn sau.
- Chỉ bàn màn 1, màn 2–3 thiết kế sau. Log giả lập màn 1 đổi bài mù: sát
  thương trung vị 73 không đổi bài, 134 đổi 2 lần/lượt, 166 cuối màn đầy
  đủ build; đổi bài là nguồn sức mạnh lớn nhất màn 1.
- Máu quái màn 1: thường 400–550, tinh anh 900–1.200, Boss 1 1.600–2.200.
  Sát thương quái giữ nguyên không giảm: thường 60–120, tinh anh 150–220,
  Boss 1 200–280 mỗi lượt; cân bằng bằng hồi máu, item, cổ ngữ và bài
  thưởng thay vì giảm sát thương quái.
- Hồi máu: trại 30% hoặc chỉnh kho, phần thưởng hồi 150–250, item đan hồi
  300/đan Giáp 200/đan Bạo Kích/đan Đổi Bài, tối đa 3 item/trận; cổ ngữ
  chúc phúc hồi máu khắc lên lá 10%/15%/20% sát thương của lá (gây 5.000
  hồi 500–750).
- Vòng lặp roguelite: màn 1 thua được, thua vẫn nhận tài nguyên vĩnh viễn
  nâng cấp cho run sau, có trần.
- Vẫn là thiết kế/thảo luận, chưa triển khai vào game.
