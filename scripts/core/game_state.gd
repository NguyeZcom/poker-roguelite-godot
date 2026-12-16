class_name PRGameState
extends RefCounted
## Trạng thái một run + một trận — Hệ thống Kiếm / Quyền / Ám Khí (Màn 1).
## NGUỒN: docs/he-thong-kiem-quyen-am-khi.md mục 7–18, docs/TONG-HOP.md.
##
## Luật đã chốt triển khai:
## - Khởi đầu: 16 lá (Nhất–Ngũ thức × Kiếm/Quyền/Ám Khí + 1 Thần thông Công 10),
##   trần bộ bài 25 lá, kho lưu trữ không tính vào trần.
## - Máu khởi đầu chốt tạm: 2001 HP.
## - Tiến trình: Màn 1 rút 5 dùng 5/5 (Giáp ×2); qua Boss 1 rút 6 dùng 5/6 (Giáp ×3);
##   qua Boss 2 rút 6 dùng 6/6 (Giáp ×5, Tam Hợp mốc 4).
## - Đổi bài: +2/lượt, tích lũy tối đa 8 (có thể sửa bởi cổ ngữ/lời nguyền/cổ vật).
## - Tinh Thông Võ Học: ống EXP [100,120,150,190,240,300,370,450,540,650] max cấp 10;
##   quái thường 20, tinh anh 60, sự kiện 30, Boss 80.
## - Item tiêu hao: tối đa 3/trận (Đan Hồi Máu 300, Đan Giáp 200, Đan Đổi Bài +2).

const STARTING_HP := 2001
const MASTERY_EXP_TABLE: Array[int] = [100, 120, 150, 190, 240, 300, 370, 450, 540, 650]
const MAX_MASTERY_LEVEL := 10
const THAN_THONG_MASTERY_LEVELS: Array[int] = [5, 8, 10]
const EXP_BY_SOURCE := {"monster": 20, "elite": 60, "event": 30, "boss": 80}
const DEFAULT_ITEM_SLOTS := 2
const MAX_ITEM_SLOTS := 4
const DEFAULT_REWARD_REROLLS := 3

var rng := RandomNumberGenerator.new()

# --- Run ---
var player_name := "NguyeZ.com"
var act := 1
var hand_limit := 5
var play_limit := 5
var tam_hop_min_combos := 3
var max_hp := STARTING_HP
var hp := STARTING_HP
var gold := 30
var than_vat := 0                   # Thần vật — dùng trong quá trình chơi (bàn chi tiết sau)
var linh_hon := 0                   # Linh hồn — nâng cấp roguelite ngoài trận (bàn chi tiết sau)
var item_slot_count := DEFAULT_ITEM_SLOTS  # Mặc định 2 ô, tối đa 4 ô
var deck_cards: Array = []          # tối đa 25 lá
var storage_cards: Array = []       # kho lưu trữ, không tính vào trần 25
var relic_ids: Array[String] = []
var relic_levels: Dictionary = {}     # relic_id -> cấp độ hiện tại (1..max_level)
var blessing_ids: Array[String] = []
var van_kiep_used := false            # Cổ ngữ Vạn Kiếp Bất Phục (hồi sinh 1/4 Max HP, một lần — phạm vi reset chờ chốt)
var curse_ids: Array[String] = []
var consumables: Array = []         # không stack, mỗi ô chứa 1 item
var map_data: Dictionary = {}
var map_column := 0
var losses := 0

# --- Tinh Thông Võ Học ---
var mastery_level := 0
var mastery_exp := 0
var pending_mastery_points := 0
var reward_rerolls_left := DEFAULT_REWARD_REROLLS

# --- Trận ---
var draw_pile: Array = []
var discard_pile: Array = []
var hand: Array = []
var last_redrawn_indices: Array[int] = []
var turn_number := 1
var redraws_left := 2
var redraw_gain_per_turn := 2
var redraw_cap := 8
var redraw_mode := "selected"       # "selected" | "unselected"
var auto_damage_preview := false    # Mặc định TẮT từ đầu; người chơi bật sẽ lưu vào user://settings.cfg
var allow_view_draw_pile := true    # Option trong ⚙: cho phép xem danh sách bài còn lại trong Chồng rút
var guaranteed_crit_next := false
var shield_layers: Array = []
var shield_multiplier := 2.0        # ×2 Màn 1, ×3 sau Boss 1, ×5 sau Boss 2
var shield_duration_bonus := 0
var shield_at_turn_start := 0
var player_stacks: Dictionary = PRStatusEffects.empty_stacks()
var crit_rate := PRStatusEffects.DEFAULT_CRIT_RATE
var crit_damage_bonus := PRStatusEffects.DEFAULT_CRIT_DAMAGE_BONUS

var enemy: Dictionary = {}
var enemy_hp := 0
var enemy_shield_layers: Array = []
var enemy_stacks: Dictionary = PRStatusEffects.empty_stacks()
var enemy_intent_index := 0
var boss_locked_combo_id := ""        # Boss mỗi turn ngẫu nhiên khóa 1 Hợp Chiêu
var battle_max_turn_damage := 0       # Sát thương cao nhất trong 1 lượt ở trận hiện tại
var battle_max_hit_damage := 0        # Sát thương cao nhất của 1 đòn/chiêu ở trận hiện tại
var battle_max_hit_combo_name := ""
var run_max_turn_damage := 0          # Kỷ lục sát thương 1 lượt cao nhất cả run
var run_max_hit_damage := 0           # Kỷ lục 1 chiêu cao nhất cả run


