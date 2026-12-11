class_name PRRelics
extends RefCounted
## Cổ vật = trang bị đeo tăng buff, slot dọc bên trái, kích hoạt có hiệu ứng,
## mở rộng được. NGUỒN: yêu cầu của Ngài (docs/design.md mục 5).
##
## QUY ƯỚC NGUỒN GỐC (chốt 2026-12-11, xem docs/co-ngu-co-vat-la-bai.xlsx):
## - Mục có "source": "user"      = của Ngài, ghi ở TRÊN.
## - Mục có "source": "assistant" = Tiểu nhân sáng tạo/biến tấu, ghi ở DƯỚI,
##   chỉ là đề xuất, số liệu là số tạm, Ngài biên tập Giữ/Sửa/Xóa/Để dành.
## Không trộn hai phần với nhau.
##
## Tier: white / green / purple / yellow / rainbow
##       (trắng / xanh lá / tím / vàng / 7 màu).
## Cổ vật tím CHỈ xuất hiện khi đã có Tam Hợp Song Bội.

const TIERS := ["white", "green", "purple", "yellow", "rainbow"]
const TIER_NAMES := {
	"white": "Trắng", "green": "Xanh lá", "purple": "Tím",
	"yellow": "Vàng", "rainbow": "7 màu",
}

## ============================================================
## PHẦN TRÊN — CỦA NGÀI
## Loại cổ vật Ngài chốt: tăng x điểm cho lá cao 4-5 / lá thấp 2-3 /
## lá A / lá chẵn 2-4 / lá lẻ 3-5 (không gồm A) / theo chất / theo combo.
## Số x cụ thể Ngài chưa chốt; các số dưới đây là số tạm để chạy được,
## đánh dấu "numbers_temporary": true.
## ============================================================
const USER_RELICS := [
	{"id": "relic_high_cards", "name": "Cổ Vật Lá Cao", "tier": "white",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_points", "category": "high", "amount": 2,
		"description": "Lá cao 4-5 trong combo +2 điểm lá."},
	{"id": "relic_low_cards", "name": "Cổ Vật Lá Thấp", "tier": "white",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_points", "category": "low", "amount": 2,
		"description": "Lá thấp 2-3 trong combo +2 điểm lá."},
	{"id": "relic_aces", "name": "Cổ Vật Lá A", "tier": "green",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_points", "category": "ace", "amount": 3,
		"description": "Lá A trong combo +3 điểm lá."},
	{"id": "relic_even_cards", "name": "Cổ Vật Lá Chẵn", "tier": "white",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_points", "category": "even", "amount": 2,
		"description": "Lá chẵn 2-4 trong combo +2 điểm lá."},
	{"id": "relic_odd_cards", "name": "Cổ Vật Lá Lẻ", "tier": "white",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_points", "category": "odd", "amount": 2,
		"description": "Lá lẻ 3-5 trong combo +2 điểm lá. Không gồm A."},
	{"id": "relic_hearts", "name": "Cổ Vật Chất Cơ", "tier": "white",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_points", "category": "suit_hearts", "amount": 2,
		"description": "Lá Cơ ♥ trong combo +2 điểm lá."},
	{"id": "relic_diamonds", "name": "Cổ Vật Chất Rô", "tier": "white",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_points", "category": "suit_diamonds", "amount": 2,
		"description": "Lá Rô ♦ trong combo +2 điểm lá."},
	{"id": "relic_clubs", "name": "Cổ Vật Chất Chuồn", "tier": "white",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_points", "category": "suit_clubs", "amount": 2,
		"description": "Lá Chuồn ♣ trong combo +2 điểm lá."},
	{"id": "relic_spades", "name": "Cổ Vật Chất Bích", "tier": "white",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_points", "category": "suit_spades", "amount": 2,
		"description": "Lá Bích ♠ trong combo +2 điểm lá."},
	{"id": "relic_pair_mult", "name": "Cổ Vật Đôi", "tier": "green",
		"source": "user", "numbers_temporary": true,
		"kind": "combo_mult", "combo_id": "doi", "amount": 0.5,
		"description": "Combo Đôi +0.5 hệ số."},
	{"id": "relic_straight_mult", "name": "Cổ Vật Sảnh", "tier": "green",
		"source": "user", "numbers_temporary": true,
		"kind": "group_mult", "group": "sanh", "amount": 0.5,
		"description": "Combo nhóm Sảnh +0.5 hệ số."},
	{"id": "relic_flush_mult", "name": "Cổ Vật Thùng", "tier": "green",
		"source": "user", "numbers_temporary": true,
		"kind": "group_mult", "group": "thung", "amount": 0.5,
		"description": "Combo nhóm Thùng +0.5 hệ số."},
	# Quỳ Hoa Bảo Điển nằm trong docs/ideas.md (Mèo Thái Giám) — Ý TƯỞNG
	# để dành, chưa làm, không đưa vào pool. Chỉ ghi tên ở đây để khỏi quên.
	{"id": "quy_hoa_bao_dien", "name": "Quỳ Hoa Bảo Điển", "tier": "rainbow",
		"source": "user", "numbers_temporary": true, "idea_only": true,
		"kind": "idea_only",
		"description": "Cổ vật của Mèo Thái Giám. Chi tiết nghĩ sau (docs/ideas.md)."},
]

