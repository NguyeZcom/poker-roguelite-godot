class_name PRBlessings
extends RefCounted
## Cổ ngữ = chúc phúc trực tiếp tăng chỉ số / biến đổi.
## Mặt ngược là lời nguyền, nặng hơn là chú nguyền.
## NGUỒN: yêu cầu của Ngài (docs/design.md mục 5).
##
## QUY ƯỚC NGUỒN GỐC (chốt 2026-12-11, xem docs/co-ngu-co-vat-la-bai.xlsx):
## - "source": "user"      = của Ngài, ghi ở TRÊN.
## - "source": "assistant" = Tiểu nhân đề xuất, ghi ở DƯỚI, số tạm.
##
## Hiển thị: cổ ngữ dạng hòn đá; mỗi chúc phúc khắc 1 vết chém xanh lá
## cắt chéo góc, mỗi lời nguyền khắc 1 vết chém đỏ (chốt 2026-12-11).

## ============================================================
## PHẦN TRÊN — CỦA NGÀI: chúc phúc
## ============================================================
const USER_BLESSINGS := [
	{"id": "hoi_mau_la_10", "name": "Cổ Ngữ Hồi Nguyên", "tier": "green", "source": "user",
		"kind": "card_heal_blessing", "amount": 0.10,
		"description": "Khắc lên 1 lá bài: hồi máu 10% sát thương gây ra bởi lá đó (nâng được 15%/20%)."},
	{"id": "song_than_thong", "name": "Song Thần Thông", "tier": "purple", "source": "user",
		"kind": "add_card", "elite_boss2_only": true,
		"description": "Thêm lá Thần Thông thứ 2 (chỉ xuất hiện ở Tinh anh trước Boss 2, tối đa 2 lá)."},
	{"id": "la_nguyen_to", "name": "Lá Nguyên Tố", "tier": "green", "source": "user",
		"kind": "element_card", "description": "1 lá ngẫu nhiên có hiệu ứng nguyên tố."},
	{"id": "sanh_mult", "name": "Liên Kích +0.5 Hệ Số", "tier": "green", "source": "user",
		"kind": "group_mult", "group": "lien_kich", "amount": 0.5,
		"description": "Liên Kích Khai Diệp hệ số tăng 0.5."},
]

## ============================================================
## PHẦN TRÊN — CỦA NGÀI: lời nguyền / chú nguyền
## Số trận (x) Ngài chưa chốt; số dưới đây là số tạm.
## ============================================================
const USER_CURSES := [
	{"id": "curse_card_points", "name": "Nguyền Giảm Điểm Bài", "source": "user",
		"numbers_temporary": true, "kind": "card_points_down", "amount": 1,
		"description": "Giảm điểm bài."},
	{"id": "curse_combo_points", "name": "Nguyền Giảm Điểm Combo", "source": "user",
		"numbers_temporary": true, "kind": "combo_points_down", "amount": 5,
		"description": "Giảm điểm combo."},
	{"id": "curse_lock_item", "name": "Nguyền Khóa Item", "source": "user",
		"numbers_temporary": true, "kind": "lock_item", "battles": 2,
		"description": "Khóa sử dụng item trong x trận."},
	{"id": "curse_combo_mult", "name": "Nguyền Giảm Hệ Số", "source": "user",
		"numbers_temporary": true, "kind": "combo_mult_down", "amount": 0.5,
		"description": "Giảm hệ số combo."},
	{"id": "curse_element_attack", "name": "Nguyền Đòn Nguyên Tố", "source": "user",
		"numbers_temporary": true, "kind": "enemy_element_attack",
		"description": "Đòn tấn công của địch ngẫu nhiên kèm 1-3 hiệu ứng nguyên tố, stack 1-3 lần."},
	{"id": "heavy_delete_card", "name": "Chú Nguyền Xóa Bài", "source": "user",
		"numbers_temporary": true, "kind": "delete_card", "heavy": true,
		"description": "Xóa 1 lá bài khỏi bộ bài."},
	{"id": "heavy_lock_combo", "name": "Chú Nguyền Khóa Combo", "source": "user",
		"numbers_temporary": true, "kind": "lock_combo", "battles": 2, "heavy": true,
		"description": "Khóa 1 combo trong x trận."},
	{"id": "heavy_force_redraw", "name": "Chú Nguyền Ép Đổi Bài", "source": "user",
		"numbers_temporary": true, "kind": "force_redraw", "battles": 2, "heavy": true,
		"description": "Bắt buộc đổi bài 1-2 lá mỗi lượt chẵn/lẻ trong x trận."},
]

## ============================================================
## PHẦN DƯỚI — TIỂU NHÂN ĐỀ XUẤT (số tạm, chờ Ngài biên tập)
## ============================================================
const ASSISTANT_BLESSINGS := [
	{"id": "combo_points_10", "name": "+10 Điểm Combo", "tier": "white",
		"source": "assistant", "numbers_temporary": true,
		"kind": "combo_points_all", "amount": 10,
		"description": "Đề xuất từ bản web: mọi combo +10 điểm."},
	{"id": "la_don_cao", "name": "Lá Đơn Cao", "tier": "green",
		"source": "assistant", "numbers_temporary": true,
		"kind": "la_don_cao",
		"description": "Đề xuất: Đơn Kích tính điểm lá cao nhất."},
	{"id": "shield_multiplier", "name": "Giáp Dày", "tier": "green",
		"source": "assistant", "numbers_temporary": true,
		"kind": "shield_multiplier", "amount": 0.5,
		"description": "Đề xuất mở rộng giáp: hệ số giáp +0.5 (x1.5)."},
	{"id": "shield_duration", "name": "Giáp Bền", "tier": "purple",
		"source": "assistant", "numbers_temporary": true,
		"kind": "shield_duration", "amount": 1,
		"description": "Đề xuất mở rộng giáp: giữ giáp thêm 1 lượt."},
	{"id": "shield_at_turn_start", "name": "Giáp Đầu Lượt", "tier": "purple",
		"source": "assistant", "numbers_temporary": true,
		"kind": "shield_at_turn_start", "amount": 10,
		"description": "Đề xuất mở rộng giáp: bắt đầu mỗi lượt với 10 giáp."},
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
