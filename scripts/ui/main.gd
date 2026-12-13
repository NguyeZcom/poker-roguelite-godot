extends Control
## Cảnh chính — khung giao diện PC 1920x1080 đến 2560x1440.
## Hệ thống Kiếm / Quyền / Ám Khí — Màn 1 (2001 HP, 16 lá khởi đầu, 14 Hợp Chiêu,
## Tinh Thông Võ Học, bản đồ 9 nút, 4 ô vật phẩm góc trái trên có tooltip viền).

## TẠM THỜI để Ngài xem giao diện đủ 1-5 sao (mục 5 ngày 2026-12-13).
## Luật thật: mặc định mọi lá đều 1 sao, chỉ lên sao khi nâng cấp lá đó (`card["star_tier"]`).
## Đổi thành `false` sau khi Ngài duyệt xong giao diện 5 khung sao.
const PREVIEW_RANDOM_STAR_TIERS := true

var state: PRGameState
var selected: Array[int] = []
var _grid_bg: PRGridBackground
var _fan_hand_layout := false

var _resource_box: HBoxContainer
var _gold_label: Label
var _mastery_label: Label
var _mastery_button: Button
var _consumable_box: HBoxContainer
var _item_tooltip_panel: PanelContainer
var _item_tooltip_title: Label
var _item_tooltip_desc: Label
var _item_use_button: Button
var _selected_consumable_id := ""
var _map_label: Label
var _turn_label: Label
var _player_hp: ProgressBar
var _player_hp_text: Label
var _player_shield_label: Label
var _enemy_name: Label
var _enemy_hp: ProgressBar
var _enemy_hp_text: Label
var _enemy_shield_label: Label
var _intent_label: Label
var _preview_label: Label
var _hand_box: HBoxContainer
var _draw_button: Button
var _discard_button: Button
var _redraw_button: Button
var _play_button: Button
var _relic_box: VBoxContainer
var _stone_view: PRRuneStoneView
var _stone_button: Button
var _stone_count_label: Label
var _combo_panel: PanelContainer
var _combo_rows: Dictionary = {}
var _combo_toggle_button: Button
var _combo_tooltip_panel: PanelContainer
var _combo_tooltip_title: Label
var _combo_tooltip_group: Label
var _combo_tooltip_stats: Label
var _combo_tooltip_desc: Label
var _card_textures: Dictionary = {}
var _status_label: Label
var _cat_label: Label
var _enemy_label: Label
var _settings_panel: PanelContainer

var _encyclopedia_panel: PanelContainer
var _stone_panel: PanelContainer
var _stone_list: Label
var _map_panel: PanelContainer
var _map_box: HBoxContainer
var _reward_panel: PanelContainer
var _reward_box: VBoxContainer
var _mastery_panel: PanelContainer
var _mastery_box: VBoxContainer
var _mastery_selected_deck_idx := -1
var _mastery_choices: Array = []
var _pending_reward: Dictionary = {}
var _reward_part1_done := false
var _reward_part3_done := false


func _ready() -> void:
	state = PRGameState.new()
	state.new_run()
	_load_card_textures()
	_build_ui()
	state.start_battle("slime")
	_refresh()
	Fx.register_shake_targets([_cat_label, _enemy_label])
	AudioMan.set_music_intensity(0.30)


func _load_card_textures() -> void:
	var paths := {
		"bg": "res://assets/art/cards/nen-la-bai.png",
		"frame_1": "res://assets/art/cards/khung-1-sao-trang.png",
		"frame_2": "res://assets/art/cards/khung-2-sao-xanh-la.png",
		"frame_3": "res://assets/art/cards/khung-3-sao-tim.png",
		"frame_4": "res://assets/art/cards/khung-4-sao-vang.png",
		"frame_5": "res://assets/art/cards/khung-5-sao-7-mau.png",
		"corner": "res://assets/art/cards/khung-goc-trai-tren.png",
		"banner": "res://assets/art/cards/khung-the-ten.png",
	}
	for key in paths.keys():
		if ResourceLoader.exists(String(paths[key])):
			_card_textures[key] = load(String(paths[key]))


func _frame_texture_for_card(card: Dictionary, slot_index: int = 0) -> Texture2D:
	var tier := clampi(int(card.get("star_tier", 1)), 1, 5)
	if PREVIEW_RANDOM_STAR_TIERS:
		# Hiển thị đủ 1-5 sao trên tay bài để Ngài xem giao diện cả 5 khung.
		tier = ((slot_index + state.turn_number) % 5) + 1
	return _card_textures.get("frame_%d" % tier, null)


# ---------------------------------------------------------------- UI build

func _label(text: String, size: int = 24, color: Color = Color(0.16, 0.10, 0.05)) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


func _button(text: String, tooltip: String, font_size: int = 24) -> Button:
	var button := Button.new()
	button.text = text
	button.tooltip_text = tooltip
	button.add_theme_font_size_override("font_size", font_size)
	button.custom_minimum_size = Vector2(72, 56)
	PRUiPop.attach(button)
	button.mouse_entered.connect(func() -> void: AudioMan.play_ui("ui_hover"))
	button.pressed.connect(func() -> void: AudioMan.play_ui("ui_click"))
	return button


func _place(control: Control, x: float, y: float, w: float, h: float) -> Control:
	control.position = Vector2(x, y)
	control.size = Vector2(w, h)
	add_child(control)
	return control


