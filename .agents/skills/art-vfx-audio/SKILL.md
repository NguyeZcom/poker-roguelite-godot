---
name: art-vfx-audio
description: Quy chuẩn pipeline thay art thật, AnimationPlayer, tích hợp Effekseer MIT vào Fx, và thay nhạc/SFX chuẩn -24 LUFS cho Hội Bài Thủ Rừng Nấm. Kích hoạt khi làm việc với assets/, shaders/, scripts/fx/, hoặc scripts/audio/.
---

# Art, Animation, VFX & Audio Pipeline

Đọc kỹ `docs/JUICE_VFX_AUDIO.md` trước khi thực hiện.

## 1. Art & Animation (`assets/art/`, `scenes/`)
- Định dạng: **PNG/WebP trong suốt**, kích thước gốc 2x màn thiết kế `1920x1080`, ghi rõ pivot.
- Đặt tên nhất quán: `cat_idle_01.png`, `slime_hurt_01.png`, `bg_mushroom_forest.png`.
- **Quy tắc bất biến:** Nền art luôn nằm dưới chữ/nhân vật/HUD, tông màu tươi sáng kiểu rừng nấm, không u ám.
- **Lá bài:** Chỉ A, 2, 3, 4, 5 × 4 chất + Joker. Kiểm từng lá trước khi đưa vào game, tuyệt đối cấm 10/J/Q/K.
- **Animation:** Mèo (`idle`, `anticipation`, `lunge`, `slash`, `hurt`, `victory`); Quái (`idle`, `hurt`, `dizzy`, `defeat`). Ưu tiên `AnimationPlayer` + `Tween` trước.

## 2. Effekseer VFX (MIT)
- Tích hợp Effekseer Godot 4 plugin (MIT) cho slash / nguyên tố / boss / Tam Hợp.
- **Giữ nguyên contract của autoload `Fx`** (`Fx.combat_hit(...)`, v.v.) để không phải sửa logic chiến đấu trong `scripts/core/`.
- Kèm ngân sách hạt/draw call, kiểm rõ độ nổi của vệt chém trên nền sáng, tôn trọng `juice_settings` (giảm rung/chớp).

## 3. Audio / Music / SFX (`assets/audio/`, `scripts/audio/`)
- Giữ nguyên API của `AudioMan` (`play_sfx(name)`, `set_music_intensity(x)`, bus `Music/SFX/UI/Ambience/Voice`, ducking).
- Master WAV, đóng gói trong game dùng OGG.
- Loudness mục tiêu trên PC: tích hợp `≈ -24 LUFS`, true peak `≤ -1 dBTP`.
- Stem nhạc cùng độ dài/tempo/key, ghi rõ loop point. SFX có 3–5 biến thể/sự kiện, khô (không nướng reverb).
- **Bản quyền:** Mọi asset bắt buộc ghi rõ nguồn gốc, tác giả và license. Không đưa pack trả phí vào repo khi Ngài chưa duyệt/mua license.
