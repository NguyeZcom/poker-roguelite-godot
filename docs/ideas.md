# Hội Bài Thủ Rừng Nấm — Ý tưởng để dành (tách riêng)
## Hội Bài Thủ Rừng Nấm

File này chỉ chứa ý tưởng Ngài ghi để sau moi ra dùng. Chưa làm, chưa đưa vào thiết kế chính, chưa đưa vào game, trừ khi Ngài bảo làm.

Ngày tạo: 2026-12-11
File thiết kế chính: `workspace/poker-roguelite-design.md`
File nhật ký chỉnh sửa: `workspace/poker-roguelite-changelog.md`

---

## Ý tưởng 1 — Mèo bị dọa thiến, unlock Mèo Thái Giám (2026-12-11)

- Mèo bị dọa thiến nếu không cứu thế giới được.
- Trong lần chơi thua thứ 3, mèo sẽ bị thiến và unlock **Mèo Thái Giám** — nhân vật mới.
- Mèo Thái Giám: chỉ số ban đầu HP giảm, nhưng được **Cổ Vật Quỳ Hoa Bảo Điển**.
- Chi tiết nghĩ sau.
- Trạng thái: ý tưởng, chưa làm, chưa thiết kế chi tiết Quỳ Hoa Bảo Điển.

---

## Ý tưởng 2 — Các biến tấu Tam Hợp để dành cho Cổ vật khác (2026-12-11)

- Nguồn: lúc bàn về Tam Hợp Tam Liên / Tứ Phúc / Ngũ Thánh, Tiểu nhân nghĩ ra mấy biến tấu, Ngài bảo để cho cổ vật khác sau này, không dùng cho dòng Tam Hợp (dòng Tam Hợp chỉ đơn giản ×2 / ×3 / ×4 / ×5).
- Các ý tưởng để dành:
  - Liên hoàn: kích 3 combo liên tiếp trong 3 lượt thì giữ buff.
  - +4 phúc: kích 3 combo thì cộng thêm 4 phúc nhỏ như +điểm bài, +hệ số, +giáp, +vàng.
  - 5 thánh: kích 3 combo thì cộng thêm hiệu ứng của 5 thánh, ví dụ 5 combo cùng nổ thì ×3.
- Trạng thái: ý tưởng, chưa làm, chưa gán cho cổ vật cụ thể nào.

---

## Ý tưởng 3 — Hệ thống Nguyên tố Băng / Hỏa / Lôi (tạm loại ra khỏi gameplay 2026-12-16, giữ lại ý tưởng)

- **Nội dung:** 3 nguyên tố **Băng** (-10% dmg/stack), **Hỏa** (5% Max HP/turn/stack), **Lôi** (xuyên giáp, +10% crit rate, +20% crit dmg/stack), tối đa 5 stack, giảm 1/turn; đi kèm Cổ ngữ `Lá Nguyên Tố`, Cổ vật `Ấn Nguyên Tố`, `Nguyền Đòn Nguyên Tố`, và intent nguyên tố của quái.
- **Lý do tạm loại (2026-12-16):** Tập trung làm sạch lõi võ học (Cổ ngữ khắc lá bài, Cổ vật toàn cục theo Thức / Hệ võ / Nhóm Hợp Chiêu + nâng cấp cấp độ) trước, chưa chồng cơ chế nguyên tố vào giai đoạn hiện tại. Kiến trúc `PRStatusEffects` vẫn được giữ sẵn trong code để sau này bật lại dễ dàng khi cần.
- Trạng thái: **tạm loại khỏi gameplay hiện hành, giữ lại ý tưởng để bàn sau.**

---

## Cách dùng file này

- Ngài ghi thêm ý tưởng mới thì Tiểu nhân thêm vào đây, không lẫn vào file thiết kế chính.
- Khi Ngài bảo “làm ý tưởng số X”, Tiểu nhân mới chuyển ý tưởng đó sang file thiết kế chính và làm vào game.
- Không tự ý lấy ý tưởng trong file này đưa vào game khi Ngài chưa bảo.
