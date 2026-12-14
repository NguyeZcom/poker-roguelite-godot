# HANDOFF — đọc file này trước

> Agent vào phiên mới CHỈ đọc file này + mục changelog mới nhất trong
> `docs/changelog/`. Không đọc toàn bộ changelog/design trừ khi cần tra cứu.
> Khi hết ngữ cảnh hoặc duyệt lại toàn bộ, đọc `docs/TONG-HOP.md` (gọn, đủ).
> Chi tiết đầy đủ: `docs/he-thong-kiem-quyen-am-khi.md`,
> `docs/log-gia-lap-man-1.md`, `docs/design.md`, `docs/ideas.md`.

## Mới nhất: 2026-12-13, ĐÃ TRIỂN KHAI hệ thống Kiếm / Quyền / Ám Khí — Màn 1 + 10 nâng cấp UI/Luật (nhánh `feat/kiem-quyen-am-khi-act1`)

- Đã hoàn tất 3 đợt trên nhánh `feat/kiem-quyen-am-khi-act1` (`docs/changelog/0053`, `0054`, `0055`):
  - Hệ thống 16 lá Kiếm/Quyền/Ám Khí + Thần thông Công 10, 14 Hợp Chiêu, 2001 HP, Giáp ×2/×3/×5, Đổi bài +2 trần 8, EXP Tinh Thông Võ Học 100–650, bản đồ 9/12/15 nút, quái Màn 1, 3 Đan Dược.
  - 7 nâng cấp UI: cụm nút phải 2 cột (`Đánh tất cả`/`Bỏ chọn` + `Ra Chiêu!` cao > ×2), cụm nút trái 2 cột 2 hàng (`Bài rút`/`Bài bỏ` + `Đổi bài` ngang 1,74×), Đá Cổ Ngữ `168×168` khắc vết chém xanh/đỏ, mặc định tắt nhạc nền, lắp đủ 8 asset thẻ bài 5.2 tại `assets/art/cards/` giữ nguyên kích thước khi chọn, nút toggle `📜 Hợp Chiêu` + tooltip viền rõ, Đổi bài chỉ lật đúng các lá được đổi.
  - Mục 8–10: Sáng đầu dòng (`◆` + viền trái vàng + nền xanh sáng) trên Bảng Hợp Chiêu cho các combo đang kích khi chọn bài; chuyển toàn bộ dòng **Tam Hợp** sang **Cổ Vật** (`PRRelics`); Tam Hợp bậc cao (Tam Liên / Tứ Phúc / Ngũ Thánh) **chỉ rơi ở Tinh anh / Boss** và **chỉ mở khóa sau khi có Tam Hợp Song Bội trên người**.
  - Design lại lá bài (`0056`): tăng size `+20%` (`204×312`), xếp thẳng hàng đều (`rotation_degrees = 0`), góc trái trên nằm **dưới khung viền** với số to ở trên + icon vũ khí ở dưới cùng tông màu mực trung tính thấp của chất bài, banner tên (`Tam Thức - Kiếm`) **chỉ hiện khi hover** có animation trượt+fade. **Luật ghi nhớ:** mặc định mọi lá đều **1 sao**, chỉ lên sao khi nâng cấp lá đó (`star_tier`); hiện tạm bật `PREVIEW_RANDOM_STAR_TIERS = true` trong `main.gd` để Ngài xem đủ 5 khung sao.
  - Cụm nút dưới (`0057`): cụm trái thu ngang ~30% (`250px`); cụm phải 2 hàng `2:1 / 3` (`Đánh tất cả` | `Bỏ chọn` ở hàng 1, `Ra Chiêu!` / **`🛡 Thủ`** full ngang hàng 2 khi chưa chọn lá nào).
  - Bảng Hợp Chiêu & Tooltip (`0058`): giữ nguyên 4 nhóm cách khoảng rõ, đảo thứ tự trong nhóm yếu → mạnh, canh lề chuẩn 3 cột (`Tên chiêu | Công | Hệ số`), ẩn combo 6 lá (chừa khoảng trống đáy nhóm tới khi mở lá thứ 6); tooltip tách 2 dòng tên chiêu lớn / tên nhóm nhỏ (có slot icon), chỉ ghi `số × số` và mô tả nhiều dòng dùng "chiêu thức".
  - Tinh chỉnh UI (`0059`): bỏ khung bọc số trên lá bài, phóng to & dịch số/icon lọt hẳn vào lòng khung; đổi màu Ám Khí sang đen mực than chì; thêm tùy chọn `Kiểu xòe bài hình quạt` (`230×352`) trong `⚙`; cụm nút trái `3×3` (`162×162`) vs cụm phải `4×4` (`216×216`); thêm nền lưới caro tọa độ `16×9` (`120px`, `A..P × 1..9`, bật/tắt trong `⚙`).
  - Căn tọa độ chuẩn lưới & tương tác lá bài (`0060`): Bảng Hợp Chiêu + 3 nút `Hợp Chiêu | ? | ⚙` gọn trong `N1560–P1860` (ẩn hẳn 6 lá tự co giãn, hết tràn dọc, bấm ngoài popup tự tắt); cụm Đổi bài tại `A60–C240 / 840–1000`, cụm Thủ-Ra Chiêu (`Chọn hết`) tại `O1680–P1860 / 840–1000`; bài thẳng `234×358` hạ thấp 30px, bài xòe `254×388` đè ~20% đúng cách cầm bài; hover bài tính preview + tooltip, click phải mở popup chi tiết; icon cụm combo hiện phía trên đầu lá (lặp icon theo số chiêu kích trong cụm, giãn cách giữa cụm khác nhau, hover icon hiện tooltip).
  - Góc trái trên, thanh HP & Giáp (`0061`): Dòng 1 thành thanh EXP ngang (`240×24`, số nằm trong ống); Dòng 2 hiển thị 3 tài nguyên có icon `🪙 Vàng | 💎 Thần vật | 🔮 Linh hồn`; Item không stack (bỏ `x1`), mặc định chỉ dựng đúng `2` ô (tối đa `4` ô khi mở rộng sau); thanh HP giảm 30% chiều cao (`25px`), người chơi xanh lá `240px` (ngắn hơn quái 33%), quái đỏ `360px`; Giáp bằng `0` ẩn hẳn.
  - Sửa nền Hợp Chiêu, màu nhóm & tọa độ 1020 (`0062`): Tắt autowrap cho tiêu đề nhóm & chấm đầu dòng + fit chiều cao deferred giúp nền Bảng Hợp Chiêu ôm sát nội dung; đổi màu Bách Hoa (xanh cyan) ↔ Linh Khí (hồng tím) và chỉnh Kích Thổ sang nâu đất ấm (`Color(0.76, 0.52, 0.28)`); nâng 2 cụm nút dưới từ `840–1000` sang `840–1020` (`h = 180`).
  - Tinh chỉnh thẻ bài, tooltip & bố cục (`0063`): Xóa cụm lá trúc góc trên-trái & dưới-phải trên `khung-2-sao-xanh-la.png`; đưa số + icon lá bài lên **trên** layer khung viền; đổi màu Ám Khí sang tím nhạt (`Color(0.54, 0.38, 0.72)`); viết lại mô tả 14 Hợp Chiêu dùng **"Thức"** kèm dòng ví dụ icon (`2⚔ - 2✊`), giảm cỡ chữ tiêu đề tooltip (`20px`, 1 dòng không ngắt) + mở rộng khung tooltip (`364px`); thu gọn 3 nút góc phải trên đúng `N1560–P1800` (`240px`), hạ mép trên Bảng Hợp Chiêu xuống đúng `y = 120`; dời nhân vật người chơi sang phải bắt đầu từ `D 360`.
  - Preview giữa bằng icon (`0064`): Thay toàn bộ khối text công thức nhiều dòng ở giữa bằng 1 hàng icon cụm Hợp Chiêu (`44×44`, cùng nhóm gần nhau, khác nhóm giãn cách) + badge tổng sát thương `⚔ <dmg>` bên phải (và `🛡 +X` nếu > 0); rê chuột vào từng icon hiện tên chiêu & công thức tính dmg chi tiết; sửa `AUTOWRAP_OFF` cho icon trên đầu lá bài hết bị ép dẹp.
  - Tinh chỉnh tọa độ lưới (`0065`): Đá Cổ Ngữ tại `A60 / 6 660` (`60, 660, 168×168`); cụm Ra Chiêu/Thủ mép trên `7 780` (`1680, 780..1020`, mở rộng nút Ra Chiêu/Thủ cao `178px`); 3 nút góc phải trên dàn chính xác `N1560–P1860` (`300px` = bằng khít Bảng Hợp Chiêu); Quái dời sang `J1080–M1440` (`w = 360px`, `clip_contents = false` cho phép quái to tràn viền 2 bên).
  - Nhịp combat giao tranh 2 pha (`0066`): Tách `resolve_player_action` & `resolve_enemy_turn` trong `game_state.gd`; khóa input `_combat_busy` trong `main.gd` để chạy rõ Pha 1 (Mèo lao đánh → quái giật lùi & tụt máu) → nghỉ `0.45s` + quái lùi lấy đà → Pha 2 (Quái lao đánh trả → Giáp chặn / Mèo giật lùi & tụt máu) → chờ `0.32s` mới rút tay bài lượt sau.
  - Icon preview vuông & ví dụ thoáng (`0067`): Sắp xếp icon trong cùng nhóm yếu bên trái → mạnh bên phải (`DISPLAY_ORDER`); ép khung icon vuông 1:1 (`48×48` ở thanh giữa, `28×28` trên đầu lá); bỏ hoàn toàn dấu `-` trong dòng ví dụ tooltip, dùng khoảng trắng rộng giữa các lá.
  - Thần Thông biến hình góc phải (`0068`): Khi chọn/hover có lá Thần Thông, góc trên bên phải lá (ngang hàng số `10`) tự động hiện số Thức + icon vũ khí đang biến thành theo màu hệ tương ứng, bọc trong 2 lớp màn sương thở nhẹ + hạt khói mờ `CPUParticles2D`.
  - Giữ bài không đánh, đổi bài chọn lọc, padding +20px & Popup Chồng bài (`0071`): Bài không đánh (vd: Thần Thông) giữ nguyên trên tay qua lượt sau (chỉ lá đã đánh vào chồng bỏ, lượt sau rút bù đủ 5); đổi bài thay thế tại chỗ đúng các slot đổi kèm hiệu ứng thu/bung+chớp sáng rõ rệt, lá không đổi đứng im 100%; tăng padding đáy Bảng Hợp Chiêu lên `28px`; bấm Chồng rút (`▭+N`) / Chồng bỏ (`▭✕M`) mở popup xem danh sách lá phân theo hệ & Thức (không lộ thứ tự rút) kèm tùy chọn `"Cho phép xem bài còn lại trong Chồng rút"` trong `⚙`. (Unit test **63/63 PASS**).
  - Tooltip thống nhất toàn game tự co giãn (`0072`): Gộp mọi hover (Cổ vật, Hợp Chiêu, Lá bài, Chồng rút/bỏ, Vật phẩm, EXP/Tài nguyên, Đá Cổ Ngữ, Cài đặt & mọi nút) vào 1 Unified Tooltip duy nhất (`_show_unified_tooltip`, `z_index = 90`, bỏ tooltip xám hệ thống); chiều rộng tự đo theo dòng chữ dài nhất (ôm sát không thừa khoảng trắng phải, chỉ xuống dòng khi vượt quá `360px`); chia 3 phân vùng bằng 2 line mỏng mờ (`1px`) với chỉ số Công ở dưới cùng (`⚔ 450 = 100 × 4.5`).
  - Sửa lỗi logic chồng Hợp Chiêu (`0073`): Bỏ `elif` & `replaced_sanh5` trong `hand_evaluator.gd` để **Ngũ Khí Triều Nguyên**, **Lục Đạo Thiên Nguyên** và **Ngũ Liên Thức** kích đầy đủ mọi chiêu nhỏ hơn chứa trong nó (**Tứ Tượng Bình Nguyên**, **Ngũ Liên Thức**, **Tứ Liên Thức**), đồng nhất 100% quy chuẩn cộng dồn toàn game (`63/63 PASS`).
  - Tổng hợp phiên 2026-12-14 (`0077`): Tích hợp toàn bộ UI & Chibi Wuxia Assets 5.2 (Kiếm sĩ Chibi, HUD HP trên EXP, 4 icon combo không khung đã lọc sạch viền trắng); sửa sạch 3 lỗi layout & lỗi tràn/dính size Unified Tooltip (tăng icon tooltip lên `46×46`, tiêu đề hover đổi đúng màu nhóm); bố cục pip lá bài tây `1..5` + icon cực to giữa lá Thần Thông; số góc trái trên **luôn là Thức gốc (`1..5`/`10`)**, bonus `+5/sao` tách riêng góc trên phải; khung **0★ sơ khai mặc định** (`khung-0-sao-so-khai.png`) + `+5` Công/sao (`1★=+5..5★=+25`); lá bài thu nhỏ thật (`110×168`) trong Chồng rút/bỏ; icon Thăng tiến xanh lá lặp N lần; đồng bộ màu cả icon PNG & text (**Kích Thổ** nâu đất, **Khai Diệp** xanh lá, **Bách Hoa** xanh dương/cyan, **Linh Khí** tím); xóa sạch toàn bộ tàn dư từ ngữ Poker sang Hệ Võ Thuật; đổi `"Chọn hết"` → `"Tự Chọn"` (`find_optimal_selection()`); khóa Thần Thông ở thưởng thường & trần 2 Thần Thông; thêm cổ vật khởi đầu **Bậc Thầy Võ Thuật** (+50% dmg cuối khi cả 5 lá nằm trong Hợp Chiêu); animation chọn bài mượt (`0.24s`), chuỗi đếm đều 10 nấc `0.5s` (×2) + chém từng phát & sửa hiệu ứng Cổ Vật bồi kèm combo (nảy + chớp vàng + nổ hạt + chữ buff bay) (**68/68 PASS**).
  - [5.2 Art] Bộ Chibi Wuxia & 4 icon combo không khung (`0079`): Vẽ mới 4 icon nhóm Hợp Chiêu không khung viền (`160×160` tại `assets/art/ui/groups/`, hết cắt chân & double viền); tách & lắp Kiếm sĩ Chibi (`assets/art/characters/hero_chibi_swordsman.png`), cụm HUD góc trái trên (`assets/art/ui/hud/hero_hud_avatar_bar_empty.png`, dời thanh HP người chơi lên TRÊN ống EXP), cập nhật bộ nút UI Chibi + tăng kích thước icon `Ra Chiêu` (`72×72`) & `Đổi bài` (`68×68`). Còn 3 mục code chờ 5.1 (icon tooltip to hơn 2 dòng tiêu đề, thẻ mặc định bậc 1 + nâng cấp `+5` góc phải, dời số góc trái trên lên/trái `10px`).
  - Bổ sung 8 mục Ý tưởng 4 (`0077`): Thêm Hợp Chiêu **Ngũ Hoa Bách Hợp** (5 lá cùng Thức, `140 × 5.5`), thêm **Cổ Vật Lưu Chuyển** (`+1` đổi bài mỗi lượt), tăng tỉ lệ thưởng lá `1★` (`50%` trận thường Màn 1, `80%` Tinh anh/Boss) + hiển thị lá thu nhỏ khi chọn thưởng, dời số góc trái trên lên `15px`/trái `15px` và `+5/+10` sang trái `15px`, hiện popup lá bài khi được Cổ Ngữ nâng cấp/khắc, làm mới UI **Thăng Tiến Võ Học** dạng lưới lá thu nhỏ giống Chồng rút/bỏ, và chỉ mở dùng Thăng tiến ở giai đoạn sau nhận thưởng / hạ gục Boss kèm nút bỏ qua để dành (**72/72 PASS**).
  - Sửa tiếp 4 điểm (`0077`): Chí mạng tính **riêng lẻ từng đòn đánh** (`crit_flags` từng Hợp Chiêu trong `damage_calculator.gd`, `game_state.gd`, `main.gd`); sửa triệt để lỗi dọc chữ tiêu đề Thăng tiến Võ học; đồng bộ 100% style nền tối viền vàng (`_apply_unified_popup_style`) cho toàn bộ popup (Thưởng, Bản đồ, Thăng tiến, Chồng bài, Cài đặt, Toàn thư, Đá Cổ Ngữ, Chi tiết lá, Cổ Ngữ); dấu `+` lớn (`32×32`) ở thanh EXP chỉ hiện khi lên cấp và nằm thẳng hàng cùng trục dọc `x = 400` với icon Giáp (**73/73 PASS**).
  - Làm lại màn hình Phần thưởng 3 chỉ mục lớn + Tăng độ khó Boss ×4 HP (`0077`): 3 chỉ mục lớn (Nhận Vàng ngay bằng icon đồng xu thay chữ "Vàng"; Chọn Chúc Phúc 3 khối block ngang; Chọn 1 Lá với 3 lá cỡ to `176×268`, hover báo số lá cùng Thức/hệ trong bộ bài, nút `Xem bộ bài | X/25`, nút Đổi lại phần thưởng mặc định `3` lượt & Bỏ qua icon đồng xu `+30`); giữ Boss 1 `7.600 HP` (`×4`), Tinh anh `3.400 HP`, Quái thường `1.200–1.650 HP` và hiệu chỉnh dmg qua giả lập 40 runs (`78–126` / `142–188` / `192–250`) đạt đúng **20.0% tỉ lệ thắng (8/40)** (**75/75 PASS**).
