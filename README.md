# Hội Bài Thủ Rừng Nấm — Poker Roguelite (Godot)

Game roguelite đánh bài Poker rút gọn: mèo kiếm sĩ đánh bài dẹp loạn rừng nấm.
Bản này là project **Godot** dựng lại từ bản web, để mở rộng và làm chung qua GitHub.

- **Engine:** Godot **4.8 stable** (bản stable mới nhất ngày 2026-12-11; ưu tiên ổn định, mới, tối ưu theo chốt của Ngài). Dùng bản **standard (GDScript)**, không cần bản .NET/C#.
- **Nền tảng:** PC Windows trước. Màn hình thiết kế 1920×1080, co giãn tốt tới 2560×1440 (stretch `canvas_items`, giữ tỉ lệ 16:9).
- **Ngôn ngữ code:** GDScript, comment tiếng Việt ở những chỗ quan trọng.

## Mở project

1. Tải Godot 4.8 stable (Windows x86_64, bản standard) từ trang chính thức: https://godotengine.org/download/archive/4.8-stable
2. Giải nén, mở Godot, bấm **Import**, chọn file `project.godot` trong thư mục này.
3. Bấm **F5** (hoặc nút Play) để chạy. Cảnh chính là `scenes/main.tscn`.

> Nếu máy bạn có Godot 4.7.x: project vẫn mở được về mặt logic, nhưng Editor có thể cảnh báo khác phiên bản. Khuyến nghị dùng đúng 4.8 stable để cả nhóm giống nhau, tránh sửa file lẫn nhau.

## Chạy test logic

Test không cần mở giao diện, chạy headless:

```sh
godot --headless --path . --import
godot --headless --path . -s res://tests/run_tests.gd
```

Test kiểm các ví dụ đã chốt: tay A♥4♥3♥2♦2♥ = 216, Tam Hợp ×2/×3/×4/×5 = 432/648/864/1080, Thùng Phá Sảnh + Joker = 1300, A5553 chỉ tính điểm 555, giáp hết hạn sau 1 lượt, lá lẻ không gồm A, bản đồ 11 cột với lộ trình 5–7 trận.

## Export Windows

1. Trong Godot: **Editor → Manage Export Templates → Download and Install** (đúng phiên bản 4.8).
2. **Project → Export…**, preset **Windows Desktop** đã có sẵn trong `export_presets.cfg`.
3. Bấm **Export Project**, chọn thư mục `build/windows/` (thư mục build đã nằm trong `.gitignore`, không đẩy lên GitHub).

## Cấu trúc thư mục

```
project.godot          Cấu hình project (PC 1920x1080, cảnh chính)
export_presets.cfg     Preset export Windows Desktop
scenes/main.tscn       Cảnh chính (khung UI, dựng node bằng code)
scripts/
  core/
    deck.gd              Bộ bài 21 lá A-5 x4 chất + Joker, phân loại lá
    hand_evaluator.gd    Nhận diện TẤT CẢ combo kích hoạt (chồng combo)
    damage_calculator.gd Tính sát thương, Tam Hợp, Băng, chí mạng, giáp
    status_effects.gd    Nguyên tố Băng/Hỏa/Lôi, chí mạng, giáp theo lớp
    game_state.gd        Trạng thái run + trận, đổi bài, Ra Chiêu, intent quái
    map_generator.gd     Bản đồ cây rẽ nhánh 11 cột tới Boss
    rewards.gd           Thưởng sau trận: 3 phần, chọn 1 trong 3 lá mới
  data/
    combo_data.gd        Bảng 12 combo, 4 nhóm, điểm/hệ số gốc
    relics.gd            Cổ vật (phần của Ngài ở trên, đề xuất ở dưới)
    blessings.gd         Cổ ngữ + lời nguyền/chú nguyền (tách nguồn như trên)
    enemies.gd           Quái/Boss và intent 5 bước
  fx/                  Fx autoload: hit-stop, shake, hạt, slash, số dmg
  audio/
    audio_manager.gd   AudioMan autoload: bus, ducking, nhạc adaptive, SFX
  ui/
    main.gd              Giao diện: mèo trái quái phải, bài xoè quạt,
                         bảng combo, đá cổ ngữ, sách ?, bản đồ, thưởng
data/                  Chỗ để bảng dữ liệu ngoài (JSON/CSV) sau này
assets/art|audio|fonts Art, nhạc, font thật (hiện là placeholder)
docs/
  design.md            Thiết kế đầy đủ để dựng lại trên engine
  changelog.md         Nhật ký chỉnh sửa theo thời gian
  ideas.md             Ý tưởng để dành (TÁCH RIÊNG, chưa làm)
  co-ngu-co-vat-la-bai.xlsx  Excel cổ ngữ/cổ vật/lá mới, phân tab
tests/run_tests.gd     Unit test logic, chạy headless
tools/                 Script phụ trợ của nhóm
```

