# Juice / VFX / Đồ họa / Audio — kế hoạch chuyên nghiệp

Ngày: 2026-12-11. Lệnh của Ngài: "Có Godot thì tìm skill nâng cấp
animation, hiệu ứng, đồ hoạ, effect, audio, music sfx. vfx lên tầm cao
mới, chuyên nghiệp".

Skill tái sử dụng: `~/workspace/custom-skills/godot_game_juice/SKILL.md`
(ngoài repo; nội dung cốt lõi tóm tắt trong file này để agent làm chung đọc).

## Đã làm trong đợt này (native Godot, không asset trả phí)

### Animation / VFX
- Autoload `Fx` (`scripts/fx/fx_spawner.gd`): pool 24 emitter hạt +
  24 số sát thương, hit-stop, trauma shake, flash toàn màn, vệt chém,
  burst nguyên tố, confetti/vàng thưởng, khiên chắn.
- `scripts/fx/`: `screen_shake` (trauma², decay), `hit_stop`
  (40–160 ms theo combo/dmg/chí mạng, timer bỏ qua time scale),
  `damage_number`, `slash_trail` (vẽ cung bằng code),
  `elemental_particles` (palette Hỏa/Băng/Lôi/khiên/hồi/vàng/confetti/
  Tam Hợp, ngân sách ≤48 hạt/burst), `card_juice` (pop/squash/flip),
  `ui_pop`, `juice_settings` (giảm rung/chớp).
- Nối vào trận: Ra Chiêu → mèo lao tới chém, vệt chém + hạt tại quái,
  số dmg từng combo + tổng (chí mạng to/đỏ), quái flash + squash,
  rung + hit-stop theo sức đòn, VFX nguyên tố theo lá đã đánh,
  Tam Hợp burst + flash + duck nhạc, giáp chắn hiện tia khiên + số hấp thụ,
  quái đánh trả hiện số dmg lên mèo, thắng trận confetti + vàng,
  dùng đồ hồi máu/giáp có burst, đổi bài lật bài, chọn bài nhấc lên,
  nút hover/click pop.
- CPUParticles2D chọn vì renderer GL Compatibility ổn định; đo hiệu năng
  trên máy đích trước khi chuyển GPUParticles2D.

### Đồ họa / shader (`shaders/`)
- `hit_flash.gdshader`, `outline_glow.gdshader`,
  `foil_shine.gdshader` (lá/cổ vật hiếm, vệt sáng cầu vồng chạy),
  `elemental_tint.gdshader` (nhuộm nguyên tố nhấp nháy).
- Art nhân vật/nền vẫn placeholder chữ + màu. Pipeline art thật ở dưới.

### Audio / music / SFX
- Autoload `AudioMan` (`scripts/audio/audio_manager.gd`), native
  AudioServer trước (ổn định, không vướng license). FMOD/Wwise để sau
  nếu nhạc adaptive phức tạp vượt native.
- Bus: Master ← Music, SFX, UI, Ambience, Voice (tự tạo nếu thiếu).
- Ducking: nhạc tụt 5–7 dB khi chí mạng/Tam Hợp rồi hồi 0,45 s.
- Nhạc adaptive dọc: stem nền + stem chiến đấu crossfade theo
  intensity (combo càng nhiều nhạc càng căng, thắng trận hạ xuống).
  Re-sequencing ngang theo nhịp để đợt sau.
- SFX pool 16 player, pitch 0,94–1,06, volume ±1,5 dB chống lặp máy móc.
- Âm thanh hiện tại là **placeholder nguyên bản tạo bằng code**
  (tone/noise/nhạc vòng hợp âm Am–F–C–G + ambience rừng nấm tổng hợp),
  không nhạc có bản quyền, không file nhị phân. Thay stream thật vào
  `assets/audio/` sau, giữ nguyên `play_sfx(name)` /
  `set_music_intensity(x)`.
