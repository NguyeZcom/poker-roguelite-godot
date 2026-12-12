---
name: godot-verify
description: Quy trình chuẩn import project, chạy bộ test 49/49 trên Godot 4.8 stable và kiểm chứng trung thực cho dự án Poker Roguelite. Kích hoạt trước và sau mọi chỉnh sửa code/scene/asset.
---

# Godot 4.8 Verification Runbook

## 1. Kiểm tra công cụ
Đảm bảo lệnh `godot` trỏ tới **Godot 4.8 stable** (`4.8.stable.official`):
```powershell
godot --version
```
Nếu chưa có trong PATH của phiên hiện tại, gọi trực tiếp:
```powershell
& "$env:LOCALAPPDATA\Programs\Godot_4.8\Godot_v4.8-stable_win64_console.exe" --version
```

## 2. Chạy Import & Unit Test (BẮT BUỘC)
Chạy tại thư mục gốc dự án (`project.godot`):
```powershell
godot --headless --path . --import
godot --headless --path . -s res://tests/run_tests.gd
```

Tiêu chí đạt:
- `--import` thoát mã `0`, không có lỗi parse script hay thiếu autoload.
- `tests/run_tests.gd` thoát mã `0` và báo `TEST RESULT: >=49 passed, 0 failed`.
- Nếu có sửa `scripts/core/` hoặc `scripts/data/`, bắt buộc bổ sung test case vào `tests/run_tests.gd`.

## 3. Kiểm chứng trực quan (Khi sửa UI / Art / VFX / Audio)
- Headless **không kiểm được** cảm giác nhìn/nghe, bố cục đè chữ, vệt chém trên nền sáng, hay độ ồn nhạc/SFX.
- Khi sửa UI/Art/VFX/Audio, phải ghi rõ trong báo cáo và PR: đã chạy cửa sổ Godot trên Windows để xem/nghe trực tiếp chưa; nếu chưa thì **báo thẳng là chưa kiểm chứng trực tiếp**.