## Juice / VFX / Audio

Lớp hiệu ứng chuyên nghiệp native Godot: autoload `Fx` (hit-stop, trauma
shake, hạt nguyên tố pooled, vệt chém, số sát thương, confetti) và
`AudioMan` (bus Music/SFX/UI/Ambience/Voice, ducking, nhạc adaptive,
SFX variation). Shader ở `shaders/`, code ở `scripts/fx/` +
`scripts/audio/`. Kế hoạch, license addon và pipeline asset:
`docs/JUICE_VFX_AUDIO.md`. Âm thanh hiện là placeholder nguyên bản
tạo bằng code; art nhân vật/nền vẫn placeholder.

## Luật cốt lõi (đừng tự ý đổi)

Đọc kỹ `docs/design.md` trước khi sửa. Tóm tắt những điều không được phá:

- Bộ bài **chỉ** A, 2, 3, 4, 5 × 4 chất + 1 Joker. **Không bao giờ** có 10/J/Q/K.
- Điểm lá: A = 11, 2–5 đúng số, Joker = 10 và là wild.
- 12 combo, 4 nhóm; sát thương tính riêng cho **mọi** combo kích hoạt rồi cộng lại, lá trùng tính điểm trong từng combo nó tham gia.
- Tam Hợp: kích từ 3 combo thì tổng ×2 (Song Bội) / ×3 (Tam Liên) / ×4 (Tứ Phúc) / ×5 (Ngũ Thánh), áp trước giáp.
- Giáp từ lá không đánh **chỉ tồn tại 1 lượt**.
- Nguyên tố Băng/Hỏa/Lôi max 5 stack, −1 mỗi lượt; chí mạng mặc định 10% / +50% cả hai bên.
- Lá lẻ = 3, 5 — **không gồm A**. Lá chẵn = 2, 4. Lá A tính riêng.
- Cổ vật tím chỉ xuất hiện khi đã có Tam Hợp Song Bội.
- Ý tưởng trong `docs/ideas.md` là để dành, **chưa làm** trừ khi Ngài bảo.

## Nguồn gốc nội dung: của Ngài vs đề xuất

Ngài chốt ngày 2026-12-11: cái nào của Ngài ghi ở trên, cái nào trợ lý sáng tạo/biến tấu ghi ở dưới, tách hẳn ra để dễ biên tập.

- Trong `scripts/data/relics.gd` và `scripts/data/blessings.gd`, mỗi mục có trường `"source": "user"` (của Ngài) hoặc `"source": "assistant"` (đề xuất, số tạm).
- File Excel `docs/co-ngu-co-vat-la-bai.xlsx` là bản biên tập chính: mỗi tab phần trên của Ngài, phần dưới là đề xuất, có cột **Quyết định của Ngài** (Giữ/Sửa/Xóa/Để dành).
- Khi thêm cổ vật/cổ ngữ/lá mới, ghi rõ nguồn và cập nhật cả Excel lẫn file data tương ứng. Không trộn đề xuất vào phần của Ngài.

## Làm chung qua GitHub

Xem `docs/COLLABORATING.md`. Tóm tắt: mỗi việc một branch, không sửa thẳng `main`, không ghi đè `docs/design.md`/`docs/changelog.md`/`docs/ideas.md` mà không ghi nhật ký, chạy test trước khi mở pull request.
