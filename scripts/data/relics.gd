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
	{"id": "bac_thay_vo_thuat", "name": "Bậc Thầy Võ Thuật", "tier": "yellow",
		"source": "user", "starter_only": true,
		"kind": "all_five_used_mult", "amount": 0.50,
		"description": "Tinh thông mọi loại võ thuật nhưng luôn trong trạng thái cuồng chiến. Khi dùng cả 5 Lá đều được sử dụng và nằm trong Hợp Chiêu thì tăng 50% sát thương cuối."},
	{"id": "relic_high_cards", "name": "Cổ Vật Thức Cao", "tier": "white",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_points", "category": "high", "amount": 2,
		"description": "Tứ/Ngũ thức (4–5) trong Hợp Chiêu +2 Công."},
	{"id": "relic_low_cards", "name": "Cổ Vật Thức Thấp", "tier": "white",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_points", "category": "low", "amount": 2,
		"description": "Nhị/Tam thức (2–3) trong Hợp Chiêu +2 Công."},
	{"id": "relic_aces", "name": "Cổ Vật Nhất Thức", "tier": "green",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_points", "category": "nhat_thuc", "amount": 3,
		"description": "Nhất thức trong Hợp Chiêu +3 Công."},
	{"id": "relic_even_cards", "name": "Cổ Vật Thức Chẵn", "tier": "white",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_points", "category": "even", "amount": 2,
		"description": "Nhị/Tứ thức (2–4) trong Hợp Chiêu +2 Công."},
	{"id": "relic_odd_cards", "name": "Cổ Vật Thức Lẻ", "tier": "white",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_points", "category": "odd", "amount": 2,
		"description": "Tam/Ngũ thức (3–5) trong Hợp Chiêu +2 Công. Không gồm Nhất thức."},
	{"id": "relic_kiem", "name": "Cổ Vật Kiếm Đạo", "tier": "white",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_points", "category": "suit_kiem", "amount": 2,
		"description": "Lá Kiếm ⚔ trong Hợp Chiêu +2 Công."},
	{"id": "relic_quyen", "name": "Cổ Vật Quyền Pháp", "tier": "white",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_points", "category": "suit_quyen", "amount": 2,
		"description": "Lá Quyền ✊ trong Hợp Chiêu +2 Công."},
	{"id": "relic_am_khi", "name": "Cổ Vật Ám Khí", "tier": "white",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_points", "category": "suit_am_khi", "amount": 2,
		"description": "Lá Ám Khí ✦ trong Hợp Chiêu +2 Công."},
	{"id": "relic_pair_mult", "name": "Cổ Vật Song Kích", "tier": "green",
		"source": "user", "numbers_temporary": true,
		"kind": "combo_mult", "combo_id": "song_kich", "amount": 0.5,
		"description": "Hợp Chiêu Song Kích +0.5 hệ số."},
	{"id": "relic_straight_mult", "name": "Cổ Vật Liên Kích", "tier": "green",
		"source": "user", "numbers_temporary": true,
		"kind": "group_mult", "group": "lien_kich", "amount": 0.5,
		"description": "Liên Kích Khai Diệp +0.5 hệ số."},
	{"id": "relic_flush_mult", "name": "Cổ Vật Linh Khí", "tier": "green",
		"source": "user", "numbers_temporary": true,
		"kind": "group_mult", "group": "linh_khi", "amount": 0.5,
		"description": "Linh Khí Quy Nguyên +0.5 hệ số."},
	{"id": "co_vat_doi_bai", "name": "Cổ Vật Lưu Chuyển", "tier": "green",
		"source": "user", "kind": "redraw_per_turn", "amount": 1,
		"description": "Mỗi lượt được cộng thêm +1 lần đổi bài."},
	{"id": "co_vat_cong_hop_chieu", "name": "Cổ Vật Tụ Lực", "tier": "green",
		"source": "user", "kind": "combo_points_all", "amount": 10,
		"description": "+10 điểm Công cho tất cả các Hợp Chiêu."},
	# Dòng Cổ Vật Tam Hợp (chốt 2026-12-13: Tam Hợp là Cổ Vật; bậc Tam Liên/Tứ Phúc/Ngũ Thánh
	# chỉ rơi ở Tinh anh / Boss và chỉ mở khóa sau khi đã có Tam Hợp Song Bội trên người).
	{"id": "tam_hop_song_boi", "name": "Tam Hợp Song Bội", "tier": "green",
		"source": "user", "kind": "tam_hop", "tam_hop_level": 1,
		"description": "Cổ vật: kích từ 3 Hợp Chiêu cùng lúc, tổng sát thương x2. Mở khóa cổ vật tím & dòng Tam Hợp bậc cao."},
	{"id": "tam_hop_tam_lien", "name": "Tam Hợp Tam Liên", "tier": "purple",
		"source": "user", "kind": "tam_hop", "tam_hop_level": 2,
		"elite_boss_only": true, "requires_song_boi": true,
		"description": "Cổ vật (chỉ rơi Tinh anh/Boss sau khi có Song Bội): kích từ 3 Hợp Chiêu, tổng sát thương x3."},
	{"id": "tam_hop_tu_phuc", "name": "Tam Hợp Tứ Phúc", "tier": "yellow",
		"source": "user", "kind": "tam_hop", "tam_hop_level": 3,
		"elite_boss_only": true, "requires_song_boi": true,
		"description": "Cổ vật (chỉ rơi Tinh anh/Boss sau khi có Song Bội): kích từ 3 Hợp Chiêu, tổng sát thương x4."},
	{"id": "tam_hop_ngu_thanh", "name": "Tam Hợp Ngũ Thánh", "tier": "rainbow",
		"source": "user", "kind": "tam_hop", "tam_hop_level": 4,
		"elite_boss_only": true, "requires_song_boi": true,
		"description": "Cổ vật (chỉ rơi Tinh anh/Boss sau khi có Song Bội): kích từ 3 Hợp Chiêu, tổng sát thương x5."},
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
		"description": "+5 điểm Công cho tất cả các Hợp Chiêu. Chỉ xuất hiện khi có Tam Hợp Song Bội."},
	{"id": "la_nam_non", "name": "Lá Nấm Non", "tier": "white",
		"source": "assistant", "numbers_temporary": true,
		"kind": "combo_points_all", "amount": 5,
		"description": "+5 điểm Công cho tất cả các Hợp Chiêu."},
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


