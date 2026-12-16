class_name PRDeck
extends RefCounted
## Bộ bài 16 lá hệ Kiếm / Quyền / Ám Khí — NGUỒN: docs/he-thong-kiem-quyen-am-khi.md.
## Khởi đầu: Nhất–Ngũ thức (rank 1..5) × 3 vũ khí (Kiếm, Quyền, Ám Khí) + 1 Thần thông = 16 lá.
## Trần bộ bài: 25 lá (kho lưu trữ không tính vào trần).
##
## Một lá bài là Dictionary:
##   rank:             1..5 = Nhất..Ngũ thức, 0 = Thần thông (wild)
##   suit:             0 = Kiếm, 1 = Quyền, 2 = Ám Khí, -1 = Thần thông
##   points:           Công cơ bản (Nhất..Ngũ = 1..5, Thần thông = 10)
##   bonus_points:     Công cộng thêm vĩnh viễn (Tinh Thông Võ Học / Chợ đen)
##   base_mult_factor: Hệ số nhân Công cơ bản (mặc định 1; Nhất Thức Vạn Tinh = 3)
##   extra_suits:      Array[int] vũ khí chuyển đổi thêm (Thuật thức chuyển đổi)
##   heal_blessing_pct: float (0.0 | 0.10 | 0.15 | 0.20) chúc phúc hồi máu theo sát thương lá
##   mastery_tags:     Array[String] ("bao_ho", "hap_tinh", ...)
##   element:          "" | "bang" | "hoa" | "loi"
##   id:               chuỗi định danh lá, vd "1_kiem", "than_thong"

const SUIT_KIEM := 0
const SUIT_QUYEN := 1
const SUIT_AM_KHI := 2
const SUIT_NONE := -1

const WEAPON_COUNT := 3
const MAX_DECK_SIZE := 25
const MAX_THAN_THONG := 2
const STAR_BONUS_PER_TIER := 10  # Mỗi sao cộng +10 Công kích (0★=+0, 1★=+10, 2★=+20, 3★=+30, 4★=+40, 5★=+50)

const SUIT_SYMBOLS := ["🗡", "✊", "✦"]
const SUIT_NAMES := ["Kiếm", "Quyền", "Ám Khí"]
const SUIT_KEYS := ["kiem", "quyen", "am_khi"]
## Màu mực trung tính thấp cho 3 vũ khí (không trùng 5 tier Trắng/Xanh lá/Tím/Vàng/7 màu).
## Dùng đồng bộ cho cả số Công lẫn icon vũ khí ở góc trái trên.
const SUIT_COLORS := [
	Color(0.14, 0.36, 0.62),  # Kiếm — lam thép đậm (xanh dương lạnh)
	Color(0.60, 0.25, 0.14),  # Quyền — nâu đất son trầm (nâu đỏ ấm)
	Color(0.54, 0.38, 0.72),  # Ám Khí — tím nhạt thanh lịch (tách biệt hẳn Kiếm & Quyền)
]
## Sắc pha cực nhẹ lên nền giấy lá bài (giữ sáng thoáng, không xỉn).
const SUIT_BG_TINTS := [
	Color(0.91, 0.95, 0.99),  # Kiếm
	Color(0.98, 0.94, 0.89),  # Quyền
	Color(0.95, 0.92, 0.98),  # Ám Khí
]
const WILD_COLOR := Color(0.54, 0.37, 0.12)  # Thần thông — đồng cổ đậm
const WILD_BG_TINT := Color(0.99, 0.96, 0.88)

const RANK_NAMES := [
	"Thần Thông",
	"Nhất Thức",
	"Nhị Thức",
	"Tam Thức",
	"Tứ Thức",
	"Ngũ Thức",
]
const RANK_SHORT := ["❖", "Nhất", "Nhị", "Tam", "Tứ", "Ngũ"]


static func points_for_rank(rank: int) -> int:
	if rank == 0:
		return 10
	return clampi(rank, 1, 5)


static func star_bonus_power(card: Dictionary) -> int:
	# Lá Thần Thông không cộng tách +5/sao (mặc định 2★ Công 10; kiểm tra cả id == "than_thong" khi đang hóa thân trong evaluator).
	if int(card.get("rank", 1)) == 0 or String(card.get("id", "")) == "than_thong":
		return 0
	var tier := clampi(int(card.get("star_tier", 0)), 0, 5)
	return tier * STAR_BONUS_PER_TIER


static func card_power(card: Dictionary) -> int:
	var base := int(card.get("points", points_for_rank(int(card.get("rank", 1)))))
	var factor := maxi(1, int(card.get("base_mult_factor", 1)))
	var bonus := int(card.get("bonus_points", 0))
	return base * factor + bonus + star_bonus_power(card)


## Tổng Công cộng thêm so với giá trị gốc của lá (để hiển thị +5, +10... ở góc trên bên phải lá bài).
static func card_extra_power(card: Dictionary) -> int:
	var base := int(card.get("points", points_for_rank(int(card.get("rank", 1)))))
	return maxi(0, card_power(card) - base)


