class_name PRDamageCalculator
extends RefCounted
## Tính sát thương — tách riêng, chỉ là số học, dễ test.
## NGUỒN: yêu cầu của Ngài (docs/design.md mục 3.3, 4, 5.3).
##
## Thứ tự áp dụng (chốt):
##   từng combo = (điểm nền + điểm lá trong combo + điểm cộng thêm)
##                x (hệ số nền + hệ số cộng thêm)
##   -> cộng mọi combo
##   -> Tam Hợp (x2/x3/x4/x5 khi kích từ 3 combo, trước giáp)
##   -> Băng của người đánh (giảm % dmg gây ra)
##   -> chí mạng
##   -> trừ Giáp của mục tiêu (trừ khi xuyên giáp nhờ Lôi)
##
## calculate(combos, cards, options) -> Dictionary:
##   lines: từng dòng công thức để preview ở giữa hiển thị
##   subtotal, tam_hop_multiplier, after_tam_hop, after_ice,
##   is_crit, total_before_shield, shield_absorbed, final_damage
##
## options (tất cả tuỳ chọn):
##   point_bonus_by_combo: {combo_id: int}
##   mult_bonus_by_combo:  {combo_id: float}
##   point_bonus_by_group: {group: int}
##   mult_bonus_by_group:  {group: float}
##   card_point_bonus:     {vị trí lá trong cards: int}  (cổ vật theo lá)
##   tam_hop_level:        0..4 (0 = không có, 1 = Song Bội x2, ... 4 = Ngũ Thánh x5)
##   ice_stacks:           stack Băng của người đánh
##   is_crit:              bool (đã tung xúc xắc ở nơi khác, ở đây chỉ tính)
##   crit_damage_bonus:    mặc định 0.5
##   enemy_shield:         Giáp của mục tiêu
##   pierce_shield:        bool (Lôi: chắc chắn xuyên giáp)

const TAM_HOP_MULTIPLIERS := [1, 2, 3, 4, 5]
const TAM_HOP_NAMES := ["", "Tam Hợp Song Bội", "Tam Hợp Tam Liên",
	"Tam Hợp Tứ Phúc", "Tam Hợp Ngũ Thánh"]
const TAM_HOP_TIERS := ["", "green", "purple", "yellow", "rainbow"]
const TAM_HOP_MIN_COMBOS := 3


static func tam_hop_multiplier(level: int, combo_count: int,
		min_combos: int = TAM_HOP_MIN_COMBOS) -> int:
	if level <= 0 or combo_count < min_combos:
		return 1
	return TAM_HOP_MULTIPLIERS[clampi(level, 0, 4)]


