# 82. Thêm Cổ vật mặc định lúc khởi đầu: Bậc Thầy Võ Thuật (+50% sát thương cuối khi đủ 5 lá nằm trong Hợp Chiêu) (2026-12-14)

## Yêu cầu & Thay đổi
- **Cổ vật khởi đầu — `Bậc Thầy Võ Thuật` (`bac_thay_vo_thuat`):**
  - *Mô tả:* "Tinh thông mọi loại võ thuật nhưng luôn trong trạng thái cuồng chiến. Khi dùng cả 5 Lá đều được sử dụng và nằm trong Hợp Chiêu thì tăng 50% sát thương cuối."
- `scripts/data/relics.gd`:
  - Thêm `bac_thay_vo_thuat` (`tier: "yellow"`, `starter_only: true`, `kind: "all_five_used_mult"`, `amount: 0.50`), không rơi trùng trong `available_pool()`, xuất `all_five_used_bonus` trong `damage_options()`.
- `scripts/core/damage_calculator.gd`:
  - Kiểm tra nếu đánh `>= 5` lá và toàn bộ các lá đã đánh đều nằm trong ít nhất 1 Hợp Chiêu thực sự (không tính `don_kich`): nhân thêm `×1.50` (+50%) vào sát thương cuối trước giáp và trả cờ `all_five_used_active`.
- `scripts/core/game_state.gd`:
  - Khởi tạo sẵn `relic_ids = ["bac_thay_vo_thuat"]` trong `new_run()`.
- `scripts/ui/main.gd`:
  - Hiển thị `(+50%)` trên thanh tổng sát thương preview khi đang kích; nháy sáng cổ vật **Bậc Thầy Võ Thuật** ở cột trái trong chuỗi giao tranh khi kích hoạt.
- `tests/run_tests.gd`:
  - Thêm 2 unit test xác nhận khởi đầu đeo sẵn `bac_thay_vo_thuat`, kích `+50%` khi cả 5 lá nằm trong Hợp Chiêu và **không** kích khi có lá thừa (**68/68 PASS**).

## Kiểm chứng
- Godot 4.8 headless `--import` PASS · `tests/run_tests.gd` **68 passed, 0 failed** · smoke 30 frame PASS.
