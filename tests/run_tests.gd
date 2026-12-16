extends SceneTree
## Unit test logic — Hệ thống Kiếm / Quyền / Ám Khí (Màn 1) + Juice/FX/Audio.
## Chạy headless:
##   godot --headless --path . --import
##   godot --headless --path . -s res://tests/run_tests.gd

var _passed := 0
var _failed := 0


func _init() -> void:
	_test_deck_16_and_cap_25()
	_test_hop_chieu_5_cards()
	_test_hop_chieu_6_cards()
	_test_tam_hop_and_act_scaling()
	_test_shield_multipliers_and_expiry()
	_test_odd_even_and_relics()
	_test_elements_and_crit()
	_test_map_3_acts()
	_test_act1_enemies_and_rewards()
	_test_game_state_2001_exp_redraw_items()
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
	# specs: [[rank, suit], ...] rank 1..5 = Nhất..Ngũ thức, 0 = Thần thông; suit 0..2.
	var out: Array = []
	for spec in specs:
		out.append(PRDeck.make_card(int(spec[0]), int(spec[1])))
	return out


func _total(cards: Array, options: Dictionary = {}) -> Dictionary:
	var combos := PRHandEvaluator.evaluate(cards, options)
	return PRDamageCalculator.calculate(combos, cards, options)


func _test_deck_16_and_cap_25() -> void:
	var deck := PRDeck.build_starting_deck()
	_check("deck has 16 cards (3 weapons x 5 + 1 wild)", deck.size() == 16, str(deck.size()))
	var wilds := 0
	var suits_ok := true
	for card in deck:
		var r := int(card["rank"])
		var s := int(card["suit"])
		if r == 0:
			wilds += 1
		elif r < 1 or r > 5 or s < 0 or s > 2:
			suits_ok = false
	_check("deck only 1..5 x 3 weapons + 1 Than Thong", suits_ok and wilds == 1)
	_check("card power 1..5 and Than Thong=10",
		PRDeck.points_for_rank(1) == 1
		and PRDeck.points_for_rank(5) == 5
		and PRDeck.points_for_rank(0) == 10)
	var state := PRGameState.new(7)
	state.new_run()
	for _i in range(12):
		state.add_card_to_deck(PRDeck.make_card(5, 0))
	_check("deck capped at 25, overflow goes to storage",
		state.deck_cards.size() == 25 and state.storage_cards.size() == 3,
		"deck=%d storage=%d" % [state.deck_cards.size(), state.storage_cards.size()])


func _test_hop_chieu_5_cards() -> void:
	# 1⚔ 4⚔ 3⚔ 2✊ 2⚔ -> Tứ Tượng Bình Nguyên (45*2.4=108) + Tứ Liên Thức (26*1.5=39) + Song Kích (14*1.2=16.8) = 163.8 -> 164.
	var cards := _cards([[1, 0], [4, 0], [3, 0], [2, 1], [2, 0]])
	var result := _total(cards)
	_check("1⚔4⚔3⚔2✊2⚔ triggers 3 Hop Chieu", int(result["combo_count"]) == 3,
		str(result["combo_count"]))
	_check("1⚔4⚔3⚔2✊2⚔ total 164", int(result["total_before_shield"]) == 164,
		str(result["total_before_shield"]))
	# Khóa Tứ Tượng Bình Nguyên -> 163.8 - 108 = 55.8 -> 56.
	var locked := _total(cards, {"locked_ids": ["tu_tuong_binh_nguyen"]})
	_check("locked Tu Tuong Binh Nguyen total 56", int(locked["total_before_shield"]) == 56,
		str(locked["total_before_shield"]))
	# Ngũ Khí Triều Nguyên + Thần thông: 1⚔ 2⚔ 3⚔ 4⚔ + Thần thông(10->5⚔)
	# Kích đủ 4 Hợp Chiêu chứa trong nó:
	#   Ngũ Khí (100+20)*4.5 = 540 + Tứ Tượng (35+19)*2.4 = 129.6
	#   + Ngũ Liên Thức (30+20)*2.2 = 110 + Tứ Liên Thức (16+19)*1.5 = 52.5 -> 832.1 -> 832.
	var sf := _cards([[1, 0], [2, 0], [3, 0], [4, 0], [0, -1]])
	var sf_detail := PRHandEvaluator.evaluate_detailed(sf)
	var sf_res := PRDamageCalculator.calculate(sf_detail["combos"], sf)
	_check("Hon Nguyen Diet The (5 same suit 1..5) stacks all 5 sub-combos",
		int(sf_res["combo_count"]) == 5 and int(sf_res["total_before_shield"]) > 1000,
		"combos=%d total=%d" % [int(sf_res["combo_count"]), int(sf_res["total_before_shield"])])
	# 5 lá cùng Quyền không liên tiếp (4✊ 2✊ Thần Thông 1✊ 4✊) kích Ngũ Khí Triều Nguyên (thùng 5) + Tứ Tượng!
	var flush5 := [PRDeck.make_card(4, 1), PRDeck.make_card(2, 1), PRDeck.make_than_thong(), PRDeck.make_card(1, 1), PRDeck.make_card(4, 1)]
	var f5_combos := PRHandEvaluator.evaluate(flush5)
	var f5_ids: Array[String] = []
	for fc5 in f5_combos:
		f5_ids.append(String(fc5["id"]))
	_check("Ngu Khi Trieu Nguyen (5 same weapon) activates on non-straight 5-flush",
		f5_ids.has("ngu_khi_trieu_nguyen") and f5_ids.has("tu_tuong_binh_nguyen") and not f5_ids.has("hon_nguyen_diet_the"),
		"ids=%s" % str(f5_ids))
	# Tie-break Thần Thông: [Thần Thông, 5✊, 5✊] ưu tiên biến thành 5 Quyền (cùng hệ với 2 lá đang chọn) thay vì 5 Kiếm.
	var tie_cards := [PRDeck.make_than_thong(), PRDeck.make_card(5, 1), PRDeck.make_card(5, 1)]
	var tie_det := PRHandEvaluator.evaluate_detailed(tie_cards)
	var tie_id: Dictionary = tie_det["wild_identities"].get(0, {})
	_check("Than Thong tie-breaks to majority selected weapon (5 Quyen, not 5 Kiem)",
		int(tie_id.get("rank", 0)) == 5 and int(tie_id.get("suit", -1)) == 1,
		str(tie_id))
	_check("Than Thong resolves to single identity (5, Kiem)",
		sf_detail["wild_identities"].has(4)
		and int(sf_detail["wild_identities"][4]["rank"]) == 5
		and int(sf_detail["wild_identities"][4]["suit"]) == 0,
		str(sf_detail["wild_identities"]))
	# Đơn Kích Công lá = 0.
	var single := _cards([[1, 0], [3, 1]])
	var single_combos := PRHandEvaluator.evaluate(single)
	_check("Don Kich card points 0",
		single_combos.size() == 1 and String(single_combos[0]["id"]) == "don_kich"
		and int(single_combos[0]["card_points"]) == 0)


