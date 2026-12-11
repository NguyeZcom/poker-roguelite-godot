# Poker Roguelite — Thiết kế đầy đủ để dựng lại trên engine
## Hội Bài Thủ Rừng Nấm

- **Tên game:** Hội Bài Thủ Rừng Nấm (Poker Roguelite)
- **Artifact web hiện tại:** `poker-roguelite` (Muse web artifact, single-page, chạy trực tiếp trên trình duyệt, không cần cài đặt)
- **Ngày bắt đầu:** 2026-12-10
- **Ngày cập nhật tài liệu này:** 2026-12-11
- **Nền tảng mục tiêu:** PC, màn ngang 16:9, FHD 1920×1080 tới 2K 2560×1440. Không phải mobile-first.
- **Thể loại:** Roguelite đánh bài Poker rút gọn, bối cảnh tươi sáng, hài hước.
- **Tham chiếu giao diện:** GrimKeep (Resolution Games, roguelite dice-builder, ra 30/11/2026, Steam PC/Mac/PS5) — lấy cấu trúc 1 cảnh liền mạch, không chia block, nhưng đổi sang tươi sáng, không u ám.
- **Nguyên tắc làm việc với Ngài:** Bàn trước, làm sau. Phác hoạ trước, duyệt hướng rồi mới làm vào game. Chỉ thảo luận cho tới khi Ngài bảo “Sửa” / “Làm”.
- **File nhật ký chỉnh sửa theo thời gian:** `workspace/poker-roguelite-changelog.md`
- **File ý tưởng để dành (tách riêng):** `workspace/poker-roguelite-ideas.md`
- **File prompt ảnh gửi AI ngoài:** `workspace/poker-roguelite-image-prompt.txt`

---

## 1. Tóm tắt yêu cầu của Ngài — chính xác, đầy đủ

### 1.1. Mục tiêu bản mẫu
- Phiên bản chơi thử (playable prototype) hoàn chỉnh từ đầu đến cuối 1 run ngắn: khoảng 3–4 màn đấu + boss màn, nhịp chơi nhanh.
- Giao diện trực quan, công thức sát thương hiển thị minh bạch từng bước.
- Kiểm soát RNG tốt.
- Kiến trúc tách bạch để dễ bổ sung Trang bị / Cổ vật / Cổ ngữ & Nâng cấp bộ bài về sau.

### 1.2. Bối cảnh & phong cách
- Phiêu lưu kỳ ảo pha tấu hài nhẹ nhàng: hội bài thủ đi dẹp loạn khu rừng nấm (xưởng bánh kẹo nổi loạn / vương quốc quái vật ngáo ngơ là phương án dự phòng).
- Bảng màu tươi sáng, rực rỡ, tương phản cao, nền bàn chơi ấm áp, ánh sáng, sao lấp lánh, confetti. Không tông u ám.
- Kẻ địch và Boss dí dỏm, tên và câu thoại cà khịa hài hước. Ví dụ: Slime Háu Ăn, Hiệp Sĩ Quên Khiên, Vua Gà Gáy Sớm.
- Biểu cảm thay đổi theo diễn biến: tự tin nhếch mép khi sắp đánh, toát mồ hôi / mắt chữ O khi sắp dính combo lớn, choáng váng quay mòng mòng khi trúng sát thương mạnh.
- Lá bài sinh động, nảy vật lý nhẹ khi chọn/rút/bỏ, lật/nhấp nháy khi kích hoạt combo, biến hình khi Joker tham gia.
- Âm thanh tổng hợp nhẹ nhàng/vui tai qua Web Audio, có nút bật/tắt tiếng. Số sát thương bay lên rõ ràng, rung nhẹ khi nổ combo cao.

### 1.3. Run & màn
- Run ngắn: 4 màn đấu + Boss.
  - Màn 1: Slime Háu Ăn
  - Màn 2: Hiệp Sĩ Quên Khiên
  - Màn 3: Phù Thủy Bánh Kẹo
  - Màn 4: Nấm Chúa Ngáo Ngơ
  - Boss: Vua Gà Gáy Sớm
- Ngã rẽ sau mỗi màn: Đấu thường, Sự kiện vui nhộn, Cửa hàng / Nghỉ ngơi, Boss.
- Có hồi phục / thưởng sau Boss hoặc qua ngã rẽ.
- Không gây mất máu vô cớ. Có ô túi đồ dự trữ (Stash). Có phần thưởng an ủi khi thua run. Có nút xem lại luật / bảng combo và nút bắt đầu lại run bất kỳ lúc nào.
- HP và sát thương quái thường & Boss tăng mượt theo từng màn, tránh tăng vọt gây ức chế.

---

## 2. Bộ bài, lá bài, lượt chơi