func _init(seed_value: int = 0) -> void:
	if seed_value != 0:
		rng.seed = seed_value
	else:
		rng.randomize()


func new_run() -> void:
	act = 1
	hand_limit = 5
	play_limit = 5
	tam_hop_min_combos = 3
	max_hp = STARTING_HP
	hp = max_hp
	gold = 30
	than_vat = 0
	item_slot_count = DEFAULT_ITEM_SLOTS
	deck_cards = PRDeck.build_starting_deck()
	storage_cards = []
	relic_ids = ["bac_thay_vo_thuat"]  # Cổ vật mặc định lúc khởi đầu
	relic_levels = {"bac_thay_vo_thuat": 1}
	blessing_ids = []
	van_kiep_used = false
	curse_ids = []
	mastery_level = 0
	mastery_exp = 0
	pending_mastery_points = 0
	reward_rerolls_left = DEFAULT_REWARD_REROLLS
	# Không stack: mỗi ô chứa 1 item riêng lẻ; mặc định 2 ô (tối đa 4 ô khi nâng cấp).
	consumables = [
		{
			"id": "dan_hoi_mau",
			"name": "Đan Hồi Máu",
			"icon": "💊",
			"description": "Dùng không tốn lượt: hồi ngay 300 HP.",
		},
		{
			"id": "dan_giap",
			"name": "Đan Giáp",
			"icon": "🛡",
			"description": "Dùng không tốn lượt: nhận ngay 200 Giáp trong 1 lượt.",
		},
	]
	map_data = PRMapGenerator.generate(rng, act)
	map_column = 0
	redraw_gain_per_turn = 2
	redraw_cap = 8
	shield_multiplier = 2.0
	shield_duration_bonus = 0
	shield_at_turn_start = 0
	guaranteed_crit_next = false
	boss_locked_combo_id = ""
	battle_max_turn_damage = 0
	battle_max_hit_damage = 0
	battle_max_hit_combo_name = ""
	run_max_turn_damage = 0
	run_max_hit_damage = 0


## Chuyển màn sau khi hạ Boss 1 hoặc Boss 2 (giữ kiến trúc sẵn cho 3 màn).
func advance_act() -> void:
	act = mini(act + 1, 3)
	if act == 2:
		hand_limit = 6
		play_limit = 5
		shield_multiplier = maxf(shield_multiplier, 3.0)
	elif act == 3:
		hand_limit = 6
		play_limit = 6
		shield_multiplier = maxf(shield_multiplier, 5.0)
		tam_hop_min_combos = 4
	map_data = PRMapGenerator.generate(rng, act)
	map_column = 0


func count_than_thong() -> int:
	var c := 0
	for card in deck_cards:
		if int(card.get("rank", -1)) == 0:
			c += 1
	for card in storage_cards:
		if int(card.get("rank", -1)) == 0:
			c += 1
	return c


func add_card_to_deck(card: Dictionary) -> bool:
	if int(card.get("rank", -1)) == 0 and count_than_thong() >= PRDeck.MAX_THAN_THONG:
		return false
	if deck_cards.size() < PRDeck.MAX_DECK_SIZE:
		deck_cards.append(card)
		return true
	storage_cards.append(card)
	return false


func effective_redraw_gain_per_turn() -> int:
	return redraw_gain_per_turn + PRRelics.extra_redraws_per_turn(relic_ids, relic_levels)


func get_relic_level(relic_id: String) -> int:
	return clampi(int(relic_levels.get(relic_id, 1)), 1, PRRelics.relic_max_level(relic_id))


## Nhận mới hoặc nâng cấp Cổ vật đã sở hữu (+1 cấp nếu chưa đạt max_level).
func add_or_upgrade_relic(relic_id: String) -> Dictionary:
	var max_lv := PRRelics.relic_max_level(relic_id)
	if relic_ids.has(relic_id):
		var cur_lv := int(relic_levels.get(relic_id, 1))
		if cur_lv < max_lv:
			relic_levels[relic_id] = cur_lv + 1
			return {"relic_id": relic_id, "upgraded": true, "level": cur_lv + 1, "max_level": max_lv}
		return {"relic_id": relic_id, "upgraded": false, "level": cur_lv, "max_level": max_lv, "already_max": true}
	relic_ids.append(relic_id)
	relic_levels[relic_id] = 1
	return {"relic_id": relic_id, "upgraded": false, "level": 1, "max_level": max_lv}


func count_cards_by_rank_and_suit(card: Dictionary) -> Dictionary:
	var target_rank := int(card.get("rank", 0))
	var target_suit := int(card.get("suit", -1))
	var same_rank := 0
	var same_suit := 0
	for c in deck_cards:
		if int(c.get("rank", -1)) == target_rank:
			same_rank += 1
		if target_rank == 0:
			if int(c.get("rank", -1)) == 0:
				same_suit += 1
		elif int(c.get("rank", -1)) != 0 and int(c.get("suit", -1)) == target_suit:
			same_suit += 1
	return {"same_rank": same_rank, "same_suit": same_suit}