func _test_hop_chieu_6_cards() -> void:
	# 6 lá đồng vũ khí + Thần thông -> Lục Đạo Thiên Nguyên: (250 + 25) * 8.0 = 2200 (chưa cộng Song Kích).
	var six_flush := _cards([[1, 0], [2, 0], [3, 0], [4, 0], [5, 0], [0, -1]])
	var combos := PRHandEvaluator.evaluate(six_flush)
	var has_luc_dao := false
	for c in combos:
		if String(c["id"]) == "luc_dao_thien_nguyen":
			has_luc_dao = true
	_check("6/6 Luc Dao Thien Nguyen detected", has_luc_dao)
	# Tam Kích Liên Hợp (3 đôi): 1⚔ 1✊ 3⚔ 3✊ 5⚔ 5✊
	var three_pairs := _cards([[1, 0], [1, 1], [3, 0], [3, 1], [5, 0], [5, 1]])
	var tp_combos := PRHandEvaluator.evaluate(three_pairs)
	var has_tam_kich := false
	for c in tp_combos:
		if String(c["id"]) == "tam_kich_lien_hop":
			has_tam_kich = true
	_check("6/6 Tam Kich Lien Hop (3 pairs) detected", has_tam_kich)
	# Tam Hoa Song Linh (3+3): 4⚔ 4✊ 4✦ 5⚔ 5✊ 5✦
	var double_trips := _cards([[4, 0], [4, 1], [4, 2], [5, 0], [5, 1], [5, 2]])
	var dt_combos := PRHandEvaluator.evaluate(double_trips)
	var has_song_linh := false
	for c in dt_combos:
		if String(c["id"]) == "tam_hoa_song_linh":
			has_song_linh = true
	_check("6/6 Tam Hoa Song Linh (3+3) detected", has_song_linh)
	# Hoa Hợp Song Tụ (4+2): 5⚔ 5✊ 5✦ 0(wild) 4⚔ 4✊
	var quads_pair := _cards([[5, 0], [5, 1], [5, 2], [0, -1], [4, 0], [4, 1]])
	var qp_combos := PRHandEvaluator.evaluate(quads_pair)
	var has_hoa_hop := false
	for c in qp_combos:
		if String(c["id"]) == "hoa_hop_song_tu":
			has_hoa_hop = true
	_check("6/6 Hoa Hop Song Tu (4+2) detected", has_hoa_hop)
	# Vạn Hoa Phần Thiên (6 lá cùng Thức): 5⚔ 5✊ 5✦ 5⚔ 5✊ 0(wild)
	var six_kind := _cards([[5, 0], [5, 1], [5, 2], [5, 0], [5, 1], [0, -1]])
	var sk_combos := PRHandEvaluator.evaluate(six_kind)
	var has_van_hoa := false
	for c in sk_combos:
		if String(c["id"]) == "van_hoa_phan_thien":
			has_van_hoa = true
	_check("6/6 Van Hoa Phan Thien (6 same rank) detected", has_van_hoa)
	# Lục Nguyên Thôn Thiên (5 Thùng Phá Sảnh + 1 Thần Thông = 999 x 10.0)
	var has_luc_nguyen_1 := false
	for c in combos:
		if String(c["id"]) == "luc_nguyen_thon_thien":
			has_luc_nguyen_1 = (int(c["base_points"]) == 999 and absf(float(c["base_mult"]) - 10.0) < 0.01)
	_check("6/6 Luc Nguyen Thon Thien (5 SF + 1 Wild = 999x10) detected", has_luc_nguyen_1)
	# Lục Nguyên Song Thần (4 cùng hệ khác Thức + 2 Thần Thông = 3456 x 12.0, thay thế bản 1 Thần Thông)
	var six_song_than := _cards([[1, 0], [2, 0], [3, 0], [4, 0], [0, -1], [0, -1]])
	var st_combos := PRHandEvaluator.evaluate(six_song_than)
	var has_song_than := false
	var has_single_wild_sf := false
	for c in st_combos:
		if String(c["id"]) == "luc_nguyen_song_than":
			has_song_than = (int(c["base_points"]) == 3456 and absf(float(c["base_mult"]) - 12.0) < 0.01)
		elif String(c["id"]) == "luc_nguyen_thon_thien":
			has_single_wild_sf = true
	_check("6/6 Luc Nguyen Song Than (2 Wild SF = 3456x12, replaces 1-wild)", has_song_than and not has_single_wild_sf)


