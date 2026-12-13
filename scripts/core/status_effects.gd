class_name PRStatusEffects
extends RefCounted
## Nguyên tố + chí mạng + Giáp.
## NGUỒN: yêu cầu của Ngài (docs/design.md mục 2.4, 4).
##
## - Băng: giảm dmg gây ra 10%/stack, max 5, -1 mỗi turn.
## - Hỏa: rút 5% HP tối đa mỗi lượt/stack, max 5, -1 mỗi turn.
## - Lôi: chắc chắn xuyên giáp, +10% tỉ lệ chí mạng và
##   +20% sát thương chí mạng/stack, max 5, -1 mỗi turn.
## - % và max stack có thể tăng/giảm bởi cổ vật/cổ ngữ/item:
##   các hằng số dưới đây là mặc định, nơi gọi có thể truyền số khác.
## - Mặc định cả nhân vật lẫn quái: 10% chí mạng, +50% sát thương chí mạng.
## - Giáp chỉ tồn tại 1 turn; kiến trúc mở rộng: hệ số giáp,
##   giữ giáp x turn, giáp sẵn đầu turn.

const MAX_STACKS := 5
const ICE_DAMAGE_REDUCTION_PER_STACK := 0.10
const FIRE_MAX_HP_FRACTION_PER_STACK := 0.05
const LIGHTNING_CRIT_RATE_PER_STACK := 0.10
const LIGHTNING_CRIT_DAMAGE_PER_STACK := 0.20
const DEFAULT_CRIT_RATE := 0.10
const DEFAULT_CRIT_DAMAGE_BONUS := 0.50

const ELEMENTS := ["bang", "hoa", "loi"]
const ELEMENT_NAMES := {"bang": "Băng", "hoa": "Hỏa", "loi": "Lôi"}
const ELEMENT_DESCRIPTIONS := {
	"bang": "Giảm sát thương gây ra 10% mỗi stack. Mất 1 stack mỗi lượt.",
	"hoa": "Mỗi lượt mất 5% HP tối đa mỗi stack. Mất 1 stack mỗi lượt.",
	"loi": "Xuyên giáp. +10% tỉ lệ chí mạng và +20% sát thương chí mạng mỗi stack. Mất 1 stack mỗi lượt.",
}


static func empty_stacks() -> Dictionary:
	return {"bang": 0, "hoa": 0, "loi": 0}


static func add_stacks(stacks: Dictionary, element: String, amount: int,
		max_stacks: int = MAX_STACKS) -> Dictionary:
	var out := stacks.duplicate()
	out[element] = clampi(int(out.get(element, 0)) + amount, 0, max_stacks)
	return out


## Cuối lượt: mọi nguyên tố -1 stack.
static func decay_stacks(stacks: Dictionary) -> Dictionary:
	var out := stacks.duplicate()
	for element in ELEMENTS:
		out[element] = maxi(0, int(out.get(element, 0)) - 1)
	return out


## Sát thương Hỏa đầu lượt, tính theo HP tối đa.
static func fire_tick_damage(stacks: Dictionary, max_hp: int) -> int:
	return int(round(float(max_hp) * FIRE_MAX_HP_FRACTION_PER_STACK
		* float(int(stacks.get("hoa", 0)))))


static func crit_rate(base_rate: float, stacks: Dictionary) -> float:
	return clampf(base_rate + LIGHTNING_CRIT_RATE_PER_STACK
		* float(int(stacks.get("loi", 0))), 0.0, 1.0)


static func crit_damage_bonus(base_bonus: float, stacks: Dictionary) -> float:
	return base_bonus + LIGHTNING_CRIT_DAMAGE_PER_STACK \
		* float(int(stacks.get("loi", 0)))


static func pierces_shield(stacks: Dictionary) -> bool:
	return int(stacks.get("loi", 0)) > 0


## --- Giáp theo lớp có hạn lượt ---
## Mỗi lớp: {amount: int, turns_left: int}. Mặc định 1 turn.
## Mở rộng sau này bằng cổ vật/cổ ngữ/item:
##   shield_multiplier (vd 1.5), shield_duration_bonus (+x turn),
##   shield_at_turn_start (x giáp sẵn đầu mỗi lượt).

static func shield_total(layers: Array) -> int:
	var total := 0
	for layer in layers:
		total += int(layer["amount"])
	return total


static func gain_shield(layers: Array, amount: int, turns: int = 1) -> Array:
	var out := layers.duplicate(true)
	if amount > 0:
		out.append({"amount": amount, "turns_left": maxi(1, turns)})
	return out


## Giáp từ lá không đánh: tổng Công lá không đánh × hệ số giáp (×2 Màn 1, ×3 sau Boss 1, ×5 sau Boss 2).
static func shield_from_unplayed(unplayed_cards: Array, multiplier: float = 2.0) -> int:
	var pts := 0
	for card in unplayed_cards:
		pts += PRDeck.card_power(card)
	return int(round(float(pts) * multiplier))


## Đầu lượt mới: lớp hết hạn biến mất, trả về {layers, expired}.
static func expire_shield(layers: Array) -> Dictionary:
	var kept: Array = []
	var expired := 0
	for layer in layers:
		var left := int(layer["turns_left"]) - 1
		if left <= 0:
			expired += int(layer["amount"])
		else:
			kept.append({"amount": int(layer["amount"]), "turns_left": left})
	return {"layers": kept, "expired": expired}


## Chặn sát thương: trừ lớp sắp hết hạn trước.
## Trả về {layers, absorbed, remaining_damage}.
static func absorb_damage(layers: Array, damage: int, pierce: bool = false) -> Dictionary:
	if pierce or damage <= 0:
		return {"layers": layers.duplicate(true), "absorbed": 0,
			"remaining_damage": maxi(0, damage)}
	var sorted := layers.duplicate(true)
	sorted.sort_custom(func(a, b): return int(a["turns_left"]) < int(b["turns_left"]))
	var remaining := damage
	var absorbed := 0
	for layer in sorted:
		if remaining <= 0:
			break
		var taken := mini(int(layer["amount"]), remaining)
		layer["amount"] = int(layer["amount"]) - taken
		remaining -= taken
		absorbed += taken
	var kept: Array = []
	for layer in sorted:
		if int(layer["amount"]) > 0:
			kept.append(layer)
	return {"layers": kept, "absorbed": absorbed, "remaining_damage": remaining}