func _build_ui() -> void:
	_grid_bg = PRGridBackground.new()
	_grid_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_grid_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_grid_bg)
	_place(_label("Rừng Nấm — lưới tọa độ 120px (16×9: A..P × 1..9, tắt trong ⚙)", 18,
		Color(0.20, 0.36, 0.20)), 620, 108, 680, 32)

	# Hàng 1 góc trái trên: tài nguyên (Vàng + Tinh Thông Võ Học, chiếm 1 dòng).
	_resource_box = HBoxContainer.new()
	_resource_box.add_theme_constant_override("separation", 18)
	_gold_label = _label("", 24)
	_gold_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_gold_label.tooltip_text = "Vàng: dùng tại Chợ đen (bài/nâng cấp bài) hoặc Cửa hàng (item/cổ vật)."
	_gold_label.mouse_filter = Control.MOUSE_FILTER_STOP
	_resource_box.add_child(_gold_label)
	_mastery_label = _label("", 22, Color(0.18, 0.26, 0.14))
	_mastery_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_mastery_label.tooltip_text = "Kinh nghiệm Tinh Thông Võ Học (tối đa cấp 10): đầy thanh chọn 1 lá bài thăng tiến."
	_mastery_label.mouse_filter = Control.MOUSE_FILTER_STOP
	_resource_box.add_child(_mastery_label)
	_mastery_button = _button("✦ Thăng tiến", "Bấm để dùng điểm Tinh Thông Võ Học khắc lên 1 lá bài.", 18)
	_mastery_button.custom_minimum_size = Vector2(130, 36)
	_mastery_button.visible = false
	_mastery_button.pressed.connect(_open_mastery_panel)
	_resource_box.add_child(_mastery_button)
	_place(_resource_box, 24, 18, 620, 40)

	# Hàng 2 góc trái trên ngay dưới tài nguyên: 4 ô nhỏ bằng nhau chứa vật phẩm sử dụng.
	_consumable_box = HBoxContainer.new()
	_consumable_box.add_theme_constant_override("separation", 10)
	_place(_consumable_box, 24, 66, 320, 68)

	# Hàng trên giữa & phải: icon Bản đồ + tên Ải, lượt, bánh răng, dấu ? Võ Học Toàn Thư.
	var stage_box := HBoxContainer.new()
	stage_box.add_theme_constant_override("separation", 10)
	stage_box.alignment = BoxContainer.ALIGNMENT_CENTER
	var map_icon_button := _button("🗺", "Bản đồ Màn 1 (9 nút): bấm để xem và chọn tuyến đường.", 26)
	map_icon_button.custom_minimum_size = Vector2(52, 44)
	map_icon_button.pressed.connect(func() -> void:
		_refresh_map()
		_map_panel.visible = not _map_panel.visible)
	stage_box.add_child(map_icon_button)
	_map_label = _label("", 26)
	_map_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	stage_box.add_child(_map_label)
	_place(stage_box, 660, 20, 620, 48)

	_turn_label = _place(_label("", 26), 1370, 24, 150, 44)
	_combo_toggle_button = _button("📜 Hợp Chiêu", "Bật / tắt hiển thị Bảng Hợp Chiêu góc phải.", 20)
	_combo_toggle_button.toggle_mode = true
	_combo_toggle_button.button_pressed = true
	_combo_toggle_button.pressed.connect(func() -> void:
		_combo_panel.visible = _combo_toggle_button.button_pressed
		if not _combo_panel.visible:
			_hide_combo_tooltip())
	_place(_combo_toggle_button, 1530, 20, 186, 56)
	var gear_button := _button("⚙", "Cài đặt: chế độ Đổi bài, âm thanh, tự tính sát thương, giảm rung/chớp.", 28)
	gear_button.pressed.connect(_on_gear_pressed)
	_place(gear_button, 1730, 20, 64, 56)
	var help_button := _button("?", "Võ Học Toàn Thư: Kiếm/Quyền/Ám Khí, 14 Hợp Chiêu, Cổ vật, Cổ ngữ, Tinh Thông & Bản đồ.", 30)
	help_button.pressed.connect(func() -> void:
		_encyclopedia_panel.visible = not _encyclopedia_panel.visible)
	_place(help_button, 1810, 20, 64, 56)

	# Cổ vật dọc trái, không khung bọc, slot trống mờ nhạt.
	_place(_label("CỔ VẬT", 20), 24, 200, 140, 30)
	_relic_box = VBoxContainer.new()
	_relic_box.add_theme_constant_override("separation", 10)
	_place(_relic_box, 24, 236, 120, 420)

	# Đá Cổ Ngữ lớn: biểu trưng của chúc phúc (vết chém xanh lá) & nguyền rủa (vết chém đỏ).
	var stone_container := Control.new()
	_place(stone_container, 24, 696, 168, 168)
	_stone_view = PRRuneStoneView.new()
	_stone_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	_stone_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stone_container.add_child(_stone_view)
	_stone_button = _button("", "Đá Cổ Ngữ: vết chém xanh lá = chúc phúc/buff, vết chém đỏ = lời nguyền/debuff. Bấm để xem chi tiết.", 20)
	_stone_button.flat = true
	_stone_button.set_anchors_preset(Control.PRESET_FULL_RECT)
	_stone_button.pressed.connect(func() -> void:
		_refresh_stone_list()
		_stone_panel.visible = not _stone_panel.visible)
	stone_container.add_child(_stone_button)
	var stone_title := _label("Đá Cổ Ngữ", 20, Color(0.96, 0.96, 0.92))
	stone_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stone_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stone_title.position = Vector2(0, 114)
	stone_title.size = Vector2(168, 26)
	stone_container.add_child(stone_title)
	_stone_count_label = _label("+0 / -0", 16, Color(0.86, 0.94, 0.86))
	_stone_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stone_count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stone_count_label.position = Vector2(0, 138)
	_stone_count_label.size = Vector2(168, 22)
	stone_container.add_child(_stone_count_label)

	# Mèo trái, quái phải. Máu + giáp chung một hàng, hiển thị rõ số HP.
	_cat_label = _place(_label("🐱 Mèo kiếm sĩ\n(placeholder art)", 34), 240, 435, 320, 110)
	_place(_label(state.player_name, 28), 240, 336, 320, 40)
	_player_hp = ProgressBar.new()
	_player_hp.custom_minimum_size = Vector2(360, 36)
	_player_hp.show_percentage = false
	_place(_player_hp, 240, 382, 360, 36)
	_player_hp_text = _place(_label("", 20, Color(1, 1, 1)), 240, 386, 360, 28)
	_player_hp_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_player_shield_label = _place(_label("", 26), 612, 382, 160, 36)

	_enemy_label = _place(_label("👾 Quái\n(placeholder art)", 34), 1060, 435, 320, 110)
	_enemy_name = _place(_label("", 28), 1020, 336, 420, 40)
	_enemy_hp = ProgressBar.new()
	_enemy_hp.custom_minimum_size = Vector2(380, 36)
	_enemy_hp.show_percentage = false
	_place(_enemy_hp, 1020, 382, 380, 36)
	_enemy_hp_text = _place(_label("", 20, Color(1, 1, 1)), 1020, 386, 380, 28)
	_enemy_hp_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_enemy_shield_label = _place(_label("", 26), 1410, 382, 110, 36)
	_intent_label = _place(_label("", 22), 1020, 426, 460, 36)

	_build_combo_table()
	_preview_label = _place(_label("", 22), 450, 520, 960, 145)
	_preview_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	# Tay bài giữa dưới (chế độ thẳng 204x312 hoặc xòe quạt to hơn 230x352 — chỉnh trong ⚙).
	_hand_box = HBoxContainer.new()
	_hand_box.add_theme_constant_override("separation", 10)
	_hand_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_place(_hand_box, 360, 728, 1180, 320)

	# Cụm nút TRÁI DƯỚI: tỉ lệ 3×3 (162×162, đáy y=1056).
	# Cột 1 hàng 1 = Bài rút, cột 1 hàng 2 = Bài bỏ; cột 2 chiếm 2 hàng = Đổi bài (~1.6x cột 1).
	var left_cluster := HBoxContainer.new()
	left_cluster.add_theme_constant_override("separation", 6)
	var left_col1 := VBoxContainer.new()
	left_col1.add_theme_constant_override("separation", 6)
	_draw_button = _button("▭+", "Chồng rút: số lá còn lại. Hết thì xào lại chồng bỏ.", 17)
	_draw_button.custom_minimum_size = Vector2(60, 78)
	left_col1.add_child(_draw_button)
	_discard_button = _button("▭✕", "Chồng bỏ: số lá đã bỏ.", 17)
	_discard_button.custom_minimum_size = Vector2(60, 78)
	left_col1.add_child(_discard_button)
	left_cluster.add_child(left_col1)
	_redraw_button = _button("Đổi\n⟳2/8", "Đổi bài: mỗi lượt +2, tích lũy tối đa 8. Chế độ đổi nằm trong bánh răng.", 18)
	_redraw_button.custom_minimum_size = Vector2(96, 162)
	_redraw_button.pressed.connect(_on_redraw_pressed)
	left_cluster.add_child(_redraw_button)
	_place(left_cluster, 24, 894, 162, 162)

	# Cụm nút PHẢI DƯỚI: tỉ lệ 4×4 (216×216, đáy y=1056, đúng tỉ lệ 4:3 so với cụm trái 3×3).
	# Hàng 1 chia 2:1 (Đánh tất cả | Bỏ chọn); hàng 2 full 3 (Ra Chiêu / Thủ).
	var right_cluster := VBoxContainer.new()
	right_cluster.add_theme_constant_override("separation", 8)
	var right_row1 := HBoxContainer.new()
	right_row1.add_theme_constant_override("separation", 6)
	var all_button := _button("Đánh hết", "Chọn tối đa số lá được đánh trong lượt.", 17)
	all_button.custom_minimum_size = Vector2(140, 68)
	all_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	all_button.size_flags_stretch_ratio = 2.0
	all_button.pressed.connect(func() -> void:
		selected.clear()
		for i in range(mini(state.play_limit, state.hand.size())):
			selected.append(i)
		_refresh())
	right_row1.add_child(all_button)
	var clear_button := _button("Bỏ", "Bỏ chọn mọi lá.", 17)
	clear_button.custom_minimum_size = Vector2(70, 68)
	clear_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clear_button.size_flags_stretch_ratio = 1.0
	clear_button.pressed.connect(func() -> void:
		selected.clear()
		_refresh())
	right_row1.add_child(clear_button)
	right_cluster.add_child(right_row1)
	_play_button = _button("🛡 Thủ", "Chưa chọn lá nào: bấm Thủ để biến cả tay bài thành Giáp 1 lượt. Chọn lá để Ra Chiêu!", 22)
	_play_button.custom_minimum_size = Vector2(216, 140)
	_play_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_play_button.pressed.connect(_on_play_pressed)
	right_cluster.add_child(_play_button)
	_place(right_cluster, 1680, 840, 216, 216)

	_status_label = _place(_label("", 22), 510, 672, 860, 36)
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	_build_panels()