### 2.1. Bộ bài 21 lá — CHỈ CÓ VẬY, KHÔNG BAO GIỜ CÓ LÁ KHÁC
- 4 chất (Cơ ♥, Rô ♦, Chuồn ♣, Bích ♠) × 5 giá trị (A, 2, 3, 4, 5) = 20 lá.
- Cộng 1 lá Joker (Chú Hề Vạn Năng) = 21 lá.
- **Cấm tuyệt đối:** không có 10, J, Q, K, 6, 7, 8, 9 trong bộ bài, ảnh phác, hay game. Lỗi này đã xảy ra ở ảnh phác AI (tự bịa 10/J) và đã được Ngài mắng, phải kiểm từng lá trước khi gửi.
- Xem nhanh số lá còn lại trong chồng rút (Draw Pile) và chồng bỏ (Discard Pile).

### 2.2. Điểm lá bài
| Lá | Điểm |
|---|---:|
| 2, 3, 4, 5 | đúng số 2, 3, 4, 5 |
| A | 11 |
| Joker | 10, luôn là 10 |

- Joker là wild: tự khớp giá trị (A, 2, 3, 4, 5) và chất (♥, ♦, ♣, ♠) để tạo tay cao nhất cho các lá được chọn, điểm cộng của Joker vẫn luôn là 10.

### 2.3. Quy trình 1 lượt
1. Đầu lượt, rút đủ 5 lá lên tay.
2. Người chơi bắt đầu trận với 3 lượt Rút lại (Redraw).
3. Mỗi lần bấm Rút lại: chọn giữ các lá muốn giữ, đổi các lá còn lại từ chồng rút. Hết chồng rút thì tự xào lại chồng bỏ.
4. Tuỳ chọn Rút lại (trong menu bánh răng góc trái dưới, chung với âm thanh, luật combo, chơi lại): Rút lại lá đã chọn HOẶC rút lại lá không chọn.
5. Sau mỗi lượt, tự hồi 2 lượt Rút lại.
6. Người chơi chọn các lá trên tay để đánh, tạo Combo tấn công, tối đa 5 lá.
7. Sau khi đánh (nếu quái chưa chết), quái thực hiện lượt hành động theo Intent đã hiển thị.
8. **Đánh bài khiến mèo ra chiêu chém:** khi bấm Ra Chiêu, mèo kiếm sĩ lao tới chém quái, hiệu ứng chém hiện cùng số sát thương bay lên, quái rung / choáng. Không chỉ hiện số.

### 2.4. Giáp (Shield) — CHỐT 2026-12-11
- Lá không đánh trong lượt đó đóng góp Giáp bằng tổng điểm các lá giữ lại / không đánh. Hiển thị rõ số giáp nhận được.
- **Giáp chỉ tồn tại 1 turn.** Sang đầu lượt sau, Giáp biến mất / reset về 0, không cộng dồn.
- Tính sẵn kiến trúc để sau này mở rộng bằng Cổ vật / Cổ ngữ / item:
  - Tăng hệ số giáp (ví dụ lá không đánh cho Giáp ×1.5, ×2...).
  - Giữ được Giáp trong x turn.
  - Bắt đầu với x Giáp đầu turn.
- Mặc định hiện tại: chỉ 1 turn, chưa có các hiệu ứng mở rộng đó.

---

## 3. Combo — 12 tay, 4 nhóm, công thức chồng

### 3.1. Bảng 12 tay — giá trị gốc (chưa buff)
| # | Tay bài | Điều kiện | Điểm nền | Hệ số nền |
|---:|---|---|---:|---:|
| 1 | Mậu Thầu (High Card) | Không khớp bộ nào | 10 | x1.0 |
| 2 | Đôi (One Pair) | 2 lá cùng giá trị | 20 | x1.5 |
| 3 | Hai Đôi (Two Pair) | 2 cặp giá trị khác nhau | 30 | x2.0 |
| 4 | Sám Cô / Bộ Ba (Three of a Kind) | 3 lá cùng giá trị | 45 | x2.5 |
| 5 | Sảnh 4 (Straight 4) | 4 lá liên tiếp | 25 | x2.0 |
| 6 | Sảnh 5 (Straight 5) | 5 lá liên tiếp A-2-3-4-5, Joker lấp chỗ thiếu | 60 | x3.0 |
| 7 | Thùng 4 (Flush 4) | 4 lá cùng 1 chất, Joker khớp chất | 25 | x2.0 |
| 8 | Thùng 5 (Flush 5) | 5 lá cùng 1 chất, Joker khớp chất | 75 | x3.5 |
| 9 | Cù Lũ (Full House) | 1 Sám Cô + 1 Đôi | 95 | x4.0 |
| 10 | Tứ Quý (Four of a Kind) | 4 lá cùng giá trị | 130 | x5.0 |
| 11 | Thùng Phá Sảnh (Straight Flush) | A-2-3-4-5 đồng chất | 170 | x6.5 |
| 12 | Ngũ Quý (Five of a Kind) | 4 lá cùng giá trị + 1 Joker | 220 | x8.0 |

