class_name PREnemies
extends RefCounted
## Quái / Boss Màn 1 — thang HP chốt theo tiến trình ải (2026-12-14):
## - Quái thường theo cột bản đồ: 501 -> 751 -> 1201 -> 2001 -> 2501 HP (base Slime 501, Knight 751, Witch 1201).
## - Tinh anh: 3.001 HP (EXP 60).
## - Boss 1:   7.501 HP (EXP 80) — MỖI TURN ngẫu nhiên khóa 1 Hợp Chiêu!

const ACT1_MONSTER_HP_BY_COLUMN: Array[int] = [501, 751, 1201, 2001, 2501, 2501, 2501, 2501]

const ENEMIES := {
	"slime": {
		"name": "Slime Háu Ăn", "max_hp": 501, "tier": "monster", "exp": 20,
		"intent": [
			{"kind": "attack", "amount": 64},
			{"kind": "attack", "amount": 76},
			{"kind": "heal", "amount": 90},
			{"kind": "attack", "amount": 88},
			{"kind": "attack", "amount": 72},
		],
		"speech": "Cho ta xin miếng bánh!",
	},
	"knight": {
		"name": "Hiệp Sĩ Quên Khiên", "max_hp": 751, "tier": "monster", "exp": 20,
		"intent": [
			{"kind": "shield", "amount": 130},
			{"kind": "attack", "amount": 82},
			{"kind": "attack", "amount": 96},
			{"kind": "shield", "amount": 110},
			{"kind": "attack", "amount": 108},
		],
		"speech": "Khiên của ta đâu rồi?!",
	},
	"witch": {
		"name": "Phù Thủy Bánh Kẹo", "max_hp": 1201, "tier": "monster", "exp": 20,
		"intent": [
			{"kind": "attack", "amount": 88},
			{"kind": "element", "element": "hoa", "amount": 2},
			{"kind": "attack", "amount": 104},
			{"kind": "heal", "amount": 150},
			{"kind": "attack", "amount": 122},
		],
		"speech": "Ăn kẹo rồi ngủ luôn nhé!",
	},
	"mushroom_lord": {
		"name": "Nấm Chúa Ngáo Ngơ", "max_hp": 3001, "tier": "elite", "exp": 60,
		"intent": [
			{"kind": "attack", "amount": 145},
			{"kind": "shield", "amount": 195},
			{"kind": "attack", "amount": 168},
			{"kind": "element", "element": "bang", "amount": 2},
			{"kind": "attack", "amount": 192},
		],
		"speech": "Ta là chúa... ủa, ta là ai?",
	},
	"rooster_king": {
		"name": "Vua Gà Gáy Sớm", "max_hp": 7501, "tier": "boss", "exp": 80,
		"intent": [
			{"kind": "attack", "amount": 195},
			{"kind": "attack", "amount": 225},
			{"kind": "shield", "amount": 270},
			{"kind": "attack", "amount": 255},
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
			return "🛡 Sắp dùng giáp +%d" % int(step["amount"])
		"heal":
			return "✚ Sắp hồi %d HP" % int(step["amount"])
		"element":
			return "✦ Sắp gây %s x%d" % [PRStatusEffects.ELEMENT_NAMES.get(
				String(step["element"]), String(step["element"])), int(step["amount"])]
	return "Sắp hành động"
