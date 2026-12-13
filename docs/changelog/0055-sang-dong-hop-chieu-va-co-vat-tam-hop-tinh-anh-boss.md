## 55. Sáng đầu dòng Hợp Chiêu khi chọn bài & Chuyển dòng Tam Hợp sang Cổ Vật (bậc cao chỉ rơi Tinh anh / Boss) (2026-12-13)

- **Yêu cầu của Ngài (mục 8–10):**
  8. Khi kích được hệ combo nào lúc chọn bài, Bảng Hợp Chiêu phải có hiệu ứng sáng ở đầu dòng combo đó cho dễ hình dung.
  9. Tam Hợp Song Bội là **Cổ Vật**, không phải Cổ ngữ.
  10. Tam Hợp bậc cao (Tam Liên, Tứ Phúc, Ngũ Thánh) **chỉ xuất hiện ở Tinh anh / Boss** và điều kiện mở khóa là **sau khi đã có Tam Hợp Song Bội trên người**.
- **Đã làm (nhánh `feat/kiem-quyen-am-khi-act1`):**
  - `scripts/data/relics.gd`, `scripts/data/blessings.gd`: Chuyển toàn bộ dòng `tam_hop_song_boi`, `tam_hop_tam_lien`, `tam_hop_tu_phuc`, `tam_hop_ngu_thanh` từ `PRBlessings` sang `PRRelics.USER_RELICS`; thêm `PRRelics.tam_hop_level(relic_ids)`, `PRRelics.has_tam_hop_song_boi(relic_ids)` và điều kiện `elite_boss_only` + `requires_song_boi` trong `PRRelics.available_pool(has_song_boi, source_tier)`.
  - `scripts/core/game_state.gd`: Đọc `tam_hop_level` từ `PRRelics.tam_hop_level(relic_ids)` trong `preview()` và `play_cards()`.
  - `scripts/ui/main.gd`:
    - Mỗi dòng trong Bảng Hợp Chiêu có biểu tượng đầu dòng (`·` → `◆` vàng sáng) kèm viền trái vàng & nền xanh sáng khi Hợp Chiêu đó đang được kích bởi các lá đã chọn (`_refresh_combo_highlights`).
    - Rương thường dùng `source_tier = "normal"`; thắng Tinh anh / Boss rơi cổ vật từ `PRRelics.available_pool(..., "elite"/"boss")`.
  - `tests/run_tests.gd`: Thêm 3 test xác minh Tam Hợp là Cổ vật (không còn trong Cổ ngữ), Tam Hợp bậc cao bị chặn ở nguồn thường hoặc khi chưa đeo Song Bội, và mở khóa ở Tinh anh/Boss khi đã có Song Bội.
- **Đã kiểm chứng (Godot 4.8 headless):** `--import` PASS (0 lỗi), `tests/run_tests.gd` **60/60 PASS**, smoke cảnh chính `--quit-after 30` PASS (0 lỗi runtime).
- **Chưa kiểm chứng:** Chưa tự kiểm bằng mắt hiệu ứng sáng đầu dòng trên cửa sổ Windows (chờ Ngài test trực tiếp). Commit cục bộ, chưa push GitHub.
