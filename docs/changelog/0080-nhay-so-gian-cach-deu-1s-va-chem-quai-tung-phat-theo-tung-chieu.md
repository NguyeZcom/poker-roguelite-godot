# 80. Nhảy số giãn cách đều 1.0s/chiêu + Chém quái từng phát theo từng chiêu (0→dmg1 chém → 0→dmg2 chém...) (2026-12-14)

## Yêu cầu & Thay đổi (`scripts/ui/main.gd`)
- **Làm chậm rõ animation để dễ kiểm tra:** tăng thời gian trượt chọn/bỏ chọn bài lên `0.24s` và pop-in icon combo lên `0.26–0.28s`.
- **Chuỗi đếm số đều + chém từng phát theo từng chiêu (`_play_per_combo_attack_sequence`) — LUÔN CHẠY mỗi khi bấm `Ra Chiêu!`** (không phụ thuộc tùy chọn `"Tự tính sát thương"`, vì `"Tự tính sát thương"` chỉ điều khiển việc hiện/ẩn tổng sát thương preview trước khi đánh):
  - Lần lượt đi qua từng Hợp Chiêu kích hoạt từ trái sang phải (yếu → mạnh):
    1. Icon chiêu phóng to `1.32×` + sáng vàng; các **Cổ Vật** có ảnh hưởng tới chiêu đó (và Tam Hợp nếu kích) nháy sáng vàng + nảy `1.18×`.
    2. Ô số sát thương reset về `⚔ 0` rồi nhảy đếm **giãn cách đều tuyệt đối trong đúng `1.0s`** (`10` nấc đều, mỗi nấc `0.10s`, chia trung bình `hit_dmg * step / 10` — vd `0 → 26` đi đều `3, 5, 8, 10, 13, 16, 18, 21, 23, 26`, không bị dồn số đầu).
    3. Sau khi đếm xong chiêu `k`, Hero lao lên **chém quái 1 phát đúng `hit_dmg`**, nổ VFX + số sát thương + quái giật lùi + **thanh máu/giáp quái tụt đúng `hit_dmg` ngay tại phát chém đó**, rồi Hero rút về.
    4. Nghỉ `0.22s`, reset ô số về `⚔ 0` rồi mới chuyển sang chiêu `k+1` (vd `0 → 53` trong `1.0s` → chém phát 2 `53` dmg → ...).
- **Bảo toàn 100% thay đổi của 5.2 (`0079`):** giữ nguyên Chibi Hero, HUD HP nằm trên EXP góc trái trên, và bộ icon không khung mới.

## Kiểm chứng
- Godot 4.8 headless `--import`: **EXIT 0**, 0 lỗi.
- `tests/run_tests.gd`: **64 passed, 0 failed**.
- Smoke cảnh chính 30 frame (`--quit-after 30`): **EXIT 0**, 0 lỗi runtime.
- Kiểm tra trực tiếp trên Windows: chờ người dùng mở shortcut, **tắt `"Tự tính sát thương"` trong `⚙`** rồi bấm `Ra Chiêu!` để xem chuỗi đếm 1.0s + chém từng phát.
