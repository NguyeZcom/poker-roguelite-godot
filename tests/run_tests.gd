extends SceneTree
## Unit test logic — chạy headless:
##   godot --headless --path . --import
##   godot --headless --path . -s res://tests/run_tests.gd
## Thoát với mã 0 nếu tất cả đúng, 1 nếu có test sai.

var _passed := 0
var _failed := 0


func _init() -> void:
	_test_deck()
	_test_example_216()
	_test_tam_hop()
	_test_straight_flush_1300()
	_test_a5553_only_555_points()
	_test_shield_one_turn()
	_test_odd_excludes_ace()
	_test_relic_categories()
	_test_elements_and_crit()
	_test_map_routes()
	_test_rewards_shape()
	_test_game_state_flow()
	_test_juice_fx_audio()
	print("TEST RESULT: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _check(name: String, condition: bool, detail: String = "") -> void:
	if condition:
		_passed += 1
		print("PASS  ", name)
	else:
		_failed += 1
		printerr("FAIL  ", name, "  ", detail)


func _cards(specs: Array) -> Array:
	# specs: [[rank, suit], ...] rank 1=A, 0=Joker; suit 0..3.
	var out: Array = []
	for spec in specs:
		out.append(PRDeck.make_card(int(spec[0]), int(spec[1])))
	return out


func _total(cards: Array, options: Dictionary = {}) -> Dictionary:
	var combos := PRHandEvaluator.evaluate(cards, options)
	return PRDamageCalculator.calculate(combos, cards, options)


func _test_deck() -> void:
	var deck := PRDeck.build_starting_deck()
	_check("deck has 21 cards", deck.size() == 21, str(deck.size()))
	var ranks_ok := true
	var jokers := 0
	for card in deck:
		if not [0, 1, 2, 3, 4, 5].has(int(card["rank"])):
			ranks_ok = false
		if int(card["rank"]) == 0:
			jokers += 1
	_check("deck only A-5 + Joker, never 10/J/Q/K", ranks_ok and jokers == 1)
	_check("card points A=11 Joker=10", PRDeck.points_for_rank(1) == 11
		and PRDeck.points_for_rank(0) == 10 and PRDeck.points_for_rank(5) == 5)


func _test_example_216() -> void:
	# A♥ 4♥ 3♥ 2♦ 2♥ = Thùng 4 90 + Sảnh 4 90 + Đôi 36 = 216.
	var cards := _cards([[1, 0], [4, 0], [3, 0], [2, 1], [2, 0]])
	var result := _total(cards)
	_check("A♥4♥3♥2♦2♥ total 216", int(result["total_before_shield"]) == 216,
		str(result["total_before_shield"]))
	_check("A♥4♥3♥2♦2♥ triggers 3 combos", int(result["combo_count"]) == 3,
		str(result["combo_count"]))
	# Khóa Thùng 4 -> 216 - 90 = 126.
	var locked := _total(cards, {"locked_ids": ["thung_4"]})
	_check("locked Thung 4 total 126", int(locked["total_before_shield"]) == 126,
		str(locked["total_before_shield"]))
	# Băng x2 stack -> 216 x 0.8 = 172.8 -> 173.
	var iced := _total(cards, {"ice_stacks": 2})
	_check("ice x2 total 173", int(iced["total_before_shield"]) == 173,
		str(iced["total_before_shield"]))
	# Lá 2♥ thuộc cả 3 nhóm, lá 2♦ chỉ thuộc Đơn/Đôi.
	var combos := PRHandEvaluator.evaluate(cards)
	var groups := PRHandEvaluator.groups_per_card(combos, cards.size())
	_check("2♥ in 3 groups, 2♦ in 1 group",
		groups[4].size() == 3 and groups[3].size() == 1,
		str(groups))


func _test_tam_hop() -> void:
	var cards := _cards([[1, 0], [4, 0], [3, 0], [2, 1], [2, 0]])
	var expected := [216, 432, 648, 864, 1080]
	for level in range(5):
		var result := _total(cards, {"tam_hop_level": level})
		_check("Tam Hop level %d total %d" % [level, expected[level]],
			int(result["total_before_shield"]) == expected[level],
			str(result["total_before_shield"]))
	# Chỉ 2 combo thì Tam Hợp không kích.
	var pair_cards := _cards([[5, 0], [5, 1], [3, 2]])
	var pair_result := _total(pair_cards, {"tam_hop_level": 1})
	_check("Tam Hop needs 3+ combos",
		int(pair_result["tam_hop_multiplier"]) == 1)


func _test_straight_flush_1300() -> void:
	# A♠ 2♠ 3♠ 4♠ + Joker = (170 + 30) x6.5 = 1300.
	var cards := _cards([[1, 3], [2, 3], [3, 3], [4, 3], [0, -1]])
	var result := _total(cards)
	_check("Thung Pha Sanh Joker total 1300",
		int(result["total_before_shield"]) == 1300,
		str(result["total_before_shield"]))
	# Ngũ Quý 5-5-5-5 + Joker = (220 + 30) x8 = 2000.
	var ngu := _cards([[5, 0], [5, 1], [5, 2], [5, 3], [0, -1]])
	var ngu_result := _total(ngu)
	_check("Ngu Quy total 2000", int(ngu_result["total_before_shield"]) == 2000,
		str(ngu_result["total_before_shield"]))


func _test_a5553_only_555_points() -> void:
	# A 5 5 5 3: chỉ lá trong combo tính điểm; A đơn lẻ (11) không tính.
	var cards := _cards([[1, 0], [5, 0], [5, 1], [5, 2], [3, 3]])
	var combos := PRHandEvaluator.evaluate(cards)
	var sam_points := -1
	for combo in combos:
		if combo["id"] == "sam_co":
			sam_points = int(combo["card_points"])
	_check("A5553 Sam Co card points = 15 (only 555)", sam_points == 15,
		str(sam_points))
	# Mậu Thầu điểm lá = 0.
	var mau_cards := _cards([[1, 0], [3, 1]])
	var mau_combos := PRHandEvaluator.evaluate(mau_cards)
	_check("Mau Thau card points 0",
		mau_combos.size() == 1 and int(mau_combos[0]["card_points"]) == 0)


func _test_shield_one_turn() -> void:
	var layers := PRStatusEffects.gain_shield([], 31, 1)
	_check("shield total 31", PRStatusEffects.shield_total(layers) == 31)
	var absorb := PRStatusEffects.absorb_damage(layers, 16)
	_check("shield absorbs 16, 15 left",
		int(absorb["absorbed"]) == 16
		and PRStatusEffects.shield_total(absorb["layers"]) == 15)
	var expired := PRStatusEffects.expire_shield(absorb["layers"])
	_check("shield expires next turn, reset to 0",
		PRStatusEffects.shield_total(expired["layers"]) == 0
		and int(expired["expired"]) == 15)
	# Mở rộng: giữ 2 lượt thì sang lượt sau vẫn còn.
	var long_layers := PRStatusEffects.gain_shield([], 20, 2)
	var after_one := PRStatusEffects.expire_shield(long_layers)
	_check("shield duration 2 survives one turn",
		PRStatusEffects.shield_total(after_one["layers"]) == 20)
	# Xuyên giáp không trừ giáp.
	var pierced := PRStatusEffects.absorb_damage(layers, 16, true)
	_check("pierce ignores shield",
		int(pierced["remaining_damage"]) == 16
		and PRStatusEffects.shield_total(pierced["layers"]) == 31)


func _test_odd_excludes_ace() -> void:
	_check("odd = 3,5 only, not A",
		PRDeck.is_odd(PRDeck.make_card(3, 0))
		and PRDeck.is_odd(PRDeck.make_card(5, 0))
		and not PRDeck.is_odd(PRDeck.make_card(1, 0)))
	_check("even = 2,4 only, not A",
		PRDeck.is_even(PRDeck.make_card(2, 0))
		and PRDeck.is_even(PRDeck.make_card(4, 0))
		and not PRDeck.is_even(PRDeck.make_card(1, 0)))


func _test_relic_categories() -> void:
	# Cổ vật lá lẻ không cộng cho lá A.
	var cards := _cards([[1, 0], [3, 0], [5, 1]])
	var options := PRRelics.damage_options(["relic_odd_cards"], cards)
	var bonus: Dictionary = options["card_point_bonus"]
	_check("odd relic skips Ace", not bonus.has(0) and bonus.has(1) and bonus.has(2),
		str(bonus))
	# Cổ vật tím chỉ xuất hiện khi có Tam Hợp Song Bội.
	var without := PRRelics.available_pool(false)
	var with_tam := PRRelics.available_pool(true)
	var purple_without := 0
	for relic in without:
		if relic["tier"] == "purple":
			purple_without += 1
	_check("purple relics gated by Tam Hop Song Boi",
		purple_without == 0 and with_tam.size() > without.size())


func _test_elements_and_crit() -> void:
	var stacks := PRStatusEffects.empty_stacks()
	stacks = PRStatusEffects.add_stacks(stacks, "loi", 2)
	_check("lightning x2 crit 30% / +90% / pierce",
		is_equal_approx(PRStatusEffects.crit_rate(0.10, stacks), 0.30)
		and is_equal_approx(PRStatusEffects.crit_damage_bonus(0.50, stacks), 0.90)
		and PRStatusEffects.pierces_shield(stacks))
	stacks = PRStatusEffects.add_stacks(stacks, "hoa", 9)
	_check("stacks capped at 5", int(stacks["hoa"]) == 5)
	_check("fire tick 5 stacks on 120 max HP = 30",
		PRStatusEffects.fire_tick_damage(stacks, 120) == 30)
	var decayed := PRStatusEffects.decay_stacks(stacks)
	_check("stacks decay -1 per turn", int(decayed["hoa"]) == 4
		and int(decayed["loi"]) == 1)
	_check("default crit 10% / +50%",
		is_equal_approx(PRStatusEffects.DEFAULT_CRIT_RATE, 0.10)
		and is_equal_approx(PRStatusEffects.DEFAULT_CRIT_DAMAGE_BONUS, 0.50))


func _test_map_routes() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261211
	var all_ok := true
	var detail := ""
	for trial in range(50):
		var map_data := PRMapGenerator.generate(rng)
		if int(map_data["column_count"]) != 11:
			all_ok = false
			detail = "column count"
			break
		var range_result := PRMapGenerator.route_battle_range(map_data)
		if int(range_result["min"]) < 5 or int(range_result["max"]) > 7:
			all_ok = false
			detail = "battles %d-%d" % [range_result["min"], range_result["max"]]
			break
		# Không node mồ côi: mọi node trừ cột cuối đều có đường đi tiếp.
		var columns: Array = map_data["columns"]
		for column in range(columns.size() - 1):
			for node in columns[column]:
				if node["next_ids"].is_empty():
					all_ok = false
					detail = "orphan node"
	_check("map 11 columns, routes 5-7 battles, no orphans (50 maps)",
		all_ok, detail)


func _test_rewards_shape() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var reward := PRRewards.generate(rng, [])
	_check("reward has gold, heal, max HP, 3 card options, skip gold",
		int(reward["gold"]) > 0 and int(reward["heal_amount"]) > 0
		and int(reward["max_hp_amount"]) > 0
		and reward["card_options"].size() == 3
		and int(reward["skip_gold"]) > 0)


func _test_game_state_flow() -> void:
	var state := PRGameState.new(12345)
	state.new_run()
	_check("new run deck 21, map 11 columns",
		state.deck_cards.size() == 21
		and int(state.map_data["column_count"]) == 11)
	state.start_battle("slime")
	_check("battle hand 5, redraws 3",
		state.hand.size() == 5 and state.redraws_left == 3)
	var before_turn := state.turn_number
	var result := state.play_cards([0, 1, 2, 3, 4])
	_check("play cards deals damage or defeats enemy",
		int(result["total_before_shield"]) > 0)
	if not bool(result["enemy_defeated"]):
		_check("next turn redraws +2 and hand refilled",
			state.turn_number == before_turn + 1
			and state.redraws_left == 5
			and state.hand.size() == 5,
			"turn %d redraws %d hand %d" % [state.turn_number,
				state.redraws_left, state.hand.size()])


func _test_juice_fx_audio() -> void:
	# Trauma shake decays to zero and is capped.
	var shake := PRScreenShake.new()
	shake.add_trauma(2.0)
	_check("shake trauma capped at 1", shake.trauma == 1.0)
	for i in range(120):
		shake.update(1.0 / 60.0)
	_check("shake trauma decays to 0", shake.trauma == 0.0)
	# Hit-stop duration scales and stays in professional range.
	_check("hit-stop light < heavy, capped 0.16",
		PRHitStop.duration_for(1, 50, false) < PRHitStop.duration_for(3, 500, true)
		and PRHitStop.duration_for(9, 99999, true) <= 0.16)
	var hit_stop := PRHitStop.new()
	hit_stop.restore()
	_check("hit-stop restore resets time scale",
		Engine.time_scale == 1.0 and not hit_stop.is_active())
	# Damage number formatting + elemental palettes / budgets.
	_check("damage number crit format",
		PRDamageNumber.format_amount(107, true).contains("107"))
	_check("elemental palettes fire/ice/lightning exist",
		PRElementalParticles.palette("hoa").size() >= 2
		and PRElementalParticles.palette("bang").size() >= 2
		and PRElementalParticles.palette("loi").size() >= 2)
	var particles := CPUParticles2D.new()
	PRElementalParticles.configure(particles, "loi", 999)
	_check("particle burst budget capped at 48", particles.amount == 48)
	# Audio buses + slider dB mapping (native AudioServer).
	PRAudioManager.ensure_buses()
	var buses_ok := true
	for bus_name in PRAudioManager.BUS_NAMES:
		if AudioServer.get_bus_index(bus_name) == -1:
			buses_ok = false
	_check("audio buses Music/SFX/UI/Ambience/Voice exist", buses_ok)
	_check("slider 0 mutes, 1 = 0 dB, 0.5 about -12 dB",
		PRAudioManager.slider_to_db(0.0) <= -79.0
		and is_equal_approx(PRAudioManager.slider_to_db(1.0), 0.0)
		and absf(PRAudioManager.slider_to_db(0.5) + 12.04) < 0.2)
	_check("fx/audio pool budgets",
		PRFxSpawner.PARTICLE_POOL_SIZE == 24
		and PRFxSpawner.DAMAGE_POOL_SIZE == 24
		and PRAudioManager.SFX_POOL_SIZE == 16)
	var settings := PRJuiceSettings.new()
	settings.reduce_shake = true
	settings.reduce_flash = true
	_check("accessibility reduce shake/flash",
		settings.effective_shake() == 0.0 and settings.effective_flash() < 0.2)