func start_battle(enemy_id: String) -> void:
	enemy = PREnemies.get_enemy(enemy_id)
	# Thang HP theo cột bản đồ: Quái thường 501 -> 751 -> 1201 -> 2001 -> 2501; Tinh anh 3001; Boss 7501.
	# Dao động HP ngẫu nhiên theo độ khó: ±50 (đầu màn), ±100 (giữa/cuối màn), ±200 (Tinh anh / Boss).
	var tier := String(enemy.get("tier", "monster"))
	var act_mult := 1.0 + float(maxi(0, act - 1)) * 0.65
	var base_hp := int(enemy["max_hp"])
	var jitter := 200
	if tier == "monster":
		var col_idx := clampi(map_column, 0, PREnemies.ACT1_MONSTER_HP_BY_COLUMN.size() - 1)
		base_hp = PREnemies.ACT1_MONSTER_HP_BY_COLUMN[col_idx]
		jitter = 50 if col_idx <= 1 else 100
	var scaled_hp := int(round(float(base_hp) * act_mult))
	enemy["max_hp"] = maxi(100, scaled_hp + rng.randi_range(-jitter, jitter))
	var col_dmg_mult := (1.0 + float(maxi(0, map_column)) * 0.06) if tier == "monster" else 1.0
	var scaled_intent: Array = []
	for step in enemy.get("intent", []):
		var sc: Dictionary = (step as Dictionary).duplicate(true)
		var kind := String(sc.get("kind", ""))
		if kind == "attack" or kind == "shield" or kind == "heal":
			sc["amount"] = int(round(float(sc["amount"]) * act_mult * col_dmg_mult))
		scaled_intent.append(sc)
	enemy["intent"] = scaled_intent
	enemy_hp = int(enemy["max_hp"])
	enemy_shield_layers = []
	enemy_stacks = PRStatusEffects.empty_stacks()
	enemy_intent_index = 0
	draw_pile = PRDeck.shuffle_cards(deck_cards, rng)
	discard_pile = []
	hand = []
	turn_number = 1
	redraws_left = mini(redraw_cap, effective_redraw_gain_per_turn())
	guaranteed_crit_next = false
	shield_layers = []
	player_stacks = PRStatusEffects.empty_stacks()
	boss_locked_combo_id = ""
	battle_max_turn_damage = 0
	battle_max_hit_damage = 0
	battle_max_hit_combo_name = ""
	if tier == "boss":
		_roll_boss_locked_combo()
	_draw_to_hand_limit()


func _draw_to_hand_limit() -> void:
	while hand.size() < hand_limit:
		if draw_pile.is_empty():
			if discard_pile.is_empty():
				break
			draw_pile = PRDeck.shuffle_cards(discard_pile, rng)
			discard_pile = []
		hand.append(draw_pile.pop_back())


## Đổi bài mù đúng luật: selected_indices là các lá đang chọn trên tay.
func redraw(selected_indices: Array) -> bool:
	last_redrawn_indices = []
	if redraws_left <= 0:
		return false
	var to_replace: Array[int] = []
	for i in range(hand.size()):
		var is_selected := selected_indices.has(i)
		if (redraw_mode == "selected" and is_selected) \
				or (redraw_mode == "unselected" and not is_selected):
			to_replace.append(i)
	if to_replace.is_empty():
		return false
	redraws_left -= 1
	last_redrawn_indices = to_replace.duplicate()
	for i in to_replace:
		discard_pile.append(hand[i])
		hand[i] = null
	for i in to_replace:
		if draw_pile.is_empty():
			if discard_pile.is_empty():
				break
			draw_pile = PRDeck.shuffle_cards(discard_pile, rng)
			discard_pile = []
		hand[i] = draw_pile.pop_back()
	return true


## Thêm 1 item vào ô trống (không stack, giới hạn bởi item_slot_count <= 4).
func add_consumable(item: Dictionary) -> bool:
	if consumables.size() >= clampi(item_slot_count, 1, MAX_ITEM_SLOTS):
		return false
	consumables.append(item.duplicate(true))
	return true


## Dùng item tiêu hao theo vị trí ô hoặc theo id (không tốn lượt đánh, dùng xong mất ô đó).
func use_consumable(item_id: String, slot_index: int = -1) -> bool:
	var idx := -1
	if slot_index >= 0 and slot_index < consumables.size() and String(consumables[slot_index]["id"]) == item_id:
		idx = slot_index
	else:
		for i in range(consumables.size()):
			if String(consumables[i]["id"]) == item_id:
				idx = i
				break
	if idx == -1:
		return false
	consumables.remove_at(idx)
	match item_id:
		"dan_hoi_mau":
			hp = mini(max_hp, hp + 300)
		"dan_giap":
			shield_layers = PRStatusEffects.gain_shield(
				shield_layers, 200, 1 + shield_duration_bonus)
		"dan_doi_bai":
			redraws_left = mini(redraw_cap, redraws_left + 2)
		"dan_bao_kich":
			guaranteed_crit_next = true
	return true


## Cộng kinh nghiệm Tinh Thông Võ Học (mục 15).
func gain_mastery_exp(amount: int) -> int:
	if amount <= 0 or mastery_level >= MAX_MASTERY_LEVEL:
		return 0
	mastery_exp += amount
	var levels_gained := 0
	while mastery_level < MAX_MASTERY_LEVEL:
		var need := MASTERY_EXP_TABLE[mastery_level]
		if mastery_exp < need:
			break
		mastery_exp -= need
		mastery_level += 1
		pending_mastery_points += 1
		levels_gained += 1
	return levels_gained