- Sảnh 4 xếp ngay dưới Sảnh 5. Thùng 4 xếp ngay dưới Thùng 5.
- Mỗi combo có mô tả / chú thích ngắn, hiện qua tooltip khi nhấn/chạm hoặc rê chuột vào combo, không ghi dài dòng trong bảng.
- Bảng combo phân nhóm, xếp ngược: thấp ở dưới, cao ở trên, trong mỗi nhóm cũng vậy.
  - Nhóm Đơn / Đôi: Ngũ Quý, Tứ Quý, Sám Cô, Hai Đôi, Đôi, Mậu Thầu
  - Nhóm Sảnh: Thùng Phá Sảnh, Sảnh 5, Sảnh 4
  - Nhóm Cù Lũ: Cù Lũ
  - Nhóm Thùng: Thùng 5, Thùng 4
- Tên nhóm nằm bên trái, căn trái, nằm trên các tay trong nhóm. Không nằm bên phải.
- Số chính màu trắng. Phần cộng thêm trong ngoặc màu xanh lá khi tăng, đỏ khi giảm, có 1 dấu cách trước ngoặc. Ví dụ: `225 (+5)   x8.3 (+0.3)` — số trong ngoặc mới màu xanh/đỏ, số chính trắng.

### 3.2. Icon nhóm combo — thiết kế mới (2026-12-11)
| Nhóm | Icon |
|---|---|
| Đơn / Đôi | 1 dao cạnh 2 kiếm |
| Sảnh | 5 lá xòe ngang dạng hình quạt như xòe bài |
| Thùng | 4 chất xếp chồng lên nhau, Cơ ♥, Rô ♦, Chuồn ♣, Bích ♠ xen kẽ, kiểu xòe 4 chất như xòe bài hoặc xếp kiểu góc vuông 4 góc xếp chồng 4 chất |
| Cù Lũ | 1 kiếm, 2 dao 2 bên dạng xòe ra |

- Icon đặt bên trái tên nhóm, icon ở trên.
- Khi lá bài được chọn nằm trong hệ combo nào thì hiển thị icon đó trên lá, thay vì chữ ĐÁNH hay NGOÀI COMBO.
- Lá ngoài mọi combo: chỉ hơi xám + viền xám, kiểu mờ nhạt hơi nhẹ, không chữ to, không icon.

### 3.3. Công thức sát thương — CHỐT MỚI 2026-12-11, thay thế “chỉ lấy combo cao nhất”
**Công thức gốc (1 combo):**
- Tổng Điểm = Điểm nền tay bài + Tổng điểm lá tham gia Combo + Điểm cộng thêm
- Tổng Hệ Số = Hệ số nền tay bài + Hệ số cộng thêm
- Sát thương = Tổng Điểm × Tổng Hệ Số

**Công thức chồng (hiện tại, bắt buộc):**
- Tính riêng cho MỌI combo kích hoạt, rồi cộng lại.
- Mỗi combo = (Điểm nền combo + Tổng điểm lá trong combo đó + Điểm cộng thêm) × (Hệ số nền combo + Hệ số cộng thêm)
- Tổng sát thương = tổng của tất cả các combo đã kích hoạt.
- Lá trùng nhau tính điểm trong từng combo nó tham gia. Lá không nằm trong bất kỳ combo nào thì không tính điểm lá (điểm 11 đơn lẻ không tính nếu không nằm trong combo).
- Chỉ lá nằm trong combo mới tính điểm lá. Mậu Thầu điểm lá tính 0 cho tới khi có Cổ ngữ / Cổ vật “Lá Đơn Cao”.

**Ví dụ đã kiểm chứng:**
- Tay A♥ 4♥ 3♥ 2♦ 2♥:
  - Thùng 4: lá A♥, 4♥, 3♥, 2♥ = 20 điểm lá. (25 + 20) × x2.0 = 90
  - Sảnh 4: lá A, 2, 3, 4 = 20 điểm lá. (25 + 20) × x2.0 = 90
  - Đôi: lá 2♦ + 2♥ = 4 điểm lá. (20 + 4) × x1.5 = 36
  - **Tổng = 216** (không phải 100 như bản chỉ lấy Thùng 4 cao nhất trước đây)
- Ví dụ gốc: Thùng Phá Sảnh A♠ 2♠ 3♠ 4♠ + Joker = (170 + 30) × x6.5 = 1.300
- Ví dụ A 555 3: chỉ tính 555, điểm 11 của A không tính nếu A không nằm trong combo nào.

### 3.4. Preview sát thương ở giữa
- Khi chọn bài, hiển thị thông số tính dmg ở giữa màn hình, ngay trên tay bài / dưới mèo và quái, không hiện ở bảng combo.
- Có bao nhiêu combo thì hiển thị từng đấy dòng, mỗi dòng công thức riêng của combo đó, rồi dòng Tổng gộp ở cuối.
- Có option hiển thị / tắt tự tính dmg trong menu bánh răng góc trái dưới (chung với âm thanh, luật combo, chế độ đổi bài, chơi lại). Tắt thì chỉ hiện tên combo để người dùng tự nhẩm, nút Ra Chiêu cũng không hiện số dmg. Bật thì hiện đầy đủ công thức ở giữa.

