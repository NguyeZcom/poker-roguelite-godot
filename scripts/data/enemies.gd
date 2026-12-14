class_name PREnemies
extends RefCounted
## Quái / Boss Màn 1 — thang độ khó cao (cập nhật 2026-12-14: Boss cuối ×4 HP, scale ngược về đầu màn).
## Thang số Màn 1 (người chơi 2001 HP):
## - Quái thường: 1.200–1.650 HP, sát thương 130–225 / lượt (EXP 20).
## - Tinh anh:    3.400 HP, sát thương 250–330 / lượt (EXP 60).
## - Boss 1:      7.600 HP (×4 so với 1.900 cũ), sát thương 360–460 / lượt (EXP 80).

const ENEMIES := {
	"slime": {
		"name": "Slime Háu Ăn", "max_hp": 1200, "tier": "monster", "exp": 20,
		"intent": [
			{"kind": "attack", "amount": 135},
			{"kind": "attack", "amount": 160},
			{"kind": "heal", "amount": 160},
			{"kind": "attack", "amount": 185},
			{"kind": "attack", "amount": 150},
		],
		"speech": "Cho ta xin miếng bánh!",
	},
	"knight": {
		"name": "Hiệp Sĩ Quên Khiên", "max_hp": 1450, "tier": "monster", "exp": 20,
		"intent": [
			{"kind": "shield", "amount": 180},
			{"kind": "attack", "amount": 165},
			{"kind": "attack", "amount": 195},
			{"kind": "shield", "amount": 160},
			{"kind": "attack", "amount": 210},
		],
		"speech": "Khiên của ta đâu rồi?!",
	},
	"witch": {
		"name": "Phù Thủy Bánh Kẹo", "max_hp": 1650, "tier": "monster", "exp": 20,
		"intent": [
			{"kind": "attack", "amount": 160},
			{"kind": "element", "element": "hoa", "amount": 3},
			{"kind": "attack", "amount": 185},
			{"kind": "heal", "amount": 200},
			{"kind": "attack", "amount": 225},
		],
		"speech": "Ăn kẹo rồi ngủ luôn nhé!",
	},
	"mushroom_lord": {
		"name": "Nấm Chúa Ngáo Ngơ", "max_hp": 3400, "tier": "elite", "exp": 60,
		"intent": [
			{"kind": "attack", "amount": 250},
			{"kind": "shield", "amount": 240},
			{"kind": "attack", "amount": 290},
			{"kind": "element", "element": "bang", "amount": 3},
			{"kind": "attack", "amount": 330},
		],
		"speech": "Ta là chúa... ủa, ta là ai?",
	},
	"rooster_king": {
		"name": "Vua Gà Gáy Sớm", "max_hp": 7600, "tier": "boss", "exp": 80,
		"intent": [
			{"kind": "attack", "amount": 360},
			{"kind": "attack", "amount": 400},
			{"kind": "shield", "amount": 350},
			{"kind": "attack", "amount": 460},
			{"kind": "element", "element": "loi", "amount": 3},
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
