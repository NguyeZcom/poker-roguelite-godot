class_name PRHandEvaluator
extends RefCounted
## Nhận diện TẤT CẢ combo kích hoạt từ các lá đã chọn.
## NGUỒN: yêu cầu của Ngài (docs/design.md mục 3.3).
##
## Luật chồng combo (chốt 2026-12-11, thay cho "chỉ lấy combo cao nhất"):
## - Tính riêng cho MỌI combo kích hoạt rồi cộng lại ở PRDamageCalculator.
## - Lá trùng nhau tính điểm trong từng combo nó tham gia.
## - Chỉ lá nằm trong combo mới tính điểm lá.
## - Trong một nhóm chỉ lấy bậc cao nhất của nhóm đó cho Sảnh và Thùng
##   (Sảnh 5 không cộng thêm Sảnh 4; Thùng 5 không cộng thêm Thùng 4).
## - Thùng Phá Sảnh thay cho Sảnh 5 + Thùng 5 của cùng 5 lá đó,
##   nên A♠2♠3♠4♠+Joker = (170+30) x6.5 = 1300 đúng ví dụ gốc.
## - Nhóm Đơn/Đôi: combo cao kích combo thấp chứa trong nó
##   (Tứ Quý -> Sám Cô + Hai Đôi + Đôi; Cù Lũ -> Sám Cô + Hai Đôi + Đôi;
##    Sám Cô -> Đôi; Hai Đôi -> Đôi). Ngũ Quý là bậc cuối, không cộng
##    thêm các bậc Đơn/Đôi thấp hơn.
## - Mậu Thầu chỉ xuất hiện khi không có combo nào khác;
##   điểm lá của nó = 0 trừ khi options["la_don_cao"] = true.
##
## Joker là wild: thử mọi cách gán giá trị A..5 + chất cho từng Joker,
## chọn cách cho tổng sát thương nền cao nhất. Điểm của Joker luôn là 10.
##
## evaluate(cards, options) -> Array[Dictionary], mỗi phần tử:
##   {id, name, group, base_points, base_mult,
##    card_indices: Array[int] (vị trí trong mảng cards đầu vào),
##    card_points: int (tổng điểm các lá trong combo này)}
## options: {locked_ids: Array[String], la_don_cao: bool}


static func evaluate(cards: Array, options: Dictionary = {}) -> Array:
	if cards.is_empty():
		return []
	var joker_positions: Array[int] = []
	for i in range(cards.size()):
		if int(cards[i].get("rank", 0)) == 0:
			joker_positions.append(i)
	if joker_positions.is_empty():
		return _evaluate_assigned(cards, options)
	# Thử mọi cách gán cho Joker (tối đa vài lá Joker nên 20^n vẫn nhẹ).
	var best: Array = []
	var best_score := -1.0
	var assignments := _joker_assignments(joker_positions.size())
	for assignment in assignments:
		var assigned := cards.duplicate(true)
		for k in range(joker_positions.size()):
			var pos := joker_positions[k]
			assigned[pos]["rank"] = assignment[k][0]
			assigned[pos]["suit"] = assignment[k][1]
			# points giữ nguyên 10 cho Joker.
		var result := _evaluate_assigned(assigned, options)
		var score := _base_score(result)
		if score > best_score:
			best_score = score
			best = result
	return best