---

## 4. Chí mạng, nguyên tố, hiệu ứng

### 4.1. Chí mạng — mặc định
- Mặc định cả nhân vật lẫn quái: **10% tỉ lệ chí mạng, +50% sát thương chí mạng.**
- Hiện badge chí mạng trên bảng chỉ số hai bên.

### 4.2. Nguyên tố — Băng / Hỏa / Lôi
- Nguồn tạm thời: biến đổi bài, xài item, Cổ vật, Cổ ngữ, hoặc lời nguyền.
- Các chỉ số % và max stack có thể tăng/giảm bởi Cổ vật, Cổ ngữ hay item tạm thời.

| Nguyên tố | Hiệu ứng / stack | Max stack | Giảm stack |
|---|---|---|---:|
| Băng | Giảm dmg gây ra 10% / stack | 5 | -1 mỗi turn |
| Hỏa | Rút máu theo HP tối đa mỗi lượt, 5% / stack | 5 | -1 mỗi turn |
| Lôi | Chắc chắn xuyên giáp, +10% tỉ lệ chí mạng và +20% sát thương chí mạng / stack | 5 | -1 mỗi turn |

### 4.3. Hàng icon hiệu ứng tương lai
- Bảng mèo và bảng địch đều có hàng slot icon hiệu ứng trống sẵn: Băng, Lôi, Hỏa, Độc, Choáng...
- Icon có tooltip tên + mô tả khi bấm / hover.
- Kiến trúc thêm/bớt hiệu ứng mà không phải sửa lại bố cục bảng. Hiện tại chưa cần hiệu ứng thật, chỉ cần chỗ hiển thị đã sẵn sàng, đồng nhất hai bên.

---

## 5. Cổ vật, Cổ ngữ, lời nguyền — quy chuẩn chung từ 2026-12-11

### 5.1. Phân biệt tên gọi — BẮT BUỘC
- **Bài:** lá bài có điểm bài.
- **Combo:** có nhóm, combo lẻ, điểm combo, hệ số combo.
- **Cổ vật (trước đây gọi là bùa hay cổ ngữ):** trang bị đeo tăng buff. Giới hạn slot bên trái, kích hoạt có hiệu ứng, có thể mở rộng. Chi tiết bàn sau.
- **Cổ ngữ:** chúc phúc trực tiếp tăng chỉ số hay biến đổi. Ví dụ: biến lá 5 thành A (Hóa Át), thêm 1 lá Joker (Song Joker), 1 lá ngẫu nhiên có hiệu ứng nguyên tố (Lá Nguyên Tố), combo nhóm Sảnh hệ số tăng 0.5, +10 điểm combo...
- **Lời nguyền (mặt ngược của Cổ ngữ):** giảm điểm bài, giảm điểm combo, khóa sử dụng item, giảm hệ số combo, đòn tấn công địch ngẫu nhiên 1–3 hiệu ứng nguyên tố với stack 1–3 lần.
- **Chú nguyền (nặng):** xóa lá bài, khóa 1 combo trong x trận, bắt buộc phải đổi bài 1–2 lá mỗi lượt chẵn/lẻ trong x trận...

### 5.2. Tier Cổ vật / Cổ ngữ — 5 cấp
Trắng / Xanh lá / Tím / Vàng / 7 màu (cầu vồng).

### 5.3. Dòng Tam Hợp — chúc phúc Cổ ngữ
- Điều kiện kích: từ 3 combo cùng lúc trở lên (chữ Ngài dùng là “trên 3 combo”, build hiện tại hiểu là 3+; nếu Ngài muốn chỉ >3, tức 4+, thì báo lại).
- Áp hệ số vào tổng sau khi cộng các combo, trước khi trừ giáp. Chỉ cấp cao nhất có hiệu lực, nâng cấp dần qua phần thưởng.
- Có Tam Hợp Song Bội mới đủ điều kiện xuất hiện Cổ vật cấp tím.

| Tên | Tier | Hệ số |
|---|---|---:|
| Tam Hợp Song Bội | Xanh lá | ×2 |
| Tam Hợp Tam Liên | Tím | ×3 |
| Tam Hợp Tứ Phúc | Vàng | ×4 |
| Tam Hợp Ngũ Thánh | 7 màu | ×5 |

- Ví dụ với tay 216 ở mục 3.3: Song Bội = 432, Tam Liên = 648, Tứ Phúc = 864, Ngũ Thánh = 1080.
- Các ý tưởng khác (liên hoàn, +4 phúc, 5 thánh...) để dành cho Cổ vật khác sau này, không dùng cho dòng Tam Hợp.
- Tính điểm chỉ là số học, ít bug nếu tách riêng `damageCalculator`, giữ giá trị gốc không đổi, áp hệ số ở cuối, hiện từng bước ở preview, kiểm bằng unit test. Rủi ro chính: tính trùng lá, thứ tự áp hệ số trước/sau giáp, điều kiện kích.

