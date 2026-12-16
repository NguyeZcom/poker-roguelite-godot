class_name PRBlessings
extends RefCounted
## Cổ ngữ = chúc phúc trực tiếp khắc lên 1 lá bài hoặc tăng chỉ số sinh tồn (máu / giáp).
## Mặt ngược là lời nguyền, nặng hơn là chú nguyền.
## (Hiệu ứng nguyên tố Băng / Hỏa / Lôi tạm loại khỏi gameplay 2026-12-16, giữ lại trong docs/ideas.md;
##  buff toàn cục theo Thức / Hệ võ / Nhóm Hợp Chiêu thuộc về Cổ Vật trong PRRelics.)
##
## Hiển thị: cổ ngữ dạng hòn đá; mỗi chúc phúc khắc 1 vết chém xanh lá
## cắt chéo góc, mỗi lời nguyền khắc 1 vết chém đỏ.

## ============================================================
## PHẦN TRÊN — CỦA NGÀI: chúc phúc (ưu tiên khắc lên 1 lá bài, tối thiểu +10 Công)
## ============================================================
const USER_BLESSINGS := [
	{"id": "hoi_mau_la_10", "name": "Cổ Ngữ Hồi Nguyên", "tier": "green", "source": "user",
		"kind": "card_heal_blessing", "amount": 0.10, "repeatable": true,
		"description": "Khắc lên 1 lá bài: hồi máu 10% sát thương gây ra bởi lá đó (có thể nâng cấp)."},
	{"id": "co_ngu_cong_10", "name": "Cổ Ngữ Cường Công (+10)", "tier": "white", "source": "user",
		"kind": "card_bonus_power", "amount": 10, "repeatable": true,
		"description": "Khắc lên 1 lá bài: cộng vĩnh viễn +10 Công cho lá đó."},
	{"id": "co_ngu_cong_15", "name": "Cổ Ngữ Phá Quân (+15)", "tier": "green", "source": "user",
		"kind": "card_bonus_power", "amount": 15, "repeatable": true,
		"description": "Khắc lên 1 lá bài: cộng vĩnh viễn +15 Công cho lá đó."},
	{"id": "song_than_thong", "name": "Song Thần Thông", "tier": "purple", "source": "user",
		"kind": "add_card", "elite_boss2_only": true,
		"description": "Thêm lá Thần Thông thứ 2 (chỉ xuất hiện ở Tinh anh trước Boss 2, tối đa 2 lá)."},
	{"id": "van_kiep_bat_phuc", "name": "Vạn Kiếp Bất Phục", "tier": "rainbow", "source": "user",
		"kind": "revive_quarter_hp", "amount": 0.25,
		"description": "Cổ ngữ bậc hiếm cao nhất: khi chết sẽ sống lại ngay với 1/4 máu tối đa (1 lần mỗi hành trình)."},
	# Tạm loại khỏi gameplay 2026-12-16, giữ ý tưởng trong docs/ideas.md:
	{"id": "la_nguyen_to", "name": "Lá Nguyên Tố", "tier": "green", "source": "user",
		"idea_only": true, "kind": "element_card",
		"description": "Tạm khóa (ý tưởng để dành): 1 lá ngẫu nhiên có hiệu ứng nguyên tố."},
]