static func _joker_assignments(count: int) -> Array:
	var out: Array = [[]]
	for _n in range(count):
		var next: Array = []
		for partial in out:
			for rank in [1, 2, 3, 4, 5]:
				for suit in range(4):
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
		pts += int(cards[int(i)]["points"])
	if combo_id == "mau_thau":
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

	# Gom lá theo giá trị và theo chất.
	var by_rank := {}
	var by_suit := {}
	for i in range(cards.size()):
		var rank := int(cards[i]["rank"])
		var suit := int(cards[i]["suit"])
		if not by_rank.has(rank):
			by_rank[rank] = []
		by_rank[rank].append(i)
		if suit >= 0:
			if not by_suit.has(suit):
				by_suit[suit] = []
			by_suit[suit].append(i)

	# --- Sảnh / Thùng / Thùng Phá Sảnh ---
	# Khi điểm bằng nhau, ưu tiên lá cùng chất với thùng để lá đó nằm
	# trong nhiều combo nhất (vd 2♥ trong Thùng 4 + Sảnh 4 + Đôi).
	var flush_suit := _preferred_flush_suit(by_suit)
	var sanh5 := _straight_indices(cards, by_rank, [1, 2, 3, 4, 5], flush_suit)
	var sanh4 := _best_straight4(cards, by_rank, flush_suit)
	var thung5 := _flush_indices(cards, by_suit, 5)
	var thung4 := _flush_indices(cards, by_suit, 4)
	var is_straight_flush := false
	if sanh5.size() == 5 and thung5.size() == 5:
		# Cùng 5 lá vừa là sảnh vừa đồng chất?
		var suit0 := int(cards[sanh5[0]]["suit"])
		is_straight_flush = true
		for i in sanh5:
			if int(cards[i]["suit"]) != suit0:
				is_straight_flush = false
	if is_straight_flush:
		_add(result, locked, _make_instance("thung_pha_sanh", cards, sanh5))
	else:
		if sanh5.size() == 5:
			_add(result, locked, _make_instance("sanh_5", cards, sanh5))
		elif sanh4.size() == 4:
			_add(result, locked, _make_instance("sanh_4", cards, sanh4))
		if thung5.size() == 5:
			_add(result, locked, _make_instance("thung_5", cards, thung5))
		elif thung4.size() == 4:
			_add(result, locked, _make_instance("thung_4", cards, thung4))

	# --- Nhóm Đơn / Đôi + Cù Lũ ---
	var ranks_by_count := _ranks_sorted_by_count_then_points(cards, by_rank)
	var ngu := _indices_for_count(by_rank, ranks_by_count, 5)
	var tu := _indices_for_count(by_rank, ranks_by_count, 4)
	var sam := _indices_for_count(by_rank, ranks_by_count, 3)
	var pairs := _pair_ranks(cards, by_rank)  # các giá trị có >= 2 lá, điểm cao trước
	var cu_lu := _full_house_indices(cards, by_rank)

	if ngu.size() >= 5:
		_add(result, locked, _make_instance("ngu_quy", cards, ngu.slice(0, 5)))
	elif cu_lu.size() == 5:
		_add(result, locked, _make_instance("cu_lu", cards, cu_lu))
		_add_don_doi_ladder(result, locked, cards, by_rank, pairs, sam, true)
	elif tu.size() >= 4:
		_add(result, locked, _make_instance("tu_quy", cards, tu.slice(0, 4)))
		_add_don_doi_ladder(result, locked, cards, by_rank, pairs, sam, true)
	elif sam.size() >= 3:
		_add(result, locked, _make_instance("sam_co", cards, sam.slice(0, 3)))
		_add_doi(result, locked, cards, by_rank, pairs)
	elif pairs.size() >= 2:
		var hai: Array = []
		hai.append_array(_best_n_of_rank(cards, by_rank[pairs[0]], 2))
		hai.append_array(_best_n_of_rank(cards, by_rank[pairs[1]], 2))
		_add(result, locked, _make_instance("hai_doi", cards, hai))
		_add_doi(result, locked, cards, by_rank, pairs)
	elif pairs.size() == 1:
		_add_doi(result, locked, cards, by_rank, pairs)

	if result.is_empty():
		# Mậu Thầu: chỉ khi không kích combo nào khác.
		var best_i := 0
		for i in range(cards.size()):
			if int(cards[i]["points"]) > int(cards[best_i]["points"]):
				best_i = i
		var mau := _make_instance("mau_thau", cards, [best_i])
		if bool(options.get("la_don_cao", false)):
			mau["card_points"] = int(cards[best_i]["points"])
		_add(result, locked, mau)
	return result


static func _add(result: Array, locked: Array, instance: Dictionary) -> void:
	if locked.has(instance["id"]):
		return
	result.append(instance)


## Thang Đơn/Đôi thấp hơn khi đã có Tứ Quý hoặc Cù Lũ:
## Sám Cô + Hai Đôi + Đôi (mỗi loại một lần, lấy lá điểm cao nhất).
static func _add_don_doi_ladder(result: Array, locked: Array, cards: Array,
		by_rank: Dictionary, pairs: Array, sam: Array, include_sam: bool) -> void:
	if include_sam and sam.size() >= 3:
		_add(result, locked, _make_instance("sam_co", cards, sam.slice(0, 3)))
	if pairs.size() >= 2:
		var hai: Array = []
		hai.append_array(_best_n_of_rank(cards, by_rank[pairs[0]], 2))
		hai.append_array(_best_n_of_rank(cards, by_rank[pairs[1]], 2))
		_add(result, locked, _make_instance("hai_doi", cards, hai))
	_add_doi(result, locked, cards, by_rank, pairs)


