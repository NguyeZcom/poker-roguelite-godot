class_name PRComboData
extends RefCounted
## Bảng dữ liệu 12 combo — NGUỒN: yêu cầu của Ngài (docs/design.md mục 3).
## Giá trị gốc ở đây là bất biến lúc chạy: buff cộng vào qua
## PRDamageCalculator, không bao giờ sửa trực tiếp các số này.
##
## Nhóm (group):
##   don_doi = Đơn / Đôi   (icon: 2 kiếm ngắn chéo nhau — chốt 2026-12-11)
##   sanh    = Sảnh        (icon: 5 lá xòe quạt)
##   cu_lu   = Cù Lũ      (icon: 1 kiếm + 2 dao hai bên xòe ra)
##   thung   = Thùng       (icon: 4 chất Cơ/Rô/Chuồn/Bích xòe chồng)

const GROUP_DON_DOI := "don_doi"
const GROUP_SANH := "sanh"
const GROUP_CU_LU := "cu_lu"
const GROUP_THUNG := "thung"

const GROUP_NAMES := {
	GROUP_DON_DOI: "Đơn / Đôi",
	GROUP_SANH: "Sảnh",
	GROUP_CU_LU: "Cù Lũ",
	GROUP_THUNG: "Thùng",
}

## Thứ tự hiển thị trong bảng combo: cao ở trên, thấp ở dưới,
## tên nhóm căn trái nằm trên nhóm của nó.
const DISPLAY_ORDER: Array[String] = [
	"ngu_quy", "tu_quy", "sam_co", "hai_doi", "doi", "mau_thau",
	"thung_pha_sanh", "sanh_5", "sanh_4",
	"cu_lu",
	"thung_5", "thung_4",
]

const COMBOS := {
	"mau_thau": {
		"name": "Mậu Thầu", "group": GROUP_DON_DOI,
		"base_points": 10, "base_mult": 1.0,
		"description": "Không khớp bộ nào. Điểm lá tính 0, trừ khi có Lá Đơn Cao.",
	},
	"doi": {
		"name": "Đôi", "group": GROUP_DON_DOI,
		"base_points": 20, "base_mult": 1.5,
		"description": "2 lá cùng giá trị.",
	},
	"hai_doi": {
		"name": "Hai Đôi", "group": GROUP_DON_DOI,
		"base_points": 30, "base_mult": 2.0,
		"description": "2 cặp giá trị khác nhau.",
	},
	"sam_co": {
		"name": "Sám Cô", "group": GROUP_DON_DOI,
		"base_points": 45, "base_mult": 2.5,
		"description": "3 lá cùng giá trị.",
	},
	"tu_quy": {
		"name": "Tứ Quý", "group": GROUP_DON_DOI,
		"base_points": 130, "base_mult": 5.0,
		"description": "4 lá cùng giá trị. Kích luôn Sám Cô, Hai Đôi và Đôi chứa trong nó.",
	},
	"ngu_quy": {
		"name": "Ngũ Quý", "group": GROUP_DON_DOI,
		"base_points": 220, "base_mult": 8.0,
		"description": "5 lá cùng giá trị (thường là 4 lá + Joker).",
	},
	"sanh_4": {
		"name": "Sảnh 4", "group": GROUP_SANH,
		"base_points": 25, "base_mult": 2.0,
		"description": "4 lá liên tiếp (A-2-3-4 hoặc 2-3-4-5).",
	},
	"sanh_5": {
		"name": "Sảnh 5", "group": GROUP_SANH,
		"base_points": 60, "base_mult": 3.0,
		"description": "5 lá liên tiếp A-2-3-4-5.",
	},
	"thung_pha_sanh": {
		"name": "Thùng Phá Sảnh", "group": GROUP_SANH,
		"base_points": 170, "base_mult": 6.5,
		"description": "A-2-3-4-5 đồng chất. Thay cho Sảnh 5 + Thùng 5 của cùng 5 lá đó.",
	},
	"cu_lu": {
		"name": "Cù Lũ", "group": GROUP_CU_LU,
		"base_points": 95, "base_mult": 4.0,
		"description": "1 Sám Cô + 1 Đôi. Kích luôn Sám Cô, Hai Đôi và Đôi.",
	},
	"thung_4": {
		"name": "Thùng 4", "group": GROUP_THUNG,
		"base_points": 25, "base_mult": 2.0,
		"description": "4 lá cùng một chất.",
	},
	"thung_5": {
		"name": "Thùng 5", "group": GROUP_THUNG,
		"base_points": 75, "base_mult": 3.5,
		"description": "5 lá cùng một chất.",
	},
}


static func get_combo(combo_id: String) -> Dictionary:
	return COMBOS.get(combo_id, {})


static func combo_name(combo_id: String) -> String:
	return String(get_combo(combo_id).get("name", combo_id))
