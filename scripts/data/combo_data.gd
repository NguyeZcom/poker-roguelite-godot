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

## Thứ tự hiển thị trong bảng Hợp Chiêu: giữ nguyên 4 nhóm vòng đời,
## bên trong mỗi nhóm xếp yếu ở trên -> mạnh ở dưới (chừa chỗ đáy nhóm cho chiêu 6 lá).
const DISPLAY_ORDER: Array[String] = [
	"don_kich", "song_kich", "song_kich_hop", "tam_kich_lien_hop",
	"tu_lien_thuc", "ngu_lien_thuc",
	"tam_hoa_tu_dinh", "tam_hoa_song_dinh", "tu_hoa_hop_tu", "tam_hoa_song_linh", "hoa_hop_song_tu",
	"tu_tuong_binh_nguyen", "ngu_khi_trieu_nguyen", "luc_dao_thien_nguyen",
]

const COMBOS := {
	# --- Kích Thổ Sinh Cơ (tổ hợp đôi) ---
	"don_kich": {
		"name": "Đơn Kích", "group": GROUP_KICH_THO,
		"base_points": 5, "base_mult": 1.0, "requires_six": false,
		"description": "Không kích Hợp Chiêu khác",
	},
	"song_kich": {
		"name": "Song Kích", "group": GROUP_KICH_THO,
		"base_points": 10, "base_mult": 1.2, "requires_six": false,
		"description": "2 cùng chiêu thức",
	},
	"song_kich_hop": {
		"name": "Song Kích Hợp", "group": GROUP_KICH_THO,
		"base_points": 18, "base_mult": 1.6, "requires_six": false,
		"description": "2 cùng chiêu thức\n2 cùng chiêu thức khác",
	},
	"tam_kich_lien_hop": {
		"name": "Tam Kích Liên Hợp", "group": GROUP_KICH_THO,
		"base_points": 45, "base_mult": 2.8, "requires_six": true,
		"description": "2 cùng chiêu thức\n2 cùng chiêu thức khác\n2 cùng chiêu thức khác nữa",
	},

	# --- Liên Kích Khai Diệp (chiêu thức liên tiếp) ---
	"tu_lien_thuc": {
		"name": "Tứ Liên Thức", "group": GROUP_LIEN_KICH,
		"base_points": 16, "base_mult": 1.5, "requires_six": false,
		"description": "4 chiêu thức liên tiếp\n(Nhất–Tứ hoặc Nhị–Ngũ)",
	},
	"ngu_lien_thuc": {
		"name": "Ngũ Liên Thức", "group": GROUP_LIEN_KICH,
		"base_points": 30, "base_mult": 2.2, "requires_six": false,
		"description": "5 chiêu thức liên tiếp\n(Nhất đến Ngũ)",
	},

	# --- Bách Hoa Tụ Hợp (nhiều lá cùng chiêu thức) ---
	"tam_hoa_tu_dinh": {
		"name": "Tam Hoa Tụ Đỉnh", "group": GROUP_BACH_HOA,
		"base_points": 22, "base_mult": 1.8, "requires_six": false,
		"description": "3 cùng chiêu thức",
	},
	"tam_hoa_song_dinh": {
		"name": "Tam Hoa Song Đỉnh", "group": GROUP_BACH_HOA,
		"base_points": 50, "base_mult": 3.0, "requires_six": false,
		"description": "3 cùng chiêu thức\n2 cùng chiêu thức khác",
	},
	"tu_hoa_hop_tu": {
		"name": "Tứ Hoa Hợp Tụ", "group": GROUP_BACH_HOA,
		"base_points": 80, "base_mult": 4.0, "requires_six": false,
		"description": "4 cùng chiêu thức",
	},
	"tam_hoa_song_linh": {
		"name": "Tam Hoa Song Linh", "group": GROUP_BACH_HOA,
		"base_points": 110, "base_mult": 5.0, "requires_six": true,
		"description": "3 cùng chiêu thức\n3 cùng chiêu thức khác",
	},
	"hoa_hop_song_tu": {
		"name": "Hoa Hợp Song Tụ", "group": GROUP_BACH_HOA,
		"base_points": 120, "base_mult": 5.2, "requires_six": true,
		"description": "4 cùng chiêu thức\n2 cùng chiêu thức khác",
	},

	# --- Linh Khí Quy Nguyên (cùng vũ khí) ---
	"tu_tuong_binh_nguyen": {
		"name": "Tứ Tượng Bình Nguyên", "group": GROUP_LINH_KHI,
		"base_points": 35, "base_mult": 2.4, "requires_six": false,
		"description": "4 cùng vũ khí",
	},
	"ngu_khi_trieu_nguyen": {
		"name": "Ngũ Khí Triều Nguyên", "group": GROUP_LINH_KHI,
		"base_points": 100, "base_mult": 4.5, "requires_six": false,
		"description": "5 cùng vũ khí\n(đủ Nhất đến Ngũ)",
	},
	"luc_dao_thien_nguyen": {
		"name": "Lục Đạo Thiên Nguyên", "group": GROUP_LINH_KHI,
		"base_points": 250, "base_mult": 8.0, "requires_six": true,
		"description": "6 cùng vũ khí",
	},
}


static func get_combo(combo_id: String) -> Dictionary:
	return COMBOS.get(combo_id, {})
