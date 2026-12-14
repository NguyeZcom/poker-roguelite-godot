class_name PRHandEvaluator
extends RefCounted
## Nhận diện TẤT CẢ 19 Hợp Chiêu kích hoạt từ các lá đã chọn (hỗ trợ 5/5 và 6/6).
## NGUỒN: docs/he-thong-kiem-quyen-am-khi.md mục 8, 9, 13, 14.
##
## Luật đã chốt:
## - Tính riêng cho MỌI Hợp Chiêu kích hoạt rồi cộng dồn ở PRDamageCalculator.
## - Lá trùng nhau tính Công trong từng Hợp Chiêu nó tham gia.
## - Thần thông (rank=0, Công 10) giữ MỘT thân phận duy nhất trong cả lượt:
##   hệ thống tự thử mọi thân phận (5 thức × 3 vũ khí = 15) và chọn phương án
##   cho tổng sát thương nền cao nhất.
## - Hỗ trợ lá có Thuật thức chuyển đổi (`extra_suits`) tham gia nhiều vũ khí.
## - 4 Hợp Chiêu 6 lá (Tam Kích Liên Hợp, Tam Hoa Song Linh, Hoa Hợp Song Tụ,
##   Lục Đạo Thiên Nguyên) chỉ kích hoạt khi đánh đủ >= 6 lá.

static func evaluate(cards: Array, options: Dictionary = {}) -> Array:
	return evaluate_detailed(cards, options)["combos"]


## Trả về {combos: Array, wild_identities: Dictionary (vị trí lá -> {rank, suit})}.
static func evaluate_detailed(cards: Array, options: Dictionary = {}) -> Dictionary:
	if cards.is_empty():
		return {"combos": [], "wild_identities": {}}
	var wild_positions: Array[int] = []
	for i in range(cards.size()):
		if int(cards[i].get("rank", 0)) == 0:
			wild_positions.append(i)
	if wild_positions.is_empty():
		return {
			"combos": _evaluate_assigned(cards, options),
			"wild_identities": {},
		}

	# Đếm hệ vũ khí đang có trên các lá thường để làm tie-break tự nhiên khi nhiều thân phận bằng điểm.
	var suit_counts := {}
	for i in range(cards.size()):
		if int(cards[i].get("rank", 0)) != 0:
			for s_id in PRDeck.card_suits(cards[i]):
				suit_counts[s_id] = int(suit_counts.get(s_id, 0)) + 1

	var best_combos: Array = []
	var best_score := -1.0
	var best_tie := -1
	var best_identities := {}
	var assignments := _wild_assignments(wild_positions.size())
	for assignment in assignments:
		var assigned := cards.duplicate(true)
		var identities := {}
		var tie_score := 0
		for k in range(wild_positions.size()):
			var pos := wild_positions[k]
			var r := int(assignment[k][0])
			var s := int(assignment[k][1])
			assigned[pos]["rank"] = r
			assigned[pos]["suit"] = s
			identities[pos] = {"rank": r, "suit": s}
			tie_score += int(suit_counts.get(s, 0))
		var result := _evaluate_assigned(assigned, options)
		var score := _base_score(result)
		if score > best_score + 0.0001 or (absf(score - best_score) <= 0.0001 and tie_score > best_tie):
			best_score = score
			best_tie = tie_score
			best_combos = result
			best_identities = identities
	return {
		"combos": best_combos,
		"wild_identities": best_identities,
	}


static func _wild_assignments(count: int) -> Array:
	var out: Array = [[]]
	for _n in range(count):
		var next: Array = []
		for partial in out:
			for rank in [1, 2, 3, 4, 5]:
				for suit in range(PRDeck.WEAPON_COUNT):
					var extended: Array = partial.duplicate()
					extended.append([rank, suit])
					next.append(extended)
		out = next
	return out


static func _base_score(combos: Array) -> float:
	var total := 0.0
	for combo in combos:
		total += (float(combo["base_points"]) + float(combo["card_points"])) * float(combo["base_mult"])
	return total