- Chuẩn asset thật: tích hợp ≈ −24 LUFS trên PC, true peak ≤ −1 dBTP,
  slider 0..1 map sang dB bằng bình phương (0,5 ≈ −12 dB), mute ở 0.
- Cài đặt (bánh răng): giảm rung, giảm chớp, slider Nhạc/SFX,
  chế độ Đổi bài, tự tính sát thương.

## Lựa chọn addon / công cụ (chỉ ghi, không vendor nếu chưa rõ license)

| Công cụ | Việc | License/giá tham khảo | Khuyến nghị |
|---|---|---|---|
| Effekseer + plugin Godot 4 | VFX hạt chuyên nghiệp `.efkefc` | MIT, miễn phí | **Nên dùng đợt sau** cho chém/nguyên tố/boss; bản web đã thử 16 hiệu ứng (changelog mục 42) |
| Spine | Animation xương 2D | Trả phí (Essential/Professional) | Chỉ khi art xương là hướng chính |
| DragonBones | Animation xương 2D | Miễn phí | Phương án xương không tốn phí |
| Aseprite | Pixel/frame animation | Trả phí một lần | Nếu art pixel/frame-by-frame |
| Pixelorama | Pixel/frame animation | MIT, miễn phí | Phương án miễn phí |
| Pack VFX itch.io (vd Crisp Juice Particles) | Hạt dựng sẵn | Trả phí, vd $7.99 | Chỉ mua khi Ngài duyệt; không copy vào repo khi chưa có license |
| FMOD / Wwise | Middleware audio | License theo doanh thu/quy mô | Chưa cần; native trước |

Nguồn: Effekseer Godot docs
https://effekseer.github.io/Help_Godot/v4/en/how-to-use.html ;
Effekseer MIT https://gamefromscratch.com/effekseer-adds-godot-engine-support/ ;
game feel checklist
https://itch.io/devlog/1704617/game-feel-checklist-for-godot-4-24-small-fixes.amp ;
audio design (bus/ducking/adaptive)
https://github.com/gamedev-skills/awesome-gamedev-agent-skills/blob/HEAD/skills/disciplines/audio-design/SKILL.md ;
pack trả phí ví dụ https://anipixels.github.io/packs/crisp-juice-particles/index.html

## Pipeline asset chuyên nghiệp cho agent làm chung

1. **Art:** PNG/WebP trong suốt, đặt tên `cat_idle_01.png`, ghi pivot,
   kích thước gốc 2x màn thiết kế. Nền luôn dưới chữ/HUD, nền sáng.
2. **Animation:** mèo idle/anticipation/lunge/slash/hurt/victory,
   quái idle/hurt/dizzy/defeat. Ưu tiên AnimationPlayer/Tween trước,
   xương/frame khi có art thật.
3. **VFX:** Effekseer `.efkefc` + texture, hoặc flipbook PNG + JSON;
   kèm GIF preview; ngân sách hạt/draw call ghi rõ.
4. **Audio:** WAV master, OGG trong game; stem nhạc cùng độ dài/tempo/key,
   ghi loop point; SFX 3–5 biến thể/sự kiện, khô (không nướng reverb).
5. **Nguồn gốc:** mọi asset ghi tác giả + license. Nội dung của Ngài ở
   trên, đề xuất của trợ lý ở dưới, tách hẳn (chốt 2026-12-11).

## Việc tiếp theo cho agent làm chung

1. Thay placeholder mèo/quái/nền bằng art thật + AnimationPlayer.
2. Tích hợp Effekseer Godot plugin (MIT) cho slash/elemental/boss,
   giữ contract `Fx.combat_hit(...)` để không sửa logic.
3. Thu/đặt nhạc + SFX thật theo chuẩn loudness trên, thay stream procedural.
4. Quay capture/video ngắn kiểm cảm giác: vệt chém trên nền sáng,
   số dmg chồng nhau, độ rung/chớp, vòng lặp nhạc, ducking.
   Headless không nghe/nhìn cảm giác thật được.
5. Cân bằng số vàng/HP/dmg và chơi chuột thật trên Windows, export thử.
