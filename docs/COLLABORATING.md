# Làm chung qua GitHub — Hội Bài Thủ Rừng Nấm

Tài liệu này dành cho người/agent làm chung project Godot này.
Ngài (chủ game) không code; mọi quyết định thiết kế của Ngài nằm trong
`docs/design.md`, nhật ký ở `docs/changelog.md`, ý tưởng để dành ở
`docs/ideas.md` (tách riêng, chưa làm).

## Phiên bản dùng chung

- **Godot 4.8 stable**, bản standard (GDScript), Windows x86_64 cho PC trước.
- Cả nhóm dùng cùng một phiên bản. Đừng nâng/hạ phiên bản engine trong
  pull request tính năng; nâng engine là một việc riêng, báo trước.
- Màn hình thiết kế 1920×1080, stretch `canvas_items`, giữ 16:9.

## Branch và pull request

- `main` là bản chạy được. Không đẩy thẳng lên `main`.
- Mỗi việc một branch: `feat/<việc>`, `fix/<lỗi>`, `art/<việc>`, `docs/<việc>`.
- Trước khi mở pull request, chạy test logic:

  ```sh
  godot --headless --path . --import
  godot --headless --path . -s res://tests/run_tests.gd
  ```

- Pull request ghi rõ: sửa gì, theo mục nào trong `docs/design.md`,
  test nào đã chạy, phần nào chưa kiểm chứng trực tiếp trong gameplay.
- File cảnh `.tscn` và `project.godot` rất dễ xung đột: hạn chế hai người
  sửa cùng một cảnh cùng lúc; nếu phải sửa, báo nhau trước.

## Không được tự ý đổi

- Bộ bài chỉ A-5 × 4 chất + Joker; không 10/J/Q/K.
- Công thức chồng combo và các ví dụ đã chốt (216, 1300, Tam Hợp ×2–×5).
- Giáp chỉ 1 lượt; lá lẻ không gồm A; cổ vật tím cần Tam Hợp Song Bội.
- Không đưa ý tưởng trong `docs/ideas.md` vào game khi Ngài chưa bảo.
- Không ghi đè `docs/design.md`, `docs/changelog.md`, `docs/ideas.md`.
  Thay đổi thiết kế phải thêm mục mới vào `docs/changelog.md` ghi ngày,
  nội dung Ngài chốt, và trạng thái đã làm/chưa làm.

## Nguồn gốc cổ vật / cổ ngữ / lá bài mới

- Phần của Ngài ghi ở trên, phần trợ lý/agent đề xuất ghi ở dưới, tách hẳn.
- Trong code: `"source": "user"` hoặc `"source": "assistant"` cho từng mục,
  số tạm đánh dấu `"numbers_temporary": true`.
- Excel biên tập chính: `docs/co-ngu-co-vat-la-bai.xlsx`
  (tab Cổ ngữ / Cổ vật / Lá bài mới / Lời nguyền - Chú nguyền,
  cột Quyết định của Ngài: Giữ/Sửa/Xóa/Để dành).
- Thêm mục mới thì cập nhật cả Excel lẫn `scripts/data/*.gd` tương ứng.

## Art, nhạc, file nặng

- Art/nhạc/font để trong `assets/`. File rất nặng (video, bản build)
  không đẩy lên GitHub; thư mục `build/` đã nằm trong `.gitignore`.
- Placeholder hiện tại (chữ + màu) được thay dần bằng art thật;
  nền art luôn nằm dưới chữ/ảnh, không đè lên HUD.

## Kiểm chứng trung thực

- Phân biệt rõ: đã chạy test, đã lái thử trong gameplay, hay mới kiểm
  qua code. Không báo "đã xong" cho phần chưa chạy thật.
- Lỗi biết trước và phần chưa làm ghi vào pull request, không giấu.