static func make_card(rank: int, suit: int, element: String = "") -> Dictionary:
	var id := "than_thong"
	var clamped_suit := SUIT_NONE
	if rank != 0:
		clamped_suit = clampi(suit, 0, WEAPON_COUNT - 1)
		id = "%d_%s" % [rank, SUIT_KEYS[clamped_suit]]
	return {
		"rank": rank,
		"suit": clamped_suit,
		"points": points_for_rank(rank),
		"bonus_points": 0,
		"base_mult_factor": 1,
		"star_tier": 2 if rank == 0 else 0,  # Thần Thông mặc định 2★ (nâng tối đa 3 lần -> 5★); bài thường mặc định 0★.
		"extra_suits": [],
		"heal_blessing_pct": 0.0,
		"mastery_tags": [],
		"element": element,
		"id": id,
	}


static func make_than_thong(element: String = "") -> Dictionary:
	return make_card(0, SUIT_NONE, element)


## Tương thích ngược tên gọi cũ cho các nơi còn gọi make_joker.
static func make_joker(element: String = "") -> Dictionary:
	return make_than_thong(element)


static func rank_label(rank: int) -> String:
	if rank >= 0 and rank < RANK_NAMES.size():
		return RANK_NAMES[rank]
	return str(rank)


static func card_label(card: Dictionary) -> String:
	var rank := int(card.get("rank", 0))
	if rank == 0:
		return "❖ Thần thông"
	var suit := clampi(int(card.get("suit", 0)), 0, WEAPON_COUNT - 1)
	var extra_text := ""
	var extras: Array = card.get("extra_suits", [])
	for s in extras:
		var idx := clampi(int(s), 0, WEAPON_COUNT - 1)
		if idx != suit:
			extra_text += SUIT_SYMBOLS[idx]
	return "%s %s%s" % [RANK_SHORT[rank], SUIT_SYMBOLS[suit], extra_text]


static func card_full_name(card: Dictionary) -> String:
	var rank := int(card.get("rank", 0))
	if rank == 0:
		return "Thần Thông"
	var suit := clampi(int(card.get("suit", 0)), 0, WEAPON_COUNT - 1)
	return "%s - %s" % [RANK_NAMES[rank], SUIT_NAMES[suit]]


static func card_color(card: Dictionary) -> Color:
	var rank := int(card.get("rank", 0))
	if rank == 0:
		return WILD_COLOR
	var suit := clampi(int(card.get("suit", 0)), 0, WEAPON_COUNT - 1)
	return SUIT_COLORS[suit]


static func card_bg_tint(card: Dictionary) -> Color:
	var rank := int(card.get("rank", 0))
	if rank == 0:
		return WILD_BG_TINT
	var suit := clampi(int(card.get("suit", 0)), 0, WEAPON_COUNT - 1)
	return SUIT_BG_TINTS[suit]


static func card_suits(card: Dictionary) -> Array[int]:
	var out: Array[int] = []
	var suit := int(card.get("suit", SUIT_NONE))
	if suit >= 0 and suit < WEAPON_COUNT:
		out.append(suit)
	for s in card.get("extra_suits", []):
		var idx := int(s)
		if idx >= 0 and idx < WEAPON_COUNT and not out.has(idx):
			out.append(idx)
	return out


## Phân loại lá cho cổ vật:
## Lá cao = Tứ/Ngũ (4,5) · Lá thấp = Nhị/Tam (2,3) · Nhất thức (1) tính riêng.
## Lá chẵn = 2,4 · Lá lẻ = 3,5 (KHÔNG gồm Nhất thức 1).
static func card_categories(card: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var rank := int(card.get("rank", 0))
	if rank == 0:
		out.append("than_thong")
		return out
	out.append("rank_%d" % rank)
	if rank == 1:
		out.append("nhat_thuc")
		out.append("ace")  # giữ tương thích khóa cổ vật cũ
	if rank == 4 or rank == 5:
		out.append("high")
	if rank == 2 or rank == 3:
		out.append("low")
	if rank == 2 or rank == 4:
		out.append("even")
	if rank == 3 or rank == 5:
		out.append("odd")
	for suit in card_suits(card):
		out.append("suit_" + SUIT_KEYS[suit])
	return out


static func is_odd(card: Dictionary) -> bool:
	var rank := int(card.get("rank", 0))
	return rank == 3 or rank == 5  # Nhất thức (1) không phải lá lẻ.


static func is_even(card: Dictionary) -> bool:
	var rank := int(card.get("rank", 0))
	return rank == 2 or rank == 4


## Bộ bài khởi đầu đúng 16 lá: 5 thức × 3 vũ khí + 1 Thần thông.
static func build_starting_deck() -> Array:
	var cards: Array = []
	for suit in range(WEAPON_COUNT):
		for rank in [1, 2, 3, 4, 5]:
			cards.append(make_card(rank, suit))
	cards.append(make_than_thong())
	return cards


## Xào bài bằng RNG có seed để test lặp lại được.
static func shuffle_cards(cards: Array, rng: RandomNumberGenerator) -> Array:
	var out := cards.duplicate()
	for i in range(out.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = out[i]
		out[i] = out[j]
		out[j] = tmp
	return out
