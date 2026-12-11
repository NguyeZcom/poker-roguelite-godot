class_name PRRewards
extends RefCounted
## Phần thưởng sau mỗi trận thắng — NGUỒN: yêu cầu của Ngài
## (changelog mục 31-32). Đúng 3 phần:
##   1. Chọn 1: cổ ngữ chúc phúc / hồi máu / tăng máu tối đa.
##      Có thể skip phần này để nhận thêm vàng.
##   2. Cộng x vàng.
##   3. Lá bài mới: hiện 3 lá, chọn 1 lá vào bộ bài.
##      Có thể skip phần này để nhận thêm vàng.
## Số vàng cụ thể là số tạm, cân bằng chỉnh sau.

const BASE_GOLD := 45
const SKIP_GOLD := 25
const HEAL_AMOUNT := 30
const MAX_HP_AMOUNT := 10


static func generate(rng: RandomNumberGenerator, owned_blessing_ids: Array,
		elite: bool = false) -> Dictionary:
	var blessing_pool: Array = []
	for blessing in PRBlessings.all_blessings():
		if not owned_blessing_ids.has(blessing["id"]):
			blessing_pool.append(blessing)
	var blessing_options: Array = []
	if not blessing_pool.is_empty():
		blessing_options.append(blessing_pool[rng.randi_range(0, blessing_pool.size() - 1)])
	return {
		"part1_options": blessing_options,  # cộng thêm heal / max_hp ở UI
		"heal_amount": HEAL_AMOUNT,
		"max_hp_amount": MAX_HP_AMOUNT,
		"gold": BASE_GOLD + (30 if elite else 0) + rng.randi_range(0, 15),
		"card_options": generate_card_options(rng, 3),
		"skip_gold": SKIP_GOLD,
	}


## 3 lá bài mới để chọn 1. Lá mới vẫn chỉ trong A-5 + Joker,
## có thể kèm nguyên tố (lá nguyên tố là ý của Ngài).
static func generate_card_options(rng: RandomNumberGenerator, count: int) -> Array:
	var options: Array = []
	var seen := {}
	while options.size() < count:
		var card: Dictionary
		if rng.randf() < 0.12:
			card = PRDeck.make_joker()
		else:
			var element := ""
			if rng.randf() < 0.25:
				element = PRStatusEffects.ELEMENTS[rng.randi_range(0, 2)]
			card = PRDeck.make_card(rng.randi_range(1, 5), rng.randi_range(0, 3), element)
		var key := String(card["id"]) + "|" + String(card["element"])
		if seen.has(key):
			continue
		seen[key] = true
		options.append(card)
	return options
