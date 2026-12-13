## 44. Đẩy project Godot lên GitHub — CHƯA PUSH ĐƯỢC, chờ Ngài tạo repo trống (2026-12-11)


- Ngài đã nối GitHub (tài khoản NguyeZcom) và bảo "tiếp".
- Đã kiểm: get_me đúng NguyeZcom; repo `poker-roguelite-godot` chưa tồn tại (search 0 kết quả, get_file_contents 404).
- Đã thử tạo repo riêng tư `poker-roguelite-godot` qua GitHub connector: bị từ chối 403 "Resource not accessible by integration" — GitHub App của Muse không có quyền tạo repo mới chưa được chọn.
- Việc Ngài cần làm trên GitHub: tạo repo riêng tư tên đúng `poker-roguelite-godot`, để trống hoàn toàn (không tick README/.gitignore/license), rồi vào cài đặt GitHub App meta-muse-ai chọn repo này (hoặc All repositories), xong nhắn "tiếp" để Tiểu nhân push snapshot lên nhánh main.
- Khi push: snapshot UTF-8 gồm toàn bộ project trừ file nhị phân `docs/co-ngu-co-vat-la-bai.xlsx` (Excel tham chiếu, vẫn giữ trong project local/zip; design.md/changelog.md/ideas.md vẫn lên repo), trừ `.godot/`, `.git/`, file zip.
- Project local: `~/workspace/poker-roguelite-godot/`, zip dự phòng `~/workspace/poker-roguelite-godot.zip`, test Godot headless 38/38 đã qua ở mục 43.

