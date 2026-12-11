class_name PRDeck
extends RefCounted
## Bộ bài 21 lá — NGUỒN: yêu cầu của Ngài (docs/design.md mục 2).
## CHỈ CÓ A, 2, 3, 4, 5 x 4 chất + 1 Joker.
## TUYỆT ĐỐI KHÔNG có 10/J/Q/K/6/7/8/9 ở bất cứ đâu.
##
## Một lá bài là Dictionary:
##   rank:    1 = A, 2..5 = số, 0 = Joker
##   suit:    0 = Cơ ♥, 1 = Rô ♦, 2 = Chuồn ♣, 3 = Bích ♠, -1 = Joker
##   points:  A = 11, 2..5 = đúng số, Joker = 10 (luôn luôn 10)
##   element: "" | "bang" | "hoa" | "loi"  (lá nguyên tố, nếu có)
##   id:      chuỗi duy nhất trong bộ bài, vd "A_hearts", "joker"

const SUIT_HEARTS := 0
const SUIT_DIAMONDS := 1
const SUIT_CLUBS := 2
const SUIT_SPADES := 3
const SUIT_NONE := -1

const SUIT_SYMBOLS := ["♥", "♦", "♣", "♠"]
const SUIT_NAMES := ["Cơ", "Rô", "Chuồn", "Bích"]
const SUIT_KEYS := ["hearts", "diamonds", "clubs", "spades"]


static func points_for_rank(rank: int) -> int:
	if rank == 1:
		return 11
	if rank == 0:
		return 10
	return rank


static func make_card(rank: int, suit: int, element: String = "") -> Dictionary:
	var id := "joker"
	if rank != 0:
		id = "%s_%s" % [rank_label(rank), SUIT_KEYS[suit]]
	return {
		"rank": rank,
		"suit": suit,
		"points": points_for_rank(rank),
		"element": element,
		"id": id,
	}


static func make_joker(element: String = "") -> Dictionary:
	return make_card(0, SUIT_NONE, element)


static func rank_label(rank: int) -> String:
	if rank == 1:
		return "A"
	if rank == 0:
		return "Joker"
	return str(rank)


static func card_label(card: Dictionary) -> String:
	if int(card.get("rank", 0)) == 0:
		return "Joker"
	return rank_label(int(card["rank"])) + SUIT_SYMBOLS[int(card["suit"])]


## Phân loại lá cho cổ vật — NGUỒN: yêu cầu của Ngài.
## Lá cao = 4,5 · Lá thấp = 2,3 · Lá A tính riêng.
## Lá chẵn = 2,4 · Lá lẻ = 3,5 — KHÔNG gồm A (chốt 2026-12-11).
## Joker không thuộc loại nào trong các loại trên.
static func card_categories(card: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var rank := int(card.get("rank", 0))
	if rank == 0:
		out.append("joker")
		return out
	if rank == 1:
		out.append("ace")
	if rank == 4 or rank == 5:
		out.append("high")
	if rank == 2 or rank == 3:
		out.append("low")
	if rank == 2 or rank == 4:
		out.append("even")
	if rank == 3 or rank == 5:
		out.append("odd")
	out.append("suit_" + SUIT_KEYS[int(card["suit"])])
	return out


static func is_odd(card: Dictionary) -> bool:
	var rank := int(card.get("rank", 0))
	return rank == 3 or rank == 5  # A không phải lá lẻ.


static func is_even(card: Dictionary) -> bool:
	var rank := int(card.get("rank", 0))
	return rank == 2 or rank == 4


## Bộ bài khởi đầu đúng 21 lá.
static func build_starting_deck() -> Array:
	var cards: Array = []
	for suit in range(4):
		for rank in [1, 2, 3, 4, 5]:
			cards.append(make_card(rank, suit))
	cards.append(make_joker())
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
