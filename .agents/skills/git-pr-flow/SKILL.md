---
name: git-pr-flow
description: Quy chuẩn tách nhánh, commit nhỏ, cập nhật docs/changelog.md và mở Pull Request vào main qua GitHub CLI (gh). Kích hoạt khi chuẩn bị commit, push hoặc mở PR.
---

# Git & Pull Request Workflow

## 1. Quy tắc nhánh
- `main` luôn là bản sạch chạy được (49/49+ PASS). **Không push thẳng `main`** trừ khi Ngài yêu cầu rõ.
- Quy ước tên nhánh:
  - `feat/<tên-việc>` (ví dụ `feat/art-cat`, `feat/effekseer-vfx`, `feat/audio-assets`)
  - `fix/<tên-lỗi>` (ví dụ `fix/combat-bug`)
  - `chore/<tên-việc>` (ví dụ `chore/antigravity-setup`, `chore/windows-export`)
  - `docs/<tên-việc>`
- Kiểm tra `docs/ROADMAP.md` trước khi sửa `scenes/main.tscn` hoặc `project.godot` để tránh xung đột giữa nhiều agent.

## 2. Checklist trước khi commit & mở PR
1. Chạy `godot --headless --path . --import` và `godot --headless --path . -s res://tests/run_tests.gd` — phải PASS 100%.
2. Cập nhật thêm mục mới vào cuối `docs/changelog.md` (không xóa/ghi đè mục cũ):
   - Yêu cầu chính xác của Ngài
   - Tóm tắt đã làm gì
   - Đã kiểm chứng bằng cách nào
   - Còn gì chưa kiểm chứng
3. Cập nhật trạng thái trong `docs/ROADMAP.md` nếu đổi tiến độ milestone.
4. Commit nhỏ, thông điệp rõ ràng, push nhánh và mở PR bằng `gh pr create --base main`.

## 3. Mẫu mô tả Pull Request
- **Mục tiêu / Yêu cầu của Ngài:** ...
- **Tham chiếu thiết kế:** `docs/design.md` mục ... / `docs/JUICE_VFX_AUDIO.md`
- **Đã thay đổi:** ...
- **Kiểm chứng:** `tests/run_tests.gd` (X/X PASS), đã/chưa chạy trực tiếp cửa sổ Windows.
- **Chưa kiểm / Rủi ro biết trước:** ...
