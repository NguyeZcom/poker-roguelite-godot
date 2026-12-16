class_name PRComboData
extends RefCounted
## Bảng dữ liệu 19 Hợp Chiêu (4 nhóm vòng đời, không ghi chữ "Cụm").
## NGUỒN: docs/he-thong-kiem-quyen-am-khi.md mục 9 & 13 (chốt 2026-12-13).
## Một bảng điểm duy nhất dùng cả game; 4 chiêu 6 lá chỉ kích khi tung đủ 6 lá.

const GROUP_KICH_THO := "kich_tho"
const GROUP_LIEN_KICH := "lien_kich"
const GROUP_BACH_HOA := "bach_hoa"
const GROUP_LINH_KHI := "linh_khi"

const GROUP_NAMES := {
	GROUP_KICH_THO: "Kích Thổ Sinh Cơ",
	GROUP_LIEN_KICH: "Liên Thức Khai Điệp",
	GROUP_BACH_HOA: "Bách Hoa Tụ Hợp",
	GROUP_LINH_KHI: "Linh Khí Quy Nguyên",
}

## Thứ tự hiển thị trong bảng Hợp Chiêu: giữ nguyên 4 nhóm vòng đời,
## bên trong mỗi nhóm xếp yếu ở trên -> mạnh ở dưới (chừa chỗ đáy nhóm cho chiêu 6 lá).
const DISPLAY_ORDER: Array[String] = [
	"don_kich", "song_kich", "song_kich_hop", "tam_kich_lien_hop",
	"tu_lien_thuc", "ngu_lien_thuc",
	"tam_hoa_tu_dinh", "tam_hoa_song_dinh", "tu_hoa_hop_tu", "ngu_hoa_bach_hop", "tam_hoa_song_linh", "hoa_hop_song_tu", "van_hoa_phan_thien",
	"tu_tuong_binh_nguyen", "ngu_khi_trieu_nguyen", "hon_nguyen_diet_the", "luc_dao_thien_nguyen", "luc_nguyen_thon_thien", "luc_nguyen_song_than",
]

