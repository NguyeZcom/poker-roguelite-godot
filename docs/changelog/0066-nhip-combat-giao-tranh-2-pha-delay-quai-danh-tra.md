# 66. Nhịp combat giao tranh 2 pha có delay & hoạt ảnh đánh trả rõ ràng (2026-12-13)

## Yêu cầu
- Khi đánh xong không chớp 1 cái xong luôn cả lượt quái; phải có độ trễ chờ quái đánh trả với hoạt ảnh & hiệu ứng rõ ràng, thể hiện đúng cảm giác giao tranh qua lại.

## Thay đổi
- `scripts/core/game_state.gd`:
  - Tách `play_cards(selected_indices)` thành 2 pha rõ ràng `resolve_player_action(selected_indices)` (Pha 1: người chơi Ra Chiêu / Thủ) và `resolve_enemy_turn()` (Pha 2: quái phản công rồi sang lượt mới & rút bài). Giữ nguyên `play_cards()` gọi nối tiếp 2 pha để 100% unit test hiện có tương thích.
- `scripts/ui/main.gd`:
  - Thêm cờ khóa input `_combat_busy` chặn bấm bài, đổi bài, chọn hết/bỏ, ra chiêu và dùng item trong lúc giao tranh đang diễn ra.
  - Thêm `_sync_combat_bars()` cập nhật thanh HP & Giáp tức thì theo từng đòn đánh (chưa rút tay bài mới cho tới khi quái đánh trả xong).
  - Nâng cấp `_on_play_pressed()` thành chuỗi giao tranh 2 pha tuần tự:
    1. **Pha 1 (Người chơi):** Mèo lao tới (`+280px`) → nổ VFX/hit-flash/số sát thương/âm thanh → quái giật lùi (`+34px`) & Mèo rút về → tụt máu quái ngay lập tức (hoặc hiệu ứng Thủ dựng giáp). Nếu quái gục thì chờ `0.55s` rồi mở bảng thưởng.
    2. **Khoảng nghỉ chờ phản công:** Hiện `"👾 <Tên quái> chuẩn bị phản công..."`, chờ `0.45s`, quái lùi lấy đà (`+30px` trong `0.22s`).
    3. **Pha 2 (Quái phản công):** Quái lao mạnh sang trái (`-280px`) → chạm Mèo (nổ `shield_block` nếu Giáp chặn, hoặc `hit_flash` đỏ + số sát thương + Mèo giật lùi `-32px`) → tụt máu/giáp người chơi ngay → chờ `0.32s` rồi mới rút tay bài lượt mới và mở khóa input.

## Kiểm chứng
- Godot 4.8 headless `--import`: **EXIT 0**.
- `tests/run_tests.gd`: **61/61 PASS**.
- Smoke cảnh chính 30 frame (`--quit-after 30`): **EXIT 0**, 0 lỗi runtime.
- Kiểm tra cảm giác nhịp đánh trực tiếp trên cửa sổ Windows: chờ người dùng mở shortcut test.
