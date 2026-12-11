class_name PREnemies
extends RefCounted
## Quái / Boss dí dỏm. Tên và thứ tự màn: yêu cầu của Ngài.
## Số HP/sát thương dưới đây lấy từ bản web, cân bằng sẽ chỉnh sau.
## Intent: danh sách bước dự định, bấm vào quái xem 5 bước kế tiếp.

const ENEMIES := {
	"slime": {
		"name": "Slime Háu Ăn", "max_hp": 380, "tier": "monster",
		"intent": [
			{"kind": "attack", "amount": 16},
			{"kind": "attack", "amount": 16},
			{"kind": "heal", "amount": 50},
			{"kind": "attack", "amount": 20},
			{"kind": "attack", "amount": 16},
		],
		"speech": "Cho ta xin miếng bánh!",
	},
	"knight": {
		"name": "Hiệp Sĩ Quên Khiên", "max_hp": 560, "tier": "monster",
		"intent": [
			{"kind": "shield", "amount": 70},
			{"kind": "attack", "amount": 22},
			{"kind": "attack", "amount": 22},
			{"kind": "shield", "amount": 50},
			{"kind": "attack", "amount": 28},
		],
		"speech": "Khiên của ta đâu rồi?!",
	},
	"witch": {
		"name": "Phù Thủy Bánh Kẹo", "max_hp": 640, "tier": "monster",
		"intent": [
			{"kind": "attack", "amount": 24},
			{"kind": "element", "element": "hoa", "amount": 2},
			{"kind": "attack", "amount": 24},
			{"kind": "heal", "amount": 60},
			{"kind": "attack", "amount": 30},
		],
		"speech": "Ăn kẹo rồi ngủ luôn nhé!",
	},
	"mushroom_lord": {
		"name": "Nấm Chúa Ngáo Ngơ", "max_hp": 760, "tier": "elite",
		"intent": [
			{"kind": "attack", "amount": 28},
			{"kind": "shield", "amount": 60},
			{"kind": "attack", "amount": 32},
			{"kind": "element", "element": "bang", "amount": 2},
			{"kind": "attack", "amount": 36},
		],
		"speech": "Ta là chúa... ủa, ta là ai?",
	},
	"rooster_king": {
		"name": "Vua Gà Gáy Sớm", "max_hp": 1100, "tier": "boss",
		"intent": [
			{"kind": "attack", "amount": 32},
			{"kind": "attack", "amount": 36},
			{"kind": "shield", "amount": 80},
			{"kind": "attack", "amount": 44},
			{"kind": "element", "element": "loi", "amount": 2},
		],
		"speech": "Ò ó o! Dậy đánh bài nào!",
	},
}

const MONSTER_POOL: Array[String] = ["slime", "knight", "witch"]
const ELITE_POOL: Array[String] = ["mushroom_lord"]
const BOSS_ID := "rooster_king"


static func get_enemy(enemy_id: String) -> Dictionary:
	return ENEMIES.get(enemy_id, {}).duplicate(true)


static func intent_label(step: Dictionary) -> String:
	match String(step.get("kind", "")):
		"attack":
			return "⚔ Sắp tấn công • %d sát thương" % int(step["amount"])
		"shield":
			return "Sắp dùng giáp +%d" % int(step["amount"])
		"heal":
			return "Sắp hồi %d HP" % int(step["amount"])
		"element":
			return "Sắp gây %s x%d" % [PRStatusEffects.ELEMENT_NAMES.get(
				String(step["element"]), String(step["element"])), int(step["amount"])]
	return "Sắp hành động"
