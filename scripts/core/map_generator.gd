class_name PRMapGenerator
extends RefCounted
## Bản đồ cây rẽ nhánh 3 màn — NGUỒN: docs/he-thong-kiem-quyen-am-khi.md mục 11.
## - Màn 1: 9 nút · Màn 2: 12 nút · Màn 3: 15 nút.
## - Ít nhất 3 đường chính, ngã rẽ 3–4 nhánh, không lựa chọn giả.
## - Tinh anh luôn tùy chọn (không chặn đường duy nhất), tối đa 2 ở Màn 1.
## - Sự kiện nhét trên đường đi; Chợ đen (bài) tách riêng Cửa hàng (item/cổ vật).
## - Màn 1 một đường đi: 4–5 quái thường, 0–2 tinh anh tùy chọn, sự kiện, Chợ đen, trại, Boss 1.

const NODE_TYPES := [
	"monster", "elite", "event", "black_market",
	"shop", "camp", "chest", "statue", "arena", "boss",
]
const NODE_NAMES := {
	"monster": "Quái",
	"elite": "Tinh anh",
	"event": "Sự kiện",
	"black_market": "Chợ đen",
	"shop": "Cửa hàng",
	"camp": "Trại",
	"chest": "Rương",
	"statue": "Tượng võ học",
	"arena": "Luyện võ trường",
	"boss": "Trùm Ải",
}
const BATTLE_TYPES := ["monster", "elite", "boss"]
const ACT_COLUMN_COUNTS := {1: 9, 2: 12, 3: 15}
const ACT_MAX_ELITES := {1: 2, 2: 3, 3: 4}

## Cấu trúc 9 cột chuẩn Màn 1 (mọi cột giữa có 3 nhánh khác loại, không lựa chọn giả,
## Tinh anh chỉ ở nhánh tùy chọn, ít nhất 1 nhánh thường song song).
const ACT1_LAYOUT := [
	["monster"],                              # Cột 1: Quái mở màn
	["monster", "event", "monster"],          # Cột 2: 3 nhánh
	["monster", "elite", "black_market"],     # Cột 3: Tinh anh tùy chọn #1 / Chợ đen / Quái
	["event", "monster", "shop"],             # Cột 4: Sự kiện / Quái / Cửa hàng
	["monster", "chest", "monster"],          # Cột 5: Quái / Rương / Quái
	["monster", "elite", "statue"],           # Cột 6: Tinh anh tùy chọn #2 / Tượng / Quái
	["monster", "black_market", "event"],     # Cột 7: Quái / Chợ đen / Sự kiện
	["camp", "camp", "shop"],                 # Cột 8: Trại trước Boss (không hội tụ 1 nút)
	["boss"],                                 # Cột 9: Boss 1
]


static func column_count_for_act(act: int) -> int:
	return int(ACT_COLUMN_COUNTS.get(act, 9))


## Sinh bản đồ cho màn `act` (mặc định Màn 1 = 9 nút).
static func generate(rng: RandomNumberGenerator, act: int = 1) -> Dictionary:
	var col_count := column_count_for_act(act)
	var columns: Array = []
	for column in range(col_count):
		var row_types: Array = _types_for_column(act, column, col_count, rng)
		var nodes: Array = []
		for row in range(row_types.size()):
			nodes.append({
				"id": "c%d_r%d" % [column, row],
				"column": column,
				"row": row,
				"type": String(row_types[row]),
				"next_ids": [],
			})
		columns.append(nodes)

	# Nối đường: mỗi nút nối sang tối thiểu 1 nút gần nhất ở cột sau, không có nút mồ côi.
	for column in range(col_count - 1):
		var cur: Array = columns[column]
		var nxt: Array = columns[column + 1]
		for node in cur:
			var next_ids: Array[String] = []
			for next_node in nxt:
				next_ids.append(String(next_node["id"]))
			node["next_ids"] = next_ids
	return {
		"act": act,
		"columns": columns,
		"column_count": col_count,
	}


static func _types_for_column(act: int, column: int, col_count: int,
		rng: RandomNumberGenerator) -> Array:
	if act == 1 and column < ACT1_LAYOUT.size():
		var base: Array = ACT1_LAYOUT[column].duplicate()
		if base.size() == 3 and column > 0 and column < col_count - 1:
			# Xáo nhẹ thứ tự hàng để bản đồ mỗi run khác vị trí nhưng giữ nguyên tỉ lệ.
			var shift := rng.randi_range(0, 2)
			return [base[shift % 3], base[(shift + 1) % 3], base[(shift + 2) % 3]]
		return base
	if column == 0:
		return ["monster"]
	if column == col_count - 1:
		return ["boss"]
	if column == col_count - 2:
		return ["camp", "camp", "shop"]
	var pools := [
		["monster", "event", "black_market"],
		["monster", "elite", "shop"],
		["monster", "chest", "statue"],
		["monster", "arena", "event"],
	]
	return pools[column % pools.size()]


static func is_battle(node_type: String) -> bool:
	return BATTLE_TYPES.has(node_type)


static func count_elites(map_data: Dictionary) -> int:
	var total := 0
	for col in map_data["columns"]:
		for node in col:
			if String(node["type"]) == "elite":
				total += 1
	return total


## Đếm trận ít nhất / nhiều nhất trên các lộ trình mẫu.
static func route_battle_range(map_data: Dictionary) -> Dictionary:
	var columns: Array = map_data["columns"]
	var min_b := 0
	var max_b := 0
	for col in columns:
		var has_battle := false
		var has_non_battle := false
		for node in col:
			if is_battle(String(node["type"])):
				has_battle = true
			else:
				has_non_battle = true
		if has_battle and not has_non_battle:
			min_b += 1
		if has_battle:
			max_b += 1
	return {"min": min_b, "max": max_b}