---

## 6. Giao diện — PC, 1 cảnh GrimKeep, không block

### 6.1. Bố cục tổng
- **1 cảnh duy nhất, full màn hình, không khung, không chia block/panel hiện đại.** Nền là cảnh rừng nấm / làng nấm trải đầy màn, nền art luôn nằm dưới chữ/ảnh, không bao giờ đè lên.
- **PC-first:** màn ngang 16:9, FHD 1920×1080 tới 2K 2560×1440. Tận dụng chiều ngang, không dồn vào giữa như mobile. Trái–phải chia đều, giữa để trống cho cảnh.
- **HUD thu nhỏ 35–50% trừ lá bài.** Lá bài là điểm nhấn lớn nhất.
- **Phong cách nút/HUD:** không phải nút design hiện đại, mà là nút chuẩn phong cách game: viền gỗ trung cổ, lá, da, giấy cũ, chạm khắc, màu ấm. Toàn bộ HUD (bảng combo, Cổ vật, kho đồ, nút) đồng nhất phong cách đó, gọn, ít diện tích, không che cảnh.
- **Background art:** lớp nền luôn ở dưới text/images (đã sửa lỗi nền đồi xanh đè chữ ở thẻ Hiệp Sĩ Quên Khiên).

### 6.2. Vị trí từng thành phần (bản mới nhất)
| Thành phần | Vị trí |
|---|---|
| Thanh tiến trình Màn 1–4–BOSS + Lượt | Hàng trên cùng, giữa |
| Vàng | Góc trái trên, chung khu với 4 ô đồ tiêu dùng, icon đồng vàng + “Vàng …” |
| Kho đồ tiêu dùng | Góc trái trên, 4 slot. Click vào hiện nút Dùng ngay dưới, click ra ngoài thì đóng |
| Cổ vật | Thanh dọc bên trái, 4 slot xếp dọc, mở rộng được, kéo thả đổi vị trí. Bấm vào Cổ vật xổ ra đầy đủ thông tin như bấm icon mở rộng. Kích hoạt thì chớp sáng + hoạt ảnh |
| Bảng chỉ số người chơi | Bên trái, trên đầu mèo. Tên NguyeZ.com, HP, Giáp, hàng icon hiệu ứng tương lai. Đồng nhất kiểu với bảng quái. Không có Vàng ở đây |
| Mèo kiếm sĩ (người chơi) | Bên trái, trong cảnh, đối mặt quái |
| Quái / Boss | Bên phải, trong cảnh, đối mặt mèo |
| Bảng chỉ số quái | Bên phải, trên đầu quái. Tên, HP, Giáp, hàng icon hiệu ứng, Intent |
| Intent quái | Dưới bảng quái, icon kiếm cho tấn công (không dùng dấu chấm cam), ví dụ “⚔ Sắp tấn công • 16 sát thương”, hoặc khiên cho “Sắp dùng giáp +70” |
| Bảng combo | Góc phải trên, phong cách gỗ trung cổ, gọn nhất, có nút toggle thu nhỏ. Chỉ tên + điểm + hệ số |
| Preview sát thương | Ở giữa, ngay trên tay bài, từng dòng combo + dòng Tổng |
| Tay bài 5 lá | Giữa dưới, xoè quạt, lá giữa cao nhất, hai bên nghiêng dần, tạo cảm giác đang cầm bài |
| Nút Đổi bài + Chồng rút / Chồng bỏ | Bên trái dưới, cao ngang nút Ra Chiêu |
| Nút Ra Chiêu (to), Đánh tất cả, Bỏ chọn | Góc phải dưới, khu trống, không đè lá bài / bảng combo / ống máu |
| Menu bánh răng | Góc trái dưới. Chứa: chế độ Đổi bài (đổi lá đã chọn / không chọn), âm thanh, Luật & Combo, Tự tính sát thương Bật/Tắt, Chơi lại |

### 6.3. Nút & thao tác
- **Ra Chiêu:** nút to, góc phải dưới. Trước đây gọi là “Chơi Bài”.
- **Đánh tất cả:** chọn cả 5 lá.
- **Bỏ chọn:** bỏ chọn tất cả.
- **Đổi bài:** bên trái, cao ngang Ra Chiêu (64px trên PC, 50px trên mobile trong bản đã kiểm). Chỉ lá được đổi mới có hiệu ứng và đổi đúng vị trí cũ, lá không đổi giữ nguyên chỗ / trạng thái chọn.
- **Gợi ý mạnh nhất:** đã bỏ.
- **Chồng rút / Chồng bỏ:** cao ngang Ra Chiêu, hiện số lá.
- **Bấm vào quái / tên quái / thông tin quái / bong bóng thoại:** mở danh sách 5 bước dự định kế tiếp của quái, có icon kiếm/tim theo từng bước.
- **Bấm vào Cổ vật:** xổ đầy đủ tên + mô tả, kéo thả đổi vị trí.
- **Bấm / hover vào combo trong bảng:** tooltip chú giải combo đó là gì.

