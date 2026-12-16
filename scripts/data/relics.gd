class_name PRRelics
extends RefCounted
## Cổ vật = trang bị đeo mang tính TOÀN CỤC (tất cả lá cùng Thức, cùng Hệ võ,
## hoặc cả nhóm Hợp Chiêu), đặt ở slot dọc bên trái, kích hoạt có hiệu ứng và CÓ THỂ NÂNG CẤP.
## (Khác với Cổ Ngữ thường khắc trực tiếp lên 1 lá bài hoặc buff máu/giáp.)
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
## PHẦN TRÊN — CỔ VẬT TOÀN CỤC (CÓ HỆ THỐNG CẤP ĐỘ NÂNG CẤP)
## Tên các cổ vật đánh số là tên tạm dễ nhớ, chờ Ngài chốt tên chính thức.
## ============================================================
const USER_RELICS := [
	# --- Cổ vật khởi đầu & tiện ích ---
	{"id": "bac_thay_vo_thuat", "name": "Bậc Thầy Võ Thuật", "tier": "yellow",
		"source": "user", "starter_only": true,
		"kind": "all_five_used_mult", "amount": 0.50,
		"description": "Tinh thông mọi loại võ thuật nhưng luôn trong trạng thái cuồng chiến.\nKhi cả 5 Lá bài đều được sử dụng trong Hợp Chiêu, sát thương cuối tăng 50%."},
	{"id": "co_vat_doi_bai", "name": "Cổ Vật Lưu Chuyển", "tier": "green",
		"source": "user", "kind": "redraw_per_turn", "amount": 1, "levels": [1, 2, 3],
		"description": "Mỗi lượt được cộng thêm +{v} lần đổi bài."},
	{"id": "co_vat_cong_hop_chieu", "name": "Cổ Vật Tụ Lực", "tier": "green",
		"source": "user", "kind": "combo_points_all", "amount": 10, "levels": [10, 20, 30, 40, 50],
		"description": "+{v} điểm Công cho tất cả các Hợp Chiêu."},

	# --- 4 Cổ vật Hệ Số cho đủ 4 Nhóm Hợp Chiêu (4 cấp, TÊN ĐỔI THEO CẤP & thang tạm tính riêng từng nhóm theo changelog 0076) ---
	{"id": "relic_nhom_1_kich_tho_hs", "name": "Mầm Tức Thổ", "tier": "green",
		"source": "user", "numbers_temporary": true,
		"kind": "group_mult", "group": "kich_tho", "amount": 0.3,
		"level_names": ["Mầm Tức Thổ", "Thổ Khai Nguyên", "Thổ Linh Tâm", "Tức Nhưỡng"],
		"levels": [0.3, 0.5, 0.8, 1.2],
		"description": "Nhóm Kích Thổ Sinh Cơ +{v} hệ số."},
	{"id": "relic_nhom_2_lien_kich_hs", "name": "Nhất Diệp Khai Sơ", "tier": "green",
		"source": "user", "numbers_temporary": true,
		"kind": "group_mult", "group": "lien_kich", "amount": 0.4,
		"level_names": ["Nhất Diệp Khai Sơ", "Diệp Vũ Liên Hoàn", "Vạn Diệp Triều Tông", "Thiên Diệp Tuyệt Diệt"],
		"levels": [0.4, 0.6, 1.0, 1.5],
		"description": "Nhóm Liên Thức Khai Điệp +{v} hệ số."},
	{"id": "relic_nhom_3_bach_hoa_hs", "name": "Bách Hoa Khai Sơ", "tier": "green",
		"source": "user", "numbers_temporary": true,
		"kind": "group_mult", "group": "bach_hoa", "amount": 0.5,
		"level_names": ["Bách Hoa Khai Sơ", "Bách Hoa Chi Vụ", "Bách Hoa Sát Trận", "Bách Hoa Tàn Diệt"],
		"levels": [0.5, 0.8, 1.2, 1.8],
		"description": "Nhóm Bách Hoa Tụ Hợp +{v} hệ số."},
	{"id": "relic_nhom_4_linh_khi_hs", "name": "Căn Nguyên Sơ Khí", "tier": "green",
		"source": "user", "numbers_temporary": true,
		"kind": "group_mult", "group": "linh_khi", "amount": 0.7,
		"level_names": ["Căn Nguyên Sơ Khí", "Tán Nguyên Chi Khí", "Thiên Nguyên Chi Địa", "Hỗn Nguyên Thần Công"],
		"levels": [0.7, 1.1, 1.6, 2.4],
		"description": "Nhóm Linh Khí Quy Nguyên +{v} hệ số."},

	# --- 2 Cổ vật chủ chốt 0076 (Nhất Kích Tất Sát & Đòn Kết Liễu: +30 Công cho cả sát thương & Giáp giữ bài) + Thức 2/3/4 ---
	{"id": "nhat_kich_tat_sat", "name": "Nhất Kích Tất Sát", "tier": "green",
		"source": "user",
		"kind": "card_category_points", "category": "rank_1", "amount": 30, "levels": [30, 40, 50],
		"description": "Mọi lá Nhất Thức (1) +🗡{v} Công (tính cả trong sát thương lẫn Giáp khi giữ bài)."},
	{"id": "don_ket_lieu", "name": "Đòn Kết Liễu", "tier": "green",
		"source": "user",
		"kind": "card_category_points", "category": "rank_5", "amount": 30, "levels": [30, 40, 50],
		"description": "Mọi lá Ngũ Thức (5) +🗡{v} Công (tính cả trong sát thương lẫn Giáp khi giữ bài)."},
	{"id": "relic_thuc_2_cong", "name": "Cổ Vật Thức 2 - Nhị Thức (Công)", "tier": "white",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_points", "category": "rank_2", "amount": 15, "levels": [15, 24, 33, 42, 50],
		"description": "Tất cả lá Nhị Thức (2) +🗡{v} Công."},
	{"id": "relic_thuc_3_cong", "name": "Cổ Vật Thức 3 - Tam Thức (Công)", "tier": "white",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_points", "category": "rank_3", "amount": 10, "levels": [10, 20, 30, 40, 50],
		"description": "Tất cả lá Tam Thức (3) +🗡{v} Công."},
	{"id": "relic_thuc_4_cong", "name": "Cổ Vật Thức 4 - Tứ Thức (Công)", "tier": "white",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_points", "category": "rank_4", "amount": 15, "levels": [15, 24, 33, 42, 50],
		"description": "Tất cả lá Tứ Thức (4) +🗡{v} Công."},

	# --- 5 Cổ vật Hệ Số theo từng Thức (+1 -> +4, 4 cấp nâng cấp) ---
	{"id": "relic_thuc_1_hs", "name": "Cổ Vật Thức 1 - Nhất Thức (Hệ Số)", "tier": "green",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_mult", "category": "rank_1", "amount": 1.0, "levels": [1.0, 2.0, 3.0, 4.0],
		"description": "Hợp Chiêu có lá Nhất Thức (1) được +{v} hệ số."},
	{"id": "relic_thuc_2_hs", "name": "Cổ Vật Thức 2 - Nhị Thức (Hệ Số)", "tier": "green",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_mult", "category": "rank_2", "amount": 1.0, "levels": [1.0, 2.0, 3.0, 4.0],
		"description": "Hợp Chiêu có lá Nhị Thức (2) được +{v} hệ số."},
	{"id": "relic_thuc_3_hs", "name": "Cổ Vật Thức 3 - Tam Thức (Hệ Số)", "tier": "green",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_mult", "category": "rank_3", "amount": 1.0, "levels": [1.0, 2.0, 3.0, 4.0],
		"description": "Hợp Chiêu có lá Tam Thức (3) được +{v} hệ số."},
	{"id": "relic_thuc_4_hs", "name": "Cổ Vật Thức 4 - Tứ Thức (Hệ Số)", "tier": "green",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_mult", "category": "rank_4", "amount": 1.0, "levels": [1.0, 2.0, 3.0, 4.0],
		"description": "Hợp Chiêu có lá Tứ Thức (4) được +{v} hệ số."},
	{"id": "relic_thuc_5_hs", "name": "Cổ Vật Thức 5 - Ngũ Thức (Hệ Số)", "tier": "green",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_mult", "category": "rank_5", "amount": 1.0, "levels": [1.0, 2.0, 3.0, 4.0],
		"description": "Hợp Chiêu có lá Ngũ Thức (5) được +{v} hệ số."},

	# --- 3 Cổ vật Công theo Hệ Võ (+10 -> +50, 5 cấp nâng cấp) ---
	{"id": "relic_he_1_kiem_cong", "name": "Cổ Vật Hệ 1 - Kiếm Đạo (Công)", "tier": "white",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_points", "category": "suit_kiem", "amount": 10, "levels": [10, 20, 30, 40, 50],
		"description": "Tất cả lá Kiếm ⚔ trong Hợp Chiêu +{v} Công."},
	{"id": "relic_he_2_quyen_cong", "name": "Cổ Vật Hệ 2 - Quyền Pháp (Công)", "tier": "white",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_points", "category": "suit_quyen", "amount": 10, "levels": [10, 20, 30, 40, 50],
		"description": "Tất cả lá Quyền ✊ trong Hợp Chiêu +{v} Công."},
	{"id": "relic_he_3_am_khi_cong", "name": "Cổ Vật Hệ 3 - Ám Khí (Công)", "tier": "white",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_points", "category": "suit_am_khi", "amount": 10, "levels": [10, 20, 30, 40, 50],
		"description": "Tất cả lá Ám Khí ✦ trong Hợp Chiêu +{v} Công."},

	# --- 3 Cổ vật Hệ Số theo Hệ Võ (+1 -> +4, 4 cấp nâng cấp) ---
	{"id": "relic_he_1_kiem_hs", "name": "Cổ Vật Hệ 1 - Kiếm Đạo (Hệ Số)", "tier": "green",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_mult", "category": "suit_kiem", "amount": 1.0, "levels": [1.0, 2.0, 3.0, 4.0],
		"description": "Hợp Chiêu có lá Kiếm ⚔ được +{v} hệ số."},
	{"id": "relic_he_2_quyen_hs", "name": "Cổ Vật Hệ 2 - Quyền Pháp (Hệ Số)", "tier": "green",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_mult", "category": "suit_quyen", "amount": 1.0, "levels": [1.0, 2.0, 3.0, 4.0],
		"description": "Hợp Chiêu có lá Quyền ✊ được +{v} hệ số."},
	{"id": "relic_he_3_am_khi_hs", "name": "Cổ Vật Hệ 3 - Ám Khí (Hệ Số)", "tier": "green",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_mult", "category": "suit_am_khi", "amount": 1.0, "levels": [1.0, 2.0, 3.0, 4.0],
		"description": "Hợp Chiêu có lá Ám Khí ✦ được +{v} hệ số."},

	# --- 4 Cổ vật nhóm Cao/Thấp/Chẵn/Lẻ (+10 -> +50, 5 cấp nâng cấp) ---
	{"id": "relic_high_cards", "name": "Cổ Vật Thức Cao (4–5)", "tier": "white",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_points", "category": "high", "amount": 10, "levels": [10, 20, 30, 40, 50],
		"description": "Tứ/Ngũ thức (4–5) trong Hợp Chiêu +{v} Công."},
	{"id": "relic_low_cards", "name": "Cổ Vật Thức Thấp (2–3)", "tier": "white",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_points", "category": "low", "amount": 10, "levels": [10, 20, 30, 40, 50],
		"description": "Nhị/Tam thức (2–3) trong Hợp Chiêu +{v} Công."},
	{"id": "relic_even_cards", "name": "Cổ Vật Thức Chẵn (2–4)", "tier": "white",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_points", "category": "even", "amount": 10, "levels": [10, 20, 30, 40, 50],
		"description": "Nhị/Tứ thức (2–4) trong Hợp Chiêu +{v} Công."},
	{"id": "relic_odd_cards", "name": "Cổ Vật Thức Lẻ (3–5)", "tier": "white",
		"source": "user", "numbers_temporary": true,
		"kind": "card_category_points", "category": "odd", "amount": 10, "levels": [10, 20, 30, 40, 50],
		"description": "Tam/Ngũ thức (3–5) trong Hợp Chiêu +{v} Công. Không gồm Nhất thức."},

	# --- Dòng Cổ Vật Tam Hợp (Tam Liên/Tứ Phúc/Ngũ Thánh chỉ rơi Tinh anh/Boss sau khi có Song Bội) ---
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

	# Quỳ Hoa Bảo Điển nằm trong docs/ideas.md (Mèo Thái Giám) — Ý TƯỞNG để dành.
	{"id": "quy_hoa_bao_dien", "name": "Quỳ Hoa Bảo Điển", "tier": "rainbow",
		"source": "user", "numbers_temporary": true, "idea_only": true,
		"kind": "idea_only",
		"description": "Cổ vật của Mèo Thái Giám. Chi tiết nghĩ sau (docs/ideas.md)."},
]