const COMBOS := {
	# --- Kích Thổ Sinh Cơ (tổ hợp đôi) ---
	"don_kich": {
		"name": "Đơn Kích", "group": GROUP_KICH_THO,
		"base_points": 5, "base_mult": 1.0, "requires_six": false,
		"description": "1 Lá bất kỳ (không kích Hợp Chiêu khác)\n(Ví dụ: 3🗡)",
	},
	"song_kich": {
		"name": "Song Kích", "group": GROUP_KICH_THO,
		"base_points": 10, "base_mult": 1.2, "requires_six": false,
		"description": "2 Lá cùng Thức\n(Ví dụ: 2🗡    2✊)",
	},
	"song_kich_hop": {
		"name": "Song Kích Hợp", "group": GROUP_KICH_THO,
		"base_points": 18, "base_mult": 1.6, "requires_six": false,
		"description": "2 Lá cùng Thức\n2 Lá cùng Thức khác\n(Ví dụ: 2🗡   2✊    |    4🗡   4✦)",
	},
	"tam_kich_lien_hop": {
		"name": "Tam Kích Liên Hợp", "group": GROUP_KICH_THO,
		"base_points": 45, "base_mult": 2.8, "requires_six": true,
		"description": "2 Lá cùng Thức\n2 Lá cùng Thức khác\n2 Lá cùng Thức khác nữa\n(Ví dụ: 1🗡  1✊   |   3🗡  3✦   |   5✊  5✦)",
	},

	# --- Liên Kích Khai Diệp (Thức liên tiếp) ---
	"tu_lien_thuc": {
		"name": "Tứ Liên Thức", "group": GROUP_LIEN_KICH,
		"base_points": 16, "base_mult": 1.5, "requires_six": false,
		"description": "4 Lá có Thức liên tiếp\n(Ví dụ: 1🗡    2✊    3✦    4🗡)",
	},
	"ngu_lien_thuc": {
		"name": "Ngũ Liên Thức", "group": GROUP_LIEN_KICH,
		"base_points": 30, "base_mult": 2.2, "requires_six": false,
		"description": "5 Lá có Thức liên tiếp từ 1 đến 5\n(Ví dụ: 1🗡    2✊    3✦    4🗡    5✊)",
	},

	# --- Bách Hoa Tụ Hợp (nhiều lá cùng Thức) ---
	"tam_hoa_tu_dinh": {
		"name": "Tam Hoa Tụ Đỉnh", "group": GROUP_BACH_HOA,
		"base_points": 22, "base_mult": 1.8, "requires_six": false,
		"description": "3 Lá cùng Thức\n(Ví dụ: 3🗡    3✊    3✦)",
	},
	"tam_hoa_song_dinh": {
		"name": "Tam Hoa Song Đỉnh", "group": GROUP_BACH_HOA,
		"base_points": 50, "base_mult": 3.0, "requires_six": false,
		"description": "3 Lá cùng Thức\n2 Lá cùng Thức khác\n(Ví dụ: 3🗡   3✊   3✦    |    5🗡   5✊)",
	},
	"tu_hoa_hop_tu": {
		"name": "Tứ Hoa Hợp Tụ", "group": GROUP_BACH_HOA,
		"base_points": 80, "base_mult": 4.0, "requires_six": false,
		"description": "4 Lá cùng Thức\n(Ví dụ: 4🗡    4✊    4✦    4🗡)",
	},
	"ngu_hoa_bach_hop": {
		"name": "Ngũ Hoa Bách Hợp", "group": GROUP_BACH_HOA,
		"base_points": 140, "base_mult": 5.5, "requires_six": false,
		"description": "5 Lá cùng Thức\n(Ví dụ: 5🗡    5✊    5✦    5🗡    5✊)",
	},
	"tam_hoa_song_linh": {
		"name": "Tam Hoa Song Linh", "group": GROUP_BACH_HOA,
		"base_points": 110, "base_mult": 5.0, "requires_six": true,
		"description": "3 Lá cùng Thức\n3 Lá cùng Thức khác\n(Ví dụ: 2🗡  2✊  2✦    |    5🗡  5✊  5✦)",
	},
	"hoa_hop_song_tu": {
		"name": "Hoa Hợp Song Tụ", "group": GROUP_BACH_HOA,
		"base_points": 120, "base_mult": 5.2, "requires_six": true,
		"description": "4 Lá cùng Thức\n2 Lá cùng Thức khác\n(Ví dụ: 3🗡  3✊  3✦  3🗡    |    5✊  5✦)",
	},
	"van_hoa_phan_thien": {
		"name": "Vạn Hoa Phần Thiên", "group": GROUP_BACH_HOA,
		"base_points": 220, "base_mult": 7.0, "requires_six": true,
		"description": "6 Lá cùng Thức\n(Ví dụ: 5🗡  5✊  5✦  5🗡  5✊  5✦)",
	},

	# --- Linh Khí Quy Nguyên (cùng vũ khí) ---
	"tu_tuong_binh_nguyen": {
		"name": "Tứ Tượng Bình Nguyên", "group": GROUP_LINH_KHI,
		"base_points": 35, "base_mult": 2.4, "requires_six": false,
		"description": "4 Lá cùng Vũ khí\n(Ví dụ: 1🗡    2🗡    4🗡    5🗡)",
	},
	"ngu_khi_trieu_nguyen": {
		"name": "Ngũ Khí Triều Nguyên", "group": GROUP_LINH_KHI,
		"base_points": 70, "base_mult": 3.5, "requires_six": false,
		"description": "5 Lá cùng Vũ khí\n(Ví dụ: 1🗡    2🗡    4🗡    4🗡    5🗡)",
	},
	"hon_nguyen_diet_the": {
		"name": "Hỗn Nguyên Diệt Thế", "group": GROUP_LINH_KHI,
		"base_points": 130, "base_mult": 5.2, "requires_six": false,
		"description": "5 Lá cùng Vũ khí, đủ Thức 1 đến 5\n(Ví dụ: 1🗡    2🗡    3🗡    4🗡    5🗡)",
	},
	"luc_dao_thien_nguyen": {
		"name": "Lục Đạo Thiên Nguyên", "group": GROUP_LINH_KHI,
		"base_points": 250, "base_mult": 8.0, "requires_six": true,
		"description": "6 Lá cùng Vũ khí\n(Ví dụ: 6 lá đều 🗡)",
	},
	"luc_nguyen_thon_thien": {
		"name": "Lục Nguyên Thôn Thiên", "group": GROUP_LINH_KHI,
		"base_points": 999, "base_mult": 10.0, "requires_six": true,
		"description": "6 Lá: 5 Lá cùng Vũ khí đủ Thức 1–5 + 1 Thần Thông\n(Tuyệt kỹ tối thượng Màn 3)",
	},
	"luc_nguyen_song_than": {
		"name": "Lục Nguyên Song Thần", "group": GROUP_LINH_KHI,
		"base_points": 3456, "base_mult": 12.0, "requires_six": true,
		"description": "6 Lá: 4 Lá cùng Vũ khí khác Thức + 2 Thần Thông tạo Thùng Phá Sảnh\n(Đòn kết liễu tối thượng Màn 3)",
	},
}


static func get_combo(combo_id: String) -> Dictionary:
	return COMBOS.get(combo_id, {})