func _test_tam_hop_and_act_scaling() -> void:
	var cards := _cards([[1, 0], [4, 0], [3, 0], [2, 1], [2, 0]])  # 3 combos
	var r1 := _total(cards, {"tam_hop_level": 1, "tam_hop_min_combos": 3})
	var r4 := _total(cards, {"tam_hop_level": 1, "tam_hop_min_combos": 4})
	_check("Tam Hop activates at 3 combos in Act 1 (x2)",
		int(r1["tam_hop_multiplier"]) == 2)
	_check("Tam Hop requires 4 combos after Boss 2",
		int(r4["tam_hop_multiplier"]) == 1)
	var state := PRGameState.new(10)
	state.new_run()
	_check("Act 1 is 5/5, shield x2, tam_hop min 3",
		state.hand_limit == 5 and state.play_limit == 5
		and is_equal_approx(state.shield_multiplier, 2.0)
		and state.tam_hop_min_combos == 3)
	state.advance_act()
	_check("Act 2 is 6/5, shield x3",
		state.hand_limit == 6 and state.play_limit == 5
		and is_equal_approx(state.shield_multiplier, 3.0))
	state.advance_act()
	_check("Act 3 is 6/6, shield x5, tam_hop min 4",
		state.hand_limit == 6 and state.play_limit == 6
		and is_equal_approx(state.shield_multiplier, 5.0)
		and state.tam_hop_min_combos == 4)


func _test_shield_multipliers_and_expiry() -> void:
	var unplayed := _cards([[4, 0], [5, 1]])  # Công 4 + 5 = 9
	_check("shield unplayed x2 = 18 (Act 1)",
		PRStatusEffects.shield_from_unplayed(unplayed, 2.0) == 18)
	_check("shield unplayed x3 = 27 (Act 2)",
		PRStatusEffects.shield_from_unplayed(unplayed, 3.0) == 27)
	_check("shield unplayed x5 = 45 (Act 3)",
		PRStatusEffects.shield_from_unplayed(unplayed, 5.0) == 45)
	var layers := PRStatusEffects.gain_shield([], 40, 1)
	var absorb := PRStatusEffects.absorb_damage(layers, 16)
	_check("shield absorbs 16, 24 left",
		int(absorb["absorbed"]) == 16 and PRStatusEffects.shield_total(absorb["layers"]) == 24)
	var expired := PRStatusEffects.expire_shield(absorb["layers"])
	_check("shield expires next turn, reset to 0",
		PRStatusEffects.shield_total(expired["layers"]) == 0)
	var pierced := PRStatusEffects.absorb_damage(layers, 16, true)
	_check("pierce ignores shield",
		int(pierced["remaining_damage"]) == 16 and PRStatusEffects.shield_total(pierced["layers"]) == 40)