func current_exp_requirement() -> int:
	if mastery_level >= MAX_MASTERY_LEVEL:
		return MASTERY_EXP_TABLE[MAX_MASTERY_LEVEL - 1]
	return MASTERY_EXP_TABLE[mastery_level]


## Sinh 3 lựa chọn ngẫu nhiên từ kho Tinh Thông Võ Học (mục 10) cho 1 lá bài.
func generate_mastery_choices(card: Dictionary) -> Array:
	var pool: Array = [
		{"id": "power_20", "name": "Tăng Công +20", "description": "Cộng vĩnh viễn +20 Công cho lá này."},
		{"id": "nhat_thuc_van_tinh", "name": "Nhất Thức Vạn Tinh", "description": "Nhân ×3 Công cơ bản của lá này."},
		{"id": "bao_ho", "name": "Phù Phép Bảo Hộ", "description": "Khi lá nằm trong ≥2 Hợp Chiêu, tạo Giáp = 10% sát thương lá."},
		{"id": "hap_tinh", "name": "Hấp Tinh Đại Pháp", "description": "Khi lá nằm trong ≥3 Hợp Chiêu, hồi máu = 10% sát thương lá."},
	]
	if int(card.get("rank", 0)) > 0:
		var cur_suit := int(card.get("suit", 0))
		var other_suit := (cur_suit + 1) % PRDeck.WEAPON_COUNT
		pool.append({
			"id": "chuyen_doi_%d" % other_suit,
			"extra_suit": other_suit,
			"name": "Thuật Thức Chuyển Đổi (%s)" % PRDeck.SUIT_NAMES[other_suit],
			"description": "Lá này đồng thời được tính là vũ khí %s." % PRDeck.SUIT_NAMES[other_suit],
		})
	var shuffled := PRDeck.shuffle_cards(pool, rng)
	return shuffled.slice(0, mini(3, shuffled.size()))


## Kiểm tra điều kiện Thăng tiến Võ học cho 1 lá bài theo cấp độ Võ học hiện tại:
## - Lá Thần Thông (mặc định 2★, tối đa 3 lần nâng -> 5★): CHỈ nâng được tại các mốc cấp 5 / 8 / 10.
## - Lá bài thường (0★..4★): chỉ áp dụng được lên lá có bậc sao <= mastery_level (vd cấp 1 -> lá 0★ và 1★).
func can_mastery_card(card: Dictionary) -> Dictionary:
	var rank_val := int(card.get("rank", 1))
	var tier := int(card.get("star_tier", 2 if rank_val == 0 else 0))
	if tier >= 5:
		return {"ok": false, "reason": "Đã đạt tối đa (5★)"}
	if rank_val == 0:
		var upgrades_done := maxi(0, tier - 2)
		if upgrades_done >= THAN_THONG_MASTERY_LEVELS.size():
			return {"ok": false, "reason": "Đã nâng tối đa 3 lần"}
		var req_lv := THAN_THONG_MASTERY_LEVELS[upgrades_done]
		if mastery_level < req_lv:
			return {"ok": false, "reason": "Cần Võ học Cấp %d" % req_lv}
		return {"ok": true, "reason": ""}
	if tier > mastery_level:
		return {"ok": false, "reason": "Cần Võ học Cấp %d" % tier}
	return {"ok": true, "reason": ""}


func apply_mastery_choice(deck_index: int, choice: Dictionary) -> bool:
	if pending_mastery_points <= 0 or deck_index < 0 or deck_index >= deck_cards.size():
		return false
	var card: Dictionary = deck_cards[deck_index]
	var check := can_mastery_card(card)
	if not bool(check["ok"]):
		return false
	var cid := String(choice.get("id", ""))
	if cid == "power_20":
		card["bonus_points"] = int(card.get("bonus_points", 0)) + 20
	elif cid == "nhat_thuc_van_tinh":
		card["base_mult_factor"] = maxi(1, int(card.get("base_mult_factor", 1))) * 3
	elif cid == "bao_ho" or cid == "hap_tinh":
		var tags: Array = card.get("mastery_tags", [])
		if not tags.has(cid):
			tags.append(cid)
			card["mastery_tags"] = tags
	elif cid.begins_with("chuyen_doi_"):
		var extra_suit := int(choice.get("extra_suit", -1))
		if extra_suit >= 0:
			var extras: Array = card.get("extra_suits", [])
			if not extras.has(extra_suit):
				extras.append(extra_suit)
				card["extra_suits"] = extras
	var default_tier := 2 if int(card.get("rank", 1)) == 0 else 0
	card["star_tier"] = mini(5, int(card.get("star_tier", default_tier)) + 1)
	pending_mastery_points -= 1
	return true


