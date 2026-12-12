# ROADMAP & Bảng Điều Phối Đa Agent — Hội Bài Thủ Rừng Nấm

File này giúp Ngài và các agent theo dõi tiến độ từng milestone, nhánh đang mở và tránh sửa đụng nhau các file nhạy cảm (`scenes/main.tscn`, `project.godot`).

Cập nhật lần cuối: 2026-12-12

---

## 1. Trạng thái nền tảng (Baseline)

- **Engine:** Godot 4.8 stable (`4.8.stable.official`)
- **Nhánh `main` hiện tại:** commit `7ed7945` — Core logic + UI placeholder + Juice/Fx/Audio procedural
- **Unit test chuẩn:** `49/49 PASS` (`tests/run_tests.gd`)

---

## 2. Lộ trình Milestone ưu tiên

| Milestone | Nhánh đề xuất | Mục tiêu chính | Trạng thái | Ghi chú / File nhạy cảm |
|---|---|---|---|---|
| **M0 — Quản trị Antigravity** | `chore/antigravity-setup` | `AGENTS.md`, `.agents/skills/*`, `docs/ROADMAP.md` | Đang làm | Không đụng `.tscn` / `project.godot` |
| **M1 — Art thật & Animation** | `feat/art-cat` | Thay placeholder mèo, quái, nền rừng nấm, lá bài A–5 + Joker, `AnimationPlayer` | Chưa làm | Đụng `assets/art/`, `scenes/`, `scripts/ui/main.gd` |
| **M2 — Effekseer VFX (MIT)** | `feat/effekseer-vfx` | Tích hợp Effekseer Godot 4 plugin, thay/bổ sung VFX chém/nguyên tố/Tam Hợp, giữ contract `Fx` | Chưa làm | Đụng `addons/`, `scripts/fx/`, `project.godot` |
| **M3 — Audio / Music / SFX thật** | `feat/audio-assets` | Thay stream procedural bằng WAV/OGG chuẩn `-24 LUFS`, giữ contract `AudioMan` | Chưa làm | Đụng `assets/audio/`, `scripts/audio/` |
| **M4 — Kiểm cảm giác & Export Windows** | `chore/windows-export` | Chơi thử chuột thật, quay capture kiểm animation/VFX/audio, tải Export Templates 4.8, build thử Windows | Chưa làm | Đụng `export_presets.cfg`, cân bằng `scripts/data/` |
| **M5 — Cân bằng & Nội dung mở rộng** | `feat/balance-pass` | Cân bằng HP/dmg/vàng/map, biên tập Cổ vật/Cổ ngữ theo quyết định của Ngài | Chưa làm | Chờ Ngài duyệt bảng Excel nguồn gốc |

---

## 3. Quy tắc tránh xung đột giữa các Agent

- Chỉ **1 nhánh tại một thời điểm** được sửa `project.godot` hoặc `scenes/main.tscn`. Nếu cần sửa, ghi rõ tên nhánh vào cột Ghi chú ở bảng trên.
- Các hạng mục trong `docs/ideas.md` **không đưa vào Roadmap** cho tới khi Ngài ra lệnh chuyển sang thiết kế chính.