- **Kiểm chứng:** Godot 4.8 headless `--import` PASS (0 lỗi), `tests/run_tests.gd` **75/75 PASS**, smoke cảnh chính 30 frame PASS (0 lỗi runtime). Chưa kiểm trực tiếp bằng mắt/chuột trên Windows (chờ Ngài test bằng shortcut).
- **Trạng thái Git:** Commit cục bộ trên nhánh `feat/kiem-quyen-am-khi-act1`, chưa push GitHub (chờ lệnh đẩy từ Ngài).

## Trước đó: 2026-12-13, cân bằng màn 1, máu 2001

- Máu người chơi chốt tạm **2001 HP**. Chỉ bàn màn 1; màn 2–3 thiết kế sau.
- Bảng điểm 14 Hợp Chiêu đã lên số theo xác suất, mạo hiểm cao thưởng cao
  (Đơn Kích 5×1,0 … Lục Đạo Thiên Nguyên 250×8,0). Một bảng cả game.
- Thần thông Công 10, một thân phận duy nhất mỗi lượt, tự biến thành lá tạo
  combo mạnh nhất. Giáp = tổng Công lá giữ lại ×2, ×3 sau Boss 1, ×5 sau
  Boss 2; số nhỏ là chủ ý hai hướng build. Đổi bài +2/lượt, tích lũy tối
  đa 8, sửa bởi cổ ngữ/lời nguyền/cổ vật; chúc phúc gộp vào cổ ngữ.
