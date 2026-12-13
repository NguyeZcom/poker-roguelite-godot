## 49. Thử xuất bản Godot Web — PC chỉnh chính, web chỉ khi Ngài yêu cầu (2026-12-12)


- Ngài ra lệnh: "Thử nhập bản web. Bản PC sẽ chỉnh chính và khi yêu cầu mới làm bản web, ko thì vẫn PC riêng".
- Quy tắc chốt: PC Windows là bản chỉnh chính (mọi sửa/cân bằng/art/VFX/audio làm và kiểm trên PC trước); bản Web chỉ xuất khi Ngài yêu cầu rõ ràng, không tự xuất/public web sau mỗi lần sửa PC.
- Đã tải Godot 4.8 stable Linux + export templates 4.8 chính thức về máy Tiểu nhân (`~/workspace/tools/godot-4.8/`), cài template Web vào `~/.local/share/godot/export_templates/4.8.stable/`.
- Thêm preset **Web** vào `export_presets.cfg` (preset Windows Desktop giữ nguyên): single-threaded `variant/thread_support=false` để không cần header COOP/COEP cross-origin isolation, renderer GL Compatibility sẵn có, canvas resize policy 2, xuất ra `build/web/index.html` (thư mục build đã trong .gitignore).
- Kiểm trước khi xuất: import headless không lỗi, test **49/49 PASS**.
- Xuất thành công: `build/web/` gồm index.html 5,4 KB, index.js 277 KB, index.pck 110 KB, index.wasm 31 MB (gzip ~9,5 MB), audio worklet + icon. `GODOT_THREADS_ENABLED = false` xác nhận trong index.html. Phục vụ thử bằng `python3 -m http.server` tại chỗ: index.html/wasm/pck/js đều trả 200 đúng kích thước.
- Đóng gói chơi thử: `~/workspace/your_files/poker-roguelite-web-build/hoi-bai-thu-rung-nam-web-2026-12-12.zip` (9,4 MB) kèm HUONG-DAN-CHOI.txt (giải nén → `python -m http.server 8000` → http://localhost:8000; không mở file://).
- Không nhúng được vào artifact/space Muse cho chơi trực tiếp trong chat: wasm 31 MB + nhiều file phụ (pck, worklet) vượt giới hạn artifact; không public lên internet/GitHub Pages vì Ngài chỉ bảo thử xuất web, PC vẫn chính. Muốn link chơi online phải Ngài duyệt host riêng.
- README thêm mục "Quy tắc PC chính / Web theo yêu cầu".
- Chưa kiểm chứng trực tiếp: chơi thật trên trình duyệt (máy Tiểu nhân không có Chromium headless để lái), cảm giác juice/VFX trên web, âm thanh sau lần bấm đầu (autoplay policy), hiệu năng mobile yếu với bản single-threaded.
- Chưa push GitHub đợt này (preset Web + README + mục 49 đang ở local, chờ Ngài bảo mới push; build/ không lên repo).