static func _make_instance(combo_id: String, cards: Array, indices: Array) -> Dictionary:
	var data: Dictionary = PRComboData.get_combo(combo_id)
	var pts := 0
	var idx: Array[int] = []
	for i in indices:
		idx.append(int(i))
		pts += PRDeck.card_power(cards[int(i)])
	if combo_id == "don_kich":
		pts = 0  # Trừ khi Lá Đơn Cao; xử lý ở _evaluate_assigned.
	return {
		"id": combo_id,
		"name": data["name"],
		"group": data["group"],
		"base_points": int(data["base_points"]),
		"base_mult": float(data["base_mult"]),
		"card_indices": idx,
		"card_points": pts,
	}


static func _evaluate_assigned(cards: Array, options: Dictionary) -> Array:
	var locked: Array = options.get("locked_ids", [])
	var result: Array = []
	var has_six := cards.size() >= 6

	# Gom lá theo thức (1..5) và theo vũ khí (0..2, có tính extra_suits).
	var by_rank := {}
	var by_suit := {}
	for i in range(cards.size()):
		var rank := int(cards[i]["rank"])
		if not by_rank.has(rank):
			by_rank[rank] = []
		by_rank[rank].append(i)
		for suit in PRDeck.card_suits(cards[i]):
			if not by_suit.has(suit):
				by_suit[suit] = []
			if not by_suit[suit].has(i):
				by_suit[suit].append(i)

	# --- Linh Khí Quy Nguyên (đồng vũ khí) & Liên Kích Khai Diệp (sảnh) ---
	# Quy chuẩn cộng dồn toàn game: Hợp Chiêu bậc cao kích hoạt luôn Hợp Chiêu bậc thấp chứa trong nó.
	var weapon_suit := _preferred_weapon_suit(by_suit)
	var ngu_lien := _lien_thuc_indices(cards, by_rank, [1, 2, 3, 4, 5], weapon_suit)
	var tu_lien := _best_tu_lien_thuc(cards, by_rank, weapon_suit)
	var luc_dao := _dong_vu_khi_indices(cards, by_suit, 6) if has_six else []
	var hon_nguyen := _hon_nguyen_indices(cards, by_suit)
	var ngu_khi := _dong_vu_khi_indices(cards, by_suit, 5)
	var tu_tuong := _dong_vu_khi_indices(cards, by_suit, 4)

	if luc_dao.size() == 6:
		_add(result, locked, _make_instance("luc_dao_thien_nguyen", cards, luc_dao))
	# Tuyệt kỹ 6 lá Linh Khí tối thượng: 6 lá cùng Vũ khí đủ Thức 1..5 kèm 1 hoặc 2 Thần Thông.
	if has_six and luc_dao.size() == 6 and hon_nguyen.size() == 5:
		var wild_in_six := 0
		for ci in luc_dao:
			if String(cards[int(ci)].get("id", "")) == "than_thong":
				wild_in_six += 1
		if wild_in_six >= 2:
			_add(result, locked, _make_instance("luc_nguyen_song_than", cards, luc_dao))
		elif wild_in_six == 1:
			_add(result, locked, _make_instance("luc_nguyen_thon_thien", cards, luc_dao))
	if hon_nguyen.size() == 5:
		_add(result, locked, _make_instance("hon_nguyen_diet_the", cards, hon_nguyen))
	if ngu_khi.size() == 5:
		_add(result, locked, _make_instance("ngu_khi_trieu_nguyen", cards, ngu_khi))
	if tu_tuong.size() == 4:
		_add(result, locked, _make_instance("tu_tuong_binh_nguyen", cards, tu_tuong))

	if ngu_lien.size() == 5:
		_add(result, locked, _make_instance("ngu_lien_thuc", cards, ngu_lien))
	if tu_lien.size() == 4:
		_add(result, locked, _make_instance("tu_lien_thuc", cards, tu_lien))

	# --- Bách Hoa Tụ Hợp & Kích Thổ Sinh Cơ ---
	var ranks_by_count := _ranks_sorted_by_count_then_power(cards, by_rank)
	var luc := _indices_for_count(by_rank, ranks_by_count, 6) if has_six else []
	var ngu := _indices_for_count(by_rank, ranks_by_count, 5)
	var tu := _indices_for_count(by_rank, ranks_by_count, 4)
	var sam_ranks := _ranks_with_min_count(cards, by_rank, 3)
	var pair_ranks := _ranks_with_min_count(cards, by_rank, 2)
	var tam_song_dinh := _tam_hoa_song_dinh_indices(cards, by_rank)
	var hoa_song_tu := _hoa_hop_song_tu_indices(cards, by_rank) if has_six else []
	var tam_song_linh := _tam_hoa_song_linh_indices(cards, by_rank) if has_six else []

	# Bách Hoa Tụ Hợp (bậc cao kích hoạt bậc thấp chứa trong nó)
	if luc.size() >= 6:
		_add(result, locked, _make_instance("van_hoa_phan_thien", cards, _best_n_of_rank(cards, luc, 6)))
	if hoa_song_tu.size() == 6:
		_add(result, locked, _make_instance("hoa_hop_song_tu", cards, hoa_song_tu))
	if tam_song_linh.size() == 6:
		_add(result, locked, _make_instance("tam_hoa_song_linh", cards, tam_song_linh))
	if ngu.size() >= 5:
		_add(result, locked, _make_instance("ngu_hoa_bach_hop", cards, _best_n_of_rank(cards, ngu, 5)))
	if tu.size() >= 4:
		_add(result, locked, _make_instance("tu_hoa_hop_tu", cards, _best_n_of_rank(cards, tu, 4)))
	if tam_song_dinh.size() == 5:
		_add(result, locked, _make_instance("tam_hoa_song_dinh", cards, tam_song_dinh))
	if not sam_ranks.is_empty():
		var best_sam := _best_n_of_rank(cards, by_rank[sam_ranks[0]], 3)
		_add(result, locked, _make_instance("tam_hoa_tu_dinh", cards, best_sam))

	# Kích Thổ Sinh Cơ (3 đôi / 2 đôi / 1 đôi)
	if has_six and pair_ranks.size() >= 3:
		var three_pairs: Array = []
		three_pairs.append_array(_best_n_of_rank(cards, by_rank[pair_ranks[0]], 2))
		three_pairs.append_array(_best_n_of_rank(cards, by_rank[pair_ranks[1]], 2))
		three_pairs.append_array(_best_n_of_rank(cards, by_rank[pair_ranks[2]], 2))
		_add(result, locked, _make_instance("tam_kich_lien_hop", cards, three_pairs))
	if pair_ranks.size() >= 2:
		var two_pairs: Array = []
		two_pairs.append_array(_best_n_of_rank(cards, by_rank[pair_ranks[0]], 2))
		two_pairs.append_array(_best_n_of_rank(cards, by_rank[pair_ranks[1]], 2))
		_add(result, locked, _make_instance("song_kich_hop", cards, two_pairs))
	elif tu.size() >= 4:
		# 4 lá cùng thức tự chứa 2 cặp (Tứ Hoa Hợp Tụ kích luôn Song Kích Hợp).
		_add(result, locked, _make_instance("song_kich_hop", cards, _best_n_of_rank(cards, tu, 4)))
	if not pair_ranks.is_empty():
		var one_pair := _best_n_of_rank(cards, by_rank[pair_ranks[0]], 2)
		_add(result, locked, _make_instance("song_kich", cards, one_pair))

	if result.is_empty():
		# Đơn Kích: chỉ khi không kích Hợp Chiêu nào khác.
		var best_i := 0
		for i in range(cards.size()):
			if PRDeck.card_power(cards[i]) > PRDeck.card_power(cards[best_i]):
				best_i = i
		var don := _make_instance("don_kich", cards, [best_i])
		if bool(options.get("la_don_cao", false)):
			don["card_points"] = PRDeck.card_power(cards[best_i])
		_add(result, locked, don)
	return result