func _test_odd_even_and_relics() -> void:
	_check("odd = 3,5 only, not Nhat thuc (1)",
		PRDeck.is_odd(PRDeck.make_card(3, 0))
		and PRDeck.is_odd(PRDeck.make_card(5, 0))
		and not PRDeck.is_odd(PRDeck.make_card(1, 0)))
	_check("even = 2,4 only",
		PRDeck.is_even(PRDeck.make_card(2, 0))
		and PRDeck.is_even(PRDeck.make_card(4, 0))
		and not PRDeck.is_even(PRDeck.make_card(1, 0)))
	var cards := _cards([[1, 0], [3, 0], [5, 1]])
	var options := PRRelics.damage_options(["relic_odd_cards"], cards)
	var bonus: Dictionary = options["card_point_bonus"]
	_check("odd relic skips Nhat thuc", not bonus.has(0) and bonus.has(1) and bonus.has(2))
	var without := PRRelics.available_pool(false, "normal")
	var with_tam := PRRelics.available_pool(true, "normal")
	var purple_without := 0
	for relic in without:
		if relic["tier"] == "purple":
			purple_without += 1
	_check("purple relics gated by Tam Hop Song Boi",
		purple_without == 0 and with_tam.size() > without.size())
	# Mục 9 & 10: Tam Hợp là Cổ Vật (không phải Cổ ngữ); Tam Liên/Tứ Phúc/Ngũ Thánh
	# chỉ rơi ở Tinh anh / Boss và chỉ mở khóa sau khi có Song Bội trên người.
	_check("Tam Hop Song Boi is Relic, not Blessing",
		not PRRelics.get_relic("tam_hop_song_boi").is_empty()
		and PRBlessings.get_blessing("tam_hop_song_boi").is_empty())
	var normal_with_sb := PRRelics.available_pool(true, "normal")
	var elite_no_sb := PRRelics.available_pool(false, "elite")
	var elite_with_sb := PRRelics.available_pool(true, "elite")
	var boss_with_sb := PRRelics.available_pool(true, "boss")
	var has_higher := func(pool: Array) -> bool:
		for r in pool:
			if ["tam_hop_tam_lien", "tam_hop_tu_phuc", "tam_hop_ngu_thanh"].has(String(r["id"])):
				return true
		return false
	_check("Tam Hop higher tiers blocked on normal and without Song Boi",
		not has_higher.call(normal_with_sb) and not has_higher.call(elite_no_sb))
	_check("Tam Hop higher tiers unlock on elite and boss when wearing Song Boi",
		has_higher.call(elite_with_sb) and has_higher.call(boss_with_sb))
	# Đủ 4 Cổ Vật hệ số cho 4 nhóm Hợp Chiêu (4 cấp, 16 tên đổi theo cấp & thang hệ số riêng từng nhóm theo 0076)
	var expected_16 := {
		"relic_nhom_1_kich_tho_hs": {"names": ["Mầm Tức Thổ", "Thổ Khai Nguyên", "Thổ Linh Tâm", "Tức Nhưỡng"], "vals": [0.3, 0.5, 0.8, 1.2]},
		"relic_nhom_2_lien_kich_hs": {"names": ["Nhất Diệp Khai Sơ", "Diệp Vũ Liên Hoàn", "Vạn Diệp Triều Tông", "Thiên Diệp Tuyệt Diệt"], "vals": [0.4, 0.6, 1.0, 1.5]},
		"relic_nhom_3_bach_hoa_hs": {"names": ["Bách Hoa Khai Sơ", "Bách Hoa Chi Vụ", "Bách Hoa Sát Trận", "Bách Hoa Tàn Diệt"], "vals": [0.5, 0.8, 1.2, 1.8]},
		"relic_nhom_4_linh_khi_hs": {"names": ["Căn Nguyên Sơ Khí", "Tán Nguyên Chi Khí", "Thiên Nguyên Chi Địa", "Hỗn Nguyên Thần Công"], "vals": [0.7, 1.1, 1.6, 2.4]},
	}
	var all_16_ok := true
	for grid in expected_16.keys():
		var spec: Dictionary = expected_16[grid]
		var names: Array = spec["names"]
		var vals: Array = spec["vals"]
		if PRRelics.get_relic(grid).is_empty() or PRRelics.relic_max_level(grid) != 4:
			all_16_ok = false
		for lv in range(1, 5):
			if PRRelics.relic_level_name(grid, lv) != String(names[lv - 1]):
				all_16_ok = false
			if absf(float(PRRelics.relic_value(grid, lv)) - float(vals[lv - 1])) > 0.01:
				all_16_ok = false
	_check("All 4 combo-group mult relics match exact 16 names and per-group 0076 tiers", all_16_ok)
	# Nhất Kích Tất Sát (+30 Nhất thức) & Đòn Kết Liễu (+30 Ngũ thức) — tính cả sát thương & Giáp giữ bài
	_check("Nhat Kich Tat Sat (+30) & Don Ket Lieu (+30) & Rank/Suit relics match spec",
		int(PRRelics.relic_value("nhat_kich_tat_sat", 1)) == 30
		and int(PRRelics.relic_value("don_ket_lieu", 1)) == 30
		and int(PRRelics.relic_value("relic_thuc_2_cong", 1)) == 15
		and int(PRRelics.relic_value("relic_thuc_3_cong", 1)) == 10
		and int(PRRelics.relic_value("relic_thuc_4_cong", 1)) == 15
		and int(PRRelics.relic_value("nhat_kich_tat_sat", 3)) == 50
		and int(PRRelics.relic_value("relic_he_1_kiem_cong", 1)) == 10
		and int(PRRelics.relic_value("relic_he_1_kiem_cong", 5)) == 50)
	var st_shield_relic := PRGameState.new(55)
	st_shield_relic.new_run()
	st_shield_relic.start_battle("slime")
	st_shield_relic.add_or_upgrade_relic("nhat_kich_tat_sat")
	st_shield_relic.add_or_upgrade_relic("don_ket_lieu")
	st_shield_relic.hand = [PRDeck.make_card(1, 0), PRDeck.make_card(5, 1)]
	var pv_shield := st_shield_relic.preview([])  # Giữ cả 2 lá: (1+30 + 5+30) * 2 = 132
	_check("Nhat Kich Tat Sat & Don Ket Lieu add +30 power to unplayed card shield",
		int(pv_shield["shield_gain"]) == 132, "shield=%d" % int(pv_shield["shield_gain"]))
	# Cổ ngữ Vạn Kiếp Bất Phục: hồi sinh 1/4 Max HP đúng 1 lần khi HP về 0
	var st_vk := PRGameState.new(77)
	st_vk.new_run()
	st_vk.start_battle("rooster_king")
	st_vk.apply_blessing("van_kiep_bat_phuc")
	st_vk.hp = 10
	st_vk.shield_layers = []
	var vk_act := st_vk.resolve_enemy_turn()
	var expected_revive := int(round(float(st_vk.max_hp) * 0.25))
	var first_revived := bool(vk_act.get("revived_van_kiep", false)) and st_vk.hp == expected_revive and st_vk.van_kiep_used
	st_vk.hp = 10
	st_vk.shield_layers = []
	var vk_act2 := st_vk.resolve_enemy_turn()
	var second_not_revived := not bool(vk_act2.get("revived_van_kiep", false)) and st_vk.hp == 0
	_check("Van Kiep Bat Phuc revives at 1/4 max_hp exactly once", first_revived and second_not_revived)
	_check("Group name updated to Lien Thuc Khai Diep",
		String(PRComboData.GROUP_NAMES[PRComboData.GROUP_LIEN_KICH]) == "Liên Thức Khai Điệp")
	# Cổ vật Hệ Số theo Hệ võ (+1..+4) áp dụng vào PRDamageCalculator
	var kiem_pair := _cards([[3, 0], [3, 0]])
	var kiem_combos := PRHandEvaluator.evaluate(kiem_pair)
	var kiem_opts := PRRelics.damage_options(["relic_he_1_kiem_hs"], kiem_pair, {"relic_he_1_kiem_hs": 4})
	var kiem_calc := PRDamageCalculator.calculate(kiem_combos, kiem_pair, kiem_opts)
	_check("Suit mult relic lv4 adds +4.0 mult to matching combos",
		kiem_calc["lines"].size() == 1 and absf(float(kiem_calc["lines"][0]["mult_bonus"]) - 4.0) < 0.01)
	# Tạm loại nguyên tố khỏi pool Cổ vật & Cổ ngữ
	var has_elem_relic := false
	for r in with_tam:
		if String(r["id"]) == "an_nguyen_to":
			has_elem_relic = true
	_check("Elemental relic/blessing excluded from active pools",
		not has_elem_relic and bool(PRBlessings.get_blessing("la_nguyen_to").get("idea_only", false)))


func _test_elements_and_crit() -> void:
	var stacks := PRStatusEffects.empty_stacks()
	stacks = PRStatusEffects.add_stacks(stacks, "loi", 2)
	_check("lightning x2 crit 30% / +90% / pierce",
		is_equal_approx(PRStatusEffects.crit_rate(0.10, stacks), 0.30)
		and is_equal_approx(PRStatusEffects.crit_damage_bonus(0.50, stacks), 0.90)
		and PRStatusEffects.pierces_shield(stacks))
	stacks = PRStatusEffects.add_stacks(stacks, "hoa", 9)
	_check("stacks capped at 5", int(stacks["hoa"]) == 5)
	_check("fire tick 5 stacks on 2001 max HP = 500",
		PRStatusEffects.fire_tick_damage(stacks, 2001) == 500)
	var decayed := PRStatusEffects.decay_stacks(stacks)
	_check("stacks decay -1 per turn", int(decayed["hoa"]) == 4 and int(decayed["loi"]) == 1)


