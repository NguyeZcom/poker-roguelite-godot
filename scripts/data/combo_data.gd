class_name PRComboData
extends RefCounted
## Bảng dữ liệu 14 Hợp Chiêu (4 nhóm vòng đời, không ghi chữ "Cụm").
## NGUỒN: docs/he-thong-kiem-quyen-am-khi.md mục 9 & 13 (chốt 2026-12-13).
## Một bảng điểm duy nhất dùng cả game; 4 chiêu 6 lá chỉ kích khi tung đủ 6 lá.

const GROUP_KICH_THO := "kich_tho"
const GROUP_LIEN_KICH := "lien_kich"
const GROUP_BACH_HOA := "bach_hoa"
const GROUP_LINH_KHI := "linh_khi"

const GROUP_NAMES := {
	GROUP_KICH_THO: "Kích Thổ Sinh Cơ",
	GROUP_LIEN_KICH: "Liên Kích Khai Diệp",
	GROUP_BACH_HOA: "Bách Hoa Tụ Hợp",
	GROUP_LINH_KHI: "Linh Khí Quy Nguyên",
}

## Thứ tự hiển thị trong bảng Hợp Chiêu: cao ở trên, thấp ở dưới trong mỗi nhóm.
const DISPLAY_ORDER: Array[String] = [
	"tam_kich_lien_hop", "song_kich_hop", "song_kich", "don_kich",
	"ngu_lien_thuc", "tu_lien_thuc",
	"hoa_hop_song_tu", "tam_hoa_song_linh", "tu_hoa_hop_tu", "tam_hoa_song_dinh", "tam_hoa_tu_dinh",
	"luc_dao_thien_nguyen", "ngu_khi_trieu_nguyen", "tu_tuong_binh_nguyen",
]

const COMBOS := {
	# --- Kích Thổ Sinh Cơ (tổ hợp đôi) ---
	"don_kich": {
		"name": "Đơn Kích", "group": GROUP_KICH_THO,
		"base_points": 5, "base_mult": 1.0, "requires_six": false,
		"description": "Dự phòng khi không kích Hợp Chiêu nào. Công lá tính 0 (trừ khi có cổ ngữ Lá Đơn Cao).",
	},
	"song_kich": {
		"name": "Song Kích", "group": GROUP_KICH_THO,
		"base_points": 10, "base_mult": 1.2, "requires_six": false,
		"description": "2 lá cùng thức (tương đương Đôi).",
	},
	"song_kich_hop": {
		"name": "Song Kích Hợp", "group": GROUP_KICH_THO,
		"base_points": 18, "base_mult": 1.6, "requires_six": false,
		"description": "2 cặp thức khác nhau (tương đương Hai Đôi).",
	},
	"tam_kich_lien_hop": {
		"name": "Tam Kích Liên Hợp", "group": GROUP_KICH_THO,
		"base_points": 45, "base_mult": 2.8, "requires_six": true,
		"description": "3 cặp thức khác nhau (chỉ kích khi tung 6 lá).",
	},

	# --- Liên Kích Khai Diệp (thức liên tiếp) ---
	"tu_lien_thuc": {
		"name": "Tứ Liên Thức", "group": GROUP_LIEN_KICH,
		"base_points": 16, "base_mult": 1.5, "requires_six": false,
		"description": "4 thức liên tiếp: Nhất–Tứ hoặc Nhị–Ngũ (tương đương Sảnh 4).",
	},
	"ngu_lien_thuc": {
		"name": "Ngũ Liên Thức", "group": GROUP_LIEN_KICH,
		"base_points": 30, "base_mult": 2.2, "requires_six": false,
		"description": "5 thức liên tiếp Nhất–Nhị–Tam–Tứ–Ngũ (tương đương Sảnh 5).",
	},

	# --- Bách Hoa Tụ Hợp (nhiều lá cùng thức) ---
	"tam_hoa_tu_dinh": {
		"name": "Tam Hoa Tụ Đỉnh", "group": GROUP_BACH_HOA,
		"base_points": 22, "base_mult": 1.8, "requires_six": false,
		"description": "3 lá cùng thức (tương đương Sám Cô).",
	},
	"tam_hoa_song_dinh": {
		"name": "Tam Hoa Song Đỉnh", "group": GROUP_BACH_HOA,
		"base_points": 50, "base_mult": 3.0, "requires_six": false,
		"description": "3 lá cùng thức + 2 lá cùng thức khác (tương đương Cù Lũ).",
	},
	"tu_hoa_hop_tu": {
		"name": "Tứ Hoa Hợp Tụ", "group": GROUP_BACH_HOA,
		"base_points": 80, "base_mult": 4.0, "requires_six": false,
		"description": "4 lá cùng thức (tương đương Tứ Quý).",
	},
	"tam_hoa_song_linh": {
		"name": "Tam Hoa Song Linh", "group": GROUP_BACH_HOA,
		"base_points": 110, "base_mult": 5.0, "requires_six": true,
		"description": "Hai bộ 3 lá cùng thức khác nhau: 3+3 (chỉ kích khi tung 6 lá).",
	},
	"hoa_hop_song_tu": {
		"name": "Hoa Hợp Song Tụ", "group": GROUP_BACH_HOA,
		"base_points": 120, "base_mult": 5.2, "requires_six": true,
		"description": "4 lá cùng thức + 2 lá cùng thức khác: 4+2 (chỉ kích khi tung 6 lá).",
	},

	# --- Linh Khí Quy Nguyên (cùng vũ khí) ---
	"tu_tuong_binh_nguyen": {
		"name": "Tứ Tượng Bình Nguyên", "group": GROUP_LINH_KHI,
		"base_points": 35, "base_mult": 2.4, "requires_six": false,
		"description": "4 lá cùng một vũ khí (tương đương Thùng 4).",
	},
	"ngu_khi_trieu_nguyen": {
		"name": "Ngũ Khí Triều Nguyên", "group": GROUP_LINH_KHI,
		"base_points": 100, "base_mult": 4.5, "requires_six": false,
		"description": "5 lá cùng một vũ khí (tương đương Thùng Phá Sảnh / Thùng 5).",
	},
	"luc_dao_thien_nguyen": {
		"name": "Lục Đạo Thiên Nguyên", "group": GROUP_LINH_KHI,
		"base_points": 250, "base_mult": 8.0, "requires_six": true,
		"description": "6 lá cùng một vũ khí, cần Thần thông (chỉ kích khi tung 6 lá).",
	},
}


static func get_combo(combo_id: String) -> Dictionary:
	return COMBOS.get(combo_id, {})
