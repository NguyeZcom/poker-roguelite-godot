class_name PREnemies
extends RefCounted
## Quái / Boss Màn 1 — cân bằng theo docs/log-gia-lap-man-1.md (2026-12-13).
## Thang số Màn 1 (người chơi 2001 HP):
## - Quái thường: 400–550 HP, sát thương 60–120 / lượt (EXP 20).
## - Tinh anh:    900–1.200 HP, sát thương 150–220 / lượt (EXP 60).
## - Boss 1:      1.600–2.200 HP, sát thương 200–280 / lượt (EXP 80).

const ENEMIES := {
	"slime": {
		"name": "Slime Háu Ăn", "max_hp": 440, "tier": "monster", "exp": 20,
		"intent": [
			{"kind": "attack", "amount": 70},
			{"kind": "attack", "amount": 85},
			{"kind": "heal", "amount": 80},
			{"kind": "attack", "amount": 100},
			{"kind": "attack", "amount": 75},
		],
		"speech": "Cho ta xin miếng bánh!",
	},
	"knight": {
		"name": "Hiệp Sĩ Quên Khiên", "max_hp": 500, "tier": "monster", "exp": 20,
		"intent": [
			{"kind": "shield", "amount": 90},
			{"kind": "attack", "amount": 90},
			{"kind": "attack", "amount": 105},
			{"kind": "shield", "amount": 80},
			{"kind": "attack", "amount": 115},
		],
		"speech": "Khiên của ta đâu rồi?!",
	},
	"witch": {
		"name": "Phù Thủy Bánh Kẹo", "max_hp": 540, "tier": "monster", "exp": 20,
		"intent": [
			{"kind": "attack", "amount": 85},
			{"kind": "element", "element": "hoa", "amount": 2},
			{"kind": "attack", "amount": 95},
			{"kind": "heal", "amount": 100},
			{"kind": "attack", "amount": 120},
		],
		"speech": "Ăn kẹo rồi ngủ luôn nhé!",
	},
	"mushroom_lord": {
		"name": "Nấm Chúa Ngáo Ngơ", "max_hp": 1050, "tier": "elite", "exp": 60,
		"intent": [
			{"kind": "attack", "amount": 160},
			{"kind": "shield", "amount": 140},
			{"kind": "attack", "amount": 185},
			{"kind": "element", "element": "bang", "amount": 2},
			{"kind": "attack", "amount": 210},
		],
		"speech": "Ta là chúa... ủa, ta là ai?",
	},
	"rooster_king": {
		"name": "Vua Gà Gáy Sớm", "max_hp": 1900, "tier": "boss", "exp": 80,
		"intent": [
			{"kind": "attack", "amount": 210},
			{"kind": "attack", "amount": 230},
			{"kind": "shield", "amount": 180},
			{"kind": "attack", "amount": 260},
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
