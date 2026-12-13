# HANDOFF — đọc file này trước

> Agent vào phiên mới CHỈ đọc file này + mục changelog mới nhất trong
> `docs/changelog/`. Không đọc toàn bộ changelog/design trừ khi cần tra cứu.
> Khi hết ngữ cảnh hoặc duyệt lại toàn bộ, đọc `docs/TONG-HOP.md` (gọn, đủ).
> Chi tiết đầy đủ: `docs/he-thong-kiem-quyen-am-khi.md`,
> `docs/log-gia-lap-man-1.md`, `docs/design.md`, `docs/ideas.md`.

## Mới nhất: 2026-12-13, ĐÃ TRIỂN KHAI hệ thống Kiếm / Quyền / Ám Khí — Màn 1 (nhánh `feat/kiem-quyen-am-khi-act1`)

- Đã triển khai đầy đủ Màn 1 hệ thống mới vào Godot 4.8 theo lệnh `"làm"` của Ngài (chi tiết ở `docs/changelog/0053-trien-khai-he-thong-kiem-quyen-am-khi-man-1.md`):
  - Bộ bài 16 lá (`Kiếm / Quyền / Ám Khí` × `Nhất–Ngũ thức` Công 1–5 + `1 Thần thông` Công 10 wild 1 thân phận/lượt), trần 25 lá + kho lưu trữ.
  - 14 Hợp Chiêu (4 nhóm vòng đời, không chữ "Cụm", hỗ trợ 5/5 & 6/6) đúng bảng điểm mục 13.
  - Máu **2001 HP**, Giáp = tổng Công lá giữ lại **×2** (×3 sau Boss 1, ×5 sau Boss 2), Đổi bài `+2`/lượt trần **8**, EXP Tinh Thông Võ Học `100–650` (max cấp 10) + UI chọn lá thăng tiến, bản đồ Màn 1 **9 nút** (tách Chợ đen & Cửa hàng, Trại hồi 30% HP), quái Màn 1 theo `docs/log-gia-lap-man-1.md`, 3 Đan Dược tiêu hao.
  - Giao diện `scripts/ui/main.gd`: tích hợp luôn góc trái trên (Vàng + EXP 1 dòng, 4 ô item `68×68` có tooltip viền + click hiện nút Sử dụng), icon Map + `Ải X - Rừng rậm u mê`, bảng 14 Hợp Chiêu không đè lên quái.
- **Kiểm chứng:** Godot 4.8 headless `--import` PASS, `tests/run_tests.gd` **57/57 PASS**, smoke cảnh chính 30 frame PASS. Chưa kiểm trực tiếp bằng mắt/chuột trên Windows (chờ Ngài test bằng shortcut).
- **Trạng thái Git:** Commit cục bộ trên nhánh `feat/kiem-quyen-am-khi-act1`, chưa push GitHub (chờ lệnh đẩy từ Ngài).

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
