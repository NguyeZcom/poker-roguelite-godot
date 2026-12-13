# 64. Thay text preview giữa bằng hàng icon cụm Hợp Chiêu + tổng sát thương (hover xem công thức dmg) & sửa icon đầu lá bài (2026-12-13)

## Yêu cầu
- Bỏ khối text nhiều dòng liệt kê từng công thức ở giữa màn hình (`_preview_label`).
- Thay bằng **hàng ngang icon đại diện các cụm Hợp Chiêu** đang kích hoạt (cùng nhóm đứng cạnh nhau, nhóm khác giãn cách rõ — ví dụ kích 2 chiêu Kích Thổ + 2 chiêu Bách Hoa thì hiện 2 icon Kích Thổ + 2 icon Bách Hoa) kèm **số tổng sát thương ở bên phải** (và nhãn Giáp nếu > 0).
- Khi người chơi **rê chuột vào từng icon**, hiện tooltip hiển thị **tên chiêu**, **tên nhóm** và **công thức tính sát thương chi tiết** của chính chiêu đó (`(điểm nền + điểm lá [+ bonus]) × hệ số = sát thương`).
- Tiện tay sửa lỗi icon trên đầu lá bài bị ép dẹp dọc do `AUTOWRAP_WORD_SMART` (chuyển sang `AUTOWRAP_OFF`).

## Thay đổi (`scripts/ui/main.gd`)
- Thay `_preview_label` bằng `_preview_box: HBoxContainer` (`x=420, y=580, w=1040, h=56`, canh giữa).
- Thêm `_refresh_center_preview_icons(eval_indices, preview)` dựng các cụm badge `44×44` có viền màu theo nhóm (`separation = 4` trong cụm, `16` giữa cụm) + badge tổng sát thương `⚔ <dmg>` (kèm `(×N)` nếu kích Tam Hợp) + badge `🛡 +<shield>` khi `shield_gain > 0`.
- Thêm `_show_preview_line_tooltip(line, tam_mult, anchor)` mở `_combo_tooltip_panel` khi hover từng icon.
- Thêm `sym_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF` trong `_refresh_card_combo_icons`.

## Kiểm chứng
- Godot 4.8 headless `--import`: **EXIT 0**.
- `tests/run_tests.gd`: **61/61 PASS**.
- Smoke cảnh chính 30 frame (`--quit-after 30`): **EXIT 0**, 0 lỗi runtime.
- Kiểm tra thị giác trực tiếp trên cửa sổ Windows: chờ người dùng mở shortcut xem trực tiếp.