func _build_combo_table() -> void:
	_combo_panel = PanelContainer.new()
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.16, 0.22, 0.16, 0.86)
	panel_style.border_color = Color(0.32, 0.42, 0.30, 0.90)
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(8)
	panel_style.content_margin_left = 8
	panel_style.content_margin_right = 10
	panel_style.content_margin_top = 8
	panel_style.content_margin_bottom = 8
	_combo_panel.add_theme_stylebox_override("panel", panel_style)
	_combo_rows.clear()
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)

	var last_group := ""
	for combo_id in PRComboData.DISPLAY_ORDER:
		var data: Dictionary = PRComboData.get_combo(combo_id)
		if String(data["group"]) != last_group:
			if last_group != "":
				var spacer := Control.new()
				spacer.custom_minimum_size = Vector2(0, 6)
				box.add_child(spacer)
			last_group = String(data["group"])
			var group_lbl := _label("◇ " + String(PRComboData.GROUP_NAMES[last_group]), 15,
				Color(0.95, 0.74, 0.34))
			box.add_child(group_lbl)
		var req_six := bool(data.get("requires_six", false))
		var row_panel := PanelContainer.new()
		var idle_style := StyleBoxFlat.new()
		idle_style.bg_color = Color(0, 0, 0, 0)
		idle_style.content_margin_left = 3
		idle_style.content_margin_right = 3
		idle_style.content_margin_top = 1
		idle_style.content_margin_bottom = 1
		row_panel.add_theme_stylebox_override("panel", idle_style)
		row_panel.mouse_filter = Control.MOUSE_FILTER_STOP
		row_panel.mouse_entered.connect(_show_combo_tooltip.bind(data, row_panel))
		row_panel.mouse_exited.connect(_hide_combo_tooltip)

		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 6)
		hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var dot := _label("·", 16, Color(0.55, 0.55, 0.52))
		dot.custom_minimum_size = Vector2(14, 0)
		dot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var base_color := Color(0.96, 0.96, 0.94)
		var name_lbl := _label(String(data["name"]), 16, base_color)
		name_lbl.custom_minimum_size = Vector2(186, 0)
		name_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
		name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var pow_lbl := _label(str(int(data["base_points"])), 16, Color(0.92, 0.94, 0.88))
		pow_lbl.custom_minimum_size = Vector2(40, 0)
		pow_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		pow_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
		pow_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var mult_lbl := _label("×%.1f" % float(data["base_mult"]), 16, Color(0.76, 0.94, 0.78))
		mult_lbl.custom_minimum_size = Vector2(48, 0)
		mult_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		mult_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
		mult_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_child(dot)
		hbox.add_child(name_lbl)
		hbox.add_child(pow_lbl)
		hbox.add_child(mult_lbl)
		row_panel.add_child(hbox)
		box.add_child(row_panel)

		_combo_rows[combo_id] = {
			"panel": row_panel,
			"dot": dot,
			"name_label": name_lbl,
			"pow_label": pow_lbl,
			"mult_label": mult_lbl,
			"idle_style": idle_style,
			"base_color": base_color,
			"requires_six": req_six,
		}
	_combo_panel.add_child(box)
	_combo_panel.position = Vector2(1544, 84)
	add_child(_combo_panel)
	_combo_panel.reset_size()


func _build_panels() -> void:
	# Võ Học Toàn Thư (bách khoa toàn thư).
	_encyclopedia_panel = PanelContainer.new()
	var tabs := TabContainer.new()
	tabs.custom_minimum_size = Vector2(920, 560)
	var sections := {
		"Hướng dẫn": "Bộ bài 16 lá: Nhất–Ngũ thức (Công 1–5) × 3 vũ khí (Kiếm ⚔, Quyền ✊, Ám Khí ✦) + 1 Thần thông (Công 10, wild 1 thân phận tối ưu/lượt).\nMàn 1: 2001 HP, rút 5 dùng 5/5, Giáp = tổng Công lá giữ lại ×2 (1 lượt), Đổi bài +2/lượt tích lũy tối đa 8.",
		"Hợp Chiêu": "14 Hợp Chiêu chia 4 nhóm vòng đời: Kích Thổ Sinh Cơ, Liên Kích Khai Diệp, Bách Hoa Tụ Hợp, Linh Khí Quy Nguyên.\nSát thương mỗi Hợp Chiêu = (Điểm nền + tổng Công lá trong chiêu) × Hệ số, cộng dồn mọi Hợp Chiêu kích hoạt.",
		"Tinh Thông": "Mỗi trận cộng EXP Tinh Thông Võ Học (quái 20, tinh anh 60, sự kiện 30, Boss 80). Ống EXP: 100→650 (tối đa cấp 10).\nĐầy thanh chọn 1 lá thăng tiến với 3 lựa chọn: Tăng Công +20, Thuật thức chuyển đổi, Bảo hộ, Hấp Tinh Đại Pháp, Nhất Thức Vạn Tinh.",
		"Cổ vật & Cổ ngữ": "Cổ vật đeo dọc bên trái (cổ vật tím cần Tam Hợp Song Bội). Cổ ngữ khắc lên Đá Cổ Ngữ (xanh lá = chúc phúc, đỏ = lời nguyền). Cổ ngữ Hồi Nguyên khắc lên lá bài hồi 10–20% sát thương của lá.",
		"Nguyên tố": "Băng giảm dmg 10%/stack. Hỏa rút 5% HP tối đa/lượt/stack. Lôi xuyên giáp, +10% chí mạng và +20% sát thương chí mạng/stack. Max 5 stack, -1 mỗi lượt. Chí mạng mặc định 10%/+50%.",
		"Bản đồ 3 màn": "Màn 1: 9 nút (5/5, Giáp ×2). Màn 2: 12 nút (rút 6 dùng 5/6, Giáp ×3). Màn 3: 15 nút (6/6, Giáp ×5, Tam Hợp mốc 4).\nChợ đen chỉ bán bài/nâng cấp bài; Cửa hàng chỉ bán item/cổ vật; Trại hồi 30% HP tối đa.",
	}
	for title in sections.keys():
		var page := _label(String(sections[title]), 24, Color(0.96, 0.95, 0.90))
		page.name = title
		tabs.add_child(page)
	_encyclopedia_panel.add_child(tabs)
	_encyclopedia_panel.visible = false
	_encyclopedia_panel.z_index = 40
	_place(_encyclopedia_panel, 500, 220, 940, 600)

	_stone_panel = PanelContainer.new()
	_stone_list = _label("", 24, Color(0.96, 0.95, 0.90))
	_stone_list.custom_minimum_size = Vector2(560, 360)
	_stone_panel.add_child(_stone_list)
	_stone_panel.visible = false
	_stone_panel.z_index = 40
	_place(_stone_panel, 220, 320, 600, 420)

	_map_panel = PanelContainer.new()
	_map_box = HBoxContainer.new()
	_map_box.add_theme_constant_override("separation", 10)
	_map_panel.add_child(_map_box)
	_map_panel.visible = false
	_map_panel.z_index = 40
	_place(_map_panel, 110, 280, 1700, 440)

	_build_settings_panel()

	_reward_panel = PanelContainer.new()
	_reward_box = VBoxContainer.new()
	_reward_box.add_theme_constant_override("separation", 12)
	_reward_panel.add_child(_reward_box)
	_reward_panel.visible = false
	_reward_panel.z_index = 40
	_place(_reward_panel, 560, 220, 800, 620)

	_mastery_panel = PanelContainer.new()
	_mastery_box = VBoxContainer.new()
	_mastery_box.add_theme_constant_override("separation", 10)
	_mastery_panel.add_child(_mastery_box)
	_mastery_panel.visible = false
	_mastery_panel.z_index = 42
	_place(_mastery_panel, 460, 200, 1000, 640)

	_build_item_overlays()


