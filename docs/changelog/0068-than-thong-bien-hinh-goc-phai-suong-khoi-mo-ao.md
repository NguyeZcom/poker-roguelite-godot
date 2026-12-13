# 68. Hiển thị thân phận biến hình của lá Thần Thông ở góc trên bên phải kèm hiệu ứng sương khói mờ ảo (2026-12-13)

## Yêu cầu
- Khi chọn (hoặc hover preview) có lá **Thần Thông** (`10 ❖`), thân phận lá này đang biến thành (số Thức + icon vũ khí) phải hiển thị ở **góc trên bên phải lá bài** (ngang hàng số `10` ở góc trên bên trái) kèm **hiệu ứng sương khói mờ ảo**.

## Thay đổi (`scripts/ui/main.gd`)
- Thêm mảng `_card_wild_badges` song song với các lá trên tay.
- Thêm `_create_wild_morph_badge(card_size, corner_x, corner_y)`:
  - Đặt ở góc trên bên phải lá Thần Thông, ngang hàng `corner_y` của số `10`, nằm trên layer khung viền.
  - Gồm 2 lớp màn sương bo tròn có bóng tỏa mềm (`StyleBoxFlat` + `shadow_size`) kèm tween thở/trôi nhẹ lặp vô hạn (`create_tween().bind_node(root).set_loops()`) và `CPUParticles2D` 10 hạt sương khói mờ bay lững lờ chậm rãi lên trên.
  - Hiển thị số Thức + icon hệ biến hình có viền sáng mờ và màu theo đúng hệ vũ khí biến thành (`PRDeck.SUIT_COLORS[suit]`).
- Thêm `_refresh_wild_morph_badges(eval_indices, preview)` gọi trong `_update_preview_and_highlights()`: tự động đọc `preview["wild_identities"]`, cập nhật đúng Thức + hệ vũ khí biến hình khi lá Thần Thông đang được chọn/hover, và ẩn đi khi bỏ chọn.

## Kiểm chứng
- Godot 4.8 headless `--import`: **EXIT 0**.
- `tests/run_tests.gd`: **61/61 PASS**.
- Smoke cảnh chính 30 frame (`--quit-after 30`): **EXIT 0**, 0 lỗi runtime.
- Kiểm tra thị giác hiệu ứng sương khói trực tiếp trên cửa sổ Windows: chờ người dùng mở shortcut xem trực tiếp.
