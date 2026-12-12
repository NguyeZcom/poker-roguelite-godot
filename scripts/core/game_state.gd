class_name PRGameState
extends RefCounted
## Trạng thái một run + một trận. UI chỉ hiển thị và gọi vào đây;
## logic tính điểm nằm ở PRHandEvaluator / PRDamageCalculator.
##
## Luật đã chốt được cài ở đây:
## - Đầu trận 3 lượt Đổi bài, sau mỗi lượt +2 lượt Đổi bài.
## - Đổi bài: đổi lá đã chọn HOẶC lá không chọn (tuỳ chọn bánh răng).
## - Giáp chỉ 1 turn, đầu lượt sau hết hạn; mở rộng bằng hệ số /
##   giữ thêm lượt / giáp sẵn đầu lượt (mặc định x1 / +0 / 0).
## - Chí mạng mặc định 10% / +50% cả hai bên.
## - Nguyên tố Băng/Hỏa/Lôi: max 5 stack, -1 mỗi turn,
##   Hỏa rút máu đầu lượt theo HP tối đa.

var rng := RandomNumberGenerator.new()

# --- Run ---
var player_name := "NguyeZ.com"
var max_hp := 120
var hp := 120
var gold := 30
var deck_cards: Array = []       # toàn bộ bộ bài của run
var relic_ids: Array[String] = []
var blessing_ids: Array[String] = []
var curse_ids: Array[String] = []
var consumables: Array = []      # kho đồ tiêu dùng, 4 slot ở UI
var map_data: Dictionary = {}
var map_column := 0
var losses := 0

# --- Trận ---
var draw_pile: Array = []
var discard_pile: Array = []
var hand: Array = []
var turn_number := 1
var redraws_left := 3
var redraw_mode := "selected"    # "selected" | "unselected"
var auto_damage_preview := true
var shield_layers: Array = []
var shield_multiplier := 1.0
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


func _init(seed_value: int = 0) -> void:
	if seed_value != 0:
		rng.seed = seed_value
	else:
		rng.randomize()


func new_run() -> void:
	max_hp = 120
	hp = max_hp
	gold = 30
	deck_cards = PRDeck.build_starting_deck()
	relic_ids = []
	blessing_ids = []
	curse_ids = []
	consumables = [
		{
			"id": "cake_heal",
			"name": "Bánh hồi máu",
			"icon": "🍰",
			"description": "Hồi ngay 40 HP cho Mèo kiếm sĩ.",
			"count": 1,
		},
		{
			"id": "shield_candy",
			"name": "Kẹo Khiên",
			"icon": "🍬",
			"description": "Nhận ngay 28 Giáp (tồn tại 1 lượt).",
			"count": 1,
		},
	]
	map_data = PRMapGenerator.generate(rng)
	map_column = 0
	shield_multiplier = 1.0
	shield_duration_bonus = 0
	shield_at_turn_start = 0


func start_battle(enemy_id: String) -> void:
	enemy = PREnemies.get_enemy(enemy_id)
	enemy_hp = int(enemy["max_hp"])
	enemy_shield_layers = []
	enemy_stacks = PRStatusEffects.empty_stacks()
	enemy_intent_index = 0
	draw_pile = PRDeck.shuffle_cards(deck_cards, rng)
	discard_pile = []
	hand = []
	turn_number = 1
	redraws_left = 3
	shield_layers = []
	player_stacks = PRStatusEffects.empty_stacks()
	_draw_to_five()


func _draw_to_five() -> void:
	while hand.size() < 5:
		if draw_pile.is_empty():
			if discard_pile.is_empty():
				break
			draw_pile = PRDeck.shuffle_cards(discard_pile, rng)
			discard_pile = []
		hand.append(draw_pile.pop_back())


## Đổi bài: selected_indices là các lá đang chọn trên tay.
## Chế độ "selected" đổi đúng các lá đó; "unselected" đổi phần còn lại.
## Chỉ lá được đổi mới thay đổi vị trí; lá không đổi giữ nguyên.
func redraw(selected_indices: Array) -> bool:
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
	for i in to_replace:
		discard_pile.append(hand[i])
		hand[i] = null
	for i in to_replace:
		if draw_pile.is_empty():
			draw_pile = PRDeck.shuffle_cards(discard_pile, rng)
			discard_pile = []
		hand[i] = draw_pile.pop_back()
	return true


## Tính trước sát thương cho các lá đã chọn (preview ở giữa màn hình).
func preview(selected_indices: Array) -> Dictionary:
	var cards: Array = []
	for i in selected_indices:
		cards.append(hand[int(i)])
	var locked := _locked_combo_ids()
	var combos := PRHandEvaluator.evaluate(cards, {
		"locked_ids": locked,
		"la_don_cao": blessing_ids.has("la_don_cao"),
	})
	var options := PRRelics.damage_options(relic_ids, cards)
	options["tam_hop_level"] = PRBlessings.tam_hop_level(blessing_ids)
	options["ice_stacks"] = int(player_stacks.get("bang", 0))
	options["enemy_shield"] = PRStatusEffects.shield_total(enemy_shield_layers)
	options["pierce_shield"] = PRStatusEffects.pierces_shield(player_stacks)
	options["crit_damage_bonus"] = PRStatusEffects.crit_damage_bonus(
		crit_damage_bonus, player_stacks)
	var result := PRDamageCalculator.calculate(combos, cards, options)
	result["combos"] = combos
	result["cards"] = cards
	# Giáp nhận từ lá không đánh, chỉ 1 lượt.
	var unplayed: Array = []
	for i in range(hand.size()):
		if not selected_indices.has(i):
			unplayed.append(hand[i])
	result["shield_gain"] = PRStatusEffects.shield_from_unplayed(
		unplayed, shield_multiplier)
	return result


