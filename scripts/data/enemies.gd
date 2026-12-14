class_name PREnemies
extends RefCounted
## Quái / Boss Màn 1 — thang độ khó cao (cập nhật 2026-12-14: giữ Boss cuối ×4 HP = 7.600, cân chỉnh dmg mục tiêu 10–30% winrate).
## Thang số Màn 1 (người chơi 2001 HP):
## - Quái thường: 1.200–1.650 HP, sát thương 78–126 / lượt (EXP 20).
## - Tinh anh:    3.400 HP, sát thương 142–188 / lượt (EXP 60).
## - Boss 1:      7.600 HP (×4 so với 1.900 cũ), sát thương 192–250 / lượt (EXP 80).

const ENEMIES := {
	"slime": {
		"name": "Slime Háu Ăn", "max_hp": 1200, "tier": "monster", "exp": 20,
		"intent": [
			{"kind": "attack", "amount": 78},
			{"kind": "attack", "amount": 92},
			{"kind": "heal", "amount": 135},
			{"kind": "attack", "amount": 108},
			{"kind": "attack", "amount": 86},
		],
		"speech": "Cho ta xin miếng bánh!",
	},
	"knight": {
		"name": "Hiệp Sĩ Quên Khiên", "max_hp": 1450, "tier": "monster", "exp": 20,
		"intent": [
			{"kind": "shield", "amount": 155},
			{"kind": "attack", "amount": 94},
			{"kind": "attack", "amount": 110},
			{"kind": "shield", "amount": 135},
			{"kind": "attack", "amount": 120},
		],
		"speech": "Khiên của ta đâu rồi?!",
	},
	"witch": {
		"name": "Phù Thủy Bánh Kẹo", "max_hp": 1650, "tier": "monster", "exp": 20,
		"intent": [
			{"kind": "attack", "amount": 90},
			{"kind": "element", "element": "hoa", "amount": 2},
			{"kind": "attack", "amount": 105},
			{"kind": "heal", "amount": 165},
			{"kind": "attack", "amount": 126},
		],
		"speech": "Ăn kẹo rồi ngủ luôn nhé!",
	},
	"mushroom_lord": {
		"name": "Nấm Chúa Ngáo Ngơ", "max_hp": 3400, "tier": "elite", "exp": 60,
		"intent": [
			{"kind": "attack", "amount": 142},
			{"kind": "shield", "amount": 195},
			{"kind": "attack", "amount": 166},
			{"kind": "element", "element": "bang", "amount": 2},
			{"kind": "attack", "amount": 188},
		],
		"speech": "Ta là chúa... ủa, ta là ai?",
	},
	"rooster_king": {
		"name": "Vua Gà Gáy Sớm", "max_hp": 7600, "tier": "boss", "exp": 80,
		"intent": [
			{"kind": "attack", "amount": 192},
			{"kind": "attack", "amount": 220},
			{"kind": "shield", "amount": 270},
			{"kind": "attack", "amount": 250},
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