static func calculate(combos: Array, _cards: Array, options: Dictionary = {}) -> Dictionary:
	var point_by_combo: Dictionary = options.get("point_bonus_by_combo", {})
	var mult_by_combo: Dictionary = options.get("mult_bonus_by_combo", {})
	var point_by_group: Dictionary = options.get("point_bonus_by_group", {})
	var mult_by_group: Dictionary = options.get("mult_bonus_by_group", {})
	var card_bonus: Dictionary = options.get("card_point_bonus", {})
	var card_mult_entries: Array = options.get("card_category_mult_entries", [])

	var lines: Array = []
	var subtotal := 0.0
	for combo in combos:
		var extra_card_points := 0
		for i in combo["card_indices"]:
			extra_card_points += int(card_bonus.get(i, card_bonus.get(str(i), 0)))
		var point_bonus := int(point_by_combo.get(combo["id"], 0)) \
			+ int(point_by_group.get(combo["group"], 0))
		var mult_bonus := float(mult_by_combo.get(combo["id"], 0.0)) \
			+ float(mult_by_group.get(combo["group"], 0.0))
		for entry in card_mult_entries:
			var matched_idxs: Array = entry.get("indices", [])
			var has_match := false
			for ci in combo["card_indices"]:
				if matched_idxs.has(int(ci)):
					has_match = true
					break
			if has_match:
				mult_bonus += float(entry.get("amount", 0.0))
		var total_points := int(combo["base_points"]) + int(combo["card_points"]) \
			+ extra_card_points + point_bonus
		var total_mult := float(combo["base_mult"]) + mult_bonus
		var line_damage := float(total_points) * total_mult
		subtotal += line_damage
		lines.append({
			"id": combo["id"],
			"name": combo["name"],
			"group": combo["group"],
			"base_points": int(combo["base_points"]),
			"card_points": int(combo["card_points"]) + extra_card_points,
			"point_bonus": point_bonus,
			"total_points": total_points,
			"base_mult": float(combo["base_mult"]),
			"mult_bonus": mult_bonus,
			"total_mult": total_mult,
			"damage": line_damage,
			"card_indices": combo["card_indices"],
		})

	var level := int(options.get("tam_hop_level", 0))
	var min_combos := int(options.get("tam_hop_min_combos", TAM_HOP_MIN_COMBOS))
	var tam_mult := tam_hop_multiplier(level, combos.size(), min_combos)
	var after_tam := subtotal * float(tam_mult)

	var ice_stacks := clampi(int(options.get("ice_stacks", 0)), 0, PRStatusEffects.MAX_STACKS)
	var ice_factor := maxf(0.0, 1.0 - PRStatusEffects.ICE_DAMAGE_REDUCTION_PER_STACK * float(ice_stacks))
	var after_ice := after_tam * ice_factor

	# Cổ vật Bậc Thầy Võ Thuật: khi đánh >= 5 lá và TẤT CẢ các lá đều nằm trong Hợp Chiêu thực sự -> +50% sát thương cuối.
	var all_five_bonus := float(options.get("all_five_used_bonus", 0.0))
	var all_five_active := false
	if all_five_bonus > 0.0 and _cards.size() >= 5:
		var used_in_combos := {}
		for combo in combos:
			if String(combo.get("id", "")) == "don_kich":
				continue
			for ci in combo.get("card_indices", []):
				used_in_combos[int(ci)] = true
		if used_in_combos.size() >= _cards.size():
			all_five_active = true
	var all_five_factor := (1.0 + all_five_bonus) if all_five_active else 1.0

	# Chí mạng tính RIÊNG LẺ từng đòn đánh (qua `crit_flags: Array[bool]`), fallback về `is_crit` chung nếu không truyền.
	var global_is_crit := bool(options.get("is_crit", false))
	var crit_flags: Array = options.get("crit_flags", [])
	var crit_bonus := float(options.get("crit_damage_bonus", PRStatusEffects.DEFAULT_CRIT_DAMAGE_BONUS))
	var common_mult := float(tam_mult) * ice_factor * all_five_factor

	var after_crit := 0.0
	var any_crit := false
	var crit_count := 0
	for idx in range(lines.size()):
		var line_crit := bool(crit_flags[idx]) if idx < crit_flags.size() else global_is_crit
		if line_crit:
			any_crit = true
			crit_count += 1
		var line_raw := float(lines[idx]["damage"]) * float(tam_mult) * ice_factor
		var line_after_crit := line_raw * (1.0 + crit_bonus) if line_crit else line_raw
		after_crit += line_after_crit
		var line_final := float(lines[idx]["damage"]) * common_mult * (1.0 + crit_bonus if line_crit else 1.0)
		lines[idx]["is_crit"] = line_crit
		lines[idx]["final_damage"] = int(round(line_final))

	var total_before_shield := after_crit * all_five_factor

	var rounded := int(round(total_before_shield))
	var enemy_shield := maxi(0, int(options.get("enemy_shield", 0)))
	var absorbed := 0
	if not bool(options.get("pierce_shield", false)):
		absorbed = mini(enemy_shield, rounded)

	return {
		"lines": lines,
		"combo_count": combos.size(),
		"subtotal": subtotal,
		"tam_hop_level": level,
		"tam_hop_multiplier": tam_mult,
		"after_tam_hop": after_tam,
		"ice_stacks": ice_stacks,
		"after_ice": after_ice,
		"is_crit": any_crit,
		"crit_count": crit_count,
		"all_five_used_active": all_five_active,
		"all_five_used_bonus": all_five_bonus if all_five_active else 0.0,
		"total_before_shield": rounded,
		"shield_absorbed": absorbed,
		"final_damage": rounded - absorbed,
	}


## Dòng chữ preview từng bước, vd:
##   Tứ Tượng Bình Nguyên = (35 nền + 20 lá) x2.4 = 132
##   Tổng 216
static func format_preview(result: Dictionary) -> String:
	var parts: Array[String] = []
	for line in result["lines"]:
		var bonus_text := ""
		if int(line["point_bonus"]) != 0:
			bonus_text = " %+d cộng thêm" % int(line["point_bonus"])
		parts.append("%s = (%d nền + %d Công%s) x%.1f = %d" % [
			line["name"], line["base_points"], line["card_points"],
			bonus_text, line["total_mult"], int(round(line["damage"]))])
	if int(result["tam_hop_multiplier"]) > 1:
		parts.append("%s x%d" % [TAM_HOP_NAMES[int(result["tam_hop_level"])],
			int(result["tam_hop_multiplier"])])
	parts.append("Tổng %d" % int(result["total_before_shield"]))
	return "\n".join(parts)
