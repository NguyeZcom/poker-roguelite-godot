# TỔNG HỢP THIẾT KẾ HIỆN HÀNH — Poker Roguelite / Hội Bài Thủ Rừng Nấm

> Bản gọn, đủ để duyệt lại khi hết ngữ cảnh. Chi tiết và số liệu đầy đủ ở
> `he-thong-kiem-quyen-am-khi.md`, `log-gia-lap-man-1.md`, `design.md`.
> Trạng thái: thiết kế/thảo luận, hệ mới chưa triển khai; chỉ làm khi Ngài
> ra lệnh Làm/Sửa. PC Windows chỉnh chính, Web chỉ khi Ngài yêu cầu.

## Nền tảng

Godot 4.8 GDScript, PC-first 1920×1080–2560×1440, một cảnh toàn màn hình
sáng sủa kiểu GrimKeep, 5 lá quạt như cầm tay, HUD thu nhỏ 35–50%, mèo kiếm
sĩ bên trái tên NguyeZ.com, quái bên phải. Repo NguyeZcom/poker-roguelite-
godot, main có lớp juice/VFX/audio, test 49/49. Cộng tác qua GitHub PR,
không tự merge main.

## Bộ bài và Hợp Chiêu

3 vũ khí Kiếm/Quyền/Ám Khí, Nhất–Ngũ thức, Thần thông wild Công 10 một
thân phận duy nhất mỗi lượt tự biến thành lá tạo combo mạnh nhất. Khởi đầu
16 lá, trần bộ bài 25, kho lưu trữ không tính trần, sửa ở trại. Thần thông
thứ hai ở tinh anh ngay trước Boss 2, thứ ba chỉ qua nguyền rủa. Chỉ số lá
là Công 1–5. Sát thương cộng dồn mọi Hợp Chiêu: (Điểm + tổng Công lá trong
chiêu) × Hệ số. Một bảng điểm cả game, mạo hiểm cao thưởng cao.

14 Hợp Chiêu, 4 nhóm vòng đời, không ghi chữ "Cụm": Kích Thổ Sinh Cơ (Đơn
Kích, Song Kích, Song Kích Hợp, Tam Kích Liên Hợp), Liên Kích Khai Diệp
(Tứ Liên Thức, Ngũ Liên Thức), Bách Hoa Tụ Hợp (Tam Hoa Tụ Đỉnh, Tam Hoa
Song Đỉnh, Tứ Hoa Hợp Tụ, Tam Hoa Song Linh, Hoa Hợp Song Tụ), Linh Khí
Quy Nguyên (Tứ Tượng Bình Nguyên, Ngũ Khí Triều Nguyên, Lục Đạo Thiên
Nguyên). Bốn chiêu cuối mỗi nhóm chỉ ở 6/6.

## Tiến trình và bản đồ

3 màn: màn 1 rút 5 dùng 5/5, qua Boss 1 rút 6 dùng 5/6, qua Boss 2 rút 6
dùng 6/6 và Tam Hợp mốc 4 kèm nguyền rủa, qua Boss 3 thắng game không
thưởng. Bản đồ 9/12/15 nút, ít nhất 3 đường chính, ngã rẽ 3–4 nhánh, tinh
anh tùy chọn tối đa 2/3/4, sự kiện nhét trên đường đi, màn 1 quái thường
4–5. Chợ đen chỉ bán bài và nâng cấp bài; Cửa hàng chỉ bán item và cổ vật.
Trại, rương, tượng võ học, luyện võ trường là nút phụ.

## Sức mạnh người chơi

Máu chốt tạm 2001 HP. Giáp = tổng Công lá giữ lại ×2, ×3 sau Boss 1, ×5
sau Boss 2; số nhỏ là chủ ý hai hướng build full sát thương hoặc nâng Giáp
dần. Đổi bài +2/lượt, tích lũy tối đa 8, sửa bởi cổ ngữ/lời nguyền/cổ vật;
chúc phúc gộp vào cổ ngữ. Tinh Thông Võ Học: kinh nghiệm mỗi trận, ống
100–650 tối đa cấp 10, chọn 1 lá thăng tiến với 3 lựa chọn ngẫu nhiên; sự
kiện/tinh anh cho thẳng. Kho lựa chọn: tăng Công, Thuật thức chuyển đổi,
tinh thông vũ khí/thức, Bảo hộ, Hấp Tinh, Nhất Thức Vạn Tinh. Cổ ngữ chúc
phúc hồi máu 10–20% sát thương của lá. Item tối đa 3/trận. Màn 1 thua được,
thua vẫn nhận tài nguyên vĩnh viễn nâng cấp roguelite có trần.

## Cân bằng màn 1 (đã giả lập, xem log)

Sát thương trung vị/lượt: 73 không đổi bài, 134 đổi 2 lần, 166 cuối màn
đầy đủ build. Máu quái: thường 400–550, tinh anh 900–1.200, Boss 1
1.600–2.200. Sát thương quái giữ nguyên 60–120/150–220/200–280 mỗi lượt,
cân bằng bằng hồi máu, item, cổ ngữ, bài thưởng, không giảm sát thương
quái. Màn 2–3 thiết kế sau khi màn 1 chơi thử.

## Cổ vật mới và icon Công

Nhất Kích Tất Sát: Nhất thức +30 Công. Đòn Kết Liễu: Ngũ thức +30 Công.
Công biểu hiện bằng icon một cây Kiếm đơn, dùng tạm, vẽ lại sau. Bốc chỉ
góp ý tưởng và chỉnh tài liệu, không đụng code.

## Còn treo

Nguyền rủa/giải nguyền chi tiết, kinh tế vàng và giá cả, kho cổ vật/item và
duyệt Excel giữ/sửa/xóa, tên Tứ/Ngũ Liên Thức có đổi thành Liên Kích không,
cơ chế Boss, art thật, nhạc/SFX thật, export Windows, repo public sang
Private là việc của Ngài.
