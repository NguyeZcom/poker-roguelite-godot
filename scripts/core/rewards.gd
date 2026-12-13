class_name PRRewards
extends RefCounted
## Phần thưởng sau mỗi trận thắng — cập nhật theo docs/he-thong-kiem-quyen-am-khi.md mục 15 & 18.
## - Hồi máu sau trận: 150–250 HP (mặc định 200 HP ở Màn 1).
## - Tỉ lệ Thần thông trong bể bài thưởng: Màn 1 = 0,5%, Màn 2 = 2%, Màn 3 = 5%.
## - Bỏ qua phần thưởng nhận thêm vàng.

const BASE_GOLD := 45
const SKIP_GOLD := 30
const HEAL_AMOUNT := 200
const MAX_HP_AMOUNT := 60
const THAN_THONG_RATES := {1: 0.005, 2: 0.02, 3: 0.05}


static func generate(rng: RandomNumberGenerator, owned_blessing_ids: Array,
		elite: bool = false, act: int = 1) -> Dictionary:
	var blessing_pool: Array = []
	for blessing in PRBlessings.all_blessings():
		if not owned_blessing_ids.has(blessing["id"]):
			blessing_pool.append(blessing)
	var blessing_options: Array = []
	if not blessing_pool.is_empty():
		blessing_options.append(blessing_pool[rng.randi_range(0, blessing_pool.size() - 1)])
	return {
		"part1_options": blessing_options,
		"heal_amount": HEAL_AMOUNT,
		"max_hp_amount": MAX_HP_AMOUNT,
		"gold": BASE_GOLD + (35 if elite else 0) + rng.randi_range(0, 20),
		"card_options": generate_card_options(rng, 3, act),
		"skip_gold": SKIP_GOLD,
	}


## 3 lá bài mới (3 vũ khí Kiếm/Quyền/Ám Khí × Nhất–Ngũ thức; tỉ lệ Thần thông theo Màn).
static func generate_card_options(rng: RandomNumberGenerator, count: int,
		act: int = 1) -> Array:
	var options: Array = []
	var seen := {}
	var wild_rate := float(THAN_THONG_RATES.get(act, 0.005))
	while options.size() < count:
		var card: Dictionary
		if rng.randf() < wild_rate:
			card = PRDeck.make_than_thong()
		else:
			var element := ""
			if rng.randf() < 0.25:
				element = PRStatusEffects.ELEMENTS[rng.randi_range(0, 2)]
			card = PRDeck.make_card(
				rng.randi_range(1, 5),
				rng.randi_range(0, PRDeck.WEAPON_COUNT - 1),
				element)
		var key := String(card["id"]) + "|" + String(card["element"])
		if seen.has(key):
			continue
		seen[key] = true
		options.append(card)
	return options