## ============================================================
## PHẦN TRÊN — CỦA NGÀI: lời nguyền / chú nguyền
## ============================================================
const USER_CURSES := [
	{"id": "curse_card_points", "name": "Nguyền Giảm Điểm Bài", "source": "user",
		"numbers_temporary": true, "kind": "card_points_down", "amount": 2,
		"description": "Giảm điểm bài."},
	{"id": "curse_combo_points", "name": "Nguyền Giảm Điểm Combo", "source": "user",
		"numbers_temporary": true, "kind": "combo_points_down", "amount": 10,
		"description": "Giảm điểm Hợp Chiêu."},
	{"id": "curse_lock_item", "name": "Nguyền Khóa Item", "source": "user",
		"numbers_temporary": true, "kind": "lock_item", "battles": 2,
		"description": "Khóa sử dụng item trong 2 trận."},
	{"id": "curse_combo_mult", "name": "Nguyền Giảm Hệ Số", "source": "user",
		"numbers_temporary": true, "kind": "combo_mult_down", "amount": 0.5,
		"description": "Giảm hệ số Hợp Chiêu."},
	# Tạm loại khỏi gameplay 2026-12-16 (nguyên tố giữ lại trong docs/ideas.md):
	{"id": "curse_element_attack", "name": "Nguyền Đòn Nguyên Tố", "source": "user",
		"idea_only": true, "numbers_temporary": true, "kind": "enemy_element_attack",
		"description": "Tạm khóa (ý tưởng để dành): đòn địch kèm hiệu ứng nguyên tố."},
	{"id": "heavy_delete_card", "name": "Chú Nguyền Xóa Bài", "source": "user",
		"numbers_temporary": true, "kind": "delete_card", "heavy": true,
		"description": "Xóa 1 lá bài khỏi bộ bài."},
	{"id": "heavy_lock_combo", "name": "Chú Nguyền Khóa Combo", "source": "user",
		"numbers_temporary": true, "kind": "lock_combo", "battles": 2, "heavy": true,
		"description": "Khóa 1 Hợp Chiêu trong 2 trận."},
	{"id": "heavy_force_redraw", "name": "Chú Nguyền Ép Đổi Bài", "source": "user",
		"numbers_temporary": true, "kind": "force_redraw", "battles": 2, "heavy": true,
		"description": "Bắt buộc đổi bài 1-2 lá mỗi lượt chẵn/lẻ trong 2 trận."},
]

## ============================================================
## PHẦN DƯỚI — TIỂU NHÂN ĐỀ XUẤT (cổ ngữ buff lá / giáp sinh tồn)
## ============================================================
const ASSISTANT_BLESSINGS := [
	{"id": "la_don_cao", "name": "Lá Đơn Cao", "tier": "green",
		"source": "assistant", "numbers_temporary": true,
		"kind": "la_don_cao",
		"description": "Đơn Kích tính thêm Công của lá cao nhất."},
	{"id": "shield_multiplier", "name": "Cổ Ngữ Giáp Dày", "tier": "green",
		"source": "assistant", "numbers_temporary": true,
		"kind": "shield_multiplier", "amount": 0.5,
		"description": "Tăng hệ số Giáp từ bài giữ lại thêm +0.5."},
	{"id": "shield_duration", "name": "Cổ Ngữ Giáp Bền", "tier": "purple",
		"source": "assistant", "numbers_temporary": true,
		"kind": "shield_duration", "amount": 1,
		"description": "Giữ Giáp tồn tại thêm 1 lượt."},
	{"id": "shield_at_turn_start", "name": "Cổ Ngữ Giáp Đầu Lượt", "tier": "purple",
		"source": "assistant", "numbers_temporary": true,
		"kind": "shield_at_turn_start", "amount": 30,
		"description": "Bắt đầu mỗi lượt nhận sẵn +30 Giáp."},
]


static func all_blessings() -> Array:
	var out: Array = []
	out.append_array(USER_BLESSINGS)
	out.append_array(ASSISTANT_BLESSINGS)
	return out


static func get_blessing(blessing_id: String) -> Dictionary:
	for blessing in all_blessings():
		if blessing["id"] == blessing_id:
			return blessing
	return {}


static func get_curse(curse_id: String) -> Dictionary:
	for curse in USER_CURSES:
		if curse["id"] == curse_id:
			return curse
	return {}


## Cấp Tam Hợp cao nhất đang có (0 = không có). Chỉ cấp cao nhất có hiệu lực.
static func tam_hop_level(blessing_ids: Array) -> int:
	var level := 0
	for blessing_id in blessing_ids:
		var blessing := get_blessing(String(blessing_id))
		if String(blessing.get("kind", "")) == "tam_hop":
			level = maxi(level, int(blessing["tam_hop_level"]))
	return level


static func has_tam_hop_song_boi(blessing_ids: Array) -> bool:
	return tam_hop_level(blessing_ids) >= 1