static func _add(result: Array, locked: Array, instance: Dictionary) -> void:
	if locked.has(instance["id"]):
		return
	result.append(instance)


static func _is_all_five_ranks(cards: Array, indices: Array) -> bool:
	var seen := {}
	for i in indices:
		seen[int(cards[int(i)]["rank"])] = true
	return seen.has(1) and seen.has(2) and seen.has(3) and seen.has(4) and seen.has(5)


static func _best_n_of_rank(cards: Array, indices: Array, n: int,
		preferred_suit: int = -1) -> Array:
	var sorted := indices.duplicate()
	sorted.sort_custom(func(a, b):
		var pa := PRDeck.card_power(cards[a])
		var pb := PRDeck.card_power(cards[b])
		if pa != pb:
			return pa > pb
		var a_pref := preferred_suit >= 0 and PRDeck.card_suits(cards[a]).has(preferred_suit)
		var b_pref := preferred_suit >= 0 and PRDeck.card_suits(cards[b]).has(preferred_suit)
		return a_pref and not b_pref)
	return sorted.slice(0, mini(n, sorted.size()))


static func _preferred_weapon_suit(by_suit: Dictionary) -> int:
	var best_suit := -1
	var best_count := 3
	for suit in by_suit.keys():
		if by_suit[suit].size() > best_count:
			best_count = by_suit[suit].size()
			best_suit = int(suit)
	return best_suit