## Tính điểm Công nền & Hệ số hiện tại của 1 Hợp Chiêu (đã cộng/trừ Cổ vật, Cổ ngữ & Lời nguyền).
func effective_combo_stats(combo_id: String) -> Dictionary:
	var data: Dictionary = PRComboData.get_combo(combo_id)
	var base_pts := int(data.get("base_points", 0))
	var base_mult := float(data.get("base_mult", 1.0))
	var grp := String(data.get("group", ""))
	var opts := PRRelics.damage_options(relic_ids, [], relic_levels)
	var pts_delta := int((opts.get("point_bonus_by_combo", {}) as Dictionary).get(combo_id, 0)) \
		+ int((opts.get("point_bonus_by_group", {}) as Dictionary).get(grp, 0))
	var mult_delta := float((opts.get("mult_bonus_by_combo", {}) as Dictionary).get(combo_id, 0.0)) \
		+ float((opts.get("mult_bonus_by_group", {}) as Dictionary).get(grp, 0.0))
	for bid in blessing_ids:
		var bl := PRBlessings.get_blessing(String(bid))
		if String(bl.get("kind", "")) == "group_mult" and String(bl.get("group", "")) == grp:
			mult_delta += float(bl.get("amount", 0.0))
	for cid in curse_ids:
		var cu := PRBlessings.get_curse(String(cid))
		match String(cu.get("kind", "")):
			"combo_points_down":
				pts_delta -= int(cu.get("amount", 0))
			"combo_mult_down":
				mult_delta -= float(cu.get("amount", 0.0))
	return {
		"base_points": base_pts,
		"point_delta": pts_delta,
		"effective_points": maxi(0, base_pts + pts_delta),
		"base_mult": base_mult,
		"mult_delta": mult_delta,
		"effective_mult": maxf(0.1, base_mult + mult_delta),
	}


func _build_damage_options(cards: Array) -> Dictionary:
	var options := PRRelics.damage_options(relic_ids, cards, relic_levels)
	var m_grp: Dictionary = options.get("mult_bonus_by_group", {})
	var p_cmb: Dictionary = options.get("point_bonus_by_combo", {})
	var m_cmb: Dictionary = options.get("mult_bonus_by_combo", {})
	for bid in blessing_ids:
		var bl := PRBlessings.get_blessing(String(bid))
		if String(bl.get("kind", "")) == "group_mult":
			var g := String(bl.get("group", ""))
			m_grp[g] = float(m_grp.get(g, 0.0)) + float(bl.get("amount", 0.0))
	for cid in curse_ids:
		var cu := PRBlessings.get_curse(String(cid))
		match String(cu.get("kind", "")):
			"combo_points_down":
				for k in PRComboData.COMBOS.keys():
					p_cmb[k] = int(p_cmb.get(k, 0)) - int(cu.get("amount", 0))
			"combo_mult_down":
				for k in PRComboData.COMBOS.keys():
					m_cmb[k] = float(m_cmb.get(k, 0.0)) - float(cu.get("amount", 0.0))
	options["mult_bonus_by_group"] = m_grp
	options["point_bonus_by_combo"] = p_cmb
	options["mult_bonus_by_combo"] = m_cmb
	options["tam_hop_level"] = PRRelics.tam_hop_level(relic_ids)
	options["tam_hop_min_combos"] = tam_hop_min_combos
	options["ice_stacks"] = int(player_stacks.get("bang", 0))
	options["enemy_shield"] = PRStatusEffects.shield_total(enemy_shield_layers)
	options["pierce_shield"] = PRStatusEffects.pierces_shield(player_stacks)
	options["crit_damage_bonus"] = PRStatusEffects.crit_damage_bonus(
		crit_damage_bonus, player_stacks)
	return options


## Tính trước sát thương cho các lá đã chọn (preview ở giữa màn hình).
func preview(selected_indices: Array) -> Dictionary:
	var clamped: Array = selected_indices.slice(0, mini(play_limit, selected_indices.size()))
	var cards: Array = []
	for i in clamped:
		cards.append(hand[int(i)])
	var locked := _locked_combo_ids()
	var eval_detail := PRHandEvaluator.evaluate_detailed(cards, {
		"locked_ids": locked,
		"la_don_cao": blessing_ids.has("la_don_cao"),
	})
	var combos: Array = eval_detail["combos"]
	var options := _build_damage_options(cards)
	var result := PRDamageCalculator.calculate(combos, cards, options)
	result["combos"] = combos
	result["cards"] = cards
	result["wild_identities"] = eval_detail["wild_identities"]
	# Giáp nhận từ lá không đánh: tổng (Công lá giữ lại + Công cổ vật như Nhất Kích Tất Sát / Đòn Kết Liễu) × hệ số.
	var unplayed_power := 0
	for i in range(hand.size()):
		if not clamped.has(i):
			unplayed_power += PRDeck.card_power(hand[i]) + PRRelics.card_power_bonus(relic_ids, hand[i], relic_levels)
	result["shield_gain"] = int(round(float(unplayed_power) * shield_multiplier))
	return result


