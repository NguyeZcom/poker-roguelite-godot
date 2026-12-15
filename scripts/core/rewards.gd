class_name PRRewards
extends RefCounted
## Phần thưởng sau mỗi trận thắng — cập nhật theo docs/he-thong-kiem-quyen-am-khi.md mục 15 & 18.
## - Hồi máu sau trận: 150–250 HP (mặc định 200 HP ở Màn 1).
## - Tỉ lệ Thần thông trong bể bài thưởng: Màn 1 = 0,5%, Màn 2 = 2%, Màn 3 = 5%.
## - Bỏ qua phần thưởng nhận thêm vàng.

const BASE_GOLD := 45
const SKIP_GOLD := 30
const HEAL_MIN := 150
const HEAL_MAX := 250
const MAX_HP_MIN := 100
const MAX_HP_MAX := 250
const THAN_THONG_RATES := {1: 0.005, 2: 0.02, 3: 0.05}


## Hồi máu & Tăng máu tối đa ngẫu nhiên xác suất đều trong từng khung độ khó.
static func roll_heal_amount(rng: RandomNumberGenerator) -> int:
	return rng.randi_range(15, 25) * 10


static func max_hp_reward_for_difficulty(act: int = 1, elite: bool = false, is_boss: bool = false,
		rng: RandomNumberGenerator = null) -> int:
	var a := clampi(act, 1, 3)
	var lo := 100
	var hi := 160
	if is_boss:
		lo = mini(MAX_HP_MAX, 200 + (a - 1) * 15)
		hi = MAX_HP_MAX
	elif elite:
		lo = mini(MAX_HP_MAX, 150 + (a - 1) * 20)
		hi = mini(MAX_HP_MAX, 210 + (a - 1) * 20)
	else:
		lo = clampi(100 + (a - 1) * 20, MAX_HP_MIN, MAX_HP_MAX)
		hi = clampi(160 + (a - 1) * 20, MAX_HP_MIN, MAX_HP_MAX)
	if rng == null:
		return int(round(float(lo + hi) * 0.5))
	return rng.randi_range(lo / 10, hi / 10) * 10


static func generate(rng: RandomNumberGenerator, owned_blessing_ids: Array,
		elite: bool = false, act: int = 1, allow_than_thong_reward: bool = false,
		is_boss: bool = false) -> Dictionary:
	var heal_amt := roll_heal_amount(rng)
	var max_hp_amt := max_hp_reward_for_difficulty(act, elite, is_boss, rng)
	var blessing_pool: Array = []
	for blessing in PRBlessings.all_blessings():
		if bool(blessing.get("idea_only", false)):
			continue
		if bool(blessing.get("elite_boss2_only", false)) and not allow_than_thong_reward:
			continue
		if not owned_blessing_ids.has(blessing["id"]) or bool(blessing.get("repeatable", false)):
			blessing_pool.append(blessing)

	# Bể Chúc Phúc chung: toàn bộ Cổ Ngữ chưa sở hữu + Hồi Máu + Tăng Máu Tối Đa — bốc ngẫu nhiên 3 khối xác suất ngang nhau!
	var chuc_phuc_pool: Array = []
	for b in blessing_pool:
		chuc_phuc_pool.append({"type": "blessing", "blessing": b})
	chuc_phuc_pool.append({"type": "heal", "amount": heal_amt})
	chuc_phuc_pool.append({"type": "max_hp", "amount": max_hp_amt})
	var shuffled_blocks := PRDeck.shuffle_cards(chuc_phuc_pool, rng)
	var picked_blocks: Array = shuffled_blocks.slice(0, mini(3, shuffled_blocks.size()))

	var blessing_options: Array = []
	for blk in picked_blocks:
		if String(blk.get("type", "")) == "blessing":
			blessing_options.append(blk["blessing"])
	return {
		"part1_options": blessing_options,
		"blessing_blocks": picked_blocks,
		"heal_amount": heal_amt,
		"max_hp_amount": max_hp_amt,
		"gold": BASE_GOLD + (55 if is_boss else (35 if elite else 0)) + rng.randi_range(0, 20),
		"card_options": generate_card_options(rng, 3, act, elite or is_boss, allow_than_thong_reward),
		"skip_gold": SKIP_GOLD,
	}


## 3 lá bài mới (chỉ lá 3 vũ khí Kiếm/Quyền/Ám Khí × Nhất–Ngũ thức;
## lá Thần Thông thứ 2 CHỈ xuất hiện ở Tinh anh ngay trước Boss 2, không rơi ngẫu nhiên ở thưởng thường).
static func generate_card_options(rng: RandomNumberGenerator, count: int,
		act: int = 1, elite: bool = false, allow_than_thong_reward: bool = false) -> Array:
	var options: Array = []
	var seen := {}
	var wild_added := false
	while options.size() < count:
		var card: Dictionary
		if allow_than_thong_reward and not wild_added:
			card = PRDeck.make_than_thong()
			wild_added = true
		else:
			# Tạm loại hiệu ứng nguyên tố Băng/Hỏa/Lôi khỏi lá bài thưởng (giữ ý tưởng trong docs/ideas.md).
			card = PRDeck.make_card(
				rng.randi_range(1, 5),
				rng.randi_range(0, PRDeck.WEAPON_COUNT - 1),
				"")
			# Thưởng chọn bài thường xuyên ra lá 1★ hơn (mặc định bài khởi đầu là 0★).
			var r := rng.randf()
			if elite:
				if r < 0.20:
					card["star_tier"] = 2
				elif r < 0.80:
					card["star_tier"] = 1
			elif act >= 2:
				if r < 0.12:
					card["star_tier"] = 2
				elif r < 0.68:
					card["star_tier"] = 1
			else:
				if r < 0.50:
					card["star_tier"] = 1
		var key := String(card["id"]) + "|" + String(card["element"]) + "|" + str(int(card.get("star_tier", 0)))
		if seen.has(key):
			continue
		seen[key] = true
		options.append(card)
	return options
