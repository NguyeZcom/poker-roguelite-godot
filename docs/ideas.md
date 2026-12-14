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

## Ý tưởng 3 — Mở rộng Giáp trong tương lai (đã ghi trong thiết kế, nhắc lại ở đây để khỏi quên)

- Đây là hướng mở rộng, chưa phải luật hiện tại. Luật hiện tại: Giáp chỉ 1 turn.
- Ý tưởng sau này:
  - Tăng hệ số giáp: lá không đánh cho Giáp ×1.5, ×2...
  - Giữ được Giáp trong x turn.
  - Bắt đầu với x Giáp đầu turn.
- Trạng thái: ý tưởng mở rộng, chưa làm, chỉ tính sẵn kiến trúc.

---

## Ý tưởng 4 — Ghi chú bổ sung sau test giao diện & Hợp Chiêu (2026-12-14)

- **1. Thêm Hợp Chiêu `Ngũ Hoa Bách Hợp`:** Combo 5 lá cùng Thức (ví dụ: 5 lá Thức 5, bao gồm cả trường hợp có Thần Thông biến thành cùng Thức đó; thuộc nhóm Bách Hoa Tụ Hợp).
- **2. Thêm Cổ Vật `+1 lần đổi bài mỗi lượt`:** Tăng số lượt đổi bài cộng thêm mỗi turn thêm +1.
- **3. Tăng tỉ lệ ra lá `1 sao` ở thưởng chọn bài:** Thưởng chọn bài thường xuyên ra lá `1★` hơn so với hiện tại.
- **4. Tinh chỉnh vị trí số góc trái trên lá bài:** Dời con số (và icon góc trái trên) lên trên `15px` và sang trái `15px` để gọn vào góc, hết bị rời rạc.
- **5. Tinh chỉnh vị trí số `+5` / `+10`... góc trên phải lá có sao:** Dời sang trái `15px`, giữ nguyên chiều ngang (cùng hàng ngang).
- **6. Hiện lá bài khi được thăng cấp từ Cổ Ngữ:** Khi một lá bài nào đó được thăng cấp từ Cổ Ngữ, hiển thị rõ chính lá bài đó lên màn hình để người chơi biết lá nào vừa được nâng.
- **7. Giao diện Thăng tiến Võ học hiển thị lá bài thu nhỏ:** Phần chọn lá để Thăng tiến Võ học phải hiển thị dạng lưới lá bài thu nhỏ trực quan tương tự popup Chồng bài rút / Chồng bài bỏ (không dùng nút text đơn điệu).
- **8. Nhịp sử dụng & nhắc nhở Thăng tiến Võ học:** Nhắc nhở người chơi khi lên cấp; **chỉ được dùng Thăng tiến ở giai đoạn sau khi nhận thưởng và sau khi hạ gục Boss**; người chơi có thể **bỏ qua để dành** lượt sau tăng dồn.
- Trạng thái: **đã triển khai hoàn tất vào game (2026-12-14, xem `docs/changelog/0077`).**

---

## Ý tưởng 5 — Sự kiện / Cửa hàng hoàn chỉnh & Thăng tiến ngoài giao tranh (2026-12-14)

- **1. Dựng hoàn chỉnh tính năng Sự kiện, Cửa hàng, Chợ đen, Trại nghỉ, Rương...:** Khi vào các nút Sự kiện / Cửa hàng / Chợ đen... phải mở giao diện lựa chọn hoàn chỉnh có Unified Tooltip đầy đủ cho từng lựa chọn (không chỉ hiện 1 dòng text tự động cộng/trừ như hiện tại).
- **2. Thăng tiến Võ học dùng được bất cứ lúc nào NGOÀI giao tranh:** Khi lên cấp / nhận điểm Thăng tiến Võ học ở Sự kiện, Tượng võ học, sau nhận thưởng, hạ Boss... người chơi có thể bấm tăng điểm ngay lập tức — nguyên tắc chung là **dùng được bất cứ lúc nào khi không đang trong trận giao tranh** (và vẫn có thể bỏ qua để dành).
- **3. Viết lại mô tả Cổ vật `Bậc Thầy Võ Thuật` chuẩn xác hơn:** Sau đoạn giới thiệu đầu thì xuống hàng, dòng tiếp theo ghi rõ: `"Khi cả 5 Lá bài đều được sử dụng trong Hợp Chiêu, sát thương cuối tăng 50%."`
- **4. Tối ưu hiển thị khi cầm 6 lá (Màn 2–3):** Giảm nhẹ kích thước lá bài & xếp khít hơn khi `hand.size() >= 6` để không chiếm quá nhiều chiều ngang và tuyệt đối không đè lên cụm nút `Tự Chọn / Bỏ / Ra Chiêu` bên phải (hoặc cụm Đổi bài bên trái).
- **5. Popup hiển thị trực quan khi nhận bất kỳ phần thưởng/vật phẩm/Cổ vật mới:** Nhận item, Cổ vật, Đan dược... đều phải bật popup đẹp hiển thị rõ ràng (giống popup nhận/nâng lá bài), không dùng dòng text thông báo đơn điệu.
- **6. Thêm Hợp Chiêu 6 lá `Vạn Hoa Phần Thiên` (nhóm Bách Hoa Tụ Hợp):** Combo **6 lá cùng Thức** (chưa có trong 16 Hợp Chiêu hiện tại).
- **7. Thêm Hợp Chiêu 6 lá tối thượng `Lục Nguyên Thôn Thiên` (nhóm Linh Khí Quy Nguyên, gắn với thang Boss Màn 3 ~`100.000 HP`):**
  - Bản 1 Thần Thông (5 lá cùng Vũ khí đủ Thức 1–5 + 1 Thần Thông): **`999 × 10`** (~`10k` gốc; ăn Tam Hợp + Bậc Thầy + Chí mạng lên `50k–90k`).
  - Bản 2 Thần Thông (4 lá cùng Vũ khí khác Thức + 2 Thần Thông tạo Thùng Phá Sảnh 6 lá): **`3456 × 12`** (~`41.5k` gốc; ăn Tam Hợp + Bậc Thầy + Chí mạng đủ kết liễu Boss 3 `100k HP`, không cộng dồn chồng lên bản 1 Thần Thông).
- Trạng thái: **đã triển khai hoàn tất vào game (2026-12-15, xem `docs/changelog/0077`).**

---

## Cách dùng file này

- Ngài ghi thêm ý tưởng mới thì Tiểu nhân thêm vào đây, không lẫn vào file thiết kế chính.
- Khi Ngài bảo “làm ý tưởng số X”, Tiểu nhân mới chuyển ý tưởng đó sang file thiết kế chính và làm vào game.
- Không tự ý lấy ý tưởng trong file này đưa vào game khi Ngài chưa bảo.