## ============================================================
## PHẦN DƯỚI — TIỂU NHÂN ĐỀ XUẤT (số tạm, chờ Ngài biên tập)
## ============================================================
const ASSISTANT_RELICS := [
	{"id": "an_nguyen_to", "name": "Ấn Nguyên Tố", "tier": "purple",
		"source": "assistant", "numbers_temporary": true,
		"kind": "element_power", "amount": 1,
		"description": "Đề xuất: nguyên tố gây thêm 1 stack. Chỉ xuất hiện khi có Tam Hợp Song Bội."},
	{"id": "chuong_nut", "name": "Chuông Nứt", "tier": "purple",
		"source": "assistant", "numbers_temporary": true,
		"kind": "combo_points_all", "amount": 5,
		"description": "Đề xuất: mọi combo +5 điểm. Chỉ xuất hiện khi có Tam Hợp Song Bội."},
	{"id": "la_nam_non", "name": "Lá Nấm Non", "tier": "white",
		"source": "assistant", "numbers_temporary": true,
		"kind": "combo_points_all", "amount": 5,
		"description": "Đề xuất từ bản web: mỗi combo kích hoạt +5 điểm."},
]


static func all_relics() -> Array:
	var out: Array = []
	out.append_array(USER_RELICS)
	out.append_array(ASSISTANT_RELICS)
	return out


static func get_relic(relic_id: String) -> Dictionary:
	for relic in all_relics():
		if relic["id"] == relic_id:
			return relic
	return {}


## Pool cổ vật được phép xuất hiện. Cổ vật tím cần Tam Hợp Song Bội;
## mục idea_only không bao giờ vào pool.
static func available_pool(has_tam_hop_song_boi: bool) -> Array:
	var out: Array = []
	for relic in all_relics():
		if bool(relic.get("idea_only", false)):
			continue
		if relic["tier"] == "purple" and not has_tam_hop_song_boi:
			continue
		out.append(relic)
	return out


## Cộng dồn buff của các cổ vật đang đeo thành options cho
## PRDamageCalculator.calculate(). cards = các lá đã chọn đánh.
static func damage_options(relic_ids: Array, cards: Array) -> Dictionary:
	var card_bonus := {}
	var point_by_combo := {}
	var mult_by_combo := {}
	var point_by_group := {}
	var mult_by_group := {}
	for relic_id in relic_ids:
		var relic := get_relic(String(relic_id))
		if relic.is_empty():
			continue
		match String(relic.get("kind", "")):
			"card_category_points":
				for i in range(cards.size()):
					if PRDeck.card_categories(cards[i]).has(String(relic["category"])):
						card_bonus[i] = int(card_bonus.get(i, 0)) + int(relic["amount"])
			"combo_mult":
				mult_by_combo[relic["combo_id"]] = float(mult_by_combo.get(relic["combo_id"], 0.0)) + float(relic["amount"])
			"group_mult":
				mult_by_group[relic["group"]] = float(mult_by_group.get(relic["group"], 0.0)) + float(relic["amount"])
			"combo_points_all":
				for combo_id in PRComboData.COMBOS.keys():
					point_by_combo[combo_id] = int(point_by_combo.get(combo_id, 0)) + int(relic["amount"])
	return {
		"card_point_bonus": card_bonus,
		"point_bonus_by_combo": point_by_combo,
		"mult_bonus_by_combo": mult_by_combo,
		"point_bonus_by_group": point_by_group,
		"mult_bonus_by_group": mult_by_group,
	}