func _build_item_overlays() -> void:
	# Tooltip mô tả vật phẩm có viền rõ nét khi rê chuột vào 4 ô vật phẩm.
	_item_tooltip_panel = PanelContainer.new()
	var tip_style := StyleBoxFlat.new()
	tip_style.bg_color = Color(0.14, 0.12, 0.10, 0.96)
	tip_style.border_color = Color(0.92, 0.78, 0.42, 1.0)
	tip_style.set_border_width_all(2)
	tip_style.set_corner_radius_all(8)
	tip_style.content_margin_left = 14
	tip_style.content_margin_right = 14
	tip_style.content_margin_top = 10
	tip_style.content_margin_bottom = 10
	_item_tooltip_panel.add_theme_stylebox_override("panel", tip_style)
	_item_tooltip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_item_tooltip_panel.z_index = 50
	_item_tooltip_panel.visible = false

	var tip_box := VBoxContainer.new()
	tip_box.add_theme_constant_override("separation", 4)
	tip_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_item_tooltip_title = _label("", 20, Color(1.0, 0.90, 0.55))
	_item_tooltip_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_item_tooltip_desc = _label("", 18, Color(0.95, 0.94, 0.90))
	_item_tooltip_desc.custom_minimum_size = Vector2(260, 0)
	_item_tooltip_desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tip_box.add_child(_item_tooltip_title)
	tip_box.add_child(_item_tooltip_desc)
	_item_tooltip_panel.add_child(tip_box)
	add_child(_item_tooltip_panel)

	# Nút "Sử dụng" hiện ngay phía dưới vật phẩm khi người chơi click vào ô vật phẩm.
	_item_use_button = _button("Sử dụng", "", 18)
	_item_use_button.custom_minimum_size = Vector2(96, 38)
	var use_style := StyleBoxFlat.new()
	use_style.bg_color = Color(0.20, 0.46, 0.24, 0.98)
	use_style.border_color = Color(0.92, 0.84, 0.48, 1.0)
	use_style.set_border_width_all(2)
	use_style.set_corner_radius_all(6)
	_item_use_button.add_theme_stylebox_override("normal", use_style)
	var use_hover := use_style.duplicate()
	use_hover.bg_color = Color(0.26, 0.56, 0.30, 1.0)
	_item_use_button.add_theme_stylebox_override("hover", use_hover)
	_item_use_button.z_index = 45
	_item_use_button.visible = false
	_item_use_button.pressed.connect(_on_use_selected_consumable_pressed)
	add_child(_item_use_button)

	# Tooltip có viền rõ nét cho từng dòng trong Bảng Hợp Chiêu:
	# Dòng 1: [icon] Tên chiêu (size lớn) · Dòng 2: [icon] Tên nhóm (size nhỏ) · Dòng 3: số × số · Dưới: mô tả nhiều dòng.
	_combo_tooltip_panel = PanelContainer.new()
	var ctip_style := tip_style.duplicate()
	_combo_tooltip_panel.add_theme_stylebox_override("panel", ctip_style)
	_combo_tooltip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_combo_tooltip_panel.z_index = 55
	_combo_tooltip_panel.visible = false
	var ctip_box := VBoxContainer.new()
	ctip_box.add_theme_constant_override("separation", 4)
	ctip_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_combo_tooltip_title = _label("", 23, Color(1.0, 0.91, 0.56))
	_combo_tooltip_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_combo_tooltip_group = _label("", 15, Color(0.84, 0.78, 0.64))
	_combo_tooltip_group.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_combo_tooltip_stats = _label("", 20, Color(0.68, 0.95, 0.74))
	_combo_tooltip_stats.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_combo_tooltip_desc = _label("", 18, Color(0.95, 0.94, 0.90))
	_combo_tooltip_desc.custom_minimum_size = Vector2(280, 0)
	_combo_tooltip_desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ctip_box.add_child(_combo_tooltip_title)
	ctip_box.add_child(_combo_tooltip_group)
	ctip_box.add_child(_combo_tooltip_stats)
	ctip_box.add_child(_combo_tooltip_desc)
	_combo_tooltip_panel.add_child(ctip_box)
	add_child(_combo_tooltip_panel)


func _input(event: InputEvent) -> void:
	if not _item_use_button or not _item_use_button.visible:
		return
	if event is InputEventMouseButton and event.pressed:
		var pos: Vector2 = event.position
		var in_use := _item_use_button.get_global_rect().has_point(pos)
		var in_slots := _consumable_box.get_global_rect().has_point(pos)
		if not in_use and not in_slots:
			_hide_item_use_button()


func _build_settings_panel() -> void:
	_settings_panel = PanelContainer.new()
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	box.add_child(_label("Cài đặt", 32, Color(1.0, 0.92, 0.65)))
	var shake_check := CheckBox.new()
	shake_check.text = "Giảm rung màn hình"
	shake_check.tooltip_text = "Tắt rung khi trúng đòn (accessibility)."
	shake_check.toggled.connect(func(on: bool) -> void: Fx.settings.reduce_shake = on)
	box.add_child(shake_check)
	var flash_check := CheckBox.new()
	flash_check.text = "Giảm chớp sáng"
	flash_check.tooltip_text = "Giảm flash toàn màn và hit-flash."
	flash_check.toggled.connect(func(on: bool) -> void: Fx.settings.reduce_flash = on)
	box.add_child(flash_check)
	for entry in [["Nhạc (Music)", "Music", 0.0], ["Hiệu ứng (SFX)", "SFX", 0.9]]:
		box.add_child(_label(String(entry[0]), 22, Color(0.95, 0.94, 0.90)))
		var slider := HSlider.new()
		slider.min_value = 0.0
		slider.max_value = 1.0
		slider.step = 0.01
		slider.value = float(entry[2])
		slider.custom_minimum_size = Vector2(420, 40)
		var bus_name := String(entry[1])
		slider.value_changed.connect(func(v: float) -> void:
			AudioMan.set_bus_slider(bus_name, v))
		box.add_child(slider)
	var redraw_mode_button := _button("Chế độ Đổi bài: lá đã chọn",
		"Luân phiên đổi lá đã chọn / lá không chọn.", 22)
	redraw_mode_button.pressed.connect(func() -> void:
		if state.redraw_mode == "selected":
			state.redraw_mode = "unselected"
			redraw_mode_button.text = "Chế độ Đổi bài: lá KHÔNG chọn"
		else:
			state.redraw_mode = "selected"
			redraw_mode_button.text = "Chế độ Đổi bài: lá đã chọn")
	box.add_child(redraw_mode_button)
	var auto_check := CheckBox.new()
	auto_check.text = "Tự tính sát thương (preview đầy đủ)"
	auto_check.button_pressed = state.auto_damage_preview
	auto_check.toggled.connect(func(on: bool) -> void:
		state.auto_damage_preview = on
		_refresh())
	box.add_child(auto_check)
	var fan_check := CheckBox.new()
	fan_check.text = "Kiểu xòe bài hình quạt (lá to hơn)"
	fan_check.button_pressed = _fan_hand_layout
	fan_check.toggled.connect(func(on: bool) -> void:
		_fan_hand_layout = on
		_refresh())
	box.add_child(fan_check)
	var grid_check := CheckBox.new()
	grid_check.text = "Hiện lưới caro tọa độ (120px)"
	grid_check.button_pressed = true
	grid_check.toggled.connect(func(on: bool) -> void:
		if _grid_bg:
			_grid_bg.set_show_grid(on))
	box.add_child(grid_check)
	var restart_button := _button("Chơi lại từ đầu (Màn 1)", "Khởi tạo run mới 2001 HP, bộ bài 16 lá.", 22)
	restart_button.pressed.connect(func() -> void:
		_settings_panel.visible = false
		selected.clear()
		state.new_run()
		state.start_battle("slime")
		_status_label.text = ""
		_refresh())
	box.add_child(restart_button)
	_settings_panel.add_child(box)
	_settings_panel.visible = false
	_settings_panel.z_index = 45
	_place(_settings_panel, 700, 230, 520, 610)


# ---------------------------------------------------------------- refresh