### 6.4. Bảng chỉ số hai bên — đồng nhất
- Mèo (trái): tên NguyeZ.com, HP, Giáp, hàng icon hiệu ứng.
- Quái (phải): tên, HP, Giáp, hàng icon hiệu ứng, Intent.
- Không để ống máu/giáp ở giữa màn nữa (đã bỏ ở bản 16:07).

---

## 7. Kiến trúc để dựng lại trên engine

Mục này là tóm tắt những gì Tiểu nhân đã làm trong bản web, để sau này Ngài dựng lại trên engine rõ ràng.

### 7.1. Module tách riêng (bắt buộc)
- `deck` — định nghĩa bộ 21 lá, xào bài, rút bài, chồng rút/bỏ, reshuffle.
- `handEvaluator` — nhận diện combo từ lá đã chọn, trả về danh sách TẤT CẢ combo kích hoạt (không chỉ combo cao nhất), kèm lá thuộc combo nào, điểm nền, hệ số nền.
- `damageCalculator` — tính sát thương, tách riêng, giá trị gốc đóng băng không sửa.
  - Đầu vào: danh sách combo, điểm lá trong từng combo, buff Cổ vật/Cổ ngữ, hệ số Tam Hợp, hiệu ứng Băng/Lôi, chí mạng.
  - Thứ tự: từng combo = (điểm nền + điểm lá trong combo + buff) × (hệ số nền + buff) → cộng các combo → áp Tam Hợp (×2/×3/×4/×5) → áp Băng (giảm % dmg) → áp chí mạng → trừ Giáp quái.
  - Đầu ra: từng dòng công thức + Tổng, để preview ở giữa hiển thị.
- `gameState` — trạng thái run, màn, lượt, HP/Giáp/Vàng, tay bài, chồng rút/bỏ, Cổ vật, Cổ ngữ, lời nguyền, stack nguyên tố, số lần thua, nhân vật đã unlock.
- `UI` — chỉ hiển thị, không chứa logic tính điểm. Gọi `handEvaluator` + `damageCalculator` để lấy số hiển thị.
- `audio` — Web Audio tổng hợp, bật/tắt trong menu bánh răng.
- `effects` — animation chém của mèo, số sát thương bay, rung, confetti, chớp sáng Cổ vật, xám nhẹ lá ngoài combo.

### 7.2. Bảng dữ liệu cần có trong engine
- `CARDS`: 21 lá, mỗi lá `{value: A|2|3|4|5|Joker, suit: ♥|♦|♣|♠|null, points: 11|2|3|4|5|10}`.
- `COMBOS`: 12 tay, mỗi tay `{id, name, group: DonDoi|Thanh|CuLu|Thung, basePoints, baseMult, description, icon}`.
  - Nhóm Đơn/Đôi: Mậu Thầu 10/x1.0, Đôi 20/x1.5, Hai Đôi 30/x2.0, Sám Cô 45/x2.5, Tứ Quý 130/x5.0, Ngũ Quý 220/x8.0
  - Nhóm Sảnh: Sảnh 4 25/x2.0, Sảnh 5 60/x3.0, Thùng Phá Sảnh 170/x6.5
  - Nhóm Thùng: Thùng 4 25/x2.0, Thùng 5 75/x3.5
  - Nhóm Cù Lũ: Cù Lũ 95/x4.0
- `TAM_HOP`: Song Bội ×2 (xanh lá), Tam Liên ×3 (tím), Tứ Phúc ×4 (vàng), Ngũ Thánh ×5 (7 màu). Điều kiện: kích từ 3 combo trở lên. Chỉ cấp cao nhất có hiệu lực.
- `ELEMENTS`: Băng -10% dmg/stack, Hỏa -5% HP tối đa/lượt/stack, Lôi xuyên giáp +10% crit rate +20% crit dmg/stack. Max 5 stack, -1/turn.
- `CRIT`: mặc định 10% rate, +50% dmg, cả hai bên.
- `RELIC_TIERS`: trắng, xanh lá, tím, vàng, 7 màu. Cổ vật tím chỉ xuất hiện khi đã có Tam Hợp Song Bội.

### 7.3. Test case bắt buộc (đã dùng để kiểm bản web)
- Thùng Phá Sảnh A♠ 2♠ 3♠ 4♠ + Joker = (170+30) × 6.5 = 1300.
- A♥ 4♥ 3♥ 2♦ 2♥ = Thùng 4 90 + Sảnh 4 90 + Đôi 36 = 216. Song Bội 432, Tam Liên 648, Tứ Phúc 864, Ngũ Thánh 1080.
- A 555 3: chỉ tính 555, A đơn lẻ không tính.
- A5553 (trong script cũ) = 150 khi chỉ tính 555 theo luật cũ “chỉ combo cao nhất” — lưu ý: luật mới chồng combo sẽ cho số khác, phải cập nhật test theo luật chồng.
- Ngũ Quý = 2000 (theo script kiểm 15:56, với buff lúc đó).
- Băng ×2 stack → ví dụ 216 thành 173 (đã kiểm).
- Khóa Thùng 4 → ví dụ 216 thành 126 (đã kiểm).
- Mậu Thầu điểm lá = 0 cho tới khi có Cổ ngữ Lá Đơn Cao.
- Giáp chỉ 1 turn: sang lượt sau reset về 0.