## Cấp Tam Hợp cao nhất đang đeo trên người (0 = không có).
static func tam_hop_level(relic_ids: Array) -> int:
	var best := 0
	for relic_id in relic_ids:
		var relic := get_relic(String(relic_id))
		if String(relic.get("kind", "")) == "tam_hop":
			best = maxi(best, int(relic.get("tam_hop_level", 0)))
	return best


static func has_tam_hop_song_boi(relic_ids: Array) -> bool:
	return relic_ids.has("tam_hop_song_boi") or tam_hop_level(relic_ids) >= 1


## Tổng số lượt đổi bài cộng thêm mỗi lượt từ các cổ vật đang đeo.
static func extra_redraws_per_turn(relic_ids: Array) -> int:
	var extra := 0
	for relic_id in relic_ids:
		var relic := get_relic(String(relic_id))
		if String(relic.get("kind", "")) == "redraw_per_turn":
			extra += int(relic.get("amount", 0))
	return extra


## Pool cổ vật được phép xuất hiện.
## - source_tier: "normal" | "elite" | "boss".
## - Cổ vật tím cần có Tam Hợp Song Bội trên người.
## - Tam Hợp bậc cao (Tam Liên / Tứ Phúc / Ngũ Thánh) CHỈ rơi ở "elite" / "boss"
##   và CHỈ mở khóa sau khi đã có Tam Hợp Song Bội trên người.
## - Mục idea_only không bao giờ vào pool.
static func available_pool(has_song_boi: bool, source_tier: String = "normal") -> Array:
	var is_elite_or_boss := source_tier == "elite" or source_tier == "boss"
	var out: Array = []
	for relic in all_relics():
		if bool(relic.get("idea_only", false)) or bool(relic.get("starter_only", false)):
			continue
		if bool(relic.get("elite_boss_only", false)) and not is_elite_or_boss:
			continue
		if bool(relic.get("requires_song_boi", false)) and not has_song_boi:
			continue
		if String(relic["tier"]) == "purple" and not has_song_boi:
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
	var all_five_used_bonus := 0.0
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
			"all_five_used_mult":
				all_five_used_bonus += float(relic.get("amount", 0.50))
	return {
		"card_point_bonus": card_bonus,
		"point_bonus_by_combo": point_by_combo,
		"mult_bonus_by_combo": mult_by_combo,
		"point_bonus_by_group": point_by_group,
		"mult_bonus_by_group": mult_by_group,
		"all_five_used_bonus": all_five_used_bonus,
	}