func _refresh() -> void:
	_gold_label.text = "● Vàng %d" % state.gold
	_mastery_label.text = "✦ Tinh Thông Cấp %d (%d/%d)" % [
		state.mastery_level, state.mastery_exp, state.current_exp_requirement()]
	_mastery_button.visible = state.pending_mastery_points > 0
	if state.pending_mastery_points > 0:
		_mastery_button.text = "✦ Thăng tiến (%d)" % state.pending_mastery_points
	_map_label.text = "Ải %d - Rừng rậm u mê" % (state.map_column + 1)
	_turn_label.text = "Lượt %d" % state.turn_number
	_player_hp.max_value = state.max_hp
	_player_hp.value = state.hp
	_player_hp_text.text = "%d / %d" % [state.hp, state.max_hp]
	_player_shield_label.text = "🛡 %d" % PRStatusEffects.shield_total(state.shield_layers)
	_player_shield_label.tooltip_text = "Giáp = tổng Công lá giữ lại ×%.0f (tồn tại 1 lượt)." % state.shield_multiplier
	_enemy_name.text = String(state.enemy.get("name", ""))
	_enemy_hp.max_value = int(state.enemy.get("max_hp", 1))
	_enemy_hp.value = state.enemy_hp
	_enemy_hp_text.text = "%d / %d" % [state.enemy_hp, int(state.enemy.get("max_hp", 1))]
	_enemy_shield_label.text = "🛡 %d" % PRStatusEffects.shield_total(state.enemy_shield_layers)
	var intent: Array = state.enemy.get("intent", [])
	if not intent.is_empty():
		_intent_label.text = PREnemies.intent_label(
			intent[state.enemy_intent_index % intent.size()])
	_draw_button.text = "▭+%d" % state.draw_pile.size()
	_discard_button.text = "▭✕%d" % state.discard_pile.size()
	_redraw_button.text = "Đổi bài\n⟳ %d/%d" % [state.redraws_left, state.redraw_cap]
	if _stone_view:
		_stone_view.set_counts(state.blessing_ids.size(), state.curse_ids.size())
	if _stone_count_label:
		_stone_count_label.text = "+%d / -%d" % [state.blessing_ids.size(), state.curse_ids.size()]

	_refresh_consumables()

	# Cổ vật: slot có đồ rõ, slot trống mờ.
	for child in _relic_box.get_children():
		child.queue_free()
	for i in range(maxi(4, state.relic_ids.size())):
		if i < state.relic_ids.size():
			var relic := PRRelics.get_relic(state.relic_ids[i])
			var slot := _button(String(relic.get("name", state.relic_ids[i])),
				String(relic.get("description", "")), 18)
			slot.custom_minimum_size = Vector2(120, 72)
			_relic_box.add_child(slot)
		else:
			var empty := _button("+", "Ô cổ vật trống.", 24)
			empty.custom_minimum_size = Vector2(120, 72)
			empty.modulate = Color(1, 1, 1, 0.35)
			empty.disabled = true
			_relic_box.add_child(empty)

	# Tay bài giữa dưới: hỗ trợ 2 kiểu trong ⚙ — Thẳng hàng (204x312) hoặc Xòe quạt to hơn (230x352).
	# Bỏ khung bọc số góc trái trên; số & icon to rõ đặt gọn bên trong lòng khung (dịch xuống + sang phải).
	for child in _hand_box.get_children():
		child.queue_free()
	var preview := state.preview(selected) if not selected.is_empty() else {}
	var groups := {}
	var wild_ids: Dictionary = preview.get("wild_identities", {})
	if not preview.is_empty():
		groups = PRHandEvaluator.groups_per_card(preview["combos"], mini(state.play_limit, selected.size()))
	var hand_count := state.hand.size()
	var center_offset := float(hand_count - 1) * 0.5
	var card_size := Vector2(230, 352) if _fan_hand_layout else Vector2(204, 312)
	_hand_box.add_theme_constant_override("separation", -12 if _fan_hand_layout else 10)
	_hand_box.position = Vector2(340, 692) if _fan_hand_layout else Vector2(360, 728)
	_hand_box.size = Vector2(1220, 356) if _fan_hand_layout else Vector2(1180, 320)
	for i in range(hand_count):
		var card: Dictionary = state.hand[i]
		var is_sel := selected.has(i)
		var slot := Control.new()
		slot.custom_minimum_size = card_size
		slot.size = card_size

		var d := float(i) - center_offset
		var arch_y := (d * d * 9.0) if _fan_hand_layout else 0.0
		var sel_lift := -30.0 if _fan_hand_layout else -26.0
		var card_root := Control.new()
		card_root.size = card_size
		card_root.position = Vector2(0, arch_y + (sel_lift if is_sel else 0.0))
		card_root.rotation_degrees = (d * 5.0) if _fan_hand_layout else 0.0
		card_root.pivot_offset = Vector2(card_size.x * 0.5, card_size.y * 0.85 if _fan_hand_layout else card_size.y * 0.5)
		card_root.z_index = 10 + i if is_sel else (1 + i)
		slot.add_child(card_root)

		var suit_ink := PRDeck.card_color(card)

		# Lớp 1: nền lá bài (nen-la-bai.png) sáng sạch, pha cực nhẹ tông vũ khí.
		if _card_textures.has("bg"):
			var bg_tex := TextureRect.new()
			bg_tex.texture = _card_textures["bg"]
			bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			bg_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			bg_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
			bg_tex.modulate = PRDeck.card_bg_tint(card)
			bg_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card_root.add_child(bg_tex)
		else:
			var fallback_bg := ColorRect.new()
			fallback_bg.color = PRDeck.card_bg_tint(card)
			fallback_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
			fallback_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card_root.add_child(fallback_bg)

		# Lớp 2 (NẰM DƯỚI KHUNG VIỀN, KHÔNG KHUNG BỌC SỐ):
		# Số & icon vũ khí TO, đặt dịch xuống & sang phải để không dính viền khung lá bài.
		var weapon_sym: String = "❖" if int(card.get("rank", 0)) == 0 else String(PRDeck.SUIT_SYMBOLS[int(card.get("suit", 0))])
		var num_font := 50 if _fan_hand_layout else 44
		var icon_font := 40 if _fan_hand_layout else 34
		var corner_x := 28.0 if _fan_hand_layout else 24.0
		var corner_y := 38.0 if _fan_hand_layout else 34.0
		var num_lbl := _label(str(PRDeck.card_power(card)), num_font, suit_ink)
		num_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		num_lbl.position = Vector2(corner_x, corner_y)
		num_lbl.size = Vector2(58, 56)
		num_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card_root.add_child(num_lbl)
		var icon_lbl := _label(weapon_sym, icon_font, suit_ink)
		icon_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		icon_lbl.position = Vector2(corner_x, corner_y + (52.0 if _fan_hand_layout else 46.0))
		icon_lbl.size = Vector2(58, 46)
		icon_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card_root.add_child(icon_lbl)

		# Nhãn giữa lá (biến hóa Thần thông / nguyên tố / nhóm Hợp Chiêu khi chọn).
		var selected_pos := selected.find(i)
		var mid_lines: Array[String] = []
		if selected_pos >= 0 and wild_ids.has(selected_pos):
			var wid: Dictionary = wild_ids[selected_pos]
			mid_lines.append("→ %d %s" % [int(wid["rank"]), PRDeck.SUIT_SYMBOLS[int(wid["suit"])]])
		if String(card.get("element", "")) != "":
			mid_lines.append(String(PRStatusEffects.ELEMENT_NAMES[card["element"]]))
		if float(card.get("heal_blessing_pct", 0.0)) > 0.0:
			mid_lines.append("✚%d%%" % int(round(float(card["heal_blessing_pct"]) * 100.0)))
		if selected_pos >= 0 and groups.has(selected_pos):
			for group in groups[selected_pos]:
				mid_lines.append("[" + String(PRComboData.GROUP_NAMES[group]) + "]")
		if not mid_lines.is_empty():
			var mid_lbl := _label("\n".join(mid_lines), 15, suit_ink)
			mid_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			mid_lbl.position = Vector2(20, card_size.y * 0.45)
			mid_lbl.size = Vector2(card_size.x - 40.0, 90)
			mid_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card_root.add_child(mid_lbl)

		# Lớp 3 (NẰM TRÊN GÓC TRÁI TRÊN): khung sao 5.2 (khung-1..5-sao-*.png).
		var frame_tex := _frame_texture_for_card(card, i)
		if frame_tex:
			var frame_rect := TextureRect.new()
			frame_rect.texture = frame_tex
			frame_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			frame_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			frame_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
			frame_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if is_sel:
				frame_rect.modulate = Color(1.18, 1.14, 0.96)
			card_root.add_child(frame_rect)

		# Lớp 4: Khung thẻ tên (CHỈ HIỆN KHI HOVER vào thẻ, có animation trượt + fade).
		var banner_w := card_size.x - 28.0
		var banner_show_y := card_size.y - 80.0
		var banner_hide_y := card_size.y - 62.0
		var banner_root := Control.new()
		banner_root.position = Vector2(14, banner_hide_y)
		banner_root.size = Vector2(banner_w, 48)
		banner_root.modulate.a = 0.0
		banner_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card_root.add_child(banner_root)
		if _card_textures.has("banner"):
			var banner_rect := TextureRect.new()
			banner_rect.texture = _card_textures["banner"]
			banner_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			banner_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			banner_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
			banner_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			banner_root.add_child(banner_rect)
		var name_lbl := _label(PRDeck.card_full_name(card), 16, Color(0.98, 0.94, 0.84))
		name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		name_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
		name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		banner_root.add_child(name_lbl)

		# Nút bấm trong suốt phủ đúng kích thước lá bài (KHÔNG scale/phình kích thước).
		var hit_btn := Button.new()
		hit_btn.flat = true
		hit_btn.set_anchors_preset(Control.PRESET_FULL_RECT)
		hit_btn.tooltip_text = ""
		hit_btn.mouse_entered.connect(_animate_card_banner.bind(banner_root, true, banner_show_y, banner_hide_y))
		hit_btn.mouse_exited.connect(_animate_card_banner.bind(banner_root, false, banner_show_y, banner_hide_y))
		hit_btn.pressed.connect(_on_card_pressed.bind(i))
		card_root.add_child(hit_btn)

		_hand_box.add_child(slot)

	_refresh_combo_highlights(preview)

	if selected.is_empty():
		var full_shield := PRStatusEffects.shield_from_unplayed(state.hand, state.shield_multiplier)
		_preview_label.text = "Chọn lá để Ra Chiêu, hoặc bấm Thủ nhận +%d Giáp (1 lượt · ×%.0f)" % [
			full_shield, state.shield_multiplier]
		_play_button.text = "🛡 Thủ · +%d Giáp" % full_shield
	else:
		if state.auto_damage_preview:
			_preview_label.text = PRDamageCalculator.format_preview(preview) \
				+ "\nGiáp +%d · 1 lượt (×%.0f)" % [int(preview["shield_gain"]), state.shield_multiplier]
			_play_button.text = "⚔ Ra Chiêu! · %d" % int(preview["total_before_shield"])
		else:
			var names: Array[String] = []
			for combo in preview["combos"]:
				names.append(String(combo["name"]))
			_preview_label.text = " + ".join(names)
			_play_button.text = "⚔ Ra Chiêu!"