- Kinh nghiệm Tinh Thông: ống 100/120/150/190/240/300/370/450/540/650,
  tối đa cấp 10; quái 20, tinh anh 60, sự kiện 30, Boss 80; màn 1 đánh 5
  quái + 2 tinh anh đủ 2 cấp. Tỉ lệ Thần thông bể thưởng 0,5%/2%/5%.
- Log giả lập màn 1 ở `docs/log-gia-lap-man-1.md`: đổi bài là nguồn sức
  mạnh lớn nhất (trung vị 73 → 134 với 2 đổi/lượt → 166 cuối màn đầy đủ).
  Máu quái màn 1: thường 400–550, tinh anh 900–1.200, Boss 1 1.600–2.200.
  Sát thương quái giữ nguyên 60–120/150–220/200–280, cân bằng bằng hồi
  máu, item, cổ ngữ, bài thưởng. Cổ ngữ chúc phúc hồi máu 10–20% sát
  thương của lá.
- Chưa triển khai hệ mới vào game. Chỉ làm khi Ngài ra lệnh Làm/Sửa.
- Repo vẫn public (Ngài lỡ để public, tự Ngài đổi Private). PC Windows là
  bản chỉnh chính; Web chỉ xuất khi Ngài yêu cầu.

## Quy tắc tài liệu từ 2026-12-13

- Mỗi thay đổi một file changelog riêng trong `docs/changelog/`, đánh số
  tiếp nối, cập nhật `docs/CHANGELOG-INDEX.md` và mục "Mới nhất" ở file này.
- Không dồn thêm vào `docs/changelog.md` siêu dài nữa; file đó là lưu trữ
  lịch sử đến mục 52.
- `docs/TONG-HOP.md` là bản tổng hợp gọn toàn bộ thiết kế hiện hành, cập
  nhật khi có chốt mới, để duyệt lại khi hết ngữ cảnh.