---

## 8. Tóm tắt những gì Tiểu nhân đã làm — rõ ràng theo từng bản

### Bản prototype đầu (2026-12-10, trước khi sửa giao diện)
- Đã làm: game chơi được trọn 1 run 4 màn + Boss, ngã rẽ, thưởng chọn 1 trong 3, bùa, Stash, thưởng an ủi khi thua, âm thanh, confetti.
- Đã kiểm: Thùng Phá Sảnh = 1300 đúng. Lái thử 1 lượt đánh Đôi 56 dmg, quái phản công 16.
- Chưa kiểm: chưa lái hết tới thưởng/cửa hàng/boss/thua-thắng, chưa nghe âm thanh trong môi trường kiểm tra.

### Sửa nền đè chữ (2026-12-10)
- Đã làm: nền đồi xanh xuống dưới chữ/ảnh/HP/intent (z-index nền 0, nội dung 1, nhãn màn 2).
- Đã kiểm: kiểm CSS nguồn, chờ audit tự động xác nhận hiển thị.

### Bản làm lại theo ảnh 2 (2026-12-10, 15:43)
- Đã làm: 1 cảnh làng nấm full màn kiểu GrimKeep tươi sáng, mèo trái, quái phải, mèo chém khi đánh bài, bài xoè quạt chỉ A–5 + Joker, HUD thu nhỏ, máu/giáp giữa, bùa dọc trái, kho đồ góc trái trên, bảng combo góc phải phân nhóm ngược, chỉ số tăng xanh lá / giảm đỏ, live preview.
- Đã kiểm: script Thùng Phá Sảnh 1300, Tứ Quý kích Hai Đôi + Sám Cô, bùa Đôi +2 cho hệ số x3.5. Lái thử quái 380→293 HP, bùa +5 điểm, Đổi bài hồi 2→4, dùng Kẹo Khiên cho Giáp 28.
- Đã sửa qua audit: cắt bài, cắt chữ combo, chồng bong bóng, HUD quái bị bảng combo che.

### Bản 7 chỉnh sửa (2026-12-10, 15:56)
- Đã làm đủ 7 ý: Đổi bài chỉ lá đổi có hiệu ứng, bấm bùa xổ đầy đủ + kéo thả, bảng combo số trắng + cộng thêm xanh trong ngoặc có space `225 (+5) x8.3 (+0.3)`, chỉ tính lá trong combo, option Đổi bài vào bánh răng góc trái dưới, nút Chơi Bài thành Ra Chiêu to + bỏ gợi ý mạnh nhất + thêm Đánh tất cả, nút Đổi bài/Chồng rút/Chồng bỏ cao ngang Ra Chiêu 64px PC.
- Đã kiểm: script 14 trường hợp đều đúng, A5553 = 150, Ngũ Quý = 2000, 225 (+5)/x8.3 (+0.3). Lái thử Đánh tất cả, Đổi 1 lá thì 4 lá còn lại giữ nguyên, menu bánh răng đổi chế độ + tắt âm thanh, bấm bùa xổ 54→216px, Ra Chiêu 130 dmg.
- Chưa kiểm trực tiếp: kéo thả bùa bằng pointer events, lúc lái thử chưa kéo trực tiếp được, chỉ kiểm bấm xổ.

### Bản 13–16 (2026-12-10, 16:07)
- Đã làm: bảng NguyeZ.com trên đầu mèo đồng nhất bảng quái, intent kiếm thay chấm cam, bấm quái mở 5 bước dự định, Ra Chiêu góc phải dưới, Đổi bài trái, bảng combo bỏ giải thích dài + chuyển sang gỗ trung cổ, preview dmg ra giữa, option Tự tính dmg Bật/Tắt trong bánh răng.
- Đã kiểm: Đánh tất cả preview Đôi 71 dmg (20 nền + 22 lá + 5 bùa = 47 × x1.5), bấm quái mở 5 bước Slime (tấn công 16, tấn công 16, hồi 50 HP, tấn công 20, tấn công 16), tắt Tự tính dmg thì preview chỉ còn tên Đôi.