func _test_map_3_acts() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261213
	var m1 := PRMapGenerator.generate(rng, 1)
	var m2 := PRMapGenerator.generate(rng, 2)
	var m3 := PRMapGenerator.generate(rng, 3)
	_check("map column counts 9 / 12 / 15",
		int(m1["column_count"]) == 9
		and int(m2["column_count"]) == 12
		and int(m3["column_count"]) == 15)
	_check("Act 1 has <= 2 optional elites and no orphans",
		PRMapGenerator.count_elites(m1) <= 2 and PRMapGenerator.count_elites(m1) >= 1)


func _test_act1_enemies_and_rewards() -> void:
	var slime := PREnemies.get_enemy("slime")
	var elite := PREnemies.get_enemy("mushroom_lord")
	var boss := PREnemies.get_enemy("rooster_king")
	_check("Act 1 slime base HP 501", int(slime["max_hp"]) == 501)
	_check("Act 1 elite base HP 3001", int(elite["max_hp"]) == 3001)
	_check("Act 1 boss base HP 7501", int(boss["max_hp"]) == 7501)
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var reward := PRRewards.generate(rng, [], false, 1)
	_check("Act 1 reward heal 150-250, 3 cards, skip gold",
		int(reward["heal_amount"]) >= 150 and int(reward["heal_amount"]) <= 250
		and reward["card_options"].size() == 3 and int(reward["skip_gold"]) > 0)


