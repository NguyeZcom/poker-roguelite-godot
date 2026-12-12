---
name: content-data
description: Quy chuẩn thêm hoặc chỉnh sửa Cổ vật, Cổ ngữ, Lời nguyền, Quái và Lá bài mới trong scripts/data/. Kích hoạt khi biên tập dữ liệu game.
---

# Content & Data Authoring Standard

## 1. Quy chuẩn tách nguồn (BẮT BUỘC)
- Trong `scripts/data/relics.gd`, `scripts/data/blessings.gd` và các bảng dữ liệu tương tự:
  - Phần của **Ngài** ghi ở **trên**, gán `"source": "user"`.
  - Phần agent đề xuất/biến tấu ghi ở **dưới**, tách hẳn bằng comment phân cách, gán `"source": "assistant"` và `"numbers_temporary": true` nếu là số tạm.
- Không bao giờ trộn đề xuất của agent vào phần của Ngài.
- Đồng bộ ghi chú với bản Excel biên tập (`docs/co-ngu-co-vat-la-bai.xlsx` khi có ở local).

## 2. Luật nội dung bất biến
- **Cổ vật tím:** Chỉ xuất hiện trong pool khi người chơi đã có **Tam Hợp Song Bội**.
- **Phân loại lá:** Lá lẻ = `3, 5` (KHÔNG gồm `A`); lá chẵn = `2, 4`; lá `A` tính riêng.
- **Cấm lấy từ `docs/ideas.md`:** Các ý tưởng để dành (như Mèo Thái Giám, biến tấu Tam Hợp khác, mở rộng Giáp nhiều turn) tuyệt đối không đưa vào code khi Ngài chưa ra lệnh.
- **Test:** Mọi thay đổi dữ liệu/logic phải chạy `godot --headless --path . -s res://tests/run_tests.gd` và đạt 100% PASS.