### Bản chồng combo (2026-12-11, 02:20)
- Đã làm: tính riêng mọi combo rồi cộng, preview giữa từng dòng + Tổng, đổi “bùa” thành “cổ ngữ”, thêm Cổ Ngữ Tam Hợp vào pool phần thưởng (kích từ 3 combo thì tổng ×2), Vàng lên góc trái trên, Lượt lên hàng trên cùng, bảng combo thu hẹp + toggle, tên nhóm căn trái, icon họ combo, lá ngoài combo xám nhẹ viền xám, bảng mèo/địch có slot icon hiệu ứng trống.
- Đã kiểm: unit test tay A♥ 4♥ 3♥ 2♦ 2♥ = 216, Cổ Ngữ Tam Hợp nằm trong pool phần thưởng chứ không trang bị sẵn nên ×2 mới kiểm bằng unit test, chưa thấy trực tiếp trong probe. Icon hiệu ứng thật chưa có, mới kiểm kiến trúc slot + hàm add/remove status.

### Bản quy chuẩn + icon + Tam Hợp x2/x3/x4/x5 + nguyên tố (2026-12-11, 02:48)
- Đã làm: thanh trái đổi thành Cổ vật (tier trắng/xanh lá/tím/vàng/7 màu, tím chỉ xuất hiện khi có Tam Hợp Song Bội); Cổ ngữ là chúc phúc (Hóa Át, Song Joker, Lá Nguyên Tố, Sảnh +0.5…) kèm lời nguyền và chú nguyền nặng (xóa bài, khóa combo, ép đổi bài); nguyên tố Băng/Hỏa/Lôi thật với stack, -1/turn, chí mạng mặc định 10%/+50% hai bên; icon nhóm mới (Đơn/Đôi 1 dao 2 kiếm, Sảnh 5 lá xòe quạt, Thùng 4 chất xòe chồng, Cù Lũ 1 kiếm 2 dao) + tooltip khi hover/chạm; dòng Tam Hợp Song Bội ×2 → Tam Liên ×3 → Tứ Phúc ×4 → Ngũ Thánh ×5, áp vào tổng sau combo, trước giáp, preview hiện từng bước.
- Đã kiểm: unit test 15/15, A♥ 4♥ 3♥ 2♦ 2♥ = 216, Song Bội 432, Tam Liên 648, Tứ Phúc 864, Ngũ Thánh 1080, Băng ×2 → 173, khóa Thùng 4 → 126. Hover Sảnh 4 hiện tooltip đúng. Audit desktop+mobile sạch, không lỗi console, không tràn ngang. Đã sửa overlap mobile P1 (combo panel che HUD địch, relic rail chạm HUD người chơi).
- Chưa lái trực tiếp: nhận Tam Hợp cấp cao / cổ vật tím, dính nguyền, tick nguyên tố nhiều turn — mới kiểm bằng unit test + code. Còn lỗi nhỏ P2 trên mobile: mép pill intent bị chồng nhẹ, chữ vẫn đọc được.

### Bản sửa Giáp 1 turn (2026-12-11, đang làm khi viết tài liệu này)
- Đang sửa: Giáp từ lá không đánh chỉ tồn tại 1 turn, sang đầu lượt sau reset về 0, không cộng dồn. Tính sẵn kiến trúc mở rộng (tăng hệ số giáp, giữ Giáp x turn, bắt đầu với x Giáp đầu turn).

---

## 9. Những gì chưa kiểm chứng / chưa làm — phải kiểm khi dựng lại

- Kéo thả Cổ vật bằng kéo trực tiếp (mới kiểm bấm xổ, chưa kéo trực tiếp trong probe).
- Cổ Ngữ Tam Hợp ×2, Tam Liên ×3, Tứ Phúc ×4, Ngũ Thánh ×5 trong gameplay thật (mới kiểm unit test, chưa chơi tới lúc nhận được).
- Cổ vật tím, dính lời nguyền / chú nguyền, tick Băng/Hỏa/Lôi qua nhiều turn.
- Tooltip icon hiệu ứng thật (mới kiểm kiến trúc slot, chưa lái thử tooltip trực tiếp).
- Chơi thử tới Boss / thua / thắng trọn 1 run trên bản mới nhất.
- Lỗi nhỏ mobile: mép pill intent bị chồng nhẹ.
- “Trực tiếp” ở đây nghĩa là lái thử trên trang thật, không phải chỉ unit test.

---

## 10. Quy tắc cố định

- Bộ bài CHỈ A, 2, 3, 4, 5 × 4 chất + Joker. KHÔNG BAO GIỜ có 10/J/Q/K.
- 1 cảnh full màn PC 16:9, không khung, không chia block. HUD thu nhỏ 35–50% trừ lá bài.
- Bàn trước, làm sau. Phác trước, duyệt hướng rồi mới làm.
- Không gửi widget “Duyệt / Chỉnh lại” trong bất kỳ chat nào.
- Xưng hô: gọi Ngài là “Ngài”, tự xưng “Tiểu nhân” / “Tại hạ” / “Bốc”, không bao giờ xưng “em”.
- Background art luôn nằm dưới text/images.
- Nhật ký chỉnh sửa đầy đủ ở `workspace/poker-roguelite-changelog.md`, cập nhật sau mỗi lần Ngài chỉnh sửa.
- Ý tưởng để dành tách riêng ở `workspace/poker-roguelite-ideas.md`, không lẫn vào thiết kế chính.