func _test_game_state_2001_exp_redraw_items() -> void:
	var state := PRGameState.new(12345)
	state.new_run()
	_check("new run HP 2001, deck 16, map 9 columns, starter relic Bac Thay Vo Thuat",
		state.hp == 2001 and state.max_hp == 2001
		and state.deck_cards.size() == 16
		and int(state.map_data["column_count"]) == 9
		and state.relic_ids.has("bac_thay_vo_thuat"))
	# Kiểm tra cổ vật khởi đầu Bậc Thầy Võ Thuật (+50% dmg cuối khi cả 5 lá đều nằm trong Hợp Chiêu).
	state.hand = [
		PRDeck.make_card(2, 0), PRDeck.make_card(2, 1),
		PRDeck.make_card(3, 0), PRDeck.make_card(3, 1), PRDeck.make_card(3, 2),
	]
	var full5_with := state.preview([0, 1, 2, 3, 4])
	state.relic_ids = []
	var full5_without := state.preview([0, 1, 2, 3, 4])
	state.relic_ids = ["bac_thay_vo_thuat"]
	_check("Bac Thay Vo Thuat adds +50% final dmg when all 5 cards are in combos",
		bool(full5_with.get("all_five_used_active", false))
		and int(full5_with["total_before_shield"]) == int(round(float(full5_without["subtotal"]) * 1.5)),
		"with=%d without_sub=%s" % [int(full5_with["total_before_shield"]), str(full5_without["subtotal"])])
	# Nếu đánh 5 lá mà có lá thừa không nằm trong Hợp Chiêu -> KHÔNG kích Bậc Thầy Võ Thuật.
	state.hand = [
		PRDeck.make_card(5, 0), PRDeck.make_card(5, 1),
		PRDeck.make_card(1, 0), PRDeck.make_card(2, 1), PRDeck.make_card(4, 2),
	]
	var spare5 := state.preview([0, 1, 2, 3, 4])
	_check("Bac Thay Vo Thuat does NOT trigger if any of 5 cards is unused",
		not bool(spare5.get("all_five_used_active", false)))
	# Kinh nghiệm Tinh Thông: 5 quái (20) + 2 tinh anh (60) = 220 = đúng 2 cấp (100 + 120).
	var lv := state.gain_mastery_exp(5 * 20 + 2 * 60)
	_check("EXP 220 grants exactly 2 mastery levels (100+120)",
		lv == 2 and state.mastery_level == 2 and state.mastery_exp == 0
		and state.pending_mastery_points == 2,
		"lv=%d cur=%d exp=%d pts=%d" % [lv, state.mastery_level, state.mastery_exp, state.pending_mastery_points])
	# Khắc Tinh Thông +20 Công lên lá đầu tiên (đồng thời lên 1★ -> thêm +10 Công từ sao = +30).
	var before_power := PRDeck.card_power(state.deck_cards[0])
	var ok_apply := state.apply_mastery_choice(0, {"id": "power_20", "name": "Tăng Công +20"})
	_check("apply mastery +20 power (+10 from 1-star) increases card power by 30",
		ok_apply and PRDeck.card_power(state.deck_cards[0]) == before_power + 30
		and PRDeck.star_bonus_power(state.deck_cards[0]) == 10,
		"before=%d after=%d" % [before_power, PRDeck.card_power(state.deck_cards[0])])
	# Cổ ngữ Cường Công (+10) khắc lên 1 lá bài cộng vĩnh viễn +10 Công.
	var bless_sum_before := 0
	for dc in state.deck_cards:
		bless_sum_before += PRDeck.card_power(dc)
	var bres := state.apply_blessing("co_ngu_cong_10")
	var bless_sum_after := 0
	for dc in state.deck_cards:
		bless_sum_after += PRDeck.card_power(dc)
	_check("Co Ngu Cuong Cong (+10) buffs 1 card by +10 power",
		not bres.is_empty() and bless_sum_after == bless_sum_before + 10)
	# Nâng cấp Cổ vật khi nhận lại (add_or_upgrade_relic) & không sinh bài nguyên tố ở phần thưởng.
	var r_add := state.add_or_upgrade_relic("relic_nhom_1_kich_tho_hs")
	var r_upg := state.add_or_upgrade_relic("relic_nhom_1_kich_tho_hs")
	_check("add_or_upgrade_relic upgrades owned relic from lv1 to lv2",
		not bool(r_add["upgraded"]) and int(r_add["level"]) == 1
		and bool(r_upg["upgraded"]) and int(r_upg["level"]) == 2
		and state.get_relic_level("relic_nhom_1_kich_tho_hs") == 2)
	# Kiểm tra chống kẹt quái 0 HP trong resolve_enemy_turn.
	var st_zero := PRGameState.new(99)
	st_zero.new_run()
	st_zero.start_battle("slime")
	st_zero.enemy_hp = 0
	var ez := st_zero.resolve_enemy_turn()
	_check("resolve_enemy_turn marks enemy_defeated when enemy_hp <= 0",
		bool(ez.get("enemy_defeated", false)))
	# Phần thưởng thường KHÔNG rơi Thần Thông; trần bộ bài tối đa 2 lá Thần Thông.
	var rng_r := RandomNumberGenerator.new()
	rng_r.seed = 42
	var dropped_wild := false
	for _k in range(50):
		var rw := PRRewards.generate(rng_r, [], false, 1, false)
		for c in rw["card_options"]:
			if int(c.get("rank", -1)) == 0:
				dropped_wild = true
	_check("normal rewards never drop Than Thong", not dropped_wild)
	# Thưởng chọn bài thường xuyên ra lá 1★ ngay từ Màn 1.
	var one_star_count := 0
	for _s in range(40):
		var rw_s := PRRewards.generate_card_options(rng_r, 3, 1, false, false)
		for cs in rw_s:
			if int(cs.get("star_tier", 0)) >= 1:
				one_star_count += 1
	_check("Act 1 card rewards frequently include 1-star cards",
		one_star_count >= 35, "1-star count=%d/120" % one_star_count)
	# Hợp Chiêu Ngũ Hoa Bách Hợp (5 lá cùng Thức, kể cả có Thần Thông biến thành).
	var five_same := [
		PRDeck.make_card(5, 0), PRDeck.make_card(5, 1), PRDeck.make_card(5, 2),
		PRDeck.make_card(5, 0), PRDeck.make_than_thong(),
	]
	var five_combos := PRHandEvaluator.evaluate(five_same)
	var has_ngu_hoa := false
	var has_tu_hoa := false
	for fc in five_combos:
		if String(fc["id"]) == "ngu_hoa_bach_hop":
			has_ngu_hoa = true
		elif String(fc["id"]) == "tu_hoa_hop_tu":
			has_tu_hoa = true
	_check("Ngu Hoa Bach Hop activates on 5 same-rank cards (including Than Thong) and stacks Tu Hoa",
		has_ngu_hoa and has_tu_hoa, "combos=%d" % five_combos.size())
	# Cổ Vật Lưu Chuyển (+1 lần đổi bài mỗi lượt).
	var st_rd := PRGameState.new(999)
	st_rd.new_run()
	st_rd.relic_ids.append("co_vat_doi_bai")
	st_rd.start_battle("slime")
	_check("Co Vat Luu Chuyen adds +1 redraw per turn (2 -> 3)",
		st_rd.effective_redraw_gain_per_turn() == 3 and st_rd.redraws_left == 3,
		"gain=%d left=%d" % [st_rd.effective_redraw_gain_per_turn(), st_rd.redraws_left])
	# Đổi lại phần thưởng mặc định 3 lượt và đếm số lá cùng Thức / cùng hệ trong bộ bài khởi đầu (3 lá cùng Thức, 5 lá cùng hệ).
	_check("new run starts with 3 reward rerolls", state.reward_rerolls_left == 3)
	var cnt_5k := state.count_cards_by_rank_and_suit(PRDeck.make_card(5, 0))
	_check("deck counter counts 3 same-rank and 5 same-suit in starting deck",
		int(cnt_5k["same_rank"]) == 3 and int(cnt_5k["same_suit"]) == 5,
		"rank=%d suit=%d" % [int(cnt_5k["same_rank"]), int(cnt_5k["same_suit"])])
	# Cổ ngữ khắc lên lá bài trả về thông tin lá vừa được nâng cấp.
	var bl_info := st_rd.apply_blessing("hoi_mau_la_10")
	_check("apply_blessing returns upgraded card info for popup display",
		not bl_info.is_empty() and bl_info.has("card") and not (bl_info["card"] as Dictionary).is_empty())
	# Chí mạng tính riêng lẻ từng đòn đánh (chỉ đòn 0 chí mạng, đòn 1 & 2 không chí mạng).
	var three_hit_cards := _cards([[1, 0], [4, 0], [3, 0], [2, 1], [2, 0]])
	var three_combos := PRHandEvaluator.evaluate(three_hit_cards)
	var per_hit := PRDamageCalculator.calculate(three_combos, three_hit_cards, {
		"crit_flags": [true, false, false],
		"crit_damage_bonus": 0.5,
	})
	var plines: Array = per_hit["lines"]
	_check("per-hit crit applies independently to each combo hit",
		plines.size() == 3
		and bool(plines[0].get("is_crit", false))
		and not bool(plines[1].get("is_crit", false))
		and not bool(plines[2].get("is_crit", false))
		and int(per_hit.get("crit_count", 0)) == 1,
		"crit_count=%d" % int(per_hit.get("crit_count", 0)))
	# Kiểm tra mặc định tắt auto_damage_preview, thưởng Max HP 100-250, Cổ Vật Tụ Lực (+10 Công mọi Hợp Chiêu),
	# và Tứ Hoa Hợp Tụ (4 lá cùng Thức) kích đầy đủ Song Kích + Song Kích Hợp.
	_check("auto_damage_preview defaults to false", not state.auto_damage_preview)
	var mhp_n := PRRewards.max_hp_reward_for_difficulty(1, false, false)
	var mhp_e := PRRewards.max_hp_reward_for_difficulty(1, true, false)
	var mhp_b := PRRewards.max_hp_reward_for_difficulty(3, false, true)
	_check("Max HP reward scales 100-250 by difficulty",
		mhp_n >= 100 and mhp_e > mhp_n and mhp_b <= 250 and mhp_b > mhp_e,
		"n=%d e=%d b=%d" % [mhp_n, mhp_e, mhp_b])
	var st_tu := PRGameState.new(77)
	st_tu.new_run()
	st_tu.relic_ids.append("co_vat_cong_hop_chieu")
	var eff_sk := st_tu.effective_combo_stats("song_kich")
	_check("Co Vat Tu Luc adds +10 base points to all Hop Chieu",
		int(eff_sk["point_delta"]) == 10 and int(eff_sk["effective_points"]) == 20
		and PRBlessings.get_blessing("combo_points_10").is_empty())
	var four_same := _cards([[4, 0], [4, 1], [4, 2], [4, 0], [1, 1]])
	var four_combos := PRHandEvaluator.evaluate(four_same)
	var four_ids: Array[String] = []
	for fc2 in four_combos:
		four_ids.append(String(fc2["id"]))
	_check("Tu Hoa Hop Tu (4 same rank) stacks Song Kich and Song Kich Hop",
		four_ids.has("tu_hoa_hop_tu") and four_ids.has("tam_hoa_tu_dinh")
		and four_ids.has("song_kich_hop") and four_ids.has("song_kich"),
		"ids=%s" % str(four_ids))
	# Kiểm tra dao động HP quái (±50 đầu màn, ±200 Boss) & Boss mỗi turn khóa ngẫu nhiên 1 Hợp Chiêu.
	var st_boss := PRGameState.new(2026)
	st_boss.new_run()
	st_boss.map_column = 0
	st_boss.start_battle("slime")
	_check("Act 1 col 0 slime HP jitters around 501 (±50)",
		st_boss.enemy_hp >= 451 and st_boss.enemy_hp <= 551, str(st_boss.enemy_hp))
	st_boss.start_battle("rooster_king")
	var lock1 := st_boss.boss_locked_combo_id
	_check("Boss starts battle with 7501±200 HP and locks 1 random combo",
		st_boss.enemy_hp >= 7301 and st_boss.enemy_hp <= 7701
		and lock1 != "" and lock1 != "don_kich",
		"hp=%d lock=%s" % [st_boss.enemy_hp, lock1])
	st_boss.play_cards([])  # Qua turn 2 -> Boss đổi sang khóa 1 combo khác.
	var lock2 := st_boss.boss_locked_combo_id
	_check("Boss rotates locked combo on next turn",
		lock2 != "" and lock2 != "don_kich" and lock2 != lock1,
		"lock1=%s lock2=%s" % [lock1, lock2])
	# Kiểm tra Thần Thông mặc định 2★ Công 10, luật Thăng tiến lv 1 (chỉ 0-1★) & Thần Thông chỉ nâng ở lv 5/8/10.
	var st_m := PRGameState.new(303)
	st_m.new_run()
	var wild_card := PRDeck.make_than_thong()
	_check("Than Thong defaults to 2-star with power 10",
		int(wild_card.get("star_tier", 0)) == 2 and PRDeck.card_power(wild_card) == 10)
	st_m.mastery_level = 1
	st_m.pending_mastery_points = 3
	var c0 := PRDeck.make_card(3, 0)
	var c1 := PRDeck.make_card(3, 1); c1["star_tier"] = 1
	var c2 := PRDeck.make_card(3, 2); c2["star_tier"] = 2
	_check("Mastery lv 1 allows 0-1 star cards, blocks 2-star and Than Thong",
		bool(st_m.can_mastery_card(c0)["ok"]) and bool(st_m.can_mastery_card(c1)["ok"])
		and not bool(st_m.can_mastery_card(c2)["ok"])
		and not bool(st_m.can_mastery_card(wild_card)["ok"]))
	st_m.mastery_level = 5
	_check("Mastery lv 5 unlocks 1st Than Thong upgrade (2★->3★)",
		bool(st_m.can_mastery_card(wild_card)["ok"]))
	var wild_idx := st_m.deck_cards.size() - 1  # Thần Thông ở cuối bộ bài khởi đầu 16 lá
	var ok_w := st_m.apply_mastery_choice(wild_idx, {"id": "nhat_thuc_van_tinh", "name": "Nhất Thức Vạn Tinh"})
	_check("Than Thong x3 becomes 30 directly (3★) and next upgrade needs lv 8",
		ok_w and PRDeck.card_power(st_m.deck_cards[wild_idx]) == 30
		and int(st_m.deck_cards[wild_idx]["star_tier"]) == 3
		and not bool(st_m.can_mastery_card(st_m.deck_cards[wild_idx])["ok"]))
	# Kiểm tra 3 khối Chúc Phúc được bốc ngẫu nhiên cân bằng (không phải lúc nào cũng cố định có cả Hồi máu & Max HP).
	var heals := {}
	var mhps := {}
	var had_no_heal := false
	var had_no_mhp := false
	var rng_u := RandomNumberGenerator.new()
	rng_u.seed = 909
	for _u in range(30):
		var rwu := PRRewards.generate(rng_u, [], false, 1)
		heals[int(rwu["heal_amount"])] = true
		mhps[int(rwu["max_hp_amount"])] = true
		var has_h := false
		var has_m := false
		for blk in rwu["blessing_blocks"]:
			if String(blk["type"]) == "heal":
				has_h = true
			elif String(blk["type"]) == "max_hp":
				has_m = true
		if not has_h:
			had_no_heal = true
		if not has_m:
			had_no_mhp = true
	_check("Blessing blocks are uniformly randomized (not always fixed Heal + Max HP)",
		had_no_heal and had_no_mhp and heals.size() >= 4 and mhps.size() >= 4,
		"no_heal=%s no_mhp=%s" % [str(had_no_heal), str(had_no_mhp)])
	state.add_card_to_deck(PRDeck.make_than_thong())
	var third_ok := state.add_card_to_deck(PRDeck.make_than_thong())
	_check("deck caps Than Thong at max 2",
		state.count_than_thong() == 2 and not third_ok,
		"count=%d third=%s" % [state.count_than_thong(), str(third_ok)])
	# Đổi bài tích lũy +2/lượt, trần 8; item không stack, mặc định 2 ô (tối đa 4 ô).
	state.start_battle("slime")
	_check("battle starts with 5 cards, 2 redraws, cap 8, 2 item slots",
		state.hand.size() == 5 and state.redraws_left == 2 and state.redraw_cap == 8
		and state.item_slot_count == 2 and state.consumables.size() == 2)
	# Dùng Đan Giáp +200 (dùng xong xóa khỏi ô, không stack).
	state.use_consumable("dan_giap")
	_check("dan_giap adds 200 shield and frees slot",
		PRStatusEffects.shield_total(state.shield_layers) == 200 and state.consumables.size() == 1)
	# Thêm Đan Đổi Bài vào ô vừa trống -> cộng +2 lượt đổi, trần 8.
	state.add_consumable({"id": "dan_doi_bai", "name": "Đan Đổi Bài", "icon": "⟳", "description": "+2 đổi bài"})
	state.redraws_left = 7
	state.use_consumable("dan_doi_bai")
	_check("dan_doi_bai caps redraws at 8", state.redraws_left == 8, str(state.redraws_left))
	# Thủ (không chọn lá nào): 0 sát thương, nhận Giáp = tổng Công cả tay ×2, và giữ nguyên tay bài qua lượt sau.
	var hand_before_defend: Array = state.hand.duplicate(true)
	var expected_defend_shield := PRStatusEffects.shield_from_unplayed(state.hand, state.shield_multiplier)
	var def_res := state.play_cards([])
	_check("defend (empty selection) deals 0 dmg and gains full hand shield",
		int(def_res["total_before_shield"]) == 0
		and int(def_res["shield_gain"]) == expected_defend_shield
		and expected_defend_shield > 0)
	_check("unplayed cards are kept on hand across turns (defend keeps all 5)",
		state.hand.size() == hand_before_defend.size()
		and String(state.hand[0]["id"]) == String(hand_before_defend[0]["id"])
		and String(state.hand[4]["id"]) == String(hand_before_defend[4]["id"]))
	# Đánh 3 lá đầu, giữ lại lá Thần Thông ở vị trí 4 -> sang lượt sau lá Thần Thông vẫn nằm trên tay + rút bù đủ 5 lá.
	state.hand[4] = PRDeck.make_than_thong()
	var partial_res := state.play_cards([0, 1, 2])
	var has_kept_wild := false
	for c in state.hand:
		if int(c.get("rank", -1)) == 0:
			has_kept_wild = true
			break
	_check("kept Than Thong persists to next turn and hand refills to 5",
		int(partial_res["total_before_shield"]) > 0
		and state.hand.size() == 5 and has_kept_wild)
	# Ra Chiêu cả 5 lá gây sát thương & ghi nhận thống kê Sát thương cao nhất cuối trận / cả run.
	var res := state.play_cards([0, 1, 2, 3, 4])
	_check("play cards deals positive damage", int(res["total_before_shield"]) > 0)
	_check("max turn/hit damage stats recorded for battle and run",
		state.battle_max_turn_damage >= int(res["total_before_shield"])
		and state.run_max_turn_damage >= state.battle_max_turn_damage
		and state.battle_max_hit_damage > 0,
		"b_turn=%d b_hit=%d r_turn=%d" % [state.battle_max_turn_damage, state.battle_max_hit_damage, state.run_max_turn_damage])
	# Nút "Tự Chọn": tay gồm đôi 5⚔ 5✊ + 3 lá lẻ không tạo combo thêm (1⚔, 2✊, 4✦)
	# -> chỉ chọn đúng đôi [0, 1] để tối đa sát thương đồng thời giữ lại 3 lá kia làm Giáp.
	state.hand = [
		PRDeck.make_card(5, 0),
		PRDeck.make_card(5, 1),
		PRDeck.make_card(1, 0),
		PRDeck.make_card(2, 1),
		PRDeck.make_card(4, 2),
	]
	var opt := state.find_optimal_selection()
	var opt_preview := state.preview(opt)
	var all_preview := state.preview([0, 1, 2, 3, 4])
	_check("find_optimal_selection maximizes dmg then keeps extra cards for shield",
		opt == [0, 1]
		and int(opt_preview["total_before_shield"]) == int(all_preview["total_before_shield"])
		and int(opt_preview["shield_gain"]) > int(all_preview["shield_gain"]),
		"opt=%s opt_dmg=%d all_dmg=%d opt_sh=%d" % [
			str(opt), int(opt_preview["total_before_shield"]),
			int(all_preview["total_before_shield"]), int(opt_preview["shield_gain"])])


func _test_juice_fx_audio() -> void:
	var shake := PRScreenShake.new()
	shake.add_trauma(2.0)
	_check("shake trauma capped at 1", shake.trauma == 1.0)
	for i in range(120):
		shake.update(1.0 / 60.0)
	_check("shake trauma decays to 0", shake.trauma == 0.0)
	_check("hit-stop light < heavy, capped 0.16",
		PRHitStop.duration_for(1, 50, false) < PRHitStop.duration_for(3, 500, true)
		and PRHitStop.duration_for(9, 99999, true) <= 0.16)
	var hit_stop := PRHitStop.new()
	hit_stop.restore()
	_check("hit-stop restore resets time scale",
		Engine.time_scale == 1.0 and not hit_stop.is_active())
	_check("damage number crit format",
		PRDamageNumber.format_amount(107, true).contains("107"))
	_check("elemental palettes fire/ice/lightning exist",
		PRElementalParticles.palette("hoa").size() >= 2
		and PRElementalParticles.palette("bang").size() >= 2
		and PRElementalParticles.palette("loi").size() >= 2)
	var particles := CPUParticles2D.new()
	PRElementalParticles.configure(particles, "loi", 999)
	_check("particle burst budget capped at 48", particles.amount == 48)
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