static func _ranks_sorted_by_count_then_power(cards: Array, by_rank: Dictionary) -> Array:
	var ranks: Array = by_rank.keys()
	ranks.sort_custom(func(a, b):
		if by_rank[a].size() != by_rank[b].size():
			return by_rank[a].size() > by_rank[b].size()
		return _sum_top_power(cards, by_rank[a], by_rank[a].size()) \
			> _sum_top_power(cards, by_rank[b], by_rank[b].size()))
	return ranks


static func _ranks_with_min_count(cards: Array, by_rank: Dictionary, min_count: int) -> Array:
	var out: Array = []
	for rank in by_rank.keys():
		if by_rank[rank].size() >= min_count:
			out.append(rank)
	out.sort_custom(func(a, b):
		var pa := _sum_top_power(cards, by_rank[a], min_count)
		var pb := _sum_top_power(cards, by_rank[b], min_count)
		if pa != pb:
			return pa > pb
		return int(a) > int(b))
	return out


static func _sum_top_power(cards: Array, indices: Array, n: int) -> int:
	var best := _best_n_of_rank(cards, indices, n)
	var total := 0
	for i in best:
		total += PRDeck.card_power(cards[int(i)])
	return total


static func _indices_for_count(by_rank: Dictionary, ranks: Array, count: int) -> Array:
	for rank in ranks:
		if by_rank[rank].size() >= count:
			return by_rank[rank].duplicate()
	return []


static func _tam_hoa_song_dinh_indices(cards: Array, by_rank: Dictionary) -> Array:
	var best: Array = []
	var best_points := -1
	for sam_rank in by_rank.keys():
		if by_rank[sam_rank].size() < 3:
			continue
		for pair_rank in by_rank.keys():
			if pair_rank == sam_rank or by_rank[pair_rank].size() < 2:
				continue
			var indices: Array = []
			indices.append_array(_best_n_of_rank(cards, by_rank[sam_rank], 3))
			indices.append_array(_best_n_of_rank(cards, by_rank[pair_rank], 2))
			var pts := 0
			for i in indices:
				pts += PRDeck.card_power(cards[int(i)])
			if pts > best_points:
				best_points = pts
				best = indices
	return best