## Ra Chiêu: đánh các lá đã chọn, lá không đánh thành Giáp 1 lượt,
## rồi quái hành động theo intent (nếu chưa chết).
## Trả về Dictionary mô tả mọi chuyện đã xảy ra để UI diễn hoạt ảnh.
func play_cards(selected_indices: Array) -> Dictionary:
	var result := preview(selected_indices)
	var is_crit := rng.randf() < PRStatusEffects.crit_rate(crit_rate, player_stacks)
	if is_crit:
		var cards: Array = result["cards"]
		var options := PRRelics.damage_options(relic_ids, cards)
		options["tam_hop_level"] = PRBlessings.tam_hop_level(blessing_ids)
		options["ice_stacks"] = int(player_stacks.get("bang", 0))
		options["enemy_shield"] = PRStatusEffects.shield_total(enemy_shield_layers)
		options["pierce_shield"] = PRStatusEffects.pierces_shield(player_stacks)
		options["crit_damage_bonus"] = PRStatusEffects.crit_damage_bonus(
			crit_damage_bonus, player_stacks)
		options["is_crit"] = true
		var crit_result := PRDamageCalculator.calculate(result["combos"], cards, options)
		crit_result["combos"] = result["combos"]
		crit_result["cards"] = cards
		crit_result["shield_gain"] = result["shield_gain"]
		result = crit_result

	# Giáp quái chặn trước (trừ khi xuyên giáp).
	var absorb := PRStatusEffects.absorb_damage(enemy_shield_layers,
		int(result["total_before_shield"]), bool(PRStatusEffects.pierces_shield(player_stacks)))
	enemy_shield_layers = absorb["layers"]
	enemy_hp = maxi(0, enemy_hp - int(absorb["remaining_damage"]))

	# Lá nguyên tố đã đánh gây stack lên quái.
	for card in result["cards"]:
		var element := String(card.get("element", ""))
		if element != "":
			enemy_stacks = PRStatusEffects.add_stacks(enemy_stacks, element, 1)

	# Giáp từ lá không đánh (1 lượt + bonus giữ giáp nếu có).
	shield_layers = PRStatusEffects.gain_shield(shield_layers,
		int(result["shield_gain"]), 1 + shield_duration_bonus)

	# Bỏ cả tay bài, rút tay mới ở đầu lượt sau.
	for card in hand:
		discard_pile.append(card)
	hand = []

	result["enemy_hp_after"] = enemy_hp
	result["enemy_defeated"] = enemy_hp <= 0
	result["enemy_action"] = {}
	if enemy_hp > 0:
		result["enemy_action"] = _enemy_act()
		_start_next_turn()
	return result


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
			# Băng của quái giảm dmg quái gây ra; chí mạng của quái 10%/+50%.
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
	redraws_left += 2
	# Giáp hết hạn: lớp 1 lượt biến mất, không cộng dồn.
	var expired := PRStatusEffects.expire_shield(shield_layers)
	shield_layers = expired["layers"]
	var enemy_expired := PRStatusEffects.expire_shield(enemy_shield_layers)
	enemy_shield_layers = enemy_expired["layers"]
	if shield_at_turn_start > 0:
		shield_layers = PRStatusEffects.gain_shield(
			shield_layers, shield_at_turn_start, 1 + shield_duration_bonus)
	# Hỏa rút máu đầu lượt, rồi nguyên tố -1 stack.
	hp = maxi(0, hp - PRStatusEffects.fire_tick_damage(player_stacks, max_hp))
	enemy_hp = maxi(0, enemy_hp - PRStatusEffects.fire_tick_damage(
		enemy_stacks, int(enemy.get("max_hp", enemy_hp))))
	player_stacks = PRStatusEffects.decay_stacks(player_stacks)
	enemy_stacks = PRStatusEffects.decay_stacks(enemy_stacks)
	_draw_to_five()


func _locked_combo_ids() -> Array:
	# Chú nguyền khóa combo: dữ liệu đầy đủ ở PRBlessings.USER_CURSES;
	# bản khung này khóa theo id dạng "lock_combo:<combo_id>" nếu có.
	var locked: Array = []
	for curse_id in curse_ids:
		if curse_id.begins_with("lock_combo:"):
			locked.append(curse_id.trim_prefix("lock_combo:"))
	return locked


## Áp dụng chúc phúc nhận được (phần thưởng / tượng cổ ngữ).
func apply_blessing(blessing_id: String) -> void:
	if blessing_ids.has(blessing_id):
		return
	blessing_ids.append(blessing_id)
	var blessing := PRBlessings.get_blessing(blessing_id)
	match String(blessing.get("kind", "")):
		"transform_card":
			for i in range(deck_cards.size()):
				if int(deck_cards[i]["rank"]) == 5:
					deck_cards[i] = PRDeck.make_card(1, int(deck_cards[i]["suit"]),
						String(deck_cards[i].get("element", "")))
					break
		"add_card":
			deck_cards.append(PRDeck.make_joker())
		"element_card":
			if not deck_cards.is_empty():
				var i := rng.randi_range(0, deck_cards.size() - 1)
				deck_cards[i]["element"] = PRStatusEffects.ELEMENTS[rng.randi_range(0, 2)]
		"shield_multiplier":
			shield_multiplier += float(blessing["amount"])
		"shield_duration":
			shield_duration_bonus += int(blessing["amount"])
		"shield_at_turn_start":
			shield_at_turn_start += int(blessing["amount"])
