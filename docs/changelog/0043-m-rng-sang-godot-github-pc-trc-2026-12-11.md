## 43. Mở rộng sang Godot + GitHub, PC trước (2026-12-11)


- Ngài chốt: mở rộng game ra chuẩn Godot; Ngài không biết code và không quan tâm chọn bản nào, ưu tiên ổn định, mới, tối ưu; PC trước; làm chung qua GitHub (không phải Drive), bên làm chung là một agent khác.
- Đã chọn Godot 4.8 stable (bản stable mới nhất ngày 2026-12-11, bản standard GDScript, không cần .NET/C#), PC Windows trước, màn thiết kế 1920x1080 co giãn tới 2560x1440.
- Đã dựng project tại `~/workspace/poker-roguelite-godot/`: project.godot, cảnh chính, scripts/core (deck, hand_evaluator, damage_calculator, status_effects, game_state, map_generator, rewards), scripts/data (combo_data, relics, blessings, enemies — phần của Ngài ở trên, đề xuất của Tiểu nhân ở dưới, ghi rõ nguồn), scripts/ui/main.gd (khung giao diện PC chơi được, art placeholder), docs/ (design, changelog, ideas tách riêng, Excel cổ ngữ/cổ vật/lá mới, COLLABORATING.md), tests/run_tests.gd, README.md tiếng Việt, .gitignore/.gitattributes, preset export Windows.
- Logic đã port: bộ bài 21 lá A-5 + Joker, 12 combo chồng, Tam Hợp x2/x3/x4/x5, giáp 1 lượt, nguyên tố Băng/Hỏa/Lôi, chí mạng 10%/+50%, đổi bài +2/lượt, map rẽ nhánh 11 nút lộ trình 5-7 trận, thưởng 3 phần chọn 1 trong 3 lá mới, cổ vật theo lá cao/thấp/A/chẵn/lẻ (không gồm A)/chất/combo, tier trắng/xanh lá/tím/vàng/7 màu, cổ vật tím cần Tam Hợp Song Bội.
- Đã kiểm thật bằng Godot 4.8 stable headless tải về máy: import project không lỗi, unit test 38/38 đúng (216, 432/648/864/1080, Thùng Phá Sảnh 1300, giáp hết hạn, lá lẻ không gồm A, map 50 lần), cảnh chính chạy headless 10 frame không lỗi. Test còn bắt và đã sửa lỗi chọn lá sảnh: ưu tiên lá cùng chất thùng để 2♥ nằm trong cả 3 nhóm như ví dụ của Ngài.
- Chưa kiểm chứng: chơi trực tiếp bằng chuột trên Windows, export Windows thật (chưa tải export templates), art/âm thanh thật (hiện placeholder), cân bằng số.
- GitHub chưa kết nối nên chưa push. Project đã init git tại chỗ, sẵn sàng push khi GitHub được kết nối; tên repo đề xuất: `poker-roguelite-godot`. File zip dự phòng: `~/workspace/poker-roguelite-godot.zip`.