## Tìm tập con lá bài tối ưu trên tay cho nút "Tự Chọn":
## Ưu tiên 1: tổng sát thương cao nhất (total_before_shield).
## Ưu tiên 2: Giáp giữ lại cao nhất (shield_gain — bỏ lại lá thừa không góp dmg thành Giáp).
## Ưu tiên 3: ít lá đánh hơn (giữ nhiều bài lại cho lượt sau).
func find_optimal_selection() -> Array[int]:
	var n := hand.size()
	if n == 0 or play_limit <= 0:
		return []
	var max_pick := mini(play_limit, n)
	var best_subset: Array[int] = []
	var best_dmg := -1
	var best_shield := -1
	var best_count := n + 1

	var total_masks := 1 << n
	for mask in range(1, total_masks):
		var subset: Array[int] = []
		for bit in range(n):
			if (mask & (1 << bit)) != 0:
				subset.append(bit)
		if subset.size() > max_pick:
			continue
		var p := preview(subset)
		var dmg := int(p.get("total_before_shield", 0))
		var sh := int(p.get("shield_gain", 0))
		var cnt := subset.size()
		var better := false
		if dmg > best_dmg:
			better = true
		elif dmg == best_dmg:
			if sh > best_shield:
				better = true
			elif sh == best_shield and cnt < best_count:
				better = true
		if better:
			best_dmg = dmg
			best_shield = sh
			best_count = cnt
			best_subset = subset
	return best_subset


## Ra Chiêu: đánh các lá đã chọn, lá không đánh thành Giáp 1 lượt,
## kích hoạt hồi máu/giáp theo lá (Chúc phúc hồi máu 10–20%, Bảo hộ, Hấp Tinh),
## rồi quái hành động theo intent (nếu chưa chết).
func play_cards(selected_indices: Array) -> Dictionary:
	var result := resolve_player_action(selected_indices)
	if not bool(result["enemy_defeated"]):
		result["enemy_action"] = resolve_enemy_turn()
	return result


## Pha 1 của lượt giao tranh: xử lý hành động người chơi (Ra Chiêu hoặc Thủ),
## chưa để quái phản công và chưa rút bài lượt mới để UI thể hiện rõ nhịp đánh qua lại.
func resolve_player_action(selected_indices: Array) -> Dictionary:
	var result := preview(selected_indices)
	# Chí mạng tung xúc xắc RIÊNG LẺ cho từng đòn đánh (từng Hợp Chiêu), không gộp chung cả lượt.
	var c_rate := PRStatusEffects.crit_rate(crit_rate, player_stacks)
	var crit_flags: Array[bool] = []
	var any_crit := false
	for _ci in range((result["combos"] as Array).size()):
		var hit_crit := guaranteed_crit_next or rng.randf() < c_rate
		crit_flags.append(hit_crit)
		if hit_crit:
			any_crit = true
	guaranteed_crit_next = false
	if any_crit:
		var cards: Array = result["cards"]
		var options := _build_damage_options(cards)
		options["crit_flags"] = crit_flags
		var crit_result := PRDamageCalculator.calculate(result["combos"], cards, options)
		crit_result["combos"] = result["combos"]
		crit_result["cards"] = cards
		crit_result["shield_gain"] = result["shield_gain"]
		crit_result["wild_identities"] = result["wild_identities"]
		result = crit_result

	# Tính đóng góp sát thương & số Hợp Chiêu từng lá để kích hồi máu / Bảo hộ / Hấp Tinh.
	var card_combo_counts := {}
	var card_damage_share := {}
	for line in result["lines"]:
		var idxs: Array = line["card_indices"]
		if idxs.is_empty():
			continue
		var share := float(line["damage"]) / float(idxs.size())
		for idx in idxs:
			card_combo_counts[idx] = int(card_combo_counts.get(idx, 0)) + 1
			card_damage_share[idx] = float(card_damage_share.get(idx, 0.0)) + share
	var heal_from_cards := 0
	var extra_shield_from_cards := 0
	var played_cards: Array = result["cards"]
	for i in range(played_cards.size()):
		var c: Dictionary = played_cards[i]
		var dmg_i := float(card_damage_share.get(i, 0.0))
		var cnt_i := int(card_combo_counts.get(i, 0))
		var heal_pct := float(c.get("heal_blessing_pct", 0.0))
		if heal_pct > 0.0 and dmg_i > 0.0:
			heal_from_cards += int(round(dmg_i * heal_pct))
		var tags: Array = c.get("mastery_tags", [])
		if tags.has("bao_ho") and cnt_i >= 2 and dmg_i > 0.0:
			extra_shield_from_cards += int(round(dmg_i * 0.10))
		if tags.has("hap_tinh") and cnt_i >= 3 and dmg_i > 0.0:
			heal_from_cards += int(round(dmg_i * 0.10))
	if heal_from_cards > 0:
		hp = mini(max_hp, hp + heal_from_cards)
	result["heal_from_cards"] = heal_from_cards
	result["shield_gain"] = int(result["shield_gain"]) + extra_shield_from_cards

	var turn_dmg := int(result["total_before_shield"])
	if turn_dmg > battle_max_turn_damage:
		battle_max_turn_damage = turn_dmg
	if turn_dmg > run_max_turn_damage:
		run_max_turn_damage = turn_dmg
	for line in result.get("lines", []):
		var l_dmg := int(line.get("final_damage", int(round(float(line.get("damage", 0.0))))))
		if l_dmg > battle_max_hit_damage:
			battle_max_hit_damage = l_dmg
			battle_max_hit_combo_name = String(line.get("name", ""))
		if l_dmg > run_max_hit_damage:
			run_max_hit_damage = l_dmg

	# Giáp quái chặn trước (trừ khi xuyên giáp).
	var absorb := PRStatusEffects.absorb_damage(enemy_shield_layers,
		int(result["total_before_shield"]), bool(PRStatusEffects.pierces_shield(player_stacks)))
	enemy_shield_layers = absorb["layers"]
	enemy_hp = maxi(0, enemy_hp - int(absorb["remaining_damage"]))

	# Tạm loại hiệu ứng nguyên tố Băng/Hỏa/Lôi khỏi gameplay (giữ ý tưởng trong docs/ideas.md).
	# Giáp từ lá không đánh + Bảo hộ (1 lượt + bonus giữ giáp nếu có).
	shield_layers = PRStatusEffects.gain_shield(shield_layers,
		int(result["shield_gain"]), 1 + shield_duration_bonus)

	# Chỉ đưa các lá ĐÃ ĐÁNH vào chồng bỏ; các lá KHÔNG ĐÁNH giữ nguyên trên tay qua lượt sau (vd: để dành Thần Thông).
	var played_idx_set := {}
	var clamped_indices: Array = selected_indices.slice(0, mini(play_limit, selected_indices.size()))
	for raw_idx in clamped_indices:
		var idx := int(raw_idx)
		if idx >= 0 and idx < hand.size():
			played_idx_set[idx] = true
	var kept_hand: Array = []
	for i in range(hand.size()):
		if played_idx_set.has(i):
			discard_pile.append(hand[i])
		else:
			kept_hand.append(hand[i])
	hand = kept_hand

	result["enemy_hp_after"] = enemy_hp
	result["enemy_defeated"] = enemy_hp <= 0
	result["enemy_action"] = {}
	result["exp_gained"] = 0
	result["mastery_levels_gained"] = 0
	if enemy_hp <= 0:
		var exp_gain := int(enemy.get("exp", EXP_BY_SOURCE.get(String(enemy.get("tier", "monster")), 20)))
		result["exp_gained"] = exp_gain
		result["mastery_levels_gained"] = gain_mastery_exp(exp_gain)
	return result