func _refresh_consumables() -> void:
	for child in _consumable_box.get_children():
		child.queue_free()
	var active_items: Array = []
	for item in state.consumables:
		if int(item.get("count", 0)) > 0:
			active_items.append(item)
	var still_exists := false
	for i in range(4):
		if i < active_items.size():
			var item: Dictionary = active_items[i]
			var item_id := String(item.get("id", ""))
			var icon := String(item.get("icon", "✦"))
			var count := int(item.get("count", 0))
			var slot := _button("%s\nx%d" % [icon, count], "", 18)
			slot.custom_minimum_size = Vector2(68, 68)
			slot.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			slot.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			if item_id == _selected_consumable_id:
				still_exists = true
				slot.modulate = Color(1.15, 1.10, 0.85)
			slot.mouse_entered.connect(_show_item_tooltip.bind(item, slot))
			slot.mouse_exited.connect(_hide_item_tooltip)
			slot.pressed.connect(_on_consumable_slot_pressed.bind(item, slot))
			_consumable_box.add_child(slot)
		else:
			var empty := _button("", "", 18)
			empty.custom_minimum_size = Vector2(68, 68)
			empty.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			empty.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			empty.modulate = Color(1, 1, 1, 0.35)
			empty.disabled = true
			empty.mouse_entered.connect(_show_empty_item_tooltip.bind(empty))
			empty.mouse_exited.connect(_hide_item_tooltip)
			_consumable_box.add_child(empty)
	if not still_exists:
		_hide_item_use_button()


func _show_item_tooltip(item: Dictionary, slot: Control) -> void:
	var item_name := String(item.get("name", "Vật phẩm"))
	var count := int(item.get("count", 0))
	var desc := String(item.get("description", "Vật phẩm tiêu dùng. Click để mở nút Sử dụng."))
	_item_tooltip_title.text = "%s (x%d)" % [item_name, count]
	_item_tooltip_desc.text = desc
	var rect := slot.get_global_rect()
	_item_tooltip_panel.position = Vector2(rect.position.x + rect.size.x + 10.0, rect.position.y)
	_item_tooltip_panel.reset_size()
	_item_tooltip_panel.visible = true


func _show_empty_item_tooltip(slot: Control) -> void:
	_item_tooltip_title.text = "Ô vật phẩm trống"
	_item_tooltip_desc.text = "Chứa vật phẩm tiêu dùng (tối đa 3 item/trận, dùng không tốn lượt)."
	var rect := slot.get_global_rect()
	_item_tooltip_panel.position = Vector2(rect.position.x + rect.size.x + 10.0, rect.position.y)
	_item_tooltip_panel.reset_size()
	_item_tooltip_panel.visible = true


func _hide_item_tooltip() -> void:
	if _item_tooltip_panel:
		_item_tooltip_panel.visible = false


func _show_combo_tooltip(data: Dictionary, row: Control) -> void:
	if bool(data.get("requires_six", false)) and state.play_limit < 6:
		return
	var group_name := String(PRComboData.GROUP_NAMES.get(String(data.get("group", "")), ""))
	_combo_tooltip_title.text = "◈ %s" % String(data["name"])
	_combo_tooltip_group.text = "◇ %s" % group_name
	_combo_tooltip_stats.text = "%d  ×  %.1f" % [
		int(data["base_points"]), float(data["base_mult"])]
	_combo_tooltip_desc.text = String(data.get("description", ""))
	_combo_tooltip_panel.reset_size()
	var rect := row.get_global_rect()
	var panel_w := maxf(316.0, _combo_tooltip_panel.size.x)
	var x := maxf(24.0, _combo_panel.global_position.x - panel_w - 14.0)
	var y := clampf(rect.position.y - 12.0, 24.0, 900.0)
	_combo_tooltip_panel.position = Vector2(x, y)
	_combo_tooltip_panel.visible = true


func _hide_combo_tooltip() -> void:
	if _combo_tooltip_panel:
		_combo_tooltip_panel.visible = false


func _animate_card_banner(banner: Control, show: bool,
		show_y: float = 232.0, hide_y: float = 248.0) -> void:
	if not is_instance_valid(banner):
		return
	var tw := banner.create_tween()
	tw.set_parallel(true)
	tw.set_trans(Tween.TRANS_CUBIC)
	tw.set_ease(Tween.EASE_OUT if show else Tween.EASE_IN)
	tw.tween_property(banner, "modulate:a", 1.0 if show else 0.0, 0.16 if show else 0.13)
	tw.tween_property(banner, "position:y", show_y if show else hide_y, 0.16 if show else 0.13)


## Làm sáng đầu dòng các Hợp Chiêu đang kích hoạt trên Bảng Hợp Chiêu khi chọn bài,
## đồng thời ẩn các combo 6 lá (giữ nguyên khoảng trống đáy nhóm) khi chưa mở lá thứ 6.
func _refresh_combo_highlights(preview: Dictionary) -> void:
	var active_ids := {}
	if not preview.is_empty():
		for combo in preview.get("combos", []):
			active_ids[String(combo["id"])] = true
	var unlocked_six := state.play_limit >= 6
	for combo_id in _combo_rows.keys():
		var entry: Dictionary = _combo_rows[combo_id]
		var panel: PanelContainer = entry["panel"]
		var dot: Label = entry["dot"]
		var name_lbl: Label = entry["name_label"]
		var pow_lbl: Label = entry["pow_label"]
		var mult_lbl: Label = entry["mult_label"]
		var hidden_six := bool(entry["requires_six"]) and not unlocked_six
		if hidden_six:
			panel.modulate.a = 0.0
			panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
			continue
		panel.modulate.a = 1.0
		panel.mouse_filter = Control.MOUSE_FILTER_STOP
		if active_ids.has(combo_id):
			var lit := StyleBoxFlat.new()
			lit.bg_color = Color(0.24, 0.44, 0.22, 0.88)
			lit.border_color = Color(1.0, 0.88, 0.32, 1.0)
			lit.border_width_left = 4
			lit.set_corner_radius_all(4)
			lit.content_margin_left = 6
			lit.content_margin_right = 4
			lit.content_margin_top = 1
			lit.content_margin_bottom = 1
			panel.add_theme_stylebox_override("panel", lit)
			dot.text = "◆"
			dot.add_theme_color_override("font_color", Color(1.0, 0.92, 0.35))
			name_lbl.add_theme_color_override("font_color", Color(1.0, 0.98, 0.82))
			pow_lbl.add_theme_color_override("font_color", Color(1.0, 0.98, 0.82))
			mult_lbl.add_theme_color_override("font_color", Color(0.75, 1.0, 0.65))
		else:
			panel.add_theme_stylebox_override("panel", entry["idle_style"])
			dot.text = "·"
			dot.add_theme_color_override("font_color", Color(0.55, 0.55, 0.52))
			name_lbl.add_theme_color_override("font_color", entry["base_color"])
			pow_lbl.add_theme_color_override("font_color", Color(0.92, 0.94, 0.88))
			mult_lbl.add_theme_color_override("font_color", Color(0.76, 0.94, 0.78))


func _hide_item_use_button() -> void:
	_selected_consumable_id = ""
	if _item_use_button:
		_item_use_button.visible = false


func _on_consumable_slot_pressed(item: Dictionary, slot: Button) -> void:
	var item_id := String(item.get("id", ""))
	if _item_use_button.visible and _selected_consumable_id == item_id:
		_hide_item_use_button()
		return
	_selected_consumable_id = item_id
	var rect := slot.get_global_rect()
	var btn_w := 96.0
	var btn_x := maxf(16.0, rect.position.x + (rect.size.x - btn_w) * 0.5)
	var btn_y := rect.position.y + rect.size.y + 6.0
	_item_use_button.position = Vector2(btn_x, btn_y)
	_item_use_button.size = Vector2(btn_w, 38.0)
	_item_use_button.visible = true


func _on_use_selected_consumable_pressed() -> void:
	var item_id := _selected_consumable_id
	_hide_item_use_button()
	_hide_item_tooltip()
	if item_id != "":
		_on_consumable_pressed(item_id)


