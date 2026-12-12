---
description: Quy tắc bất biến và quy chuẩn đồng phát triển dự án Poker Roguelite / Hội Bài Thủ Rừng Nấm (Godot 4.8).
---

# AGENTS.md — Hội Bài Thủ Rừng Nấm (Poker Roguelite)

Dự án đồng phát triển giữa chủ project **NguyeZ Gaming** (**Ngài**) và các AI agent qua GitHub (`https://github.com/NguyeZcom/poker-roguelite-godot`).

- **Engine:** Godot **4.8 stable** (bản standard GDScript, Windows x86_64). Không tự ý nâng/hạ phiên bản engine trong PR tính năng.
- **Nền tảng:** PC Windows trước. Màn hình thiết kế `1920x1080`, giữ tỉ lệ `16:9` tới `2560x1440` (`canvas_items`).
- **Xưng hô khi báo cáo:** Nói tiếng Việt, gọi chủ project là **Ngài**, tự xưng **Tại hạ** / **Tiểu nhân** hoặc tên agent, **không xưng em**.

## 1. Tài liệu bắt buộc đọc trước khi sửa bất cứ thứ gì

1. `README.md`
2. `docs/design.md` — thiết kế đầy đủ và yêu cầu gốc của Ngài
3. `docs/changelog.md` — nhật ký mọi chỉnh sửa (bắt buộc cập nhật sau mỗi lần sửa)
4. `docs/ideas.md` — ý tưởng để dành, tách riêng (**CẤM tự ý implement khi Ngài chưa bảo**)
5. `docs/COLLABORATING.md` — quy ước làm chung qua GitHub
6. `docs/JUICE_VFX_AUDIO.md` — chuẩn animation, VFX, đồ họa, audio, music, SFX
7. `docs/ROADMAP.md` — bảng milestone, nhánh đang mở và file nhạy cảm dễ xung đột

## 2. Quy tắc bất biến (TUYỆT ĐỐI KHÔNG PHÁ VỠ)

- **Bộ bài:** CHỈ gồm `A, 2, 3, 4, 5` × 4 chất (`♥ ♦ ♣ ♠`) + `1 Joker` = **21 lá**. TUYỆT ĐỐI không bao giờ có `6, 7, 8, 9, 10, J, Q, K`.
- **Điểm lá:** `A = 11`, `2–5` đúng số, `Joker = 10` và là wild.
- **Combo & Công thức chồng:** 12 combo chia 4 nhóm (`Đơn/Đôi`, `Sảnh`, `Cù Lũ`, `Thùng`). Sát thương tính riêng cho **MỌI combo kích hoạt** rồi cộng lại; lá trùng tính điểm trong từng combo nó tham gia. Ví dụ chuẩn: `A♥ 4♥ 3♥ 2♦ 2♥` = Thùng 4 (`90`) + Sảnh 4 (`90`) + Đôi (`36`) = `216`. Thùng Phá Sảnh + Joker = `1300`.
- **Tam Hợp:** Song Bội `×2` (Xanh lá), Tam Liên `×3` (Tím), Tứ Phúc `×4` (Vàng), Ngũ Thánh `×5` (7 màu) khi kích từ **3 combo trở lên**, áp vào tổng sau combo, trước giáp.
- **Giáp:** Giáp từ lá không đánh chỉ tồn tại **1 turn**, sang lượt sau reset về 0.
- **Nguyên tố & Chí mạng:** Băng / Hỏa / Lôi tối đa **5 stack**, giảm `-1` mỗi lượt. Chí mạng mặc định **10% tỉ lệ, +50% sát thương** cho cả hai bên.
- **Phân loại lá:** Lá lẻ là `3` và `5` (**KHÔNG gồm A**). Lá chẵn là `2` và `4`. Lá `A` tính riêng.
- **Cổ vật & Cổ ngữ:** Cổ vật là trang bị đeo slot bên trái; Cổ ngữ là chúc phúc (mặt ngược là lời nguyền / chú nguyền). 5 tier: Trắng / Xanh lá / Tím / Vàng / 7 màu. **Cổ vật tím chỉ xuất hiện khi đã có Tam Hợp Song Bội.**
- **Tách nguồn nội dung:** Phần của Ngài (`"source": "user"`) luôn ghi ở trên, phần agent đề xuất (`"source": "assistant"`) ghi ở dưới, tách hẳn để dễ biên tập.
- **Giao diện:** 1 cảnh full màn kiểu GrimKeep nhưng tươi sáng; mèo trái, quái phải; bài xoè quạt là điểm nhấn lớn nhất; HUD thu nhỏ, dùng icon tả, không lạm dụng text nhưng tooltip đầy đủ. Máu & giáp chung 1 hàng; buff/debuff chỉ hiện khi dính; chỉ số chi tiết bấm vào nhân vật mới thấy. Cổ ngữ dạng hòn đá khắc vết chém xanh lá/đỏ. Dấu `?` góc phải trên mở sách bách khoa toàn thư.
- **An toàn repo:** Không tự ý public web, không đổi visibility repo, không xóa repo/nhánh của người khác, không ghi đè mất lịch sử trong `docs/design.md`, `docs/changelog.md`, `docs/ideas.md`.

## 3. Quy trình làm việc & kiểm chứng trung thực

- **Nguyên tắc:** Bàn trước, làm sau. Khi Ngài chưa bảo "Sửa"/"Làm", chỉ thảo luận và phác hướng.
- **Nhánh & PR:** Mỗi việc một nhánh (`feat/...`, `fix/...`, `art/...`, `chore/...`). Commit nhỏ, rõ ràng. Không push thẳng `main` trừ khi Ngài yêu cầu rõ.
- **Kiểm thử bắt buộc trước và sau khi sửa:**
  ```powershell
  godot --headless --path . --import
  godot --headless --path . -s res://tests/run_tests.gd
  ```
  Phải đạt tối thiểu **49/49 PASS** (và bổ sung test mới nếu thêm logic).
- **Trung thực tuyệt đối:** Phân biệt rõ phần đã chạy headless test, phần đã chơi/nhìn/nghe trực tiếp trên Windows, và phần mới kiểm bằng code. Không báo "xong" khi chưa kiểm chứng trực tiếp.
- **Cập nhật nhật ký:** Mỗi đợt sửa bắt buộc thêm mục mới vào cuối `docs/changelog.md` ghi rõ yêu cầu của Ngài, tóm tắt đã làm, cách kiểm chứng và phần còn chưa kiểm.
- **Báo cáo ngắn gọn cho Ngài:** Đã làm gì, test ra sao, commit/nhánh nào, còn gì chưa kiểm, cần Ngài quyết gì tiếp theo.