## Pha 2 của lượt giao tranh: quái phản công rồi chuyển sang lượt tiếp theo & rút tay bài mới.
func resolve_enemy_turn() -> Dictionary:
	var action := _enemy_act()
	if enemy_hp <= 0:
		action["enemy_defeated"] = true
		var exp_gain := int(enemy.get("exp", EXP_BY_SOURCE.get(String(enemy.get("tier", "monster")), 20)))
		action["exp_gained"] = exp_gain
		action["mastery_levels_gained"] = gain_mastery_exp(exp_gain)
		return action
	_start_next_turn()
	if enemy_hp <= 0:
		action["enemy_defeated"] = true
		var exp_gain := int(enemy.get("exp", EXP_BY_SOURCE.get(String(enemy.get("tier", "monster")), 20)))
		action["exp_gained"] = exp_gain
		action["mastery_levels_gained"] = gain_mastery_exp(exp_gain)
	else:
		action["enemy_defeated"] = false
	return action


func _enemy_act() -> Dictionary:
	var intent: Array = enemy.get("intent", [])
	if intent.is_empty():
		return {}
	var step: Dictionary = intent[enemy_intent_index % intent.size()]
	enemy_intent_index += 1
	var action := {"step": step, "damage_to_player": 0}
	match String(step.get("kind", "")):
		"attack":
			var amount := int(step["amount"])
			var ice := clampi(int(enemy_stacks.get("bang", 0)), 0, PRStatusEffects.MAX_STACKS)
			amount = int(round(float(amount) * (1.0 - 0.10 * float(ice))))
			var enemy_crit := rng.randf() < PRStatusEffects.crit_rate(
				PRStatusEffects.DEFAULT_CRIT_RATE, enemy_stacks)
			if enemy_crit:
				amount = int(round(float(amount) * (1.0 + PRStatusEffects.crit_damage_bonus(
					PRStatusEffects.DEFAULT_CRIT_DAMAGE_BONUS, enemy_stacks))))
			action["is_crit"] = enemy_crit
			var absorb := PRStatusEffects.absorb_damage(shield_layers, amount,
				PRStatusEffects.pierces_shield(enemy_stacks))
			shield_layers = absorb["layers"]
			hp = maxi(0, hp - int(absorb["remaining_damage"]))
			action["damage_to_player"] = int(absorb["remaining_damage"])
			action["shield_absorbed"] = int(absorb["absorbed"])
			# Cổ ngữ Vạn Kiếp Bất Phục: chết sẽ sống lại 1 lần với 1/4 máu tối đa.
			if hp <= 0 and blessing_ids.has("van_kiep_bat_phuc") and not van_kiep_used:
				van_kiep_used = true
				hp = maxi(1, int(round(float(max_hp) * 0.25)))
				action["revived_van_kiep"] = true
				action["revived_hp"] = hp
		"shield":
			enemy_shield_layers = PRStatusEffects.gain_shield(
				enemy_shield_layers, int(step["amount"]), 1)
		"heal":
			enemy_hp = mini(int(enemy["max_hp"]), enemy_hp + int(step["amount"]))
		"element":
			player_stacks = PRStatusEffects.add_stacks(player_stacks,
				String(step["element"]), int(step["amount"]))
	return action


