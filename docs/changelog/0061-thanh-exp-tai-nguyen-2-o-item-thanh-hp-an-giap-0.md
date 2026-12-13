# 61. Góc trái trên (Thanh EXP bar, Tài nguyên Vàng/Thần vật/Linh hồn, 2 ô Item không stack), Thanh HP & Ẩn Giáp 0 (2026-12-13)

## Yêu cầu
1. **Góc trái trên — Dòng 1:** Thanh EXP Tinh Thông dạng thanh ngang (`ProgressBar`, vẽ đồ họa sau), số `Cấp X · cur/need` hiển thị trực tiếp bên trong ống giống thanh máu.
2. **Góc trái trên — Dòng 2:** Hàng tài nguyên có icon: `🪙 Vàng | 💎 Thần vật | 🔮 Linh hồn` (Vàng & Thần vật dùng trong lượt chơi; Linh hồn để nâng cấp roguelite ngoài trận — chi tiết bàn sau).
3. **Ô vật phẩm (Item):** Không stack (bỏ hoàn toàn chữ `x1`), mỗi ô chứa đúng 1 item; mặc định **2 ô**, tối đa **4 ô**, **không tạo sẵn ô 3–4** cho tới khi nâng cấp/mở rộng sau này.
4. **Thanh HP:** Giảm **30%** chiều cao cả người chơi lẫn quái (`36px → 25px`); chiều ngang thanh máu người chơi ngắn hơn thanh máu quái **33%** (`240px` so với `360px`).
5. **Màu thanh HP:** Người chơi ống máu **xanh lá**, quái ống máu **đỏ**.
6. **Giáp 0:** Khi giáp bằng 0 thì **ẩn hẳn**, không hiển thị `🛡 0`.

## Thay đổi đã thực hiện
- `scripts/core/game_state.gd`:
  - Thêm tài nguyên `than_vat := 0` và `linh_hon := 0`.
  - Thêm hằng `DEFAULT_ITEM_SLOTS := 2`, `MAX_ITEM_SLOTS := 4` và biến `item_slot_count := DEFAULT_ITEM_SLOTS`.
  - Chuyển túi vật phẩm sang dạng không stack: khởi đầu có 2 món vừa khít 2 ô (`dan_hoi_mau`, `dan_giap`), thêm hàm `add_consumable(item_id)` kiểm tra giới hạn `item_slot_count` và cập nhật `use_consumable(item_id, slot_index = -1)` xóa đúng ô sau khi dùng.
- `scripts/ui/main.gd`:
  - Dựng lại cụm góc trái trên 3 dòng:
    - Dòng 1: `_mastery_exp_bar` (`240×24`, nền xanh đậm + thanh fill xanh lam) có `_mastery_exp_text` căn giữa bên trong, cạnh nút `_mastery_button` (hiện khi đủ điểm nâng cấp).
    - Dòng 2: `_resource_box` hiển thị `🪙 <gold> | 💎 <than_vat> | 🔮 <linh_hon>`.
    - Dòng 3: `_consumable_box` chỉ dựng đúng `state.item_slot_count` ô (`64×64`, mặc định 2 ô), chỉ hiện icon item (bỏ chữ `x1`), tooltip bỏ `(x1)`.
  - Thanh HP: giảm chiều cao xuống `25px` (`-30%`); thanh người chơi rộng `240px` màu xanh lá (`Color(0.18, 0.72, 0.28)`), thanh quái rộng `360px` màu đỏ (`Color(0.82, 0.20, 0.20)`).
  - Giáp: `_player_shield_label.visible = p_shield > 0`, `_enemy_shield_label.visible = e_shield > 0`.
- `tests/run_tests.gd`:
  - Cập nhật unit test túi vật phẩm theo luật 2 ô mặc định không stack, kiểm tra đầy 2 ô từ chối nhặt thêm và mở ô lên 3 vẫn nhặt thêm được `dan_doi_bai`.

## Kiểm chứng
- Godot 4.8 headless `--import`: **EXIT 0**, 0 lỗi.
- `tests/run_tests.gd`: **61 passed, 0 failed** (EXIT 0).
- Smoke cảnh chính 30 frame (`--quit-after 30`): **EXIT 0**, 0 lỗi runtime.
- Kiểm tra thị giác trực tiếp trên cửa sổ Windows: chưa chạy (chờ kiểm chứng thực tế qua shortcut).