static func _hoa_hop_song_tu_indices(cards: Array, by_rank: Dictionary) -> Array:
	var best: Array = []
	var best_points := -1
	for quad_rank in by_rank.keys():
		if by_rank[quad_rank].size() < 4:
			continue
		for pair_rank in by_rank.keys():
			if pair_rank == quad_rank or by_rank[pair_rank].size() < 2:
				continue
			var indices: Array = []
			indices.append_array(_best_n_of_rank(cards, by_rank[quad_rank], 4))
			indices.append_array(_best_n_of_rank(cards, by_rank[pair_rank], 2))
			var pts := 0
			for i in indices:
				pts += PRDeck.card_power(cards[int(i)])
			if pts > best_points:
				best_points = pts
				best = indices
	return best


static func _tam_hoa_song_linh_indices(cards: Array, by_rank: Dictionary) -> Array:
	var sam_ranks := _ranks_with_min_count(cards, by_rank, 3)
	if sam_ranks.size() < 2:
		return []
	var indices: Array = []
	indices.append_array(_best_n_of_rank(cards, by_rank[sam_ranks[0]], 3))
	indices.append_array(_best_n_of_rank(cards, by_rank[sam_ranks[1]], 3))
	return indices


static func _lien_thuc_indices(cards: Array, by_rank: Dictionary, sequence: Array,
		preferred_suit: int = -1) -> Array:
	var indices: Array = []
	for rank in sequence:
		if not by_rank.has(rank):
			return []
		indices.append(_best_n_of_rank(cards, by_rank[rank], 1, preferred_suit)[0])
	return indices


static func _best_tu_lien_thuc(cards: Array, by_rank: Dictionary,
		preferred_suit: int = -1) -> Array:
	var best: Array = []
	var best_points := -1
	for sequence in [[1, 2, 3, 4], [2, 3, 4, 5]]:
		var indices := _lien_thuc_indices(cards, by_rank, sequence, preferred_suit)
		if indices.size() != 4:
			continue
		var pts := 0
		for i in indices:
			pts += PRDeck.card_power(cards[int(i)])
		if pts > best_points:
			best_points = pts
			best = indices
	return best


static func _dong_vu_khi_indices(cards: Array, by_suit: Dictionary, count: int) -> Array:
	var best: Array = []
	var best_points := -1
	for suit in by_suit.keys():
		if by_suit[suit].size() < count:
			continue
		var indices := _best_n_of_rank(cards, by_suit[suit], count)
		var pts := 0
		for i in indices:
			pts += PRDeck.card_power(cards[int(i)])
		if pts > best_points:
			best_points = pts
			best = indices
	return best


## Tìm 5 lá cùng 1 vũ khí và đủ cả 5 Thức (1..5) có tổng Công cao nhất (kể cả khi cầm 6 lá).
static func _hon_nguyen_indices(cards: Array, by_suit: Dictionary) -> Array:
	var best: Array = []
	var best_power := -1
	for suit in by_suit.keys():
		var suit_indices: Array = by_suit[suit]
		if suit_indices.size() < 5:
			continue
		var by_r := {}
		for idx in suit_indices:
			var r := int(cards[int(idx)]["rank"])
			if r >= 1 and r <= 5:
				if not by_r.has(r) or PRDeck.card_power(cards[int(idx)]) > PRDeck.card_power(cards[int(by_r[r])]):
					by_r[r] = int(idx)
		if by_r.size() == 5:
			var picked: Array = []
			var power := 0
			for r in [1, 2, 3, 4, 5]:
				var ci := int(by_r[r])
				picked.append(ci)
				power += PRDeck.card_power(cards[ci])
			if power > best_power:
				best_power = power
				best = picked
	return best


## Icon nhóm của từng lá: lá thuộc bao nhiêu Hợp Chiêu thì hiện đủ bấy nhiêu icon nhóm.
static func groups_per_card(combos: Array, card_count: int) -> Dictionary:
	var out := {}
	for i in range(card_count):
		out[i] = []
	for combo in combos:
		for i in combo["card_indices"]:
			if not out[i].has(combo["group"]):
				out[i].append(combo["group"])
	return out