func _refresh_stone_list() -> void:
	var lines: Array[String] = ["Đá Cổ Ngữ", ""]
	if state.blessing_ids.is_empty() and state.curse_ids.is_empty():
		lines.append("Đá chưa khắc vết nào.")
	for blessing_id in state.blessing_ids:
		var blessing := PRBlessings.get_blessing(blessing_id)
		lines.append("╱ Cổ ngữ: %s — %s" % [blessing.get("name", blessing_id),
			blessing.get("description", "")])
	for curse_id in state.curse_ids:
		var curse := PRBlessings.get_curse(curse_id)
		lines.append("╲ Lời nguyền: %s — %s" % [curse.get("name", curse_id),
			curse.get("description", "")])
	_stone_list.text = "\n".join(lines)


func _refresh_map() -> void:
	for child in _map_box.get_children():
		child.queue_free()
	var columns: Array = state.map_data.get("columns", [])
	for column in range(columns.size()):
		var column_box := VBoxContainer.new()
		column_box.add_theme_constant_override("separation", 8)
		column_box.add_child(_label("Ải %d" % (column + 1), 20, Color(1.0, 0.92, 0.65)))
		for node in columns[column]:
			var node_button := _button(String(PRMapGenerator.NODE_NAMES.get(node["type"], node["type"])),
				"Đi tới nút này trên bản đồ Màn %d." % state.act, 18)
			node_button.custom_minimum_size = Vector2(150, 64)
			node_button.disabled = column != state.map_column
			if column < state.map_column:
				node_button.modulate = Color(1, 1, 1, 0.4)
			node_button.pressed.connect(_on_map_node_pressed.bind(node))
			column_box.add_child(node_button)
		_map_box.add_child(column_box)


# ---------------------------------------------------------------- Tinh Thông UI

func _open_mastery_panel() -> void:
	_mastery_selected_deck_idx = -1
	_mastery_choices = []
	_rebuild_mastery_panel()
	_mastery_panel.visible = true


func _rebuild_mastery_panel() -> void:
	for child in _mastery_box.get_children():
		child.queue_free()
	_mastery_box.add_child(_label(
		"Tinh Thông Võ Học (còn %d điểm)" % state.pending_mastery_points,
		28, Color(1.0, 0.90, 0.55)))
	if state.pending_mastery_points <= 0:
		var close_btn := _button("Đóng", "", 22)
		close_btn.pressed.connect(func() -> void: _mastery_panel.visible = false)
		_mastery_box.add_child(close_btn)
		return
	if _mastery_selected_deck_idx < 0:
		_mastery_box.add_child(_label("Bước 1: Chọn 1 lá bài trong bộ bài để thăng tiến:", 22, Color(0.95, 0.94, 0.90)))
		var grid := GridContainer.new()
		grid.columns = 4
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 8)
		for idx in range(state.deck_cards.size()):
			var c: Dictionary = state.deck_cards[idx]
			var btn := _button("%s (Công %d)" % [PRDeck.card_label(c), PRDeck.card_power(c)],
				PRDeck.card_full_name(c), 18)
			btn.custom_minimum_size = Vector2(210, 48)
			btn.pressed.connect(func() -> void:
				_mastery_selected_deck_idx = idx
				_mastery_choices = state.generate_mastery_choices(state.deck_cards[idx])
				_rebuild_mastery_panel())
			grid.add_child(btn)
		_mastery_box.add_child(grid)
	else:
		var c: Dictionary = state.deck_cards[_mastery_selected_deck_idx]
		_mastery_box.add_child(_label(
			"Bước 2: Chọn 1 trong 3 hướng Tinh Thông cho %s (Công %d):" % [
				PRDeck.card_full_name(c), PRDeck.card_power(c)],
			22, Color(0.95, 0.94, 0.90)))
		for choice in _mastery_choices:
			var btn := _button("%s — %s" % [choice["name"], choice["description"]], "", 20)
			btn.pressed.connect(func() -> void:
				state.apply_mastery_choice(_mastery_selected_deck_idx, choice)
				_mastery_selected_deck_idx = -1
				_mastery_choices = []
				if state.pending_mastery_points <= 0:
					_mastery_panel.visible = false
				else:
					_rebuild_mastery_panel()
				_status_label.text = "Đã khắc Tinh Thông: %s!" % String(choice["name"])
				_refresh())
			_mastery_box.add_child(btn)
	var cancel_btn := _button("Để sau", "Đóng bảng, giữ lại điểm Tinh Thông.", 20)
	cancel_btn.pressed.connect(func() -> void: _mastery_panel.visible = false)
	_mastery_box.add_child(cancel_btn)


# ---------------------------------------------------------------- actions

func _on_card_pressed(index: int) -> void:
	AudioMan.play_sfx("card_select", "UI", -12.0)
	if selected.has(index):
		selected.erase(index)
	elif selected.size() < state.play_limit:
		selected.append(index)
		selected.sort()
	else:
		_status_label.text = "Tối đa đánh %d lá trong lượt này." % state.play_limit
	_refresh()


func _on_redraw_pressed() -> void:
	if state.redraw(selected):
		var changed: Array[int] = state.last_redrawn_indices.duplicate()
		selected.clear()
		_status_label.text = ""
		AudioMan.play_sfx("card_flip")
		_refresh()
		# Chỉ chạy hiệu ứng lật ở đúng những lá bài vừa đổi; lá giữ nguyên đứng yên hoàn toàn.
		var slots := _hand_box.get_children()
		for idx in changed:
			if idx >= 0 and idx < slots.size() and slots[idx].get_child_count() > 0:
				var card_root := slots[idx].get_child(0) as Control
				if card_root:
					PRCardJuice.flip(card_root)
	else:
		_status_label.text = "Không đổi bài được: hết lượt đổi hoặc chưa chọn lá."
		_refresh()


func _on_play_pressed() -> void:
	var is_defend := selected.is_empty()
	var elements: Array = []
	for index in selected:
		var element := String(state.hand[index].get("element", ""))
		if element != "" and not elements.has(element):
			elements.append(element)
	var result := state.play_cards(selected)
	selected.clear()
	if not is_defend:
		var enemy_at := Vector2(1200, 490)
		var cat_base := _cat_label.position
		var lunge := create_tween()
		lunge.tween_property(_cat_label, "position:x", cat_base.x + 260.0, 0.13) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		lunge.tween_property(_cat_label, "position:x", cat_base.x, 0.30) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		Fx.combat_hit(enemy_at, result.get("lines", []),
			int(result["total_before_shield"]), int(result["combo_count"]),
			bool(result.get("is_crit", false)),
			int(result.get("tam_hop_multiplier", 1)), elements)
		Fx.hit_flash(_enemy_label, Color(1.0, 0.55, 0.40) if bool(result.get("is_crit", false)) else Color.WHITE)
		AudioMan.play_sfx("slash")
		AudioMan.play_sfx("crit" if bool(result.get("is_crit", false)) else "hit")
		for element in elements:
			AudioMan.play_sfx(String(element))
		if int(result.get("tam_hop_multiplier", 1)) > 1:
			AudioMan.play_sfx("tam_hop")
			AudioMan.duck_music(7.0, 0.45)
		elif bool(result.get("is_crit", false)):
			AudioMan.duck_music(5.0, 0.30)
		AudioMan.set_music_intensity(clampf(0.30 + 0.16 * float(result["combo_count"]), 0.0, 1.0))
	if int(result.get("shield_gain", 0)) > 0:
		Fx.burst(Vector2(420, 470), "shield", 26 if is_defend else 20)
		if is_defend:
			AudioMan.play_sfx("shield")
	if int(result.get("heal_from_cards", 0)) > 0:
		Fx.burst(Vector2(420, 470), "heal", 20)
	var enemy_action: Dictionary = result.get("enemy_action", {})
	if int(enemy_action.get("shield_absorbed", 0)) > 0:
		Fx.shield_block(Vector2(420, 470), int(enemy_action["shield_absorbed"]))
		AudioMan.play_sfx("shield")
	if int(enemy_action.get("damage_to_player", 0)) > 0:
		Fx.hit_flash(_cat_label, Color(1.0, 0.45, 0.40))
		Fx.damage_number(Vector2(380, 330), int(enemy_action["damage_to_player"]),
			Color(1.0, 0.50, 0.45), 46)
	if bool(result["enemy_defeated"]):
		var exp_msg := " (+%d EXP Tinh Thông)" % int(result.get("exp_gained", 0))
		_status_label.text = "Thắng trận!" + exp_msg
		Fx.reward_burst(Vector2(960, 420))
		AudioMan.play_sfx("reward")
		AudioMan.set_music_intensity(0.15)
		_show_reward()
	elif state.hp <= 0:
		_status_label.text = "Mèo gục rồi. Bấm bánh răng để chơi lại."
	elif is_defend:
		_status_label.text = "Thủ! Nhận +%d Giáp (1 lượt)." % int(result.get("shield_gain", 0))
	else:
		_status_label.text = "Chí mạng!" if bool(result.get("is_crit", false)) else ""
	_refresh()
	Fx.register_shake_targets([_cat_label, _enemy_label])