static func _add_doi(result: Array, locked: Array, cards: Array,
		by_rank: Dictionary, pairs: Array) -> void:
	if pairs.is_empty():
		return
	var indices := _best_n_of_rank(cards, by_rank[pairs[0]], 2)
	_add(result, locked, _make_instance("doi", cards, indices))


static func _best_n_of_rank(cards: Array, indices: Array, n: int,
		preferred_suit: int = -1) -> Array:
	var sorted := indices.duplicate()
	sorted.sort_custom(func(a, b):
		if int(cards[a]["points"]) != int(cards[b]["points"]):
			return int(cards[a]["points"]) > int(cards[b]["points"])
		var a_pref := int(cards[a]["suit"]) == preferred_suit
		var b_pref := int(cards[b]["suit"]) == preferred_suit
		return a_pref and not b_pref)
	return sorted.slice(0, mini(n, sorted.size()))


static func _preferred_flush_suit(by_suit: Dictionary) -> int:
	var best_suit := -1
	var best_count := 3  # Chỉ ưu tiên khi thật sự có thùng 4 trở lên.
	for suit in by_suit.keys():
		if by_suit[suit].size() > best_count:
			best_count = by_suit[suit].size()
			best_suit = int(suit)
	return best_suit


static func _ranks_sorted_by_count_then_points(cards: Array, by_rank: Dictionary) -> Array:
	var ranks: Array = by_rank.keys()
	ranks.sort_custom(func(a, b):
		if by_rank[a].size() != by_rank[b].size():
			return by_rank[a].size() > by_rank[b].size()
		return int(cards[by_rank[a][0]]["points"]) > int(cards[by_rank[b][0]]["points"]))
	return ranks


static func _indices_for_count(by_rank: Dictionary, ranks: Array, count: int) -> Array:
	for rank in ranks:
		if by_rank[rank].size() >= count:
			return by_rank[rank].duplicate()
	return []


static func _pair_ranks(cards: Array, by_rank: Dictionary) -> Array:
	var pairs: Array = []
	for rank in by_rank.keys():
		if by_rank[rank].size() >= 2:
			pairs.append(rank)
	pairs.sort_custom(func(a, b):
		return int(cards[by_rank[a][0]]["points"]) > int(cards[by_rank[b][0]]["points"]))
	return pairs


static func _full_house_indices(cards: Array, by_rank: Dictionary) -> Array:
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
				pts += int(cards[i]["points"])
			if pts > best_points:
				best_points = pts
				best = indices
	return best


static func _straight_indices(cards: Array, by_rank: Dictionary, sequence: Array,
		preferred_suit: int = -1) -> Array:
	var indices: Array = []
	for rank in sequence:
		if not by_rank.has(rank):
			return []
		indices.append(_best_n_of_rank(cards, by_rank[rank], 1, preferred_suit)[0])
	return indices


static func _best_straight4(cards: Array, by_rank: Dictionary,
		preferred_suit: int = -1) -> Array:
	var best: Array = []
	var best_points := -1
	for sequence in [[1, 2, 3, 4], [2, 3, 4, 5]]:
		var indices := _straight_indices(cards, by_rank, sequence, preferred_suit)
		if indices.size() != 4:
			continue
		var pts := 0
		for i in indices:
			pts += int(cards[i]["points"])
		if pts > best_points:
			best_points = pts
			best = indices
	return best


static func _flush_indices(cards: Array, by_suit: Dictionary, count: int) -> Array:
	var best: Array = []
	var best_points := -1
	for suit in by_suit.keys():
		if by_suit[suit].size() < count:
			continue
		var indices := _best_n_of_rank(cards, by_suit[suit], count)
		var pts := 0
		for i in indices:
			pts += int(cards[i]["points"])
		if pts > best_points:
			best_points = pts
			best = indices
	return best


## Icon nhóm của từng lá: lá thuộc bao nhiêu combo thì hiện đủ bấy nhiêu
## icon (lỗi đã sửa ở bản web 2026-12-11, giữ nguyên luật ở đây).
## Trả về Dictionary: vị trí lá -> Array[String] các group.
static func groups_per_card(combos: Array, card_count: int) -> Dictionary:
	var out := {}
	for i in range(card_count):
		out[i] = []
	for combo in combos:
		for i in combo["card_indices"]:
			if not out[i].has(combo["group"]):
				out[i].append(combo["group"])
	return out