## ============================================================
## PHẦN DƯỚI — TIỂU NHÂN ĐỀ XUẤT
## ============================================================
const ASSISTANT_RELICS := [
	# Tạm loại Ấn Nguyên Tố (nguyên tố giữ lại trong docs/ideas.md).
	{"id": "an_nguyen_to", "name": "Ấn Nguyên Tố", "tier": "purple",
		"source": "assistant", "idea_only": true, "numbers_temporary": true,
		"kind": "element_power", "amount": 1,
		"description": "Tạm khóa (ý tưởng để dành): nguyên tố gây thêm 1 stack."},
	{"id": "chuong_nut", "name": "Chuông Nứt", "tier": "purple",
		"source": "assistant", "numbers_temporary": true,
		"kind": "combo_points_all", "amount": 15, "levels": [15, 25, 35, 45, 55],
		"description": "+{v} điểm Công cho tất cả các Hợp Chiêu. Chỉ xuất hiện khi có Tam Hợp Song Bội."},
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


static func relic_max_level(relic_id: String) -> int:
	var relic := get_relic(relic_id)
	var lvls: Array = relic.get("levels", [])
	return maxi(1, lvls.size())


static func relic_value(relic_id: String, level: int = 1) -> Variant:
	var relic := get_relic(relic_id)
	var lvls: Array = relic.get("levels", [])
	if lvls.is_empty():
		return relic.get("amount", 0)
	var idx := clampi(level - 1, 0, lvls.size() - 1)
	return lvls[idx]


static func _format_val(val: Variant) -> String:
	if typeof(val) == TYPE_FLOAT:
		var f := float(val)
		if is_equal_approx(f, round(f)):
			return str(int(round(f)))
		return "%.1f" % f
	return str(val)


static func relic_level_name(relic_id: String, level: int = 1) -> String:
	var relic := get_relic(relic_id)
	var lnames: Array = relic.get("level_names", [])
	if not lnames.is_empty():
		var idx := clampi(level - 1, 0, lnames.size() - 1)
		return String(lnames[idx])
	return String(relic.get("name", relic_id))


static func relic_display_name(relic_id: String, level: int = 1) -> String:
	var base_name := relic_level_name(relic_id, level)
	var max_lv := relic_max_level(relic_id)
	if max_lv > 1:
		return "%s [Cấp %d/%d]" % [base_name, clampi(level, 1, max_lv), max_lv]
	return base_name


static func relic_description(relic_id: String, level: int = 1) -> String:
	var relic := get_relic(relic_id)
	var tmpl := String(relic.get("description", ""))
	var max_lv := relic_max_level(relic_id)
	var lv := clampi(level, 1, max_lv)
	var cur_val: Variant = relic_value(relic_id, lv)
	var desc := tmpl.replace("{v}", _format_val(cur_val))
	if max_lv > 1:
		if lv < max_lv:
			var next_val: Variant = relic_value(relic_id, lv + 1)
			var next_name := relic_level_name(relic_id, lv + 1)
			var cur_name := relic_level_name(relic_id, lv)
			if next_name != cur_name:
				desc += "\n⬆ Thăng cấp: %s (Cấp %d/%d · +%s)" % [next_name, lv + 1, max_lv, _format_val(next_val)]
			else:
				desc += "\n⬆ Có thể nâng cấp: Cấp %d/%d (+%s)" % [lv + 1, max_lv, _format_val(next_val)]
		else:
			desc += "\n✦ Đã đạt cấp tối đa (%d/%d)." % [max_lv, max_lv]
	return desc


## Tổng Công cộng thêm từ các Cổ Vật đang đeo cho 1 lá bài cụ thể (dùng cho cả Giáp giữ bài lẫn hiển thị).
static func card_power_bonus(relic_ids: Array, card: Dictionary, relic_levels: Dictionary = {}) -> int:
	var cats := PRDeck.card_categories(card)
	var bonus := 0
	for relic_id in relic_ids:
		var rid := String(relic_id)
		var relic := get_relic(rid)
		if String(relic.get("kind", "")) == "card_category_points":
			if cats.has(String(relic.get("category", ""))):
				bonus += int(relic_value(rid, int(relic_levels.get(rid, 1))))
	return bonus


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
static func extra_redraws_per_turn(relic_ids: Array, relic_levels: Dictionary = {}) -> int:
	var extra := 0
	for relic_id in relic_ids:
		var rid := String(relic_id)
		var relic := get_relic(rid)
		if String(relic.get("kind", "")) == "redraw_per_turn":
			extra += int(relic_value(rid, int(relic_levels.get(rid, 1))))
	return extra


## Pool cổ vật được phép xuất hiện (bao gồm cả cổ vật đã sở hữu nhưng chưa đạt max_level để nâng cấp!).
static func available_pool(has_song_boi: bool, source_tier: String = "normal",
		owned_relic_ids: Array = [], relic_levels: Dictionary = {}) -> Array:
	var is_elite_or_boss := source_tier == "elite" or source_tier == "boss"
	var out: Array = []
	for relic in all_relics():
		var rid := String(relic["id"])
		if bool(relic.get("idea_only", false)) or bool(relic.get("starter_only", false)):
			continue
		if bool(relic.get("elite_boss_only", false)) and not is_elite_or_boss:
			continue
		if bool(relic.get("requires_song_boi", false)) and not has_song_boi:
			continue
		if String(relic["tier"]) == "purple" and not has_song_boi:
			continue
		if owned_relic_ids.has(rid):
			var cur_lv := int(relic_levels.get(rid, 1))
			if cur_lv >= relic_max_level(rid):
				continue
		out.append(relic)
	return out


## Cộng dồn buff của các cổ vật đang đeo thành options cho PRDamageCalculator.calculate().
static func damage_options(relic_ids: Array, cards: Array, relic_levels: Dictionary = {}) -> Dictionary:
	var card_bonus := {}
	var card_mult_entries: Array = []
	var point_by_combo := {}
	var mult_by_combo := {}
	var point_by_group := {}
	var mult_by_group := {}
	var all_five_used_bonus := 0.0
	for relic_id in relic_ids:
		var rid := String(relic_id)
		var relic := get_relic(rid)
		if relic.is_empty():
			continue
		var lv := int(relic_levels.get(rid, 1))
		var val: Variant = relic_value(rid, lv)
		match String(relic.get("kind", "")):
			"card_category_points":
				var cat := String(relic["category"])
				var amt := int(val)
				for i in range(cards.size()):
					if PRDeck.card_categories(cards[i]).has(cat):
						card_bonus[i] = int(card_bonus.get(i, 0)) + amt
			"card_category_mult":
				var cat := String(relic["category"])
				var amt_f := float(val)
				var matched: Array[int] = []
				for i in range(cards.size()):
					if PRDeck.card_categories(cards[i]).has(cat):
						matched.append(i)
				if not matched.is_empty():
					card_mult_entries.append({"indices": matched, "amount": amt_f})
			"combo_mult":
				mult_by_combo[relic["combo_id"]] = float(mult_by_combo.get(relic["combo_id"], 0.0)) + float(val)
			"group_mult":
				mult_by_group[relic["group"]] = float(mult_by_group.get(relic["group"], 0.0)) + float(val)
			"combo_points_all":
				var amt_all := int(val)
				for combo_id in PRComboData.COMBOS.keys():
					point_by_combo[combo_id] = int(point_by_combo.get(combo_id, 0)) + amt_all
			"all_five_used_mult":
				all_five_used_bonus += float(val)
	return {
		"card_point_bonus": card_bonus,
		"card_category_mult_entries": card_mult_entries,
		"point_bonus_by_combo": point_by_combo,
		"mult_bonus_by_combo": mult_by_combo,
		"point_bonus_by_group": point_by_group,
		"mult_bonus_by_group": mult_by_group,
		"all_five_used_bonus": all_five_used_bonus,
	}