func _start_next_turn() -> void:
	turn_number += 1
	redraws_left = mini(redraw_cap, redraws_left + effective_redraw_gain_per_turn())
	var expired := PRStatusEffects.expire_shield(shield_layers)
	shield_layers = expired["layers"]
	var enemy_expired := PRStatusEffects.expire_shield(enemy_shield_layers)
	enemy_shield_layers = enemy_expired["layers"]
	if shield_at_turn_start > 0:
		shield_layers = PRStatusEffects.gain_shield(
			shield_layers, shield_at_turn_start, 1 + shield_duration_bonus)
	# Tạm loại hiệu ứng nguyên tố Băng/Hỏa/Lôi khỏi tick đầu lượt (giữ kiến trúc PRStatusEffects trong docs/ideas.md).
	player_stacks = PRStatusEffects.empty_stacks()
	enemy_stacks = PRStatusEffects.empty_stacks()
	if String(enemy.get("tier", "")) == "boss":
		_roll_boss_locked_combo()
	else:
		boss_locked_combo_id = ""
	_draw_to_hand_limit()


## Boss mỗi lượt ngẫu nhiên khóa 1 Hợp Chiêu đang mở (trừ Đơn Kích), ưu tiên đổi sang chiêu khác lượt trước.
func _roll_boss_locked_combo() -> void:
	var pool: Array[String] = []
	for cid in PRComboData.DISPLAY_ORDER:
		if cid == "don_kich":
			continue
		var data: Dictionary = PRComboData.get_combo(cid)
		if bool(data.get("requires_six", false)) and play_limit < 6:
			continue
		pool.append(cid)
	if pool.is_empty():
		boss_locked_combo_id = ""
		return
	var filtered: Array[String] = []
	for cid in pool:
		if cid != boss_locked_combo_id:
			filtered.append(cid)
	var pick_from: Array[String] = filtered if not filtered.is_empty() else pool
	boss_locked_combo_id = pick_from[rng.randi_range(0, pick_from.size() - 1)]


func _locked_combo_ids() -> Array:
	var locked: Array = []
	for curse_id in curse_ids:
		if curse_id.begins_with("lock_combo:"):
			locked.append(curse_id.trim_prefix("lock_combo:"))
	if boss_locked_combo_id != "" and not locked.has(boss_locked_combo_id):
		locked.append(boss_locked_combo_id)
	return locked


## Áp dụng cổ ngữ nhận được (phần thưởng / tượng võ học).
## Trả về Dictionary thông tin lá bài vừa được thăng cấp/khắc (hoặc {} nếu cổ ngữ không tác động lên lá cụ thể).
func apply_blessing(blessing_id: String) -> Dictionary:
	var blessing := PRBlessings.get_blessing(blessing_id)
	var repeatable := bool(blessing.get("repeatable", false)) or blessing_id == "hoi_mau_la_10"
	if blessing_ids.has(blessing_id) and not repeatable:
		return {}
	if not blessing_ids.has(blessing_id):
		blessing_ids.append(blessing_id)
	var affected_card: Dictionary = {}
	var effect_summary := ""
	match String(blessing.get("kind", "")):
		"card_bonus_power":
			if not deck_cards.is_empty():
				var amt := int(blessing.get("amount", 10))
				var idx := rng.randi_range(0, deck_cards.size() - 1)
				deck_cards[idx]["bonus_points"] = int(deck_cards[idx].get("bonus_points", 0)) + amt
				affected_card = deck_cards[idx]
				effect_summary = "Khắc Cổ Ngữ: +%d Công vĩnh viễn cho lá bài" % amt
		"card_heal_blessing":
			# Khắc chúc phúc hồi máu 10% (hoặc nâng lên 15% -> 20%) lên 1 lá bài.
			for card in deck_cards:
				var cur := float(card.get("heal_blessing_pct", 0.0))
				if cur <= 0.0:
					card["heal_blessing_pct"] = 0.10
					affected_card = card
					effect_summary = "Khắc Hồi Nguyên: hồi máu 10% sát thương của lá"
					break
				elif cur < 0.15:
					card["heal_blessing_pct"] = 0.15
					affected_card = card
					effect_summary = "Nâng Hồi Nguyên: hồi máu 15% sát thương của lá"
					break
				elif cur < 0.20:
					card["heal_blessing_pct"] = 0.20
					affected_card = card
					effect_summary = "Nâng Hồi Nguyên tối đa: hồi máu 20% sát thương của lá"
					break
		"add_card":
			var new_card := PRDeck.make_than_thong()
			add_card_to_deck(new_card)
			affected_card = new_card
			effect_summary = "Thêm vào bộ bài: Thần Thông (Vạn năng)"
		"element_card":
			if not deck_cards.is_empty():
				var i := rng.randi_range(0, deck_cards.size() - 1)
				var elem := String(PRStatusEffects.ELEMENTS[rng.randi_range(0, 2)])
				deck_cards[i]["element"] = elem
				affected_card = deck_cards[i]
				effect_summary = "Khắc nguyên tố %s lên lá bài" % String(PRStatusEffects.ELEMENT_NAMES.get(elem, elem))
		"shield_multiplier":
			shield_multiplier += float(blessing["amount"])
		"shield_duration":
			shield_duration_bonus += int(blessing["amount"])
		"shield_at_turn_start":
			shield_at_turn_start += int(blessing["amount"])
	if not affected_card.is_empty():
		return {
			"blessing_name": String(blessing.get("name", blessing_id)),
			"card": affected_card,
			"summary": effect_summary,
		}
	return {}
