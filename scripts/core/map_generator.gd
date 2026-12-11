class_name PRMapGenerator
extends RefCounted
## Bản đồ cây rẽ nhánh đi ngang, 11 cột tới Boss cuối map.
## NGUỒN: yêu cầu của Ngài (changelog mục 31).
## Node: quái / quái tinh anh / event / thương nhân / campaign /
##       rương (cổ vật) / tượng (cổ ngữ) / boss.
## Một lộ trình có 5-7 trận đánh (quái + tinh anh + boss), chỉnh sau.
##
## Cách bảo đảm số trận: kiểu cột cố định dưới đây cho lộ trình
## ít nhất 6 trận, nhiều nhất 7 trận, dù chọn nhánh nào.
## Mỗi node nối tới mọi node ở cột kế tiếp (không có node mồ côi).

const NODE_TYPES := ["monster", "elite", "event", "merchant",
	"campaign", "chest", "statue", "boss"]
const NODE_NAMES := {
	"monster": "Quái",
	"elite": "Quái tinh anh",
	"event": "Sự kiện",
	"merchant": "Thương nhân",
	"campaign": "Campaign",
	"chest": "Rương (cổ vật)",
	"statue": "Tượng (cổ ngữ)",
	"boss": "Boss",
}
const BATTLE_TYPES := ["monster", "elite", "boss"]
const COLUMN_COUNT := 11

## Kiểu node cho phép ở từng cột 0..10.
const COLUMN_TYPES := [
	["monster"],
	["monster", "event"],
	["chest", "statue", "event"],
	["elite", "monster"],
	["merchant", "event", "campaign"],
	["monster", "elite"],
	["chest", "statue", "event"],
	["monster", "elite"],
	["merchant", "campaign", "event"],
	["monster", "elite"],
	["boss"],
]


## Sinh map: trả về {columns: Array[Array[Dictionary]], column_count}
## Mỗi node: {id, column, row, type, next_ids: Array[String]}
static func generate(rng: RandomNumberGenerator) -> Dictionary:
	var columns: Array = []
	for column in range(COLUMN_COUNT):
		var allowed: Array = COLUMN_TYPES[column]
		var node_count := 1
		if column > 0 and column < COLUMN_COUNT - 1:
			node_count = rng.randi_range(2, 3)
		var nodes: Array = []
		for row in range(node_count):
			var node_type: String = allowed[rng.randi_range(0, allowed.size() - 1)]
			# Cột nhiều node thì cố gắng không trùng kiểu hết.
			if node_count > 1 and allowed.size() > 1 and row < allowed.size():
				node_type = allowed[(row + rng.randi_range(0, allowed.size() - 1)) % allowed.size()]
			nodes.append({
				"id": "c%d_r%d" % [column, row],
				"column": column,
				"row": row,
				"type": node_type,
				"next_ids": [],
			})
		columns.append(nodes)
	for column in range(COLUMN_COUNT - 1):
		for node in columns[column]:
			var next_ids: Array[String] = []
			for next_node in columns[column + 1]:
				next_ids.append(String(next_node["id"]))
			node["next_ids"] = next_ids
	return {"columns": columns, "column_count": COLUMN_COUNT}


static func is_battle(node_type: String) -> bool:
	return BATTLE_TYPES.has(node_type)


## Đếm trận ít nhất / nhiều nhất trên mọi lộ trình (để test cân bằng).
static func route_battle_range(map_data: Dictionary) -> Dictionary:
	var columns: Array = map_data["columns"]
	var min_battles := 999
	var max_battles := 0
	# Duyệt mọi đường đi: mỗi cột chọn 1 node.
	var paths: Array = [[]]
	for column in range(columns.size()):
		var next_paths: Array = []
		for path in paths:
			for node in columns[column]:
				var extended: Array = path.duplicate()
				extended.append(node)
				next_paths.append(extended)
		paths = next_paths
	for path in paths:
		var battles := 0
		for node in path:
			if is_battle(String(node["type"])):
				battles += 1
		min_battles = mini(min_battles, battles)
		max_battles = maxi(max_battles, battles)
	return {"min": min_battles, "max": max_battles, "path_count": paths.size()}