func _on_gear_pressed() -> void:
	_settings_panel.visible = not _settings_panel.visible
	if _settings_panel.visible:
		PRCardJuice.pop(_settings_panel, 1.03, 0.18)


func _on_consumable_pressed(item_id: String) -> void:
	if not state.use_consumable(item_id):
		return
	match item_id:
		"dan_hoi_mau":
			Fx.burst(Vector2(420, 470), "heal", 30)
			AudioMan.play_sfx("heal")
			_status_label.text = "Dùng Đan Hồi Máu: +300 HP!"
		"dan_giap":
			Fx.burst(Vector2(420, 470), "shield", 28)
			AudioMan.play_sfx("shield")
			_status_label.text = "Dùng Đan Giáp: +200 Giáp (1 lượt)!"
		"dan_doi_bai":
			AudioMan.play_sfx("card_flip")
			_status_label.text = "Dùng Đan Đổi Bài: +2 lượt Đổi bài!"
		"dan_bao_kich":
			AudioMan.play_sfx("crit")
			_status_label.text = "Dùng Đan Bạo Kích: lượt tới chắc chắn Chí mạng!"
	_refresh()


func _on_map_node_pressed(node: Dictionary) -> void:
	_map_panel.visible = false
	var max_col := int(state.map_data.get("column_count", 9)) - 1
	state.map_column = mini(state.map_column + 1, max_col)
	match String(node["type"]):
		"monster":
			var pool := PREnemies.MONSTER_POOL
			state.start_battle(pool[state.rng.randi_range(0, pool.size() - 1)])
		"elite":
			state.start_battle(PREnemies.ELITE_POOL[0])
		"boss":
			state.start_battle(PREnemies.BOSS_ID)
		"chest":
			var pool := PRRelics.available_pool(
				PRRelics.has_tam_hop_song_boi(state.relic_ids), "normal")
			var relic: Dictionary = pool[state.rng.randi_range(0, pool.size() - 1)]
			if not state.relic_ids.has(String(relic["id"])):
				state.relic_ids.append(String(relic["id"]))
			_status_label.text = "Rương: nhận cổ vật %s" % String(relic["name"])
		"statue":
			state.pending_mastery_points += 1
			_status_label.text = "Tượng võ học: nhận ngay 1 điểm Tinh Thông Võ Học!"
		"black_market":
			var cards := PRRewards.generate_card_options(state.rng, 1, state.act)
			if state.gold >= 30 and not cards.is_empty():
				state.gold -= 30
				state.add_card_to_deck(cards[0])
				_status_label.text = "Chợ đen: mua lá %s (-30 vàng)." % PRDeck.card_full_name(cards[0])
			else:
				_status_label.text = "Chợ đen: không đủ 30 vàng để mua bài."
		"shop":
			if state.gold >= 30:
				state.gold -= 30
				state.consumables[0]["count"] = int(state.consumables[0]["count"]) + 1
				_status_label.text = "Cửa hàng: mua Đan Hồi Máu (-30 vàng)."
			else:
				_status_label.text = "Cửa hàng: không đủ 30 vàng."
		"camp":
			var heal := int(round(float(state.max_hp) * 0.30))
			state.hp = mini(state.max_hp, state.hp + heal)
			_status_label.text = "Trại nghỉ: hồi 30%% máu tối đa (+%d HP)." % heal
		"event":
			state.gain_mastery_exp(int(PRGameState.EXP_BY_SOURCE["event"]))
			_status_label.text = "Sự kiện: +30 EXP Tinh Thông Võ Học!"
		_:
			state.start_battle(PREnemies.MONSTER_POOL[0])
	selected.clear()
	_refresh()


func _show_reward() -> void:
	var tier := String(state.enemy.get("tier", "monster"))
	var is_elite := tier == "elite"
	_pending_reward = PRRewards.generate(state.rng, state.blessing_ids, is_elite, state.act)
	if tier == "elite" or tier == "boss":
		var relic_pool := PRRelics.available_pool(
			PRRelics.has_tam_hop_song_boi(state.relic_ids), tier)
		var unowned: Array = []
		for r in relic_pool:
			if not state.relic_ids.has(String(r["id"])):
				unowned.append(r)
		if not unowned.is_empty():
			var dropped: Dictionary = unowned[state.rng.randi_range(0, unowned.size() - 1)]
			state.relic_ids.append(String(dropped["id"]))
			_pending_reward["relic_drop"] = dropped
	_reward_part1_done = false
	_reward_part3_done = false
	state.gold += int(_pending_reward["gold"])
	AudioMan.play_sfx("coin")
	_rebuild_reward_panel()
	_reward_panel.visible = true


func _rebuild_reward_panel() -> void:
	for child in _reward_box.get_children():
		child.queue_free()
	_reward_box.add_child(_label("Chiến Lợi Phẩm", 32, Color(1.0, 0.92, 0.65)))
	_reward_box.add_child(_label("Vàng +%d (đã cộng)" % int(_pending_reward["gold"]), 24, Color(0.95, 0.94, 0.90)))
	if not _reward_part1_done:
		_reward_box.add_child(_label("Phần 1 — chọn 1:", 22, Color(0.95, 0.94, 0.90)))
		for blessing in _pending_reward["part1_options"]:
			var blessing_button := _button("Cổ ngữ: " + String(blessing["name"]),
				String(blessing["description"]), 22)
			blessing_button.pressed.connect(func() -> void:
				state.apply_blessing(String(blessing["id"]))
				_reward_part1_done = true
				_rebuild_reward_panel()
				_refresh())
			_reward_box.add_child(blessing_button)
		var heal_button := _button("Hồi %d HP" % int(_pending_reward["heal_amount"]),
			"Hồi máu ngay (150–250 HP).", 22)
		heal_button.pressed.connect(func() -> void:
			state.hp = mini(state.max_hp, state.hp + int(_pending_reward["heal_amount"]))
			_reward_part1_done = true
			_rebuild_reward_panel()
			_refresh())
		_reward_box.add_child(heal_button)
		var max_hp_button := _button("Tăng máu tối đa +%d" % int(_pending_reward["max_hp_amount"]),
			"Tăng HP tối đa và hồi chừng đó.", 22)
		max_hp_button.pressed.connect(func() -> void:
			state.max_hp += int(_pending_reward["max_hp_amount"])
			state.hp += int(_pending_reward["max_hp_amount"])
			_reward_part1_done = true
			_rebuild_reward_panel()
			_refresh())
		_reward_box.add_child(max_hp_button)
		var skip1 := _button("Bỏ qua phần 1: +%d vàng" % int(_pending_reward["skip_gold"]),
			"Nhận thêm vàng.", 22)
		skip1.pressed.connect(func() -> void:
			state.gold += int(_pending_reward["skip_gold"])
			_reward_part1_done = true
			_rebuild_reward_panel()
			_refresh())
		_reward_box.add_child(skip1)
	if not _reward_part3_done:
		_reward_box.add_child(_label("Phần 3 — chọn 1 trong 3 lá bài mới (trần 25 lá):", 22, Color(0.95, 0.94, 0.90)))
		var card_row := HBoxContainer.new()
		card_row.add_theme_constant_override("separation", 12)
		for card in _pending_reward["card_options"]:
			var card_button := _button("%s\nCông %d" % [PRDeck.card_label(card), PRDeck.card_power(card)],
				"Thêm lá này vào bộ bài (hoặc kho lưu trữ nếu đủ 25 lá).", 24)
			card_button.custom_minimum_size = Vector2(170, 180)
			card_button.pressed.connect(func() -> void:
				state.add_card_to_deck(card)
				_reward_part3_done = true
				_rebuild_reward_panel()
				_refresh())
			card_row.add_child(card_button)
		_reward_box.add_child(card_row)
		var skip3 := _button("Bỏ qua lá mới: +%d vàng" % int(_pending_reward["skip_gold"]),
			"Nhận thêm vàng.", 22)
		skip3.pressed.connect(func() -> void:
			state.gold += int(_pending_reward["skip_gold"])
			_reward_part3_done = true
			_rebuild_reward_panel()
			_refresh())
		_reward_box.add_child(skip3)
	if _reward_part1_done and _reward_part3_done:
		var continue_button := _button("Đi tiếp: mở bản đồ",
			"Chọn nút tiếp theo trên bản đồ Màn %d." % state.act, 26)
		continue_button.pressed.connect(func() -> void:
			_reward_panel.visible = false
			_refresh_map()
			_map_panel.visible = true
			_refresh())
		_reward_box.add_child(continue_button)
