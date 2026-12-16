extends Control
## Cảnh chính — khung giao diện PC 1920x1080 đến 2560x1440.
## Hệ thống Kiếm / Quyền / Ám Khí — Màn 1 (2001 HP, 16 lá khởi đầu, 16 Hợp Chiêu,
## Tinh Thông Võ Học, bản đồ 9 nút, 4 ô vật phẩm góc trái trên có tooltip viền).

## Luật thật: mặc định mọi lá đều 1 sao khung trắng; chỉ bài thưởng xịn / nâng cấp mới lên 2..5 sao.
const PREVIEW_RANDOM_STAR_TIERS := false

const GROUP_ICONS := {
	"kich_tho": {"symbol": "◈", "color": Color(0.76, 0.52, 0.28)},   # Nâu đất (Thổ)
	"lien_kich": {"symbol": "❖", "color": Color(0.32, 0.88, 0.48)},  # Xanh lá (Khai Diệp — giữ nguyên!)
	"bach_hoa": {"symbol": "✿", "color": Color(0.36, 0.82, 0.98)},   # Xanh dương/cyan (Bách Hoa)
	"linh_khi": {"symbol": "✦", "color": Color(0.86, 0.48, 0.96)},   # Tím (Linh Khí)
}
const GROUP_ORDER: Array[String] = ["kich_tho", "lien_kich", "bach_hoa", "linh_khi"]
const GROUP_DESCRIPTIONS := {
	"kich_tho": "Nhóm tổ hợp Đôi — nền tảng kích hoạt thường xuyên nhất.\nĐặc trưng: kết hợp các cặp lá cùng Thức.\nGồm: Đơn Kích · Song Kích · Song Kích Hợp · Tam Kích Liên Hợp (6 lá).",
	"lien_kich": "Nhóm chuỗi Thức liên tiếp — dễ mở nhịp combo mạnh.\nĐặc trưng: các lá có Thức nối tiếp nhau (1→4, 2→5, 1→5).\nGồm: Tứ Liên Thức · Ngũ Liên Thức.",
	"bach_hoa": "Nhóm tụ nhiều lá cùng Thức — trục sát thương bùng nổ.\nĐặc trưng: gom 3–6 lá cùng Thức (hoặc 3+2 / 3+3 / 4+2).\nGồm: Tam Hoa Tụ Đỉnh · Tam Hoa Song Đỉnh · Tứ Hoa Hợp Tụ · Ngũ Hoa Bách Hợp · Tam Hoa Song Linh (6 lá) · Hoa Hợp Song Tụ (6 lá) · Vạn Hoa Phần Thiên (6 lá).",
	"linh_khi": "Nhóm đồng nhất Vũ khí — sát thương đỉnh điểm hiếm gặp.\nĐặc trưng: 4–6 lá cùng hệ Kiếm / Quyền / Ám Khí.\nGồm: Tứ Tượng Bình Nguyên · Ngũ Khí Triều Nguyên · Hỗn Nguyên Diệt Thế · Lục Đạo Thiên Nguyên (6 lá) · Lục Nguyên Thôn Thiên (6 lá).",
}

var state: PRGameState
var selected: Array[int] = []
var _combat_busy := false
var _hovered_card_index := -1
var _bamboo_bg: PRBambooBackdrop
var _grid_bg: PRGridBackground
var _hero_view: PRChibiCatHero
var _boss_view: PRChibiBossView
var _fan_hand_layout := false
var _card_icon_bars: Array = []
var _card_roots: Array = []
var _card_frames: Array = []
var _card_wild_badges: Array = []
var _relic_slots: Dictionary = {}
var _preview_badges_in_order: Array = []
var _preview_dmg_label: Label
var _last_preview_sig := ""
var _last_card_combo_sigs: Array = []
var _help_button: Button
var _gear_button: Button
var _card_tooltip_panel: PanelContainer
var _card_tooltip_title: Label
var _card_tooltip_body: Label
var _card_detail_panel: PanelContainer
var _card_detail_box: VBoxContainer
var _pile_panel: PanelContainer
var _pile_box: VBoxContainer
var _pile_panel_kind := ""
var _blessing_card_popup: PanelContainer
var _blessing_card_box: VBoxContainer
var _node_panel: PanelContainer
var _node_box: VBoxContainer
var _can_use_mastery_now := false
var _mastery_return_to_map := false
var _last_battle_was_boss := false

var _resource_box: HBoxContainer
var _gold_label: Label
var _than_vat_label: Label
var _linh_hon_label: Label
var _mastery_exp_bar: ProgressBar
var _mastery_exp_text: Label
var _mastery_level_badge: Label
var _mastery_level_icons: HBoxContainer
var _mastery_button: Button
var _mastery_btn_icons: HBoxContainer
var _mastery_btn_label: Label
var _consumable_box: HBoxContainer
var _item_tooltip_panel: PanelContainer
var _item_tooltip_title: Label
var _item_tooltip_desc: Label
var _item_use_button: Button
var _selected_consumable_slot := -1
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
var _intent_button: Button
var _intent_detail_title := ""
var _intent_detail_body := ""
var _map_button: Button
var _preview_box: HBoxContainer
var _hand_box: HBoxContainer
var _draw_button: Button
var _discard_button: Button
var _redraw_button: Button
var _redraw_label: Label
var _play_button: Button
var _play_icon_rect: TextureRect
var _play_text_label: Label
var _relic_box: VBoxContainer
var _stone_view: PRRuneStoneView
var _stone_button: Button
var _stone_count_label: Label
var _combo_panel: PanelContainer
var _combo_rows: Dictionary = {}
var _combo_toggle_button: Button
var _combo_tooltip_panel: PanelContainer
var _combo_tooltip_box: VBoxContainer
var _combo_tooltip_icon: TextureRect
var _combo_tooltip_title: Label
var _combo_tooltip_group: Label
var _combo_tooltip_sep1: ColorRect
var _combo_tooltip_desc: Label
var _combo_tooltip_sep2: ColorRect
var _combo_tooltip_stats: Label
var _tooltip_seq := 0
var _card_textures: Dictionary = {}
var _ui_textures: Dictionary = {}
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
var _reward_gold_done := false
var _reward_part1_done := false
var _reward_part3_done := false
var _reward_view := "index"  # "index" | "blessing" | "cards"
var _hover_preview_blessing_id := ""
var _hover_preview_relic_id := ""
var _last_eval_preview: Dictionary = {}
var _music_volume := 0.0
var _sfx_volume := 0.9
var _show_grid := true

const SETTINGS_CFG_PATH := "user://settings.cfg"
const COMBAT_LOG_PATH := "user://combat_debug.log"


func _ready() -> void:
	state = PRGameState.new()
	state.new_run()
	_load_user_settings()
	_load_card_textures()
	_build_ui()
	if _grid_bg:
		_grid_bg.set_show_grid(_show_grid)
	state.start_battle("slime")
	_refresh()
	Fx.register_shake_targets([_cat_label, _enemy_label])
	Fx.register_wuxia_actors(_hero_view, _boss_view, _bamboo_bg)
	AudioMan.set_bus_slider("Music", _music_volume)
	AudioMan.set_bus_slider("SFX", _sfx_volume)
	AudioMan.set_music_intensity(0.30)


func _load_user_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_CFG_PATH) != OK:
		return
	Fx.settings.reduce_shake = bool(cfg.get_value("settings", "reduce_shake", false))
	Fx.settings.reduce_flash = bool(cfg.get_value("settings", "reduce_flash", false))
	_music_volume = clampf(float(cfg.get_value("settings", "music_volume", 0.0)), 0.0, 1.0)
	_sfx_volume = clampf(float(cfg.get_value("settings", "sfx_volume", 0.9)), 0.0, 1.0)
	state.redraw_mode = String(cfg.get_value("settings", "redraw_mode", "selected"))
	state.auto_damage_preview = bool(cfg.get_value("settings", "auto_damage_preview", false))
	state.allow_view_draw_pile = bool(cfg.get_value("settings", "allow_view_draw_pile", true))
	_fan_hand_layout = bool(cfg.get_value("settings", "fan_hand_layout", false))
	_show_grid = bool(cfg.get_value("settings", "show_grid", true))


func _save_user_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("settings", "reduce_shake", Fx.settings.reduce_shake)
	cfg.set_value("settings", "reduce_flash", Fx.settings.reduce_flash)
	cfg.set_value("settings", "music_volume", _music_volume)
	cfg.set_value("settings", "sfx_volume", _sfx_volume)
	cfg.set_value("settings", "redraw_mode", state.redraw_mode)
	cfg.set_value("settings", "auto_damage_preview", state.auto_damage_preview)
	cfg.set_value("settings", "allow_view_draw_pile", state.allow_view_draw_pile)
	cfg.set_value("settings", "fan_hand_layout", _fan_hand_layout)
	cfg.set_value("settings", "show_grid", _show_grid)
	cfg.save(SETTINGS_CFG_PATH)


func _append_combat_debug_log(result: Dictionary, played_indices: Array[int]) -> void:
	var cards: Array = result.get("cards", [])
	var card_strs: Array[String] = []
	for c in cards:
		card_strs.append("%s(r=%d,s=%d,p=%d)" % [
			PRDeck.card_label(c), int(c.get("rank", 0)), int(c.get("suit", -1)), PRDeck.card_power(c)])
	var combo_strs: Array[String] = []
	for line in result.get("lines", []):
		combo_strs.append("%s[pts=%d,x%.1f,dmg=%d,crit=%s]" % [
			String(line.get("id", "")), int(line.get("total_points", 0)),
			float(line.get("total_mult", 1.0)), int(line.get("final_damage", 0)),
			str(bool(line.get("is_crit", false)))])
	var entry := "[T%d | Act%d Col%d | %s] idx=%s cards=[%s] wild=%s -> combos=[%s] total=%d relics=%s\n" % [
		state.turn_number, state.act, state.map_column, String(state.enemy.get("name", "")),
		str(played_indices), ", ".join(card_strs), str(result.get("wild_identities", {})),
		", ".join(combo_strs), int(result.get("total_before_shield", 0)), str(state.relic_ids)]
	var f: FileAccess = null
	if FileAccess.file_exists(COMBAT_LOG_PATH):
		f = FileAccess.open(COMBAT_LOG_PATH, FileAccess.READ_WRITE)
		if f and f.get_length() > 200000:
			f.close()
			f = FileAccess.open(COMBAT_LOG_PATH, FileAccess.WRITE)
		elif f:
			f.seek_end()
	else:
		f = FileAccess.open(COMBAT_LOG_PATH, FileAccess.WRITE)
	if f:
		f.store_string(entry)
		f.close()


func _load_card_textures() -> void:
	var paths := {
		"bg": "res://assets/art/cards/nen-la-bai.png",
		"bg_wild": "res://assets/art/cards/nen-than-thong-ultimate.png",
		"bg_wild_2": "res://assets/art/cards/nen-than-thong-tier-2.png",
		"bg_wild_3": "res://assets/art/cards/nen-than-thong-tier-3.png",
		"bg_wild_4": "res://assets/art/cards/nen-than-thong-tier-4.png",
		"bg_wild_5": "res://assets/art/cards/nen-than-thong-tier-5.png",
		"frame_0": "res://assets/art/cards/khung-0-sao-so-khai.png",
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
	_load_ui_textures()


func _load_ui_textures() -> void:
	var ui_paths := {
		"suit_0": "res://assets/art/ui/suits/suit_kiem.png",
		"suit_1": "res://assets/art/ui/suits/suit_quyen.png",
		"suit_2": "res://assets/art/ui/suits/suit_am_khi.png",
		"group_kich_tho": "res://assets/art/ui/groups/group_kich_tho.png",
		"group_lien_kich": "res://assets/art/ui/groups/group_lien_kich.png",
		"group_bach_hoa": "res://assets/art/ui/groups/group_bach_hoa.png",
		"group_linh_khi": "res://assets/art/ui/groups/group_linh_khi.png",
		"res_gold": "res://assets/art/ui/resources/res_gold.png",
		"res_than_vat": "res://assets/art/ui/resources/res_than_vat.png",
		"res_linh_hon": "res://assets/art/ui/resources/res_linh_hon.png",
		"item_dan_hoi_mau": "res://assets/art/ui/items/item_dan_hoi_mau.png",
		"item_dan_giap": "res://assets/art/ui/items/item_dan_giap.png",
		"item_dan_bao_kich": "res://assets/art/ui/items/item_dan_bao_kich.png",
		"item_dan_doi_bai": "res://assets/art/ui/items/item_dan_doi_bai.png",
		"btn_help": "res://assets/art/ui/buttons/btn_help.png",
		"btn_settings": "res://assets/art/ui/buttons/btn_settings.png",
		"btn_attack": "res://assets/art/ui/buttons/btn_attack.png",
		"btn_redraw": "res://assets/art/ui/buttons/btn_redraw.png",
		"btn_star": "res://assets/art/ui/buttons/btn_star.png",
		"btn_thang_tien_green": "res://assets/art/ui/buttons/btn_thang_tien_green.png",
		"hero_chibi": "res://assets/art/characters/hero_chibi_swordsman.png",
		"hero_avatar_logo": "res://assets/art/ui/hud/hero_avatar_logo.png",
		"hud_hero_bar": "res://assets/art/ui/hud/hero_hud_avatar_bar_empty.png",
	}
	for key in ui_paths.keys():
		if ResourceLoader.exists(String(ui_paths[key])):
			_ui_textures[key] = load(String(ui_paths[key]))


func _icon_rect(tex: Texture2D, sz: Vector2) -> TextureRect:
	var tr := TextureRect.new()
	# BẮT BUỘC đặt expand_mode TRƯỚC texture & size để Godot không ép size về kích thước ảnh gốc (160x160).
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.texture = tex
	tr.custom_minimum_size = sz
	tr.size = sz
	tr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	tr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr


func _frame_texture_for_card(card: Dictionary, slot_index: int = 0) -> Texture2D:
	var tier := clampi(int(card.get("star_tier", 0)), 0, 5)
	if PREVIEW_RANDOM_STAR_TIERS:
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
	button.tooltip_text = ""
	button.add_theme_font_size_override("font_size", font_size)
	button.custom_minimum_size = Vector2(72, 56)
	PRUiPop.attach(button)
	button.mouse_entered.connect(func() -> void: AudioMan.play_ui("ui_hover"))
	button.pressed.connect(func() -> void:
		_hide_combo_tooltip()
		AudioMan.play_ui("ui_click"))
	if tooltip != "":
		var clean_title := text.replace("\n", " ").strip_edges()
		var body_text := tooltip
		if clean_title == "" and tooltip.contains(":"):
			var idx := tooltip.find(":")
			clean_title = tooltip.substr(0, idx).strip_edges()
			body_text = tooltip.substr(idx + 1).strip_edges()
		_attach_hover_tooltip(button, clean_title, body_text)
	return button


func _attach_hover_tooltip(control: Control, title: String, body: String,
		subtitle: String = "", stats: String = "", prefer_side: String = "auto") -> void:
	control.tooltip_text = ""
	if control.mouse_filter == Control.MOUSE_FILTER_IGNORE:
		control.mouse_filter = Control.MOUSE_FILTER_STOP
	control.mouse_entered.connect(func() -> void:
		_show_unified_tooltip(title, subtitle, stats, body, control, prefer_side))
	control.mouse_exited.connect(_hide_combo_tooltip)


func _place(control: Control, x: float, y: float, w: float, h: float) -> Control:
	control.position = Vector2(x, y)
	control.size = Vector2(w, h)
	add_child(control)
	return control


func _build_ui() -> void:
	_bamboo_bg = PRBambooBackdrop.new()
	_bamboo_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bamboo_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bamboo_bg)

	_grid_bg = PRGridBackground.new()
	_grid_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_grid_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_grid_bg)

	# Góc trái trên: Cụm Avatar + Ống HP (trên) + Ống EXP (dưới) theo bộ Chibi HUD.
	var hp_bg := StyleBoxFlat.new()
	hp_bg.bg_color = Color(0.15, 0.15, 0.15, 0.85)
	hp_bg.border_color = Color(0.08, 0.08, 0.08, 0.95)
	hp_bg.set_border_width_all(1)
	hp_bg.set_corner_radius_all(5)
	var player_hp_fill := StyleBoxFlat.new()
	player_hp_fill.bg_color = Color(0.18, 0.72, 0.28, 0.98)
	player_hp_fill.set_corner_radius_all(4)
	var enemy_hp_fill := StyleBoxFlat.new()
	enemy_hp_fill.bg_color = Color(0.82, 0.20, 0.20, 0.98)
	enemy_hp_fill.set_corner_radius_all(4)

	var exp_bg := StyleBoxFlat.new()
	exp_bg.bg_color = Color(0.12, 0.15, 0.18, 0.88)
	exp_bg.set_corner_radius_all(4)
	var exp_fill := StyleBoxFlat.new()
	exp_fill.bg_color = Color(0.24, 0.64, 0.94, 0.98)
	exp_fill.set_corner_radius_all(4)

	var hud_root := Control.new()
	hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(hud_root, 12, 8, 420, 122)

	# Nền tròn tối lọt lòng Avatar (trái) & Level kinh nghiệm (phải) đặt DƯỚI khung HUD.
	var av_bg := Panel.new()
	av_bg.position = Vector2(20, 21)
	av_bg.size = Vector2(84, 84)
	av_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var av_st := StyleBoxFlat.new()
	av_st.bg_color = Color(0.08, 0.12, 0.14, 0.94)
	av_st.set_corner_radius_all(42)
	av_bg.add_theme_stylebox_override("panel", av_st)
	hud_root.add_child(av_bg)
	if _ui_textures.has("hero_avatar_logo"):
		var av_pic := _icon_rect(_ui_textures["hero_avatar_logo"], Vector2(82, 82))
		av_pic.position = Vector2(21, 22)
		hud_root.add_child(av_pic)
	elif _ui_textures.has("hero_chibi"):
		var av_pic := _icon_rect(_ui_textures["hero_chibi"], Vector2(68, 68))
		av_pic.position = Vector2(28, 29)
		hud_root.add_child(av_pic)

	var lv_bg := Panel.new()
	lv_bg.position = Vector2(368, 41)
	lv_bg.size = Vector2(44, 44)
	lv_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lv_st := StyleBoxFlat.new()
	lv_st.bg_color = Color(0.09, 0.11, 0.15, 0.96)
	lv_st.set_corner_radius_all(22)
	lv_bg.add_theme_stylebox_override("panel", lv_st)
	hud_root.add_child(lv_bg)

	# Thanh HP người chơi nằm TRÊN ống EXP, lọt khít rãnh trên của khung HUD 002 (1).
	_player_hp = ProgressBar.new()
	_player_hp.position = Vector2(110, 29)
	_player_hp.size = Vector2(254, 28)
	_player_hp.show_percentage = false
	_player_hp.add_theme_stylebox_override("background", hp_bg)
	_player_hp.add_theme_stylebox_override("fill", player_hp_fill)
	hud_root.add_child(_player_hp)

	# Thanh EXP Tinh Thông nằm DƯỚI ống HP, lọt khít rãnh dưới của khung HUD 002 (1).
	_mastery_exp_bar = ProgressBar.new()
	_mastery_exp_bar.position = Vector2(113, 68)
	_mastery_exp_bar.size = Vector2(250, 24)
	_mastery_exp_bar.show_percentage = false
	_attach_hover_tooltip(_mastery_exp_bar, "✦ Tinh Thông Võ Học",
		"Đầy ống EXP chọn 1 lá bài thăng tiến (tối đa cấp 10).", "Kinh nghiệm nâng cấp", "", "right")
	_mastery_exp_bar.add_theme_stylebox_override("background", exp_bg)
	_mastery_exp_bar.add_theme_stylebox_override("fill", exp_fill)
	hud_root.add_child(_mastery_exp_bar)

	# Khung HUD đồng-trúc đè lên trên mép thanh HP/EXP & 2 vòng tròn để che gọn góc vuông.
	if _ui_textures.has("hud_hero_bar"):
		var hud_bg := _icon_rect(_ui_textures["hud_hero_bar"], Vector2(420, 122))
		hud_bg.position = Vector2.ZERO
		hud_root.add_child(hud_bg)

	_player_hp_text = _label("", 13, Color(1, 1, 1))
	_player_hp_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_player_hp_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_player_hp_text.position = Vector2(110, 29)
	_player_hp_text.size = Vector2(254, 27)
	_player_hp_text.add_theme_constant_override("outline_size", 3)
	_player_hp_text.add_theme_color_override("font_outline_color", Color(0.04, 0.08, 0.06, 0.92))
	_player_hp_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(_player_hp_text)

	_mastery_exp_text = _label("0 / 100", 12, Color(0.98, 0.98, 0.96))
	_mastery_exp_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mastery_exp_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_mastery_exp_text.position = Vector2(113, 68)
	_mastery_exp_text.size = Vector2(250, 23)
	_mastery_exp_text.add_theme_constant_override("outline_size", 3)
	_mastery_exp_text.add_theme_color_override("font_outline_color", Color(0.05, 0.08, 0.14, 0.92))
	_mastery_exp_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(_mastery_exp_text)

	# Ô tròn bên phải của khung HUD: hiển thị trực tiếp Level Tinh Thông Võ Học.
	_mastery_level_badge = _label("0", 19, Color(1.0, 0.90, 0.48))
	_mastery_level_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mastery_level_badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_mastery_level_badge.position = Vector2(368, 41)
	_mastery_level_badge.size = Vector2(44, 44)
	_mastery_level_badge.add_theme_constant_override("outline_size", 4)
	_mastery_level_badge.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.02, 0.95))
	_mastery_level_badge.mouse_filter = Control.MOUSE_FILTER_PASS
	_attach_hover_tooltip(_mastery_level_badge, "✦ Cấp Tinh Thông Võ Học",
		"Cấp hiện tại của nhân vật (tối đa cấp 10). Mỗi cấp mở khóa điểm Thăng Tiến nâng cấp lá bài.",
		"Cấp độ kinh nghiệm", "", "right")
	hud_root.add_child(_mastery_level_badge)

	# Giáp + dấu + lớn Thăng tiến đặt thẳng hàng theo cùng 1 trục dọc x = 442 bên phải cụm HUD.
	_player_shield_label = _place(_label("", 20), 442, 34, 120, 26)
	_mastery_level_icons = HBoxContainer.new()  # Giữ ref ẩn (không vẽ dấu + thừa khi chưa lên cấp)
	_mastery_level_icons.visible = false
	_mastery_button = Button.new()
	_mastery_button.flat = true
	_mastery_button.focus_mode = Control.FOCUS_NONE
	_mastery_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_mastery_button.visible = false
	_mastery_button.pressed.connect(func() -> void: _open_mastery_panel(false))
	_attach_hover_tooltip(_mastery_button, "✦ Thăng Tiến Võ Học",
		"Đã lên cấp! Dùng ở giai đoạn sau khi nhận thưởng hoặc hạ gục Boss (có thể để dành).",
		"Điểm Thăng Tiến", "", "right")
	var mbtn_hbox := HBoxContainer.new()
	mbtn_hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	mbtn_hbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	mbtn_hbox.add_theme_constant_override("separation", 4)
	mbtn_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mastery_btn_icons = HBoxContainer.new()
	_mastery_btn_icons.add_theme_constant_override("separation", 2)
	_mastery_btn_icons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mastery_btn_label = _label("", 18, Color(0.55, 0.96, 0.52))
	_mastery_btn_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_mastery_btn_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mbtn_hbox.add_child(_mastery_btn_icons)
	mbtn_hbox.add_child(_mastery_btn_label)
	_mastery_button.add_child(mbtn_hbox)
	_place(_mastery_button, 442, 62, 92, 34)

	# Dòng 2 góc trái trên: Vàng | Thần vật | Linh hồn (icon + số, tách bạch rõ ràng với ô vật phẩm).
	_resource_box = HBoxContainer.new()
	_resource_box.add_theme_constant_override("separation", 20)
	var gold_box := HBoxContainer.new()
	gold_box.add_theme_constant_override("separation", 6)
	gold_box.alignment = BoxContainer.ALIGNMENT_CENTER
	gold_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if _ui_textures.has("res_gold"):
		gold_box.add_child(_icon_rect(_ui_textures["res_gold"], Vector2(26, 26)))
	_gold_label = _label("", 20)
	_gold_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_gold_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_gold_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gold_box.add_child(_gold_label)
	_attach_hover_tooltip(gold_box, "Vàng", "Dùng trong run tại Chợ đen / Cửa hàng.", "Tài nguyên trong trận", "", "bottom")
	_resource_box.add_child(gold_box)

	var tv_box := HBoxContainer.new()
	tv_box.add_theme_constant_override("separation", 6)
	tv_box.alignment = BoxContainer.ALIGNMENT_CENTER
	tv_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if _ui_textures.has("res_than_vat"):
		tv_box.add_child(_icon_rect(_ui_textures["res_than_vat"], Vector2(26, 26)))
	_than_vat_label = _label("", 20)
	_than_vat_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_than_vat_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_than_vat_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tv_box.add_child(_than_vat_label)
	_attach_hover_tooltip(tv_box, "Thần vật", "Tài nguyên dùng trong quá trình chơi.", "Tài nguyên trong trận", "", "bottom")
	_resource_box.add_child(tv_box)

	var lh_box := HBoxContainer.new()
	lh_box.add_theme_constant_override("separation", 6)
	lh_box.alignment = BoxContainer.ALIGNMENT_CENTER
	lh_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if _ui_textures.has("res_linh_hon"):
		lh_box.add_child(_icon_rect(_ui_textures["res_linh_hon"], Vector2(26, 26)))
	_linh_hon_label = _label("", 20)
	_linh_hon_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_linh_hon_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_linh_hon_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lh_box.add_child(_linh_hon_label)
	_attach_hover_tooltip(lh_box, "Linh hồn", "Tài nguyên vĩnh viễn nâng cấp ngoài game kiểu roguelite.", "Tài nguyên ngoài trận", "", "bottom")
	_resource_box.add_child(lh_box)
	_place(_resource_box, 126, 128, 420, 32)

	# Dòng 3 góc trái trên: ô vật phẩm sử dụng đặt gọn bên dưới cụm Avatar + HUD.
	_consumable_box = HBoxContainer.new()
	_consumable_box.add_theme_constant_override("separation", 10)
	_place(_consumable_box, 24, 162, 300, 66)

	# Hàng trên: Bản đồ gọn (1 icon + "Ải 1"), Máu quái kéo dài ở giữa trên (chia 4 vạch 25% + ghi tên quái vào ống máu), Lượt.
	_map_button = _button("🗺 Ải 1", "Bản đồ Màn 1 (9 nút): bấm để xem và chọn tuyến đường.", 20)
	_map_button.custom_minimum_size = Vector2(124, 42)
	_place(_map_button, 488, 20, 124, 42)
	_map_button.pressed.connect(func() -> void:
		_refresh_map()
		_map_panel.visible = not _map_panel.visible)
	_map_label = _label("", 18)
	_map_label.visible = false

	_turn_label = _place(_label("", 22, Color(0.95, 0.96, 0.90)), 1426, 22, 120, 40)
	_turn_label.add_theme_constant_override("outline_size", 3)
	_turn_label.add_theme_color_override("font_outline_color", Color(0.03, 0.08, 0.07, 0.95))
	# Thứ tự 3 nút góc phải trên: Hợp Chiêu - ? - ⚙, dàn chính xác N1560 đến mép phải P1860 (300px = bằng Bảng Hợp Chiêu).
	_combo_toggle_button = _button("📜 Hợp Chiêu", "Bật / tắt hiển thị Bảng Hợp Chiêu.", 17)
	_combo_toggle_button.custom_minimum_size = Vector2(188, 46)
	_combo_toggle_button.toggle_mode = true
	_combo_toggle_button.button_pressed = true
	_combo_toggle_button.pressed.connect(func() -> void:
		_combo_panel.visible = _combo_toggle_button.button_pressed
		if not _combo_panel.visible:
			_hide_combo_tooltip())
	_place(_combo_toggle_button, 1560, 18, 188, 46)
	_help_button = _button("?", "Võ Học Toàn Thư: Kiếm/Quyền/Ám Khí, 16 Hợp Chiêu, Cổ vật, Cổ ngữ, Tinh Thông & Bản đồ.", 24)
	_help_button.custom_minimum_size = Vector2(50, 46)
	if _ui_textures.has("btn_help"):
		_help_button.text = ""
		_help_button.icon = _ui_textures["btn_help"]
		_help_button.expand_icon = true
		_help_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_help_button.flat = true
	_help_button.pressed.connect(func() -> void:
		_encyclopedia_panel.visible = not _encyclopedia_panel.visible)
	_place(_help_button, 1754, 18, 50, 46)
	_gear_button = _button("⚙", "Cài đặt: kiểu xòe bài, lưới tọa độ, chế độ Đổi bài, âm thanh, giảm rung/chớp.", 22)
	_gear_button.custom_minimum_size = Vector2(50, 46)
	if _ui_textures.has("btn_settings"):
		_gear_button.text = ""
		_gear_button.icon = _ui_textures["btn_settings"]
		_gear_button.expand_icon = true
		_gear_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_gear_button.flat = true
	_gear_button.pressed.connect(_on_gear_pressed)
	_place(_gear_button, 1810, 18, 50, 46)

	# Cổ vật dọc trái, không khung bọc, slot trống mờ nhạt (hạ xuống dưới ô vật phẩm).
	_place(_label("CỔ VẬT", 20), 24, 244, 140, 30)
	_relic_box = VBoxContainer.new()
	_relic_box.add_theme_constant_override("separation", 10)
	_place(_relic_box, 24, 280, 120, 360)

	# Đá Cổ Ngữ lớn: mép trái A60 (x=60), mép trên 6 660 (y=660), ngay trên cụm Đổi bài.
	var stone_container := Control.new()
	_place(stone_container, 60, 660, 168, 168)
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

	# Nhân vật người chơi: Model Mèo Kiếm Sĩ Rừng Trúc Chibi (tạm ẩn tên nhân vật phía trên đầu).
	_cat_label = _place(_label("", 34), 340, 324, 250, 242)
	_cat_label.clip_contents = false
	_hero_view = PRChibiCatHero.new()
	_hero_view.position = Vector2.ZERO
	_hero_view.size = Vector2(250, 242)
	_cat_label.add_child(_hero_view)

	# Quái / Boss Chibi đứng trên mặt đất bên phải đối diện Mèo Kiếm Sĩ (port 1:1 từ HTML Workbench).
	_enemy_label = _place(_label("", 34), 1100, 336, 320, 250)
	_enemy_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_enemy_label.clip_contents = false
	_boss_view = PRChibiBossView.new()
	_boss_view.position = Vector2.ZERO
	_boss_view.size = Vector2(320, 250)
	_enemy_label.add_child(_boss_view)
	_enemy_name = _label("", 22, Color(0.98, 0.94, 0.86))
	_enemy_name.visible = false

	# Thanh máu quái dời thẳng lên trên cùng giữa (vị trí bản đồ cũ), kéo dài 680px, chia 4 đoạn 25% bằng vạch mờ & ghi tên quái vào trong.
	_enemy_hp = ProgressBar.new()
	_enemy_hp.custom_minimum_size = Vector2(680, 36)
	_enemy_hp.show_percentage = false
	_enemy_hp.add_theme_stylebox_override("background", hp_bg.duplicate())
	_enemy_hp.add_theme_stylebox_override("fill", enemy_hp_fill)
	_place(_enemy_hp, 634, 23, 680, 36)
	for q_i in [1, 2, 3]:
		var tick := ColorRect.new()
		tick.color = Color(1.0, 1.0, 1.0, 0.34)
		tick.position = Vector2(680.0 * 0.25 * float(q_i) - 1.0, 2.0)
		tick.size = Vector2(2.0, 32.0)
		tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_enemy_hp.add_child(tick)
	_enemy_hp_text = _place(_label("", 18, Color(1, 1, 1)), 634, 23, 680, 36)
	_enemy_hp_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_enemy_hp_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_enemy_hp_text.add_theme_constant_override("outline_size", 3)
	_enemy_hp_text.add_theme_color_override("font_outline_color", Color(0.06, 0.02, 0.02, 0.92))
	_enemy_hp_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_enemy_shield_label = _place(_label("", 22, Color(0.75, 0.92, 1.0)), 1322, 26, 98, 30)
	_enemy_shield_label.add_theme_constant_override("outline_size", 3)
	_enemy_shield_label.add_theme_color_override("font_outline_color", Color(0.03, 0.08, 0.12, 0.92))

	# Đòn sắp tới gọn trên đầu quái (vd: "⚔ 64"); rê chuột hoặc bấm vào hiện tooltip thông tin đầy đủ.
	_intent_button = Button.new()
	_intent_button.flat = true
	_intent_button.focus_mode = Control.FOCUS_NONE
	_intent_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_place(_intent_button, 1140, 290, 240, 44)
	_intent_label = _label("", 26, Color(1.0, 0.86, 0.54))
	_intent_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_intent_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_intent_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_intent_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_intent_label.add_theme_constant_override("outline_size", 5)
	_intent_label.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02, 0.95))
	_intent_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intent_button.add_child(_intent_label)
	var show_intent_tip := func() -> void:
		if _intent_detail_body != "":
			_show_unified_tooltip(_intent_detail_title, "Ý định kẻ địch lượt này", "", _intent_detail_body, _intent_button, "left", null, Color(1.0, 0.72, 0.42))
	_intent_button.mouse_entered.connect(show_intent_tip)
	_intent_button.mouse_exited.connect(_hide_combo_tooltip)
	_intent_button.pressed.connect(show_intent_tip)

	_build_combo_table()
	_preview_box = HBoxContainer.new()
	_preview_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_preview_box.add_theme_constant_override("separation", 18)
	_place(_preview_box, 380, 532, 1120, 84)

	# Tay bài giữa dưới (thẳng hàng 234x358 hạ thấp 30px; xòe quạt 254x388 đè 20% kiểu cầm bài thật).
	_hand_box = HBoxContainer.new()
	_hand_box.add_theme_constant_override("separation", 10)
	_hand_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_place(_hand_box, 290, 706, 1340, 360)

	# Cụm 3 nút ĐỔI BÀI (trái dưới): chính xác A60-C240 (w=180), y=840..1020 (h=180).
	var left_cluster := HBoxContainer.new()
	left_cluster.add_theme_constant_override("separation", 6)
	var left_col1 := VBoxContainer.new()
	left_col1.add_theme_constant_override("separation", 6)
	_draw_button = _button("▭+", "Chồng rút: bấm để xem các lá bài còn lại (bật/tắt trong ⚙). Hết thì xào lại chồng bỏ.", 17)
	_draw_button.custom_minimum_size = Vector2(66, 87)
	_draw_button.pressed.connect(_toggle_pile_panel.bind("draw"))
	left_col1.add_child(_draw_button)
	_discard_button = _button("▭✕", "Chồng bỏ: bấm để xem các lá bài đã bỏ.", 17)
	_discard_button.custom_minimum_size = Vector2(66, 87)
	_discard_button.pressed.connect(_toggle_pile_panel.bind("discard"))
	left_col1.add_child(_discard_button)
	left_cluster.add_child(left_col1)
	_redraw_button = _button("", "Đổi bài: mỗi lượt +2, tích lũy tối đa 8. Chế độ đổi nằm trong bánh răng.", 18)
	_redraw_button.custom_minimum_size = Vector2(108, 180)
	_redraw_button.clip_contents = true
	var redraw_vbox := VBoxContainer.new()
	redraw_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	redraw_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	redraw_vbox.add_theme_constant_override("separation", 6)
	redraw_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _ui_textures.has("btn_redraw"):
		redraw_vbox.add_child(_icon_rect(_ui_textures["btn_redraw"], Vector2(68, 68)))
	_redraw_label = _label("Đổi bài\n2/8", 17, Color(0.96, 0.96, 0.94))
	_redraw_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_redraw_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_redraw_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	redraw_vbox.add_child(_redraw_label)
	_redraw_button.add_child(redraw_vbox)
	_redraw_button.pressed.connect(_on_redraw_pressed)
	left_cluster.add_child(_redraw_button)
	_place(left_cluster, 60, 840, 180, 180)

	# Cụm 3 nút THỦ / RA CHIÊU (phải dưới): O1680-P1860 (w=180), y=780..1020 (h=240).
	# Hàng 1 (mép trên 7 780) chia 2:1 (Tự Chọn | Bỏ); hàng 2 mở rộng nút Thủ / Ra Chiêu bù khoảng trống (h=178).
	var right_cluster := VBoxContainer.new()
	right_cluster.add_theme_constant_override("separation", 6)
	var right_row1 := HBoxContainer.new()
	right_row1.add_theme_constant_override("separation", 6)
	var auto_pick_button := _button("Tự Chọn",
		"Tự động chọn tổ hợp bài tối ưu: ưu tiên sát thương cao nhất, sau đó giữ tối đa lá thừa làm Giáp.", 16)
	auto_pick_button.custom_minimum_size = Vector2(116, 56)
	auto_pick_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	auto_pick_button.size_flags_stretch_ratio = 2.0
	auto_pick_button.pressed.connect(func() -> void:
		if _combat_busy:
			return
		selected = state.find_optimal_selection()
		_apply_selection_animations())
	right_row1.add_child(auto_pick_button)
	var clear_button := _button("Bỏ", "Bỏ chọn mọi lá.", 16)
	clear_button.custom_minimum_size = Vector2(58, 56)
	clear_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clear_button.size_flags_stretch_ratio = 1.0
	clear_button.pressed.connect(func() -> void:
		if _combat_busy:
			return
		selected.clear()
		_apply_selection_animations())
	right_row1.add_child(clear_button)
	right_cluster.add_child(right_row1)
	_play_button = _button("", "Chưa chọn lá nào: bấm Thủ để biến cả tay bài thành Giáp 1 lượt. Chọn lá để Ra Chiêu!", 20)
	_play_button.custom_minimum_size = Vector2(180, 178)
	_play_button.clip_contents = true
	_play_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var play_vbox := VBoxContainer.new()
	play_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	play_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	play_vbox.add_theme_constant_override("separation", 6)
	play_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_play_icon_rect = _icon_rect(_ui_textures.get("btn_attack", null), Vector2(72, 72))
	_play_icon_rect.visible = false
	play_vbox.add_child(_play_icon_rect)
	_play_text_label = _label("🛡 Thủ", 20, Color(0.98, 0.96, 0.92))
	_play_text_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_play_text_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_play_text_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	play_vbox.add_child(_play_text_label)
	_play_button.add_child(play_vbox)
	_play_button.pressed.connect(_on_play_pressed)
	right_cluster.add_child(_play_button)
	_place(right_cluster, 1680, 780, 180, 240)

	_status_label = _place(_label("", 22), 510, 672, 860, 36)
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	_build_panels()


func _build_combo_table() -> void:
	_combo_panel = PanelContainer.new()
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.16, 0.22, 0.16, 0.88)
	panel_style.border_color = Color(0.32, 0.42, 0.30, 0.92)
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(8)
	panel_style.content_margin_left = 8
	panel_style.content_margin_right = 8
	panel_style.content_margin_top = 8
	panel_style.content_margin_bottom = 28
	_combo_panel.add_theme_stylebox_override("panel", panel_style)
	_combo_panel.custom_minimum_size = Vector2(300, 0)
	_combo_rows.clear()
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)

	var last_group := ""
	for combo_id in PRComboData.DISPLAY_ORDER:
		var data: Dictionary = PRComboData.get_combo(combo_id)
		if String(data["group"]) != last_group:
			if last_group != "":
				var spacer := Control.new()
				spacer.custom_minimum_size = Vector2(0, 14)
				box.add_child(spacer)
			last_group = String(data["group"])
			var gicon: Dictionary = GROUP_ICONS.get(last_group, {"symbol": "◇", "color": Color(0.76, 0.52, 0.28)})
			var group_tex_key := "group_" + last_group
			var grp_panel := PanelContainer.new()
			var grp_style := StyleBoxFlat.new()
			grp_style.bg_color = Color(0, 0, 0, 0)
			grp_style.content_margin_left = 2
			grp_style.content_margin_right = 2
			grp_style.content_margin_top = 2
			grp_style.content_margin_bottom = 2
			grp_panel.add_theme_stylebox_override("panel", grp_style)
			grp_panel.mouse_filter = Control.MOUSE_FILTER_STOP
			var ghbox := HBoxContainer.new()
			ghbox.add_theme_constant_override("separation", 8)
			ghbox.alignment = BoxContainer.ALIGNMENT_BEGIN
			ghbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if _ui_textures.has(group_tex_key):
				ghbox.add_child(_icon_rect(_ui_textures[group_tex_key], Vector2(28, 28)))
				var group_lbl := _label(String(PRComboData.GROUP_NAMES[last_group]), 18, gicon["color"])
				group_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
				group_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				group_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
				ghbox.add_child(group_lbl)
			else:
				var group_lbl := _label("%s %s" % [String(gicon["symbol"]), String(PRComboData.GROUP_NAMES[last_group])], 18,
					gicon["color"])
				group_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
				group_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
				ghbox.add_child(group_lbl)
			grp_panel.add_child(ghbox)
			var grp_id_captured := last_group
			grp_panel.mouse_entered.connect(func() -> void:
				var gtex: Texture2D = _ui_textures.get("group_" + grp_id_captured, null)
				var gcol: Color = GROUP_ICONS.get(grp_id_captured, {"color": Color(1.0, 0.91, 0.56)})["color"]
				_show_unified_tooltip(
					String(PRComboData.GROUP_NAMES.get(grp_id_captured, grp_id_captured)),
					"◇ Nhóm Hợp Chiêu",
					"",
					String(GROUP_DESCRIPTIONS.get(grp_id_captured, "")),
					grp_panel, "left", gtex, gcol)
				_combo_tooltip_panel.position.x = maxf(16.0, _combo_panel.global_position.x - _combo_tooltip_panel.size.x - 14.0))
			grp_panel.mouse_exited.connect(_hide_combo_tooltip)
			box.add_child(grp_panel)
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
		row_panel.mouse_entered.connect(_show_combo_tooltip.bind(combo_id, data, row_panel))
		row_panel.mouse_exited.connect(_hide_combo_tooltip)

		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 4)
		hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var dot := _label("·", 15, Color(0.55, 0.55, 0.52))
		dot.custom_minimum_size = Vector2(14, 0)
		dot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		dot.autowrap_mode = TextServer.AUTOWRAP_OFF
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var base_color := Color(0.96, 0.96, 0.94)
		var name_lbl := _label(String(data["name"]), 15, base_color)
		name_lbl.custom_minimum_size = Vector2(166, 0)
		name_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
		name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var pow_lbl := _label(str(int(data["base_points"])), 15, Color(0.92, 0.94, 0.88))
		pow_lbl.custom_minimum_size = Vector2(36, 0)
		pow_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		pow_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
		pow_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var mult_lbl := _label("×%.1f" % float(data["base_mult"]), 15, Color(0.76, 0.94, 0.78))
		mult_lbl.custom_minimum_size = Vector2(46, 0)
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
	# Chính xác N1560-P1860 (rộng 300px), trần mép trên đúng hàng 2 (y=120), tự co giãn chiều cao sát nội dung.
	_combo_panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_combo_panel.position = Vector2(1560, 120)
	add_child(_combo_panel)
	_fit_combo_panel_size()


func _apply_unified_popup_style(panel: PanelContainer, pad_x: int = 20, pad_y: int = 16) -> void:
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.11, 0.10, 0.09, 0.97)
	st.border_color = Color(0.92, 0.78, 0.42, 0.96)
	st.set_border_width_all(2)
	st.set_corner_radius_all(10)
	st.content_margin_left = pad_x
	st.content_margin_right = pad_x
	st.content_margin_top = pad_y
	st.content_margin_bottom = pad_y
	panel.add_theme_stylebox_override("panel", st)


func _build_panels() -> void:
	# Võ Học Toàn Thư (bách khoa toàn thư) — dùng chung 1 style popup thống nhất toàn game.
	_encyclopedia_panel = PanelContainer.new()
	_apply_unified_popup_style(_encyclopedia_panel, 18, 14)
	var tabs := TabContainer.new()
	tabs.custom_minimum_size = Vector2(900, 560)
	var sections := {
		"Hướng dẫn": "Bộ bài 16 lá: Nhất–Ngũ thức (Công 1–5) × 3 vũ khí (Kiếm ⚔, Quyền ✊, Ám Khí ✦) + 1 Thần thông (Công 10, wild 1 thân phận tối ưu/lượt).\nMàn 1: 2001 HP, rút 5 dùng 5/5, Giáp = tổng Công lá giữ lại ×2 (1 lượt), Đổi bài +2/lượt tích lũy tối đa 8.",
		"Hợp Chiêu": "19 Hợp Chiêu chia 4 nhóm vòng đời: Kích Thổ Sinh Cơ, Liên Thức Khai Điệp, Bách Hoa Tụ Hợp, Linh Khí Quy Nguyên.\nSát thương mỗi Hợp Chiêu = (Điểm nền + tổng 🗡 lá trong chiêu) × Hệ số, cộng dồn mọi Hợp Chiêu kích hoạt.",
		"Tinh Thông": "Mỗi trận cộng EXP Tinh Thông Võ Học (quái 20, tinh anh 60, sự kiện 30, Boss 80). Ống EXP: 100→650 (tối đa cấp 10).\nĐầy thanh chọn 1 lá thăng tiến với 3 lựa chọn: Tăng Công +20, Thuật thức chuyển đổi, Bảo hộ, Hấp Tinh Đại Pháp, Nhất Thức Vạn Tinh.",
		"Cổ vật & Cổ ngữ": "Cổ vật đeo dọc bên trái (cổ vật tím cần Tam Hợp Song Bội). Cổ ngữ khắc lên Đá Cổ Ngữ (xanh lá = chúc phúc, đỏ = lời nguyền). Cổ ngữ Hồi Nguyên khắc lên lá bài hồi 10–20% sát thương của lá.",
		"Nguyên tố": "Băng giảm dmg 10%/stack. Hỏa rút 5% HP tối đa/lượt/stack. Lôi xuyên giáp, +10% chí mạng và +20% sát thương chí mạng/stack. Max 5 stack, -1 mỗi lượt. Chí mạng mặc định 10%/+50% tính riêng từng đòn đánh.",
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
	_apply_unified_popup_style(_stone_panel, 20, 16)
	_stone_list = _label("", 24, Color(0.96, 0.95, 0.90))
	_stone_list.custom_minimum_size = Vector2(560, 360)
	_stone_panel.add_child(_stone_list)
	_stone_panel.visible = false
	_stone_panel.z_index = 40
	_place(_stone_panel, 220, 320, 600, 420)

	_map_panel = PanelContainer.new()
	_apply_unified_popup_style(_map_panel, 20, 16)
	_map_box = HBoxContainer.new()
	_map_box.add_theme_constant_override("separation", 10)
	_map_panel.add_child(_map_box)
	_map_panel.visible = false
	_map_panel.z_index = 40
	_place(_map_panel, 110, 280, 1700, 440)

	_build_settings_panel()

	_reward_panel = PanelContainer.new()
	_apply_unified_popup_style(_reward_panel, 24, 20)
	_reward_box = VBoxContainer.new()
	_reward_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_reward_box.add_theme_constant_override("separation", 16)
	_reward_panel.add_child(_reward_box)
	_reward_panel.visible = false
	_reward_panel.z_index = 40
	_place(_reward_panel, 480, 170, 960, 680)

	_mastery_panel = PanelContainer.new()
	_apply_unified_popup_style(_mastery_panel, 20, 16)
	var mastery_scroll := ScrollContainer.new()
	mastery_scroll.custom_minimum_size = Vector2(1020, 720)
	mastery_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mastery_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_mastery_box = VBoxContainer.new()
	_mastery_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mastery_box.add_theme_constant_override("separation", 12)
	mastery_scroll.add_child(_mastery_box)
	_mastery_panel.add_child(mastery_scroll)
	_mastery_panel.visible = false
	_mastery_panel.z_index = 46
	_place(_mastery_panel, 430, 150, 1060, 760)

	# Popup hiển thị trực quan khi nhận bất kỳ Cổ vật / Đan dược / Lá bài / Cổ Ngữ mới nào.
	_blessing_card_popup = PanelContainer.new()
	_apply_unified_popup_style(_blessing_card_popup, 24, 20)
	_blessing_card_box = VBoxContainer.new()
	_blessing_card_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_blessing_card_box.add_theme_constant_override("separation", 12)
	_blessing_card_popup.add_child(_blessing_card_box)
	_blessing_card_popup.visible = false
	_blessing_card_popup.z_index = 65
	_place(_blessing_card_popup, 700, 220, 520, 500)

	# Popup tương tác hoàn chỉnh cho Sự kiện, Cửa hàng, Chợ đen, Trại nghỉ, Tượng võ học.
	_node_panel = PanelContainer.new()
	_apply_unified_popup_style(_node_panel, 24, 20)
	_node_box = VBoxContainer.new()
	_node_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_node_box.add_theme_constant_override("separation", 16)
	_node_panel.add_child(_node_box)
	_node_panel.visible = false
	_node_panel.z_index = 44
	_place(_node_panel, 470, 175, 980, 680)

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

	# Tooltip thống nhất toàn game (nền tối bo góc, viền vàng 2px, co giãn chiều rộng ôm sát chữ):
	# Dùng chung cho Hợp Chiêu, Cổ vật, Vật phẩm, Lá bài, Tài nguyên, Đá Cổ Ngữ và mọi nút bấm.
	_combo_tooltip_panel = PanelContainer.new()
	var ctip_style := tip_style.duplicate()
	_combo_tooltip_panel.add_theme_stylebox_override("panel", ctip_style)
	_combo_tooltip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_combo_tooltip_panel.z_index = 90
	_combo_tooltip_panel.visible = false
	_combo_tooltip_box = VBoxContainer.new()
	var ctip_box := _combo_tooltip_box
	ctip_box.add_theme_constant_override("separation", 5)
	ctip_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ctip_hdr := HBoxContainer.new()
	ctip_hdr.add_theme_constant_override("separation", 8)
	ctip_hdr.alignment = BoxContainer.ALIGNMENT_BEGIN
	ctip_hdr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_combo_tooltip_icon = _icon_rect(null, Vector2(46, 46))
	_combo_tooltip_icon.visible = false
	ctip_hdr.add_child(_combo_tooltip_icon)
	var ctip_hdr_text := VBoxContainer.new()
	ctip_hdr_text.add_theme_constant_override("separation", 2)
	ctip_hdr_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_combo_tooltip_title = _label("", 20, Color(1.0, 0.91, 0.56))
	_combo_tooltip_title.autowrap_mode = TextServer.AUTOWRAP_OFF
	_combo_tooltip_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_combo_tooltip_group = _label("", 15, Color(0.84, 0.78, 0.64))
	_combo_tooltip_group.autowrap_mode = TextServer.AUTOWRAP_OFF
	_combo_tooltip_group.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ctip_hdr_text.add_child(_combo_tooltip_title)
	ctip_hdr_text.add_child(_combo_tooltip_group)
	ctip_hdr.add_child(ctip_hdr_text)
	_combo_tooltip_sep1 = ColorRect.new()
	_combo_tooltip_sep1.custom_minimum_size = Vector2(0, 1)
	_combo_tooltip_sep1.color = Color(0.92, 0.80, 0.48, 0.28)
	_combo_tooltip_sep1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_combo_tooltip_desc = _label("", 17, Color(0.95, 0.94, 0.90))
	_combo_tooltip_desc.autowrap_mode = TextServer.AUTOWRAP_OFF
	_combo_tooltip_desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_combo_tooltip_sep2 = ColorRect.new()
	_combo_tooltip_sep2.custom_minimum_size = Vector2(0, 1)
	_combo_tooltip_sep2.color = Color(0.92, 0.80, 0.48, 0.28)
	_combo_tooltip_sep2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_combo_tooltip_stats = _label("", 19, Color(0.68, 0.95, 0.74))
	_combo_tooltip_stats.autowrap_mode = TextServer.AUTOWRAP_OFF
	_combo_tooltip_stats.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ctip_box.add_child(ctip_hdr)
	ctip_box.add_child(_combo_tooltip_sep1)
	ctip_box.add_child(_combo_tooltip_desc)
	ctip_box.add_child(_combo_tooltip_sep2)
	ctip_box.add_child(_combo_tooltip_stats)
	_combo_tooltip_panel.add_child(ctip_box)
	add_child(_combo_tooltip_panel)

	# Tooltip thông tin lá bài khi hover (tên, Công, sao, buff/cổ ngữ đang khắc).
	_card_tooltip_panel = PanelContainer.new()
	_card_tooltip_panel.add_theme_stylebox_override("panel", tip_style.duplicate())
	_card_tooltip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_tooltip_panel.z_index = 54
	_card_tooltip_panel.visible = false
	var card_tip_box := VBoxContainer.new()
	card_tip_box.add_theme_constant_override("separation", 4)
	card_tip_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_tooltip_title = _label("", 20, Color(1.0, 0.91, 0.56))
	_card_tooltip_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_tooltip_body = _label("", 16, Color(0.95, 0.94, 0.90))
	_card_tooltip_body.custom_minimum_size = Vector2(260, 0)
	_card_tooltip_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_tip_box.add_child(_card_tooltip_title)
	card_tip_box.add_child(_card_tooltip_body)
	_card_tooltip_panel.add_child(card_tip_box)
	add_child(_card_tooltip_panel)

	# Popup chi tiết lá bài khi click chuột PHẢI vào lá bài.
	_card_detail_panel = PanelContainer.new()
	_apply_unified_popup_style(_card_detail_panel, 18, 14)
	_card_detail_panel.z_index = 60
	_card_detail_panel.visible = false
	_card_detail_box = VBoxContainer.new()
	_card_detail_box.add_theme_constant_override("separation", 8)
	_card_detail_panel.add_child(_card_detail_box)
	_place(_card_detail_panel, 700, 260, 520, 360)

	# Popup xem Chồng rút (bài còn lại), Chồng bỏ (bài đã bỏ) và Bộ bài hiện tại.
	_pile_panel = PanelContainer.new()
	_apply_unified_popup_style(_pile_panel, 20, 16)
	_pile_panel.z_index = 62
	_pile_panel.visible = false
	var pile_scroll := ScrollContainer.new()
	pile_scroll.custom_minimum_size = Vector2(880, 560)
	_pile_box = VBoxContainer.new()
	_pile_box.add_theme_constant_override("separation", 12)
	_pile_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pile_scroll.add_child(_pile_box)
	_pile_panel.add_child(pile_scroll)
	_place(_pile_panel, 500, 170, 920, 600)


func _input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var pos: Vector2 = event.position
	if _item_use_button and _item_use_button.visible:
		var in_use := _item_use_button.get_global_rect().has_point(pos)
		var in_slots := _consumable_box.get_global_rect().has_point(pos)
		if not in_use and not in_slots:
			_hide_item_use_button()
	if _settings_panel and _settings_panel.visible:
		if not _settings_panel.get_global_rect().has_point(pos) \
				and (not _gear_button or not _gear_button.get_global_rect().has_point(pos)):
			_settings_panel.visible = false
	if _encyclopedia_panel and _encyclopedia_panel.visible:
		if not _encyclopedia_panel.get_global_rect().has_point(pos) \
				and (not _help_button or not _help_button.get_global_rect().has_point(pos)):
			_encyclopedia_panel.visible = false
	if _stone_panel and _stone_panel.visible:
		if not _stone_panel.get_global_rect().has_point(pos) \
				and (not _stone_button or not _stone_button.get_global_rect().has_point(pos)):
			_stone_panel.visible = false
	if _card_detail_panel and _card_detail_panel.visible:
		if not _card_detail_panel.get_global_rect().has_point(pos):
			_card_detail_panel.visible = false
	if _pile_panel and _pile_panel.visible:
		var in_pile := _pile_panel.get_global_rect().has_point(pos)
		var in_draw := _draw_button and _draw_button.get_global_rect().has_point(pos)
		var in_disc := _discard_button and _discard_button.get_global_rect().has_point(pos)
		if not in_pile and not in_draw and not in_disc:
			_pile_panel.visible = false
			_pile_panel_kind = ""
	if _blessing_card_popup and _blessing_card_popup.visible:
		if not _blessing_card_popup.get_global_rect().has_point(pos):
			_blessing_card_popup.visible = false
			_hide_combo_tooltip()
	if _map_panel and _map_panel.visible and state.enemy_hp > 0:
		if not _map_panel.get_global_rect().has_point(pos):
			_map_panel.visible = false


func _build_settings_panel() -> void:
	_settings_panel = PanelContainer.new()
	_apply_unified_popup_style(_settings_panel, 20, 16)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	box.add_child(_label("Cài đặt", 32, Color(1.0, 0.92, 0.65)))
	var shake_check := CheckBox.new()
	shake_check.text = "Giảm rung màn hình"
	shake_check.button_pressed = Fx.settings.reduce_shake
	_attach_hover_tooltip(shake_check, "Giảm rung màn hình", "Tắt rung khi trúng đòn (accessibility).", "", "", "right")
	shake_check.toggled.connect(func(on: bool) -> void:
		Fx.settings.reduce_shake = on
		_save_user_settings())
	box.add_child(shake_check)
	var flash_check := CheckBox.new()
	flash_check.text = "Giảm chớp sáng"
	flash_check.button_pressed = Fx.settings.reduce_flash
	_attach_hover_tooltip(flash_check, "Giảm chớp sáng", "Giảm flash toàn màn và hit-flash.", "", "", "right")
	flash_check.toggled.connect(func(on: bool) -> void:
		Fx.settings.reduce_flash = on
		_save_user_settings())
	box.add_child(flash_check)
	for entry in [["Nhạc (Music)", "Music", _music_volume], ["Hiệu ứng (SFX)", "SFX", _sfx_volume]]:
		box.add_child(_label(String(entry[0]), 22, Color(0.95, 0.94, 0.90)))
		var slider := HSlider.new()
		slider.min_value = 0.0
		slider.max_value = 1.0
		slider.step = 0.01
		slider.value = float(entry[2])
		slider.custom_minimum_size = Vector2(420, 40)
		var bus_name := String(entry[1])
		slider.value_changed.connect(func(v: float) -> void:
			if bus_name == "Music":
				_music_volume = v
			elif bus_name == "SFX":
				_sfx_volume = v
			AudioMan.set_bus_slider(bus_name, v)
			_save_user_settings())
		box.add_child(slider)
	var redraw_mode_button := _button(
		"Chế độ Đổi bài: lá đã chọn" if state.redraw_mode == "selected" else "Chế độ Đổi bài: lá KHÔNG chọn",
		"Luân phiên đổi lá đã chọn / lá không chọn.", 22)
	redraw_mode_button.pressed.connect(func() -> void:
		if state.redraw_mode == "selected":
			state.redraw_mode = "unselected"
			redraw_mode_button.text = "Chế độ Đổi bài: lá KHÔNG chọn"
		else:
			state.redraw_mode = "selected"
			redraw_mode_button.text = "Chế độ Đổi bài: lá đã chọn"
		_save_user_settings())
	box.add_child(redraw_mode_button)
	var auto_check := CheckBox.new()
	auto_check.text = "Tự tính sát thương (preview đầy đủ)"
	auto_check.button_pressed = state.auto_damage_preview
	auto_check.toggled.connect(func(on: bool) -> void:
		state.auto_damage_preview = on
		_save_user_settings()
		_refresh())
	box.add_child(auto_check)
	var view_draw_check := CheckBox.new()
	view_draw_check.text = "Cho phép xem bài còn lại trong Chồng rút"
	_attach_hover_tooltip(view_draw_check, "Xem bài còn lại", "Bật để bấm vào Chồng rút xem chi tiết các lá còn lại (không lộ thứ tự rút).", "", "", "right")
	view_draw_check.button_pressed = state.allow_view_draw_pile
	view_draw_check.toggled.connect(func(on: bool) -> void:
		state.allow_view_draw_pile = on
		_save_user_settings()
		if _pile_panel and _pile_panel.visible and _pile_panel_kind == "draw":
			_refresh_pile_panel("draw"))
	box.add_child(view_draw_check)
	var fan_check := CheckBox.new()
	fan_check.text = "Kiểu xòe bài hình quạt (lá to hơn)"
	fan_check.button_pressed = _fan_hand_layout
	fan_check.toggled.connect(func(on: bool) -> void:
		_fan_hand_layout = on
		_save_user_settings()
		_refresh())
	box.add_child(fan_check)
	var grid_check := CheckBox.new()
	grid_check.text = "Hiện lưới caro tọa độ (120px)"
	grid_check.button_pressed = _show_grid
	grid_check.toggled.connect(func(on: bool) -> void:
		_show_grid = on
		if _grid_bg:
			_grid_bg.set_show_grid(on)
		_save_user_settings())
	box.add_child(grid_check)
	var restart_button := _button("Chơi lại từ đầu (Màn 1)", "Khởi tạo run mới 2001 HP, bộ bài 16 lá.", 22)
	restart_button.pressed.connect(func() -> void:
		_settings_panel.visible = false
		selected.clear()
		state.new_run()
		_load_user_settings()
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
	_mastery_exp_bar.max_value = state.current_exp_requirement()
	_mastery_exp_bar.value = state.mastery_exp
	_mastery_exp_text.text = "%d / %d" % [
		state.mastery_exp, state.current_exp_requirement()]
	if is_instance_valid(_mastery_level_badge):
		_mastery_level_badge.text = "%d" % state.mastery_level
	# Dấu + lớn trên trục dọc icon Giáp CHỈ hiện khi đã lên cấp có điểm Thăng tiến (chưa lên thì ẩn hoàn toàn).
	_mastery_button.visible = state.pending_mastery_points > 0
	_mastery_button.modulate = Color(1.0, 1.0, 1.0, 1.0) if _is_outside_combat() else Color(0.82, 0.92, 0.82, 0.92)
	for child in _mastery_btn_icons.get_children():
		child.queue_free()
	if state.pending_mastery_points > 0:
		if _ui_textures.has("btn_thang_tien_green"):
			_mastery_btn_icons.add_child(_icon_rect(_ui_textures["btn_thang_tien_green"], Vector2(32, 32)))
			_mastery_btn_label.text = "×%d" % state.pending_mastery_points if state.pending_mastery_points > 1 else ""
		else:
			_mastery_btn_label.text = "+%d" % state.pending_mastery_points
	_gold_label.text = "%d" % state.gold if _ui_textures.has("res_gold") else "🪙 %d" % state.gold
	_than_vat_label.text = "%d" % state.than_vat if _ui_textures.has("res_than_vat") else "💎 %d" % state.than_vat
	_linh_hon_label.text = "%d" % state.linh_hon if _ui_textures.has("res_linh_hon") else "🔮 %d" % state.linh_hon
	if is_instance_valid(_map_button):
		_map_button.text = "🗺 Ải %d" % (state.map_column + 1)
	_turn_label.text = "Lượt %d" % state.turn_number
	_player_hp.max_value = state.max_hp
	_player_hp.value = state.hp
	_player_hp_text.text = "%d / %d" % [state.hp, state.max_hp]
	var p_shield := PRStatusEffects.shield_total(state.shield_layers)
	_player_shield_label.visible = p_shield > 0
	if p_shield > 0:
		_player_shield_label.text = "🛡 %d" % p_shield
		_player_shield_label.tooltip_text = "Giáp = tổng Công lá giữ lại ×%.0f (tồn tại 1 lượt)." % state.shield_multiplier
	var e_name := String(state.enemy.get("name", ""))
	_enemy_name.text = e_name
	_enemy_hp.max_value = int(state.enemy.get("max_hp", 1))
	_enemy_hp.value = state.enemy_hp
	_enemy_hp_text.text = "%s  ·  %d / %d" % [e_name, state.enemy_hp, int(state.enemy.get("max_hp", 1))]
	var e_shield := PRStatusEffects.shield_total(state.enemy_shield_layers)
	_enemy_shield_label.visible = e_shield > 0
	if e_shield > 0:
		_enemy_shield_label.text = "🛡 %d" % e_shield
	var intent: Array = state.enemy.get("intent", [])
	if not intent.is_empty():
		var cur_step: Dictionary = intent[state.enemy_intent_index % intent.size()]
		var full_intent := PREnemies.intent_label(cur_step)
		var kind := String(cur_step.get("kind", "attack"))
		var amt := int(cur_step.get("amount", 0))
		var short_txt := ""
		if kind == "attack":
			short_txt = "⚔ %d" % amt
			_intent_label.add_theme_color_override("font_color", Color(1.0, 0.72, 0.48))
		elif kind == "shield":
			short_txt = "🛡 +%d" % amt
			_intent_label.add_theme_color_override("font_color", Color(0.62, 0.90, 1.0))
		elif kind == "heal":
			short_txt = "💚 +%d" % amt
			_intent_label.add_theme_color_override("font_color", Color(0.56, 0.96, 0.64))
		else:
			short_txt = "✦ %d" % amt
			_intent_label.add_theme_color_override("font_color", Color(0.95, 0.82, 1.0))
		if state.boss_locked_combo_id != "":
			var locked_name := String(PRComboData.get_combo(state.boss_locked_combo_id).get("name", state.boss_locked_combo_id))
			short_txt += "  🔒"
			full_intent += "\n🔒 Khóa lượt này: %s" % locked_name
		_intent_label.text = short_txt
		_intent_detail_title = e_name
		_intent_detail_body = full_intent
	_draw_button.text = "▭+%d" % state.draw_pile.size()
	_discard_button.text = "▭✕%d" % state.discard_pile.size()
	_redraw_label.text = "Đổi bài\n%d/%d" % [state.redraws_left, state.redraw_cap]
	if _stone_view:
		_stone_view.set_counts(state.blessing_ids.size(), state.curse_ids.size())
	if _stone_count_label:
		_stone_count_label.text = "+%d / -%d" % [state.blessing_ids.size(), state.curse_ids.size()]

	_refresh_consumables()

	# Cổ vật: slot có đồ rõ, slot trống mờ — hover hiện tooltip thống nhất bên phải.
	for child in _relic_box.get_children():
		child.queue_free()
	_relic_slots.clear()
	for i in range(maxi(4, state.relic_ids.size())):
		if i < state.relic_ids.size():
			var rid := String(state.relic_ids[i])
			var relic := PRRelics.get_relic(rid)
			var lv := state.get_relic_level(rid)
			var r_name := PRRelics.relic_display_name(rid, lv)
			var r_desc := PRRelics.relic_description(rid, lv)
			var r_tier := String(relic.get("tier", ""))
			var slot := _button(r_name, "", 16)
			slot.custom_minimum_size = Vector2(120, 72)
			slot.pivot_offset = Vector2(60, 36)
			_attach_hover_tooltip(slot, "◈ " + r_name, r_desc,
				"◇ Cổ vật" + ((" · " + r_tier) if r_tier != "" else ""), "", "right")
			var cap_rid := rid
			slot.mouse_entered.connect(func() -> void:
				_hover_preview_relic_id = cap_rid
				_refresh_combo_highlights(_last_eval_preview))
			slot.mouse_exited.connect(func() -> void:
				if _hover_preview_relic_id == cap_rid:
					_hover_preview_relic_id = ""
					_refresh_combo_highlights(_last_eval_preview))
			_relic_box.add_child(slot)
			_relic_slots[rid] = slot
		else:
			var empty := _button("+", "", 24)
			empty.custom_minimum_size = Vector2(120, 72)
			empty.modulate = Color(1, 1, 1, 0.35)
			empty.disabled = true
			_attach_hover_tooltip(empty, "Ô Cổ Vật trống",
				"Săn Cổ Vật từ Tinh anh, Boss hoặc Cửa hàng để tăng sức mạnh bị động.", "◇ Cổ vật", "", "right")
			_relic_box.add_child(empty)

	# Tay bài giữa dưới:
	# - Thẳng hàng: 234x358 (+15% so với 204x312), chân bài thấp xuống thêm 30px (đáy ~1064).
	# - Xòe quạt: 254x388 (+10% so với 230x352), lá sau đè lên ~20% diện tích lá trước (góc phải dưới).
	for child in _hand_box.get_children():
		child.queue_free()
	_card_icon_bars.clear()
	_card_roots.clear()
	_card_frames.clear()
	_card_wild_badges.clear()
	_last_preview_sig = ""
	_last_card_combo_sigs.clear()
	_hovered_card_index = -1
	_hide_card_tooltip()

	var hand_count := state.hand.size()
	var center_offset := float(hand_count - 1) * 0.5
	var card_size := _current_hand_card_size(hand_count)
	var is_six := hand_count >= 6
	if _fan_hand_layout:
		_hand_box.add_theme_constant_override("separation", -56 if is_six else -52)
		_hand_box.position = Vector2(270, 720) if is_six else Vector2(280, 678)
		_hand_box.size = Vector2(1380, 340) if is_six else Vector2(1360, 390)
	else:
		_hand_box.add_theme_constant_override("separation", 8)
		_hand_box.position = Vector2(270, 748) if is_six else Vector2(290, 706)
		_hand_box.size = Vector2(1380, 312) if is_six else Vector2(1340, 360)

	for i in range(hand_count):
		var built := _build_card_slot(i, state.hand[i], selected.has(i), card_size, center_offset)
		_card_roots.append(built["card_root"])
		_card_frames.append(built["frame_rect"])
		_card_wild_badges.append(built["wild_badge"])
		_card_icon_bars.append(built["icon_bar"])
		_last_card_combo_sigs.append("")
		_hand_box.add_child(built["slot"])

	_update_preview_and_highlights()


func _current_hand_card_size(hand_count: int) -> Vector2:
	if hand_count >= 6:
		return Vector2(216, 330) if _fan_hand_layout else Vector2(198, 304)
	return Vector2(254, 388) if _fan_hand_layout else Vector2(234, 358)


func _is_outside_combat() -> bool:
	return _can_use_mastery_now or state.enemy_hp <= 0 \
		or (_map_panel != null and _map_panel.visible) \
		or (_reward_panel != null and _reward_panel.visible) \
		or (_node_panel != null and _node_panel.visible)


func _wild_bg_texture_for_card(card: Dictionary) -> Texture2D:
	var tier := clampi(int(card.get("star_tier", 2)), 2, 5)
	return _card_textures.get("bg_wild_%d" % tier, _card_textures.get("bg_wild", null))


func _build_card_slot(i: int, card: Dictionary, is_sel: bool,
		card_size: Vector2, center_offset: float) -> Dictionary:
	var slot := Control.new()
	slot.custom_minimum_size = card_size
	slot.size = card_size

	var d := float(i) - center_offset
	var arch_y := (d * d * 10.0) if _fan_hand_layout else 0.0
	var sel_lift := -32.0 if _fan_hand_layout else -26.0
	var card_root := Control.new()
	card_root.size = card_size
	card_root.position = Vector2(0, arch_y + (sel_lift if is_sel else 0.0))
	card_root.rotation_degrees = (d * 5.0) if _fan_hand_layout else 0.0
	card_root.pivot_offset = Vector2(card_size.x * 0.5, card_size.y * 0.88 if _fan_hand_layout else card_size.y * 0.5)
	# Kiểu xòe: lá sau đè lên góc phải dưới lá trước (z_index tăng dần theo i); lá chọn vẫn giữ thứ tự tự nhiên.
	card_root.z_index = (2 + i) if _fan_hand_layout else (6 if is_sel else 1)
	slot.add_child(card_root)

	var suit_ink := PRDeck.card_color(card)

	var rank_val := int(card.get("rank", 0))
	var suit_val := int(card.get("suit", 0))

	# Lớp 1: nền lá bài (Thần Thông dùng bộ 4 nền Ultimate tiến hóa 2★–5★ của 5.2; bài thường dùng nen-la-bai.png).
	var wild_bg_tex: Texture2D = _wild_bg_texture_for_card(card) if rank_val == 0 else null
	if rank_val == 0 and wild_bg_tex != null:
		var bg_wild := TextureRect.new()
		bg_wild.texture = wild_bg_tex
		bg_wild.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg_wild.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		bg_wild.set_anchors_preset(Control.PRESET_FULL_RECT)
		bg_wild.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card_root.add_child(bg_wild)
	elif _card_textures.has("bg"):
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

	# Lớp 2: khung sao 5.2 (khung-0..5-sao-*.png).
	var frame_tex := _frame_texture_for_card(card, i)
	var frame_rect: TextureRect = null
	if frame_tex:
		frame_rect = TextureRect.new()
		frame_rect.texture = frame_tex
		frame_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		frame_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		frame_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		frame_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if is_sel:
			frame_rect.modulate = Color(1.18, 1.14, 0.96)
		card_root.add_child(frame_rect)

	# Lớp 3: Số Thức gốc góc trái trên (chỉ dành cho lá thường 1..5; lá Thần Thông đưa thẳng tổng Công vào chính giữa).
	var weapon_sym: String = "❖" if rank_val == 0 else String(PRDeck.SUIT_SYMBOLS[suit_val])
	var sz_scale := clampf(card_size.x / (254.0 if _fan_hand_layout else 234.0), 0.78, 1.0)
	var num_font := int(round((54.0 if _fan_hand_layout else 48.0) * sz_scale))
	var icon_font := int(round((42.0 if _fan_hand_layout else 38.0) * sz_scale))
	var base_corner_x := (30.0 if _fan_hand_layout else 26.0) * sz_scale
	var base_corner_y := (42.0 if _fan_hand_layout else 38.0) * sz_scale
	var corner_x := base_corner_x - 5.0 * sz_scale
	var corner_y := base_corner_y - 15.0 * sz_scale
	if rank_val != 0:
		var num_w := 42.0 * sz_scale
		var num_h := 56.0 * sz_scale
		var num_lbl := _label(str(rank_val), num_font, suit_ink)
		num_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		num_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		num_lbl.position = Vector2(corner_x, corner_y)
		num_lbl.size = Vector2(num_w, num_h)
		num_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card_root.add_child(num_lbl)
		var suit_tex_key := "suit_%d" % suit_val
		var suit_shrink := 0.90 if suit_val == 2 else 1.0
		if _ui_textures.has(suit_tex_key):
			var ic_sz := (40.0 if _fan_hand_layout else 36.0) * sz_scale * 0.85 * suit_shrink
			var suit_rect := _icon_rect(_ui_textures[suit_tex_key], Vector2(ic_sz, ic_sz))
			suit_rect.position = Vector2(corner_x + num_w - 4.0 * sz_scale, corner_y + (num_h - ic_sz) * 0.5 + 2.0 * sz_scale)
			card_root.add_child(suit_rect)
		else:
			var icon_lbl := _label(weapon_sym, icon_font, suit_ink)
			icon_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			icon_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			icon_lbl.position = Vector2(corner_x + num_w - 4.0 * sz_scale, corner_y)
			icon_lbl.size = Vector2(44.0 * sz_scale, num_h)
			icon_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card_root.add_child(icon_lbl)

	# Lòng giữa lá bài:
	# - Lá thường (Thức 1..5): sắp xếp icon hệ cân đối (1 giữa, 2 dọc, 3 dọc, 4 vuông, 5 chữ X).
	# - Lá Thần Thông (rank 0): đưa thẳng tổng Công (10, 30...) vào chính tâm Bát Quái cực nổi bật.
	_add_card_center_pips(card_root, rank_val, suit_val, suit_ink, card_size, PRDeck.card_power(card))

	# Nếu là lá thường có Công cộng thêm (+5/+10...): dời sang trái 15px, giữ nguyên chiều ngang (y).
	var extra_pwr := PRDeck.card_extra_power(card)
	if rank_val != 0 and extra_pwr > 0:
		var sb_font := 30 if _fan_hand_layout else 26
		var sb_lbl := _label("+%d" % extra_pwr, sb_font, Color(0.16, 0.54, 0.22))
		sb_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
		sb_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		sb_lbl.add_theme_constant_override("outline_size", 4)
		sb_lbl.add_theme_color_override("font_outline_color", Color(1.0, 0.98, 0.90, 0.94))
		sb_lbl.position = Vector2(card_size.x - base_corner_x - 89.0, base_corner_y + 6.0)
		sb_lbl.size = Vector2(72, 42)
		sb_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card_root.add_child(sb_lbl)

	# Nếu là lá Thần Thông: góc trên bên phải (ngang hàng số 10) hiện thân phận biến hình kèm sương khói mờ ảo.
	var wild_badge: Dictionary = {}
	if int(card.get("rank", 0)) == 0:
		wild_badge = _create_wild_morph_badge(card_size, base_corner_x, corner_y)
		card_root.add_child(wild_badge["root"])

	# Lớp 4: Khung thẻ tên (CHỈ HIỆN KHI HOVER vào thẻ, có animation trượt + fade).
	var banner_w := card_size.x - 32.0
	var banner_show_y := card_size.y - 86.0
	var banner_hide_y := card_size.y - 66.0
	var banner_root := Control.new()
	banner_root.position = Vector2(16, banner_hide_y)
	banner_root.size = Vector2(banner_w, 50)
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
	var name_lbl := _label(PRDeck.card_full_name(card), 17, Color(0.98, 0.94, 0.84))
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner_root.add_child(name_lbl)

	# Hàng icon xanh lá (btn_thang_tien_green) biểu thị số lần Thăng tiến của lá bài (thăng 1 -> 1 icon, thăng 2 -> 2 icon liền kề).
	var upgrade_count := int(card.get("bonus_points", 0)) / 20 \
		+ (1 if int(card.get("base_mult_factor", 1)) > 1 else 0) \
		+ (card.get("mastery_tags", []) as Array).size() \
		+ (card.get("extra_suits", []) as Array).size()
	if upgrade_count > 0 and _ui_textures.has("btn_thang_tien_green"):
		var up_bar := HBoxContainer.new()
		up_bar.alignment = BoxContainer.ALIGNMENT_END
		up_bar.add_theme_constant_override("separation", 2)
		up_bar.position = Vector2(20, card_size.y - 52.0)
		up_bar.size = Vector2(card_size.x - 40.0, 26.0)
		up_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for _u in range(mini(upgrade_count, 5)):
			up_bar.add_child(_icon_rect(_ui_textures["btn_thang_tien_green"], Vector2(24, 24)))
		card_root.add_child(up_bar)

	# Hàng icon cụm Hợp Chiêu PHÍA TRÊN ĐẦU lá bài (+30% to rõ, không đè vào viền trên lá bài).
	var icon_bar := HBoxContainer.new()
	icon_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	icon_bar.add_theme_constant_override("separation", 12)
	icon_bar.position = Vector2(0, -46)
	icon_bar.size = Vector2(card_size.x, 42)
	icon_bar.z_index = 25
	card_root.add_child(icon_bar)

	# Nút bấm trong suốt phủ đúng kích thước lá bài (hỗ trợ hover preview + click trái chọn + click phải chi tiết).
	var hit_btn := Button.new()
	hit_btn.flat = true
	hit_btn.set_anchors_preset(Control.PRESET_FULL_RECT)
	hit_btn.tooltip_text = ""
	hit_btn.mouse_entered.connect(func() -> void:
		_animate_card_banner(banner_root, true, banner_show_y, banner_hide_y)
		_on_card_hover(i, true, card_root))
	hit_btn.mouse_exited.connect(func() -> void:
		_animate_card_banner(banner_root, false, banner_show_y, banner_hide_y)
		_on_card_hover(i, false, card_root))
	hit_btn.gui_input.connect(_on_card_gui_input.bind(i))
	hit_btn.pressed.connect(_on_card_pressed.bind(i))
	card_root.add_child(hit_btn)

	return {
		"slot": slot,
		"card_root": card_root,
		"frame_rect": frame_rect,
		"icon_bar": icon_bar,
		"wild_badge": wild_badge,
	}


## Bố trí icon trong lòng lá bài theo chuẩn lá bài tây (Thức 1..5) và icon cực to ở giữa cho Thần Thông.
func _add_card_center_pips(card_root: Control, rank_val: int, suit_val: int,
		suit_ink: Color, card_size: Vector2, wild_power: int = 10) -> void:
	# Vùng an toàn căn chính giữa tâm dọc (0.25..0.75 -> tâm đúng 0.50) của lá bài.
	var area_x := card_size.x * 0.19
	var area_y := card_size.y * 0.25
	var area_w := card_size.x * 0.62
	var area_h := card_size.y * 0.50

	if rank_val == 0:
		# Riêng lá Thần Thông Ultimate: hiển thị thẳng tổng Công (10, 30...) cỡ cực lớn ngay chính giữa vòng Bát Quái.
		var num_sz := 86 if _fan_hand_layout else 78
		var big_num := _label(str(wild_power), num_sz, Color(1.0, 0.90, 0.48))
		big_num.autowrap_mode = TextServer.AUTOWRAP_OFF
		big_num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		big_num.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		big_num.add_theme_constant_override("outline_size", 8)
		big_num.add_theme_color_override("font_outline_color", Color(0.06, 0.12, 0.10, 0.96))
		big_num.position = Vector2(0.0, card_size.y * 0.50 - 54.0)
		big_num.size = Vector2(card_size.x, 108.0)
		big_num.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card_root.add_child(big_num)
		return

	# Tọa độ chuẩn hóa (0..1) bên trong lòng giữa (tâm 0.50, 0.50) theo chuẩn bài tây 1..5 (3 xếp chéo như 5).
	var layouts := {
		1: [Vector2(0.50, 0.50)],
		2: [Vector2(0.50, 0.22), Vector2(0.50, 0.78)],
		3: [Vector2(0.78, 0.16), Vector2(0.50, 0.50), Vector2(0.22, 0.84)],
		4: [Vector2(0.24, 0.22), Vector2(0.76, 0.22), Vector2(0.24, 0.78), Vector2(0.76, 0.78)],
		5: [Vector2(0.22, 0.16), Vector2(0.78, 0.16), Vector2(0.50, 0.50), Vector2(0.22, 0.84), Vector2(0.78, 0.84)],
	}
	var pts: Array = layouts.get(clampi(rank_val, 1, 5), [Vector2(0.50, 0.50)])
	var pip_sz := (86.0 if rank_val == 1 else (56.0 if rank_val == 2 else (50.0 if rank_val <= 4 else 46.0))) * 0.85
	if suit_val == 2:
		pip_sz *= 0.90
	if _fan_hand_layout:
		pip_sz *= 1.08

	var suit_tex_key := "suit_%d" % suit_val
	var has_tex := _ui_textures.has(suit_tex_key)
	var sym := String(PRDeck.SUIT_SYMBOLS[clampi(suit_val, 0, PRDeck.WEAPON_COUNT - 1)])
	for p_raw in pts:
		var p: Vector2 = p_raw
		var px: float = area_x + area_w * p.x - pip_sz * 0.5
		var py: float = area_y + area_h * p.y - pip_sz * 0.5
		if has_tex:
			var pip := _icon_rect(_ui_textures[suit_tex_key], Vector2(pip_sz, pip_sz))
			pip.position = Vector2(px, py)
			card_root.add_child(pip)
		else:
			var plbl := _label(sym, int(pip_sz * 0.82), suit_ink)
			plbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			plbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			plbl.position = Vector2(px, py)
			plbl.size = Vector2(pip_sz, pip_sz)
			plbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card_root.add_child(plbl)


func _refresh_consumables() -> void:
	for child in _consumable_box.get_children():
		child.queue_free()
	var slot_limit := clampi(state.item_slot_count, 1, PRGameState.MAX_ITEM_SLOTS)
	var still_exists := false
	for i in range(slot_limit):
		if i < state.consumables.size():
			var item: Dictionary = state.consumables[i]
			var item_id := String(item.get("id", ""))
			var icon := String(item.get("icon", "✦"))
			var item_tex_key := "item_" + item_id
			var slot := _button("" if _ui_textures.has(item_tex_key) else icon, "", 28)
			if _ui_textures.has(item_tex_key):
				slot.icon = _ui_textures[item_tex_key]
				slot.expand_icon = true
				slot.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			slot.custom_minimum_size = Vector2(64, 64)
			slot.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			slot.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			if i == _selected_consumable_slot and item_id == _selected_consumable_id:
				still_exists = true
				slot.modulate = Color(1.15, 1.10, 0.85)
			slot.mouse_entered.connect(_show_item_tooltip.bind(item, slot))
			slot.mouse_exited.connect(_hide_item_tooltip)
			slot.pressed.connect(_on_consumable_slot_pressed.bind(i, item, slot))
			_consumable_box.add_child(slot)
		else:
			var empty := _button("", "", 18)
			empty.custom_minimum_size = Vector2(64, 64)
			empty.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			empty.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			empty.modulate = Color(1, 1, 1, 0.35)
			empty.disabled = true
			empty.mouse_entered.connect(_show_empty_item_tooltip.bind(empty))
			empty.mouse_exited.connect(_hide_item_tooltip)
			_consumable_box.add_child(empty)
	if not still_exists:
		_hide_item_use_button()


func _wrap_text_lines(text: String, font: Font, font_size: int, max_w: float) -> String:
	var out_lines: Array[String] = []
	for raw_line in text.split("\n"):
		if font.get_string_size(raw_line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= max_w:
			out_lines.append(raw_line)
			continue
		var words := raw_line.split(" ")
		var cur := ""
		for w in words:
			var cand := w if cur == "" else (cur + " " + w)
			if cur != "" and font.get_string_size(cand, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > max_w:
				out_lines.append(cur)
				cur = w
			else:
				cur = cand
		if cur != "":
			out_lines.append(cur)
	return "\n".join(out_lines)


func _show_unified_tooltip(title: String, subtitle: String, stats: String, body: String,
		anchor: Control, prefer_side: String = "auto", icon_tex: Texture2D = null,
		title_color: Color = Color(1.0, 0.91, 0.56)) -> void:
	if not is_instance_valid(_combo_tooltip_panel) or not is_instance_valid(anchor):
		return
	if _combo_tooltip_icon:
		_combo_tooltip_icon.texture = icon_tex
		_combo_tooltip_icon.visible = icon_tex != null
	_combo_tooltip_title.text = title
	_combo_tooltip_title.add_theme_color_override("font_color", title_color)
	_combo_tooltip_title.visible = title != ""
	_combo_tooltip_group.text = subtitle
	_combo_tooltip_group.visible = subtitle != ""
	_combo_tooltip_desc.text = body
	_combo_tooltip_desc.visible = body != ""
	_combo_tooltip_stats.text = stats
	_combo_tooltip_stats.visible = stats != ""
	var has_header := title != "" or subtitle != ""
	_combo_tooltip_sep1.visible = has_header and (body != "" or stats != "")
	_combo_tooltip_sep2.visible = body != "" and stats != ""

	# Tự ngắt dòng thủ công ở 360px và LUÔN giữ AUTOWRAP_OFF để Godot không bao giờ tính sai
	# chiều cao thành 1 ký tự/dòng khi reset_size() (diệt tận gốc lỗi tooltip dài xuống đáy).
	var max_body_w := 360.0
	var font := _combo_tooltip_desc.get_theme_default_font()
	var wrapped_body := _wrap_text_lines(body, font, 17, max_body_w) if (font and body != "") else body
	_combo_tooltip_desc.text = wrapped_body
	_combo_tooltip_desc.visible = wrapped_body != ""
	_combo_tooltip_desc.autowrap_mode = TextServer.AUTOWRAP_OFF
	_combo_tooltip_desc.custom_minimum_size = Vector2.ZERO

	_tooltip_seq += 1
	var my_seq := _tooltip_seq

	# Reset sạch size từng Label con + VBox + Panel để KHÔNG BAO GIỜ bị dính kích thước của lần hover trước.
	_combo_tooltip_title.size = Vector2.ZERO
	_combo_tooltip_group.size = Vector2.ZERO
	_combo_tooltip_desc.size = Vector2.ZERO
	_combo_tooltip_stats.size = Vector2.ZERO
	_combo_tooltip_title.reset_size()
	_combo_tooltip_group.reset_size()
	_combo_tooltip_desc.reset_size()
	_combo_tooltip_stats.reset_size()
	if _combo_tooltip_box:
		_combo_tooltip_box.custom_minimum_size = Vector2.ZERO
		_combo_tooltip_box.size = Vector2.ZERO
		_combo_tooltip_box.reset_size()
	_combo_tooltip_panel.custom_minimum_size = Vector2.ZERO
	_combo_tooltip_panel.size = Vector2.ZERO
	_combo_tooltip_panel.reset_size()

	var tip_size := _compute_exact_tooltip_size()
	_combo_tooltip_panel.size = tip_size
	_place_unified_tooltip(anchor, prefer_side, tip_size)
	_combo_tooltip_panel.visible = true
	call_deferred("_refit_unified_tooltip_deferred", my_seq, anchor, prefer_side)


func _compute_exact_tooltip_size() -> Vector2:
	var pad_x := 28.0
	var pad_y := 20.0
	var sep := 5.0
	var w := 0.0
	var h := 0.0
	var vis_blocks := 0

	# Khối 1: Header (icon + title/group)
	var hdr_w := 0.0
	var hdr_h := 0.0
	var tw := _combo_tooltip_title.get_minimum_size() if _combo_tooltip_title.visible else Vector2.ZERO
	var gw := _combo_tooltip_group.get_minimum_size() if _combo_tooltip_group.visible else Vector2.ZERO
	var txt_w := maxf(tw.x, gw.x)
	var txt_h := tw.y + gw.y + (2.0 if (_combo_tooltip_title.visible and _combo_tooltip_group.visible) else 0.0)
	if _combo_tooltip_icon and _combo_tooltip_icon.visible:
		hdr_w = 46.0 + 8.0 + txt_w
		hdr_h = maxf(46.0, txt_h)
	else:
		hdr_w = txt_w
		hdr_h = txt_h
	if hdr_h > 0.0:
		w = maxf(w, hdr_w)
		h += hdr_h
		vis_blocks += 1

	if _combo_tooltip_sep1.visible:
		h += 1.0
		vis_blocks += 1
	if _combo_tooltip_desc.visible:
		var ds := _combo_tooltip_desc.get_minimum_size()
		w = maxf(w, ds.x)
		h += ds.y
		vis_blocks += 1
	if _combo_tooltip_sep2.visible:
		h += 1.0
		vis_blocks += 1
	if _combo_tooltip_stats.visible:
		var ss := _combo_tooltip_stats.get_minimum_size()
		w = maxf(w, ss.x)
		h += ss.y
		vis_blocks += 1

	if vis_blocks > 1:
		h += sep * float(vis_blocks - 1)
	return Vector2(ceilf(w + pad_x) + 4.0, ceilf(h + pad_y) + 2.0)


func _refit_unified_tooltip_deferred(seq: int, anchor: Control, prefer_side: String) -> void:
	if seq != _tooltip_seq or not is_instance_valid(_combo_tooltip_panel) \
			or not _combo_tooltip_panel.visible or not is_instance_valid(anchor):
		return
	var tip_size := _compute_exact_tooltip_size()
	_combo_tooltip_panel.size = tip_size
	_place_unified_tooltip(anchor, prefer_side, tip_size)


func _place_unified_tooltip(anchor: Control, prefer_side: String, tip_size: Vector2) -> void:
	var rect := anchor.get_global_rect()
	var side := prefer_side
	if side == "auto":
		if rect.position.x + rect.size.x * 0.5 > 1350.0:
			side = "left"
		elif rect.position.y > 680.0:
			side = "top"
		elif rect.position.x < 320.0:
			side = "right"
		else:
			side = "bottom"

	var x := rect.position.x
	var y := rect.position.y
	match side:
		"left":
			x = rect.position.x - tip_size.x - 12.0
			y = rect.position.y - 6.0
		"right":
			x = rect.position.x + rect.size.x + 12.0
			y = rect.position.y
		"top":
			x = rect.position.x + (rect.size.x - tip_size.x) * 0.5
			y = rect.position.y - tip_size.y - 12.0
		_:
			x = rect.position.x + (rect.size.x - tip_size.x) * 0.5
			y = rect.position.y + rect.size.y + 10.0

	if prefer_side == "left" and _combo_panel and _combo_panel.visible \
			and anchor.is_inside_tree() and _combo_panel.is_ancestor_of(anchor):
		x = _combo_panel.global_position.x - tip_size.x - 14.0

	x = clampf(x, 16.0, 1920.0 - tip_size.x - 16.0)
	y = clampf(y, 16.0, 1080.0 - tip_size.y - 16.0)
	_combo_tooltip_panel.position = Vector2(x, y)


func _show_item_tooltip(item: Dictionary, slot: Control) -> void:
	var item_name := String(item.get("name", "Vật phẩm"))
	var desc := String(item.get("description", "Vật phẩm tiêu dùng. Click để mở nút Sử dụng."))
	_show_unified_tooltip("◈ " + item_name, "◇ Vật phẩm sử dụng", "", desc, slot, "right")


func _show_empty_item_tooltip(slot: Control) -> void:
	_show_unified_tooltip("Ô vật phẩm trống", "◇ Vật phẩm sử dụng", "",
		"Mỗi ô chứa 1 vật phẩm (không cộng dồn, dùng không tốn lượt).", slot, "right")


func _hide_item_tooltip() -> void:
	_hide_combo_tooltip()


func _show_combo_tooltip(combo_id: String, data: Dictionary, row: Control) -> void:
	if bool(data.get("requires_six", false)) and state.play_limit < 6:
		return
	var grp := String(data.get("group", ""))
	var group_name := String(PRComboData.GROUP_NAMES.get(grp, ""))
	var eff := state.effective_combo_stats(combo_id)
	var base_pts := int(eff["base_points"])
	var pts_delta := int(eff["point_delta"])
	var eff_pts := int(eff["effective_points"])
	var base_mult := float(eff["base_mult"])
	var mult_delta := float(eff["mult_delta"])
	var eff_mult := float(eff["effective_mult"])
	var eff_total := int(round(float(eff_pts) * eff_mult))
	var pts_str := str(eff_pts)
	if pts_delta > 0:
		pts_str = "%d (%d+%d)" % [eff_pts, base_pts, pts_delta]
	elif pts_delta < 0:
		pts_str = "%d (%d%d)" % [eff_pts, base_pts, pts_delta]
	var mult_str := "%.1f" % eff_mult
	if mult_delta > 0.001:
		mult_str = "%.1f (%.1f+%.1f)" % [eff_mult, base_mult, mult_delta]
	elif mult_delta < -0.001:
		mult_str = "%.1f (%.1f%.1f)" % [eff_mult, base_mult, mult_delta]
	var gtex: Texture2D = _ui_textures.get("group_" + grp, null)
	var gcol: Color = GROUP_ICONS.get(grp, {"color": Color(1.0, 0.91, 0.56)})["color"]
	var desc_txt := String(data.get("description", ""))
	var is_boss_locked := state.boss_locked_combo_id == combo_id
	if is_boss_locked:
		desc_txt = "🔒 ĐANG BỊ BOSS KHÓA LƯỢT NÀY (không thể kích hoạt)\n" + desc_txt
	_show_unified_tooltip(
		("🔒 " + String(data["name"])) if is_boss_locked else (String(data["name"]) if gtex else ("◈ %s" % String(data["name"]))),
		"◇ %s" % group_name,
		"⚔ %d = %s × %s" % [eff_total, pts_str, mult_str],
		desc_txt,
		row, "left", gtex, Color(1.0, 0.36, 0.36) if is_boss_locked else gcol)
	# Căn sát bên trái Bảng Hợp Chiêu (không đè lên bảng).
	var tip_size := _combo_tooltip_panel.size
	_combo_tooltip_panel.position.x = maxf(16.0, _combo_panel.global_position.x - tip_size.x - 14.0)


func _hide_combo_tooltip() -> void:
	_tooltip_seq += 1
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


## Cập nhật preview, Bảng Hợp Chiêu & icon cụm combo trên đầu lá (hỗ trợ cả chọn bài lẫn hover xem trước).
func _update_preview_and_highlights() -> void:
	# Cấm tuyệt đối ghi đè / xóa `_preview_badges_in_order` khi đang chạy chuỗi animation Ra Chiêu!
	if _combat_busy:
		return
	var eval_indices: Array[int] = selected.duplicate()
	if _hovered_card_index >= 0 and _hovered_card_index < state.hand.size() \
			and not eval_indices.has(_hovered_card_index) \
			and eval_indices.size() < state.play_limit:
		eval_indices.append(_hovered_card_index)
		eval_indices.sort()
	var preview := state.preview(eval_indices) if not eval_indices.is_empty() else {}
	_last_eval_preview = preview
	_refresh_combo_highlights(preview)
	_refresh_card_combo_icons(eval_indices, preview)
	_refresh_wild_morph_badges(eval_indices, preview)
	_update_active_relic_highlights(preview)
	_update_active_blessing_highlight(preview)

	if selected.is_empty():
		var full_shield := PRStatusEffects.shield_from_unplayed(state.hand, state.shield_multiplier)
		_play_icon_rect.visible = false
		_play_text_label.text = "🛡 Thủ\n+%d Giáp" % full_shield
	else:
		var sel_preview := state.preview(selected)
		if _ui_textures.has("btn_attack"):
			_play_icon_rect.texture = _ui_textures["btn_attack"]
			_play_icon_rect.visible = true
			if state.auto_damage_preview:
				_play_text_label.text = "Ra Chiêu!\n%d" % int(sel_preview["total_before_shield"])
			else:
				_play_text_label.text = "Ra Chiêu!"
		else:
			_play_icon_rect.visible = false
			if state.auto_damage_preview:
				_play_text_label.text = "⚔ Ra Chiêu!\n%d" % int(sel_preview["total_before_shield"])
			else:
				_play_text_label.text = "⚔ Ra Chiêu!"

	_refresh_center_preview_icons(eval_indices, preview)


## Tạo cụm huyễn hóa (sương khói mờ ảo + số Thức + icon hệ) ở góc trên bên phải lá Thần Thông.
func _create_wild_morph_badge(card_size: Vector2, corner_x: float, corner_y: float) -> Dictionary:
	var root := Control.new()
	root.position = Vector2(card_size.x - corner_x - 68.0, corner_y - 4.0)
	root.size = Vector2(72, 114)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.visible = false

	# Hai lớp sương khói mờ ảo xếp chồng, thở & trôi nhẹ tạo cảm giác huyễn hóa.
	var mist_a := Panel.new()
	var style_a := StyleBoxFlat.new()
	style_a.bg_color = Color(0.92, 0.90, 0.98, 0.42)
	style_a.set_corner_radius_all(36)
	style_a.shadow_color = Color(0.84, 0.78, 0.98, 0.50)
	style_a.shadow_size = 14
	mist_a.add_theme_stylebox_override("panel", style_a)
	mist_a.position = Vector2(2, 4)
	mist_a.size = Vector2(68, 102)
	mist_a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(mist_a)

	var mist_b := Panel.new()
	var style_b := StyleBoxFlat.new()
	style_b.bg_color = Color(0.98, 0.96, 1.0, 0.34)
	style_b.set_corner_radius_all(32)
	style_b.shadow_color = Color(0.94, 0.88, 0.72, 0.38)
	style_b.shadow_size = 10
	mist_b.add_theme_stylebox_override("panel", style_b)
	mist_b.position = Vector2(8, 12)
	mist_b.size = Vector2(56, 86)
	mist_b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(mist_b)

	# Hạt sương khói bay lững lờ chậm rãi.
	var smoke := CPUParticles2D.new()
	smoke.position = Vector2(36, 62)
	smoke.amount = 10
	smoke.lifetime = 1.5
	smoke.preprocess = 0.6
	smoke.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	smoke.emission_rect_extents = Vector2(22, 28)
	smoke.direction = Vector2(0, -1)
	smoke.spread = 35.0
	smoke.gravity = Vector2(0, -10)
	smoke.initial_velocity_min = 6.0
	smoke.initial_velocity_max = 16.0
	smoke.scale_amount_min = 7.0
	smoke.scale_amount_max = 15.0
	var grad := Gradient.new()
	grad.set_color(0, Color(0.95, 0.92, 1.0, 0.0))
	grad.add_point(0.35, Color(0.92, 0.88, 1.0, 0.32))
	grad.set_color(grad.get_point_count() - 1, Color(0.88, 0.85, 1.0, 0.0))
	smoke.color_ramp = grad
	root.add_child(smoke)

	var tw := create_tween().bind_node(root).set_loops()
	tw.set_parallel(true)
	tw.tween_property(mist_a, "modulate:a", 0.55, 1.1).set_trans(Tween.TRANS_SINE)
	tw.tween_property(mist_b, "position:y", 8.0, 1.1).set_trans(Tween.TRANS_SINE)
	tw.chain().set_parallel(true)
	tw.tween_property(mist_a, "modulate:a", 0.95, 1.1).set_trans(Tween.TRANS_SINE)
	tw.tween_property(mist_b, "position:y", 14.0, 1.1).set_trans(Tween.TRANS_SINE)

	var num_font := 46 if _fan_hand_layout else 42
	var icon_font := 36 if _fan_hand_layout else 32
	var num_lbl := _label("", num_font, PRDeck.WILD_COLOR)
	num_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	num_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	num_lbl.add_theme_constant_override("outline_size", 5)
	num_lbl.add_theme_color_override("font_outline_color", Color(0.98, 0.96, 1.0, 0.85))
	num_lbl.position = Vector2(4, 4)
	num_lbl.size = Vector2(64, 54)
	num_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(num_lbl)

	var icon_lbl := _label("", icon_font, PRDeck.WILD_COLOR)
	icon_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	icon_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	icon_lbl.add_theme_constant_override("outline_size", 4)
	icon_lbl.add_theme_color_override("font_outline_color", Color(0.98, 0.96, 1.0, 0.85))
	icon_lbl.position = Vector2(4, 54 if _fan_hand_layout else 48)
	icon_lbl.size = Vector2(64, 46)
	icon_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(icon_lbl)

	var icon_rect := TextureRect.new()
	icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_rect.position = Vector2(16, 54 if _fan_hand_layout else 48)
	icon_rect.size = Vector2(40, 40)
	icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_rect.visible = false
	root.add_child(icon_rect)

	return {
		"root": root,
		"mist_style": style_a,
		"num_lbl": num_lbl,
		"icon_lbl": icon_lbl,
		"icon_rect": icon_rect,
	}


func _refresh_wild_morph_badges(eval_indices: Array[int], preview: Dictionary) -> void:
	for entry in _card_wild_badges:
		if not entry.is_empty():
			var root: Control = entry["root"]
			root.visible = false
	if preview.is_empty() or eval_indices.is_empty():
		return
	var wild_ids: Dictionary = preview.get("wild_identities", {})
	for pos_in_eval in range(eval_indices.size()):
		if not wild_ids.has(pos_in_eval):
			continue
		var hand_idx := eval_indices[pos_in_eval]
		if hand_idx < 0 or hand_idx >= _card_wild_badges.size():
			continue
		var entry: Dictionary = _card_wild_badges[hand_idx]
		if entry.is_empty():
			continue
		var ident: Dictionary = wild_ids[pos_in_eval]
		var r := int(ident.get("rank", 1))
		var s := clampi(int(ident.get("suit", 0)), 0, PRDeck.WEAPON_COUNT - 1)
		var col: Color = PRDeck.SUIT_COLORS[s]
		var num_lbl: Label = entry["num_lbl"]
		var icon_lbl: Label = entry["icon_lbl"]
		var mist_style: StyleBoxFlat = entry["mist_style"]
		num_lbl.text = str(r)
		num_lbl.add_theme_color_override("font_color", col)
		var wkey := "suit_%d" % s
		var icon_rect: TextureRect = entry.get("icon_rect", null)
		if icon_rect and _ui_textures.has(wkey):
			icon_rect.texture = _ui_textures[wkey]
			icon_rect.visible = true
			icon_lbl.visible = false
		else:
			if icon_rect:
				icon_rect.visible = false
			icon_lbl.visible = true
			icon_lbl.text = String(PRDeck.SUIT_SYMBOLS[s])
			icon_lbl.add_theme_color_override("font_color", col)
		mist_style.shadow_color = Color(col.r, col.g, col.b, 0.42)
		var root: Control = entry["root"]
		root.visible = true


## Trượt mượt lá bài lên/xuống khi chọn hoặc bỏ chọn (KHÔNG phá hủy dựng lại cả tay bài).
func _apply_selection_animations() -> void:
	var hand_count := _card_roots.size()
	var center_offset := float(hand_count - 1) * 0.5
	var sel_lift := -32.0 if _fan_hand_layout else -26.0
	for i in range(hand_count):
		var cr: Control = _card_roots[i]
		if not is_instance_valid(cr):
			continue
		var is_sel := selected.has(i)
		var d := float(i) - center_offset
		var arch_y := (d * d * 10.0) if _fan_hand_layout else 0.0
		var target_y := arch_y + (sel_lift if is_sel else 0.0)
		cr.z_index = (2 + i) if _fan_hand_layout else (6 if is_sel else 1)
		var tw := create_tween().bind_node(cr)
		tw.set_parallel(true)
		tw.tween_property(cr, "position:y", target_y, 0.24) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if i < _card_frames.size() and is_instance_valid(_card_frames[i]):
			var fr: TextureRect = _card_frames[i]
			tw.tween_property(fr, "modulate",
				Color(1.18, 1.14, 0.96) if is_sel else Color(1.0, 1.0, 1.0), 0.22)
	_update_preview_and_highlights()


## Thanh preview giữa màn hình bằng icon từng cụm combo (cùng nhóm đứng cạnh nhau,
## nhóm khác giãn cách) + tổng sát thương bên phải; có animation pop-in mượt, chống chớp tắt.
func _refresh_center_preview_icons(eval_indices: Array[int], preview: Dictionary,
		force_rebuild: bool = false, force_zero_dmg: bool = false) -> void:
	if eval_indices.is_empty() or preview.is_empty():
		if _last_preview_sig != "":
			_last_preview_sig = ""
			_preview_badges_in_order.clear()
			_preview_dmg_label = null
			for child in _preview_box.get_children():
				child.queue_free()
		return

	var lines: Array = preview.get("lines", [])
	var tam_mult := int(preview.get("tam_hop_multiplier", 1))
	var dmg_val := 0 if force_zero_dmg else int(preview.get("total_before_shield", 0))
	var shield_gain := int(preview.get("shield_gain", 0))
	var sig_parts: Array[String] = []
	for line in lines:
		sig_parts.append(String(line.get("id", "")))
	sig_parts.sort()
	var new_sig := "%s|%s|%d|%d|%d" % [
		",".join(sig_parts), str(state.auto_damage_preview), dmg_val, tam_mult, shield_gain]
	if not force_rebuild and new_sig == _last_preview_sig:
		return
	_last_preview_sig = new_sig

	for child in _preview_box.get_children():
		child.queue_free()
	_preview_badges_in_order.clear()
	_preview_dmg_label = null

	var by_group := {}
	for line in lines:
		var grp := String(line.get("group", ""))
		if not by_group.has(grp):
			by_group[grp] = []
		by_group[grp].append(line)

	var anim_idx := 0
	for grp in GROUP_ORDER:
		if not by_group.has(grp):
			continue
		var grp_lines: Array = by_group[grp]
		# Sắp xếp trong cùng nhóm theo đúng thứ tự Bảng Hợp Chiêu (yếu bên trái -> mạnh bên phải).
		grp_lines.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return PRComboData.DISPLAY_ORDER.find(String(a.get("id", ""))) \
				< PRComboData.DISPLAY_ORDER.find(String(b.get("id", ""))))
		var ginfo: Dictionary = GROUP_ICONS.get(grp, {"symbol": "◈", "color": Color.WHITE})
		var cluster := HBoxContainer.new()
		cluster.add_theme_constant_override("separation", 6)
		cluster.alignment = BoxContainer.ALIGNMENT_CENTER
		cluster.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		for line in grp_lines:
			var gtex_key := "group_" + grp
			var badge: Control
			if _ui_textures.has(gtex_key):
				# Không khung viền hình chữ nhật — hiển thị trực tiếp icon combo cỡ lớn (+50% -> 78x78)!
				var gtr := _icon_rect(_ui_textures[gtex_key], Vector2(78, 78))
				gtr.pivot_offset = Vector2(39, 39)
				gtr.mouse_filter = Control.MOUSE_FILTER_STOP
				badge = gtr
			else:
				var sym_lbl := _label(String(ginfo["symbol"]), 46, ginfo["color"])
				sym_lbl.custom_minimum_size = Vector2(70, 70)
				sym_lbl.pivot_offset = Vector2(35, 35)
				sym_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
				sym_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				sym_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				sym_lbl.mouse_filter = Control.MOUSE_FILTER_STOP
				badge = sym_lbl
			badge.mouse_entered.connect(_show_preview_line_tooltip.bind(line, tam_mult, badge))
			badge.mouse_exited.connect(_hide_combo_tooltip)
			cluster.add_child(badge)
			_preview_badges_in_order.append({"badge": badge, "line": line})
			# Animation pop-in mượt mà (chậm rõ để dễ quan sát) khi xuất hiện.
			badge.scale = Vector2(0.30, 0.30)
			badge.modulate.a = 0.0
			var btw := create_tween().bind_node(badge)
			btw.tween_interval(float(anim_idx) * 0.05)
			btw.set_parallel(true)
			btw.tween_property(badge, "scale", Vector2.ONE, 0.28) \
				.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			btw.tween_property(badge, "modulate:a", 1.0, 0.22)
			anim_idx += 1
		_preview_box.add_child(cluster)

	var dmg_panel := PanelContainer.new()
	var dstyle := StyleBoxFlat.new()
	dstyle.bg_color = Color(0.16, 0.14, 0.10, 0.92)
	dstyle.border_color = Color(0.95, 0.78, 0.36, 0.95)
	dstyle.set_border_width_all(2)
	dstyle.set_corner_radius_all(10)
	dstyle.content_margin_left = 12
	dstyle.content_margin_right = 12
	dstyle.content_margin_top = 4
	dstyle.content_margin_bottom = 4
	dmg_panel.add_theme_stylebox_override("panel", dstyle)
	var dmg_text := ""
	if force_zero_dmg:
		dmg_text = "⚔ 0"
	elif state.auto_damage_preview:
		dmg_text = "⚔ %d" % dmg_val
		if tam_mult > 1:
			dmg_text += "  (×%d)" % tam_mult
		if bool(preview.get("all_five_used_active", false)):
			dmg_text += "  (+50%)"
	else:
		dmg_text = "⚔ ?"
	_preview_dmg_label = _label(dmg_text, 24, Color(1.0, 0.93, 0.62))
	_preview_dmg_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	dmg_panel.add_child(_preview_dmg_label)
	_preview_box.add_child(dmg_panel)

	if state.auto_damage_preview and shield_gain > 0 and not force_zero_dmg:
		var sh_panel := PanelContainer.new()
		var sstyle := dstyle.duplicate()
		sstyle.border_color = Color(0.45, 0.76, 0.98, 0.95)
		sh_panel.add_theme_stylebox_override("panel", sstyle)
		var sh_lbl := _label("🛡 +%d" % shield_gain, 20, Color(0.76, 0.92, 1.0))
		sh_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
		sh_panel.add_child(sh_lbl)
		_preview_box.add_child(sh_panel)


func _show_preview_line_tooltip(line: Dictionary, tam_mult: int, anchor: Control) -> void:
	var grp := String(line.get("group", ""))
	var ginfo: Dictionary = GROUP_ICONS.get(grp, {"symbol": "◈", "color": Color.WHITE})
	var group_name := String(PRComboData.GROUP_NAMES.get(grp, grp))
	var pts_part := "%d + %d" % [int(line.get("base_points", 0)), int(line.get("card_points", 0))]
	var pbonus := int(line.get("point_bonus", 0))
	if pbonus != 0:
		pts_part += " + %d" % pbonus
	var formula := "⚔ %d = (%s) × %.1f" % [int(round(float(line.get("damage", 0.0)))), pts_part, float(line.get("total_mult", 1.0))]
	var data := PRComboData.get_combo(String(line.get("id", "")))
	var desc := String(data.get("description", ""))
	if tam_mult > 1:
		desc += "\nĐang kích Tam Hợp ×%d tổng sát thương." % tam_mult
	var gtex: Texture2D = _ui_textures.get("group_" + grp, null)
	var gcol: Color = ginfo.get("color", Color(1.0, 0.91, 0.56))
	_show_unified_tooltip(
		String(line.get("name", "")) if gtex else ("%s %s" % [String(ginfo["symbol"]), String(line.get("name", ""))]),
		"◇ %s" % group_name, formula, desc, anchor, "top", gtex, gcol)


## Hiện icon đại diện từng cụm combo trên đầu lá bài (chống chớp tắt + animation pop-in mượt).
func _refresh_card_combo_icons(eval_indices: Array[int], preview: Dictionary) -> void:
	var combos: Array = preview.get("combos", []) if not preview.is_empty() else []
	var eval_map := {}
	for pos_in_eval in range(eval_indices.size()):
		eval_map[eval_indices[pos_in_eval]] = pos_in_eval

	for hand_idx in range(_card_icon_bars.size()):
		var bar: HBoxContainer = _card_icon_bars[hand_idx]
		var by_group := {}
		var sig_parts: Array[String] = []
		if eval_map.has(hand_idx):
			var pos_in_eval: int = eval_map[hand_idx]
			for combo in combos:
				if combo["card_indices"].has(pos_in_eval):
					var grp := String(combo["group"])
					if not by_group.has(grp):
						by_group[grp] = []
					by_group[grp].append(combo)
					sig_parts.append(String(combo["id"]))
		sig_parts.sort()
		var new_sig := ",".join(sig_parts)
		if hand_idx < _last_card_combo_sigs.size() and _last_card_combo_sigs[hand_idx] == new_sig:
			continue
		if hand_idx < _last_card_combo_sigs.size():
			_last_card_combo_sigs[hand_idx] = new_sig
		for child in bar.get_children():
			child.queue_free()
		if by_group.is_empty():
			continue

		var anim_i := 0
		for grp in GROUP_ORDER:
			if not by_group.has(grp):
				continue
			var grp_combos: Array = by_group[grp]
			grp_combos.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
				return PRComboData.DISPLAY_ORDER.find(String(a.get("id", ""))) \
					< PRComboData.DISPLAY_ORDER.find(String(b.get("id", ""))))
			var ginfo: Dictionary = GROUP_ICONS.get(grp, {"symbol": "◈", "color": Color.WHITE})
			var cluster := HBoxContainer.new()
			cluster.add_theme_constant_override("separation", 4)
			cluster.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			for _c in grp_combos:
				var gtex_key2 := "group_" + grp
				var badge: Control
				if _ui_textures.has(gtex_key2):
					# Bỏ khung viền hình chữ nhật — hiển thị trực tiếp icon combo sắc nét trên đầu lá bài.
					var gtr2 := _icon_rect(_ui_textures[gtex_key2], Vector2(38, 38))
					gtr2.pivot_offset = Vector2(19, 19)
					gtr2.mouse_filter = Control.MOUSE_FILTER_STOP
					badge = gtr2
				else:
					var sym_lbl := _label(String(ginfo["symbol"]), 24, ginfo["color"])
					sym_lbl.custom_minimum_size = Vector2(34, 34)
					sym_lbl.pivot_offset = Vector2(17, 17)
					sym_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
					sym_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
					sym_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
					sym_lbl.mouse_filter = Control.MOUSE_FILTER_STOP
					badge = sym_lbl
				badge.mouse_entered.connect(_show_group_combo_tooltip.bind(grp, grp_combos, badge))
				badge.mouse_exited.connect(_hide_combo_tooltip)
				cluster.add_child(badge)
				badge.scale = Vector2(0.30, 0.30)
				badge.modulate.a = 0.0
				var btw := create_tween().bind_node(badge)
				btw.tween_interval(float(anim_i) * 0.04)
				btw.set_parallel(true)
				btw.tween_property(badge, "scale", Vector2.ONE, 0.26) \
					.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				btw.tween_property(badge, "modulate:a", 1.0, 0.20)
				anim_i += 1
			bar.add_child(cluster)


func _show_group_combo_tooltip(grp: String, grp_combos: Array, anchor: Control) -> void:
	var ginfo: Dictionary = GROUP_ICONS.get(grp, {"symbol": "◇", "color": Color.WHITE})
	var group_name := String(PRComboData.GROUP_NAMES.get(grp, grp))
	var stat_lines: Array[String] = []
	var desc_lines: Array[String] = []
	for combo in grp_combos:
		stat_lines.append("%s: %d × %.1f" % [String(combo["name"]), int(combo["base_points"]), float(combo["base_mult"])])
		var data := PRComboData.get_combo(String(combo["id"]))
		desc_lines.append("• %s: %s" % [String(combo["name"]), String(data.get("description", "")).replace("\n", " / ")])
	var gtex: Texture2D = _ui_textures.get("group_" + grp, null)
	var gcol: Color = ginfo.get("color", Color(1.0, 0.91, 0.56))
	_show_unified_tooltip(
		group_name if gtex else ("%s %s" % [String(ginfo["symbol"]), group_name]),
		"Đang kích %d chiêu" % grp_combos.size(),
		"\n".join(stat_lines), "\n".join(desc_lines), anchor, "top", gtex, gcol)


func _on_card_hover(index: int, entered: bool, card_root: Control) -> void:
	if entered:
		_hovered_card_index = index
		_update_preview_and_highlights()
		if index >= 0 and index < state.hand.size():
			_show_card_tooltip(state.hand[index], card_root)
	else:
		if _hovered_card_index == index:
			_hovered_card_index = -1
			_update_preview_and_highlights()
		_hide_card_tooltip()


func _on_card_gui_input(event: InputEvent, index: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		if index >= 0 and index < state.hand.size():
			_show_card_detail_popup(state.hand[index])
			get_viewport().set_input_as_handled()


func _card_buff_lines(card: Dictionary) -> Array[String]:
	var lines: Array[String] = []
	var bonus := int(card.get("bonus_points", 0))
	if bonus > 0:
		lines.append("• Tinh Thông: +%d Công vĩnh viễn" % bonus)
	var factor := int(card.get("base_mult_factor", 1))
	if factor > 1:
		lines.append("• Nhất Thức Vạn Tinh: ×%d Công cơ bản" % factor)
	var extras: Array = card.get("extra_suits", [])
	if not extras.is_empty():
		var snames: Array[String] = []
		for s in extras:
			snames.append(String(PRDeck.SUIT_NAMES[clampi(int(s), 0, PRDeck.WEAPON_COUNT - 1)]))
		lines.append("• Thuật thức chuyển đổi: +%s" % ", ".join(snames))
	var heal_pct := float(card.get("heal_blessing_pct", 0.0))
	if heal_pct > 0.0:
		lines.append("• Cổ ngữ Hồi Nguyên: hồi %d%% sát thương lá" % int(round(heal_pct * 100.0)))
	for tag in card.get("mastery_tags", []):
		if String(tag) == "bao_ho":
			lines.append("• Phù Phép Bảo Hộ: ≥2 Hợp Chiêu tạo Giáp 10% sát thương lá")
		elif String(tag) == "hap_tinh":
			lines.append("• Hấp Tinh Đại Pháp: ≥3 Hợp Chiêu hồi 10% sát thương lá")
	return lines


func _show_card_tooltip(card: Dictionary, anchor: Control) -> void:
	var weapon_name := "Vạn năng (Thần Thông)" if int(card.get("rank", 0)) == 0 \
		else String(PRDeck.SUIT_NAMES[int(card.get("suit", 0))])
	var r_bonus := PRRelics.card_power_bonus(state.relic_ids, card, state.relic_levels)
	var eff_pow := PRDeck.card_power(card) + r_bonus
	var stats := "🗡 %d%s  ·  %d★" % [eff_pow, (" (+%d Cổ vật)" % r_bonus) if r_bonus > 0 else "", int(card.get("star_tier", 0))]
	var lines: Array[String] = []
	if int(card.get("rank", 0)) == 0:
		lines.append("Tự biến thành Thức mạnh nhất lượt này.")
	var buffs := _card_buff_lines(card)
	if buffs.is_empty():
		lines.append("Chưa khắc cổ ngữ / Tinh Thông.")
	else:
		lines.append_array(buffs)
	lines.append("Click phải để xem chi tiết.")
	_show_unified_tooltip("◈ " + PRDeck.card_full_name(card), "◇ " + weapon_name,
		stats, "\n".join(lines), anchor, "top")
	# Nâng cao hơn hàng icon trên đầu lá bài để không che icon combo.
	_combo_tooltip_panel.position.y = maxf(16.0, anchor.get_global_rect().position.y - _combo_tooltip_panel.size.y - 46.0)


func _hide_card_tooltip() -> void:
	_hide_combo_tooltip()


func _show_card_detail_popup(card: Dictionary) -> void:
	for child in _card_detail_box.get_children():
		child.queue_free()
	_card_detail_box.custom_minimum_size = Vector2(460, 0)
	_card_detail_panel.custom_minimum_size = Vector2(500, 0)
	var title_lbl := _label(PRDeck.card_full_name(card), 26, Color(1.0, 0.91, 0.56))
	title_lbl.custom_minimum_size = Vector2(460, 0)
	_card_detail_box.add_child(title_lbl)
	var weapon_name := "Vạn năng (Thần Thông)" if int(card.get("rank", 0)) == 0 \
		else String(PRDeck.SUIT_NAMES[int(card.get("suit", 0))])
	var default_tier := 2 if int(card.get("rank", 0)) == 0 else 0
	var info_lbl := _label(
		"Vũ khí: %s  ·  Cấp sao: %d★\nCông cơ bản: %d  ·  Tổng Công hiện tại: %d" % [
			weapon_name, int(card.get("star_tier", default_tier)),
			int(card.get("points", 0)), PRDeck.card_power(card)],
		19, Color(0.95, 0.94, 0.90))
	info_lbl.custom_minimum_size = Vector2(460, 0)
	_card_detail_box.add_child(info_lbl)
	var buffs := _card_buff_lines(card)
	var hdr_b := _label("Cổ ngữ & Tinh Thông đã khắc:", 19, Color(0.76, 0.95, 0.78))
	hdr_b.custom_minimum_size = Vector2(460, 0)
	_card_detail_box.add_child(hdr_b)
	var body_b := _label(
		"Chưa có buff hay cổ ngữ nào khắc lên lá này." if buffs.is_empty() else "\n".join(buffs),
		17, Color(0.80, 0.80, 0.76) if buffs.is_empty() else Color(0.95, 0.94, 0.90))
	body_b.custom_minimum_size = Vector2(460, 0)
	_card_detail_box.add_child(body_b)
	var foot_lbl := _label("Bấm ra ngoài khung để đóng.", 15, Color(0.70, 0.70, 0.66))
	foot_lbl.custom_minimum_size = Vector2(460, 0)
	_card_detail_box.add_child(foot_lbl)
	_card_detail_panel.size = Vector2(500, 0)
	_card_detail_panel.reset_size()
	_card_detail_panel.visible = true


func _preview_hover_combo_delta(combo_id: String, grp: String) -> Dictionary:
	var add_pts := 0
	var add_mult := 0.0
	var shown_pts := 0
	var shown_mult := 0.0
	var highlight := false
	if _hover_preview_blessing_id != "":
		var bl := PRBlessings.get_blessing(_hover_preview_blessing_id)
		var bkind := String(bl.get("kind", ""))
		if bkind == "group_mult" and String(bl.get("group", "")) == grp:
			var am := float(bl.get("amount", 0.0))
			add_mult += am
			shown_mult += am
			highlight = true
		elif bkind == "combo_points_all":
			var ap := int(bl.get("amount", 0))
			add_pts += ap
			shown_pts += ap
			highlight = true
		elif bkind == "la_don_cao" and combo_id == "don_kich":
			highlight = true
	if _hover_preview_relic_id != "":
		var rl := PRRelics.get_relic(_hover_preview_relic_id)
		var rkind := String(rl.get("kind", ""))
		var rval: Variant = PRRelics.relic_value(_hover_preview_relic_id, state.get_relic_level(_hover_preview_relic_id))
		if rkind == "combo_points_all":
			shown_pts += int(rval)
			highlight = true
		elif rkind == "combo_mult" and String(rl.get("combo_id", "")) == combo_id:
			shown_mult += float(rval)
			highlight = true
		elif rkind == "group_mult" and String(rl.get("group", "")) == grp:
			shown_mult += float(rval)
			highlight = true
	return {
		"add_pts": add_pts,
		"add_mult": add_mult,
		"shown_pts": shown_pts,
		"shown_mult": shown_mult,
		"highlight": highlight,
	}


func _update_active_blessing_highlight(preview: Dictionary) -> void:
	if not is_instance_valid(_stone_button):
		return
	var active := false
	var lines: Array = preview.get("lines", [])
	var cards: Array = preview.get("cards", [])
	if not lines.is_empty():
		if state.blessing_ids.has("la_don_cao"):
			for ln in lines:
				if String(ln.get("id", "")) == "don_kich":
					active = true
					break
		if not active:
			for c in cards:
				if float(c.get("heal_blessing_pct", 0.0)) > 0.0 or int(c.get("bonus_points", 0)) > 0:
					active = true
					break
	if not active and int(preview.get("shield_gain", 0)) > 0:
		if state.blessing_ids.has("shield_multiplier") or state.blessing_ids.has("shield_duration"):
			active = true
	if active:
		var glow := StyleBoxFlat.new()
		glow.bg_color = Color(0.10, 0.28, 0.20, 0.55)
		glow.border_color = Color(0.38, 0.98, 0.62, 0.98)
		glow.set_border_width_all(3)
		glow.set_corner_radius_all(12)
		_stone_button.add_theme_stylebox_override("normal", glow)
		if is_instance_valid(_stone_view):
			_stone_view.modulate = Color(1.25, 1.38, 1.22, 1.0)
			_stone_view.pivot_offset = _stone_view.size * 0.5
			var tw := create_tween().bind_node(_stone_view)
			tw.tween_property(_stone_view, "scale", Vector2(1.07, 1.07), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(_stone_view, "scale", Vector2(1.03, 1.03), 0.14)
	else:
		_stone_button.remove_theme_stylebox_override("normal")
		if is_instance_valid(_stone_view):
			_stone_view.modulate = Color.WHITE
			_stone_view.scale = Vector2.ONE


func _update_active_relic_highlights(preview: Dictionary) -> void:
	var lines: Array = preview.get("lines", [])
	var cards: Array = preview.get("cards", [])
	var all_five := bool(preview.get("all_five_used_active", false))
	var tam_mult := int(preview.get("tam_hop_multiplier", 1))
	for rid in _relic_slots.keys():
		var slot: Button = _relic_slots[rid]
		if not is_instance_valid(slot):
			continue
		var relic := PRRelics.get_relic(String(rid))
		var kind := String(relic.get("kind", ""))
		var active := false
		if kind == "all_five_used_mult" and all_five:
			active = true
		elif kind == "tam_hop" and tam_mult > 1:
			active = true
		elif not lines.is_empty():
			match kind:
				"combo_points_all":
					active = true
				"combo_mult":
					var target_cid := String(relic.get("combo_id", ""))
					for ln in lines:
						if String(ln.get("id", "")) == target_cid:
							active = true
							break
				"group_mult":
					var target_grp := String(relic.get("group", ""))
					for ln in lines:
						if String(ln.get("group", "")) == target_grp:
							active = true
							break
				"card_category_points", "card_category_mult":
					var target_cat := String(relic.get("category", ""))
					for ln in lines:
						for ci in ln.get("card_indices", []):
							if int(ci) >= 0 and int(ci) < cards.size() and PRDeck.card_categories(cards[int(ci)]).has(target_cat):
								active = true
								break
						if active:
							break
		if active:
			var glow_st := StyleBoxFlat.new()
			glow_st.bg_color = Color(0.28, 0.22, 0.10, 0.96)
			glow_st.border_color = Color(1.0, 0.88, 0.34, 1.0)
			glow_st.set_border_width_all(3)
			glow_st.set_corner_radius_all(8)
			slot.add_theme_stylebox_override("normal", glow_st)
			slot.modulate = Color(1.26, 1.18, 0.92, 1.0)
			var tw := create_tween().bind_node(slot)
			tw.tween_property(slot, "scale", Vector2(1.07, 1.07), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(slot, "scale", Vector2(1.03, 1.03), 0.14)
		else:
			slot.remove_theme_stylebox_override("normal")
			slot.modulate = Color.WHITE
			slot.scale = Vector2.ONE


## Làm sáng đầu dòng các Hợp Chiêu đang kích hoạt trên Bảng Hợp Chiêu khi chọn/hover bài,
## ẩn hoàn toàn các combo 6 lá khi chưa mở lá thứ 6 và tự co giãn chiều cao bảng.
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
		panel.visible = not hidden_six
		if hidden_six:
			continue
		# Cập nhật động điểm Công & Hệ số theo Cổ vật / Cổ ngữ / Lời nguyền + preview khi đang hover Cổ ngữ/Cổ vật.
		var cid_str := String(combo_id)
		var cdata: Dictionary = PRComboData.get_combo(cid_str)
		var eff := state.effective_combo_stats(cid_str)
		var hov := _preview_hover_combo_delta(cid_str, String(cdata.get("group", "")))
		var pts_delta := int(eff["point_delta"]) + int(hov["add_pts"])
		var mult_delta := float(eff["mult_delta"]) + float(hov["add_mult"])
		var disp_pts := maxi(0, int(eff["effective_points"]) + int(hov["add_pts"]))
		var disp_mult := maxf(0.1, float(eff["effective_mult"]) + float(hov["add_mult"]))
		var is_hover_hl := bool(hov["highlight"])
		var shown_pts := int(hov.get("shown_pts", 0))
		var shown_mult := float(hov.get("shown_mult", 0.0))
		if is_hover_hl and shown_pts > 0:
			pow_lbl.text = "%d(+%d)" % [disp_pts, shown_pts]
		else:
			pow_lbl.text = str(disp_pts)
		if is_hover_hl and shown_mult > 0.001:
			mult_lbl.text = "×%.1f(+%.1f)" % [disp_mult, shown_mult]
		else:
			mult_lbl.text = "×%.1f" % disp_mult
		var is_boss_locked := state.boss_locked_combo_id == cid_str
		var is_lit := active_ids.has(combo_id) and not is_boss_locked
		var pow_col := Color(0.36, 0.96, 0.48) if pts_delta > 0 \
			else (Color(0.98, 0.36, 0.36) if pts_delta < 0 \
			else (Color(1.0, 0.98, 0.82) if is_lit else Color(0.92, 0.94, 0.88)))
		var mult_col := Color(0.36, 0.96, 0.48) if mult_delta > 0.001 \
			else (Color(0.98, 0.36, 0.36) if mult_delta < -0.001 \
			else (Color(0.75, 1.0, 0.65) if is_lit else Color(0.76, 0.94, 0.78)))
		if is_boss_locked:
			var locked_st := StyleBoxFlat.new()
			locked_st.bg_color = Color(0.36, 0.10, 0.10, 0.88)
			locked_st.border_color = Color(1.0, 0.32, 0.32, 0.95)
			locked_st.border_width_left = 4
			locked_st.set_corner_radius_all(4)
			locked_st.content_margin_left = 6
			locked_st.content_margin_right = 4
			locked_st.content_margin_top = 1
			locked_st.content_margin_bottom = 1
			panel.add_theme_stylebox_override("panel", locked_st)
			dot.text = "🔒"
			dot.add_theme_color_override("font_color", Color(1.0, 0.36, 0.36))
			name_lbl.add_theme_color_override("font_color", Color(0.96, 0.56, 0.56))
			pow_lbl.add_theme_color_override("font_color", Color(0.76, 0.48, 0.48))
			mult_lbl.add_theme_color_override("font_color", Color(0.76, 0.48, 0.48))
		elif is_hover_hl:
			var hst := StyleBoxFlat.new()
			hst.bg_color = Color(0.16, 0.36, 0.30, 0.90)
			hst.border_color = Color(0.38, 0.96, 0.64, 1.0)
			hst.border_width_left = 4
			hst.set_corner_radius_all(4)
			hst.content_margin_left = 6
			hst.content_margin_right = 4
			hst.content_margin_top = 1
			hst.content_margin_bottom = 1
			panel.add_theme_stylebox_override("panel", hst)
			dot.text = "▲"
			dot.add_theme_color_override("font_color", Color(0.38, 0.98, 0.62))
			name_lbl.add_theme_color_override("font_color", Color(0.92, 1.0, 0.92))
			pow_lbl.add_theme_color_override("font_color", Color(0.38, 0.98, 0.62) if int(hov["add_pts"]) > 0 else pow_col)
			mult_lbl.add_theme_color_override("font_color", Color(0.38, 0.98, 0.62) if float(hov["add_mult"]) > 0.001 else mult_col)
		elif is_lit:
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
			pow_lbl.add_theme_color_override("font_color", pow_col)
			mult_lbl.add_theme_color_override("font_color", mult_col)
		else:
			panel.add_theme_stylebox_override("panel", entry["idle_style"])
			dot.text = "·"
			dot.add_theme_color_override("font_color", Color(0.55, 0.55, 0.52))
			name_lbl.add_theme_color_override("font_color", entry["base_color"])
			pow_lbl.add_theme_color_override("font_color", pow_col)
			mult_lbl.add_theme_color_override("font_color", mult_col)
	_fit_combo_panel_size()


func _fit_combo_panel_size() -> void:
	if not is_instance_valid(_combo_panel):
		return
	var min_size := _combo_panel.get_combined_minimum_size()
	_combo_panel.size = Vector2(300.0, min_size.y)
	call_deferred("_fit_combo_panel_size_deferred")


func _fit_combo_panel_size_deferred() -> void:
	if not is_instance_valid(_combo_panel):
		return
	var min_size := _combo_panel.get_combined_minimum_size()
	_combo_panel.size = Vector2(300.0, min_size.y)


func _hide_item_use_button() -> void:
	_selected_consumable_slot = -1
	_selected_consumable_id = ""
	if _item_use_button:
		_item_use_button.visible = false


func _on_consumable_slot_pressed(slot_index: int, item: Dictionary, slot: Button) -> void:
	var item_id := String(item.get("id", ""))
	if _item_use_button.visible and _selected_consumable_slot == slot_index and _selected_consumable_id == item_id:
		_hide_item_use_button()
		return
	_selected_consumable_slot = slot_index
	_selected_consumable_id = item_id
	var rect := slot.get_global_rect()
	var btn_w := 96.0
	var btn_x := maxf(16.0, rect.position.x + (rect.size.x - btn_w) * 0.5)
	var btn_y := rect.position.y + rect.size.y + 6.0
	_item_use_button.position = Vector2(btn_x, btn_y)
	_item_use_button.size = Vector2(btn_w, 38.0)
	_item_use_button.visible = true


func _on_use_selected_consumable_pressed() -> void:
	var slot_idx := _selected_consumable_slot
	var item_id := _selected_consumable_id
	_hide_item_use_button()
	_hide_item_tooltip()
	if item_id != "":
		_on_consumable_pressed(item_id, slot_idx)


func _refresh_stone_list() -> void:
	var lines: Array[String] = ["Đá Cổ Ngữ", ""]
	if state.blessing_ids.is_empty() and state.curse_ids.is_empty():
		lines.append("Đá chưa khắc vết nào.")
	for blessing_id in state.blessing_ids:
		var blessing := PRBlessings.get_blessing(blessing_id)
		var suffix := " (Đã dùng 1/1)" if (blessing_id == "van_kiep_bat_phuc" and state.van_kiep_used) else ""
		lines.append("╱ Cổ ngữ: %s%s — %s" % [blessing.get("name", blessing_id), suffix,
			blessing.get("description", "")])
	for curse_id in state.curse_ids:
		var curse := PRBlessings.get_curse(curse_id)
		lines.append("╲ Lời nguyền: %s — %s" % [curse.get("name", curse_id),
			curse.get("description", "")])
	_stone_list.text = "\n".join(lines)


func _can_travel_on_map() -> bool:
	if _combat_busy:
		return false
	if state.enemy_hp > 0:
		return false
	if _reward_panel != null and _reward_panel.visible:
		return false
	if _node_panel != null and _node_panel.visible:
		return false
	return true


func _refresh_map() -> void:
	for child in _map_box.get_children():
		child.queue_free()
	var can_travel := _can_travel_on_map()
	var columns: Array = state.map_data.get("columns", [])
	for column in range(columns.size()):
		var column_box := VBoxContainer.new()
		column_box.add_theme_constant_override("separation", 8)
		column_box.add_child(_label("Ải %d" % (column + 1), 20, Color(1.0, 0.92, 0.65)))
		for node in columns[column]:
			var is_current_col := column == state.map_column
			var tip_txt := ("Đi tới nút này trên bản đồ Màn %d." % state.act) if (is_current_col and can_travel) \
				else ("⚔ Phải hạ gục quái / hoàn tất nút hiện tại mới được đi tiếp!" if is_current_col else "Chưa tới cột này.")
			var node_button := _button(String(PRMapGenerator.NODE_NAMES.get(node["type"], node["type"])),
				tip_txt, 18)
			node_button.custom_minimum_size = Vector2(150, 64)
			node_button.disabled = (not is_current_col) or (not can_travel)
			if column < state.map_column:
				node_button.modulate = Color(1, 1, 1, 0.4)
			elif is_current_col and not can_travel:
				node_button.modulate = Color(0.75, 0.75, 0.75, 0.85)
			node_button.pressed.connect(_on_map_node_pressed.bind(node))
			column_box.add_child(node_button)
		_map_box.add_child(column_box)


# ---------------------------------------------------------------- Tinh Thông UI

func _open_mastery_panel(return_to_map: bool = false) -> void:
	if not _is_outside_combat():
		_status_label.text = "✦ Thăng tiến Võ học dùng được bất cứ lúc nào NGOÀI giao tranh (hiện đang để dành %d điểm)." % state.pending_mastery_points
		return
	_mastery_return_to_map = return_to_map
	_mastery_selected_deck_idx = -1
	_mastery_choices = []
	_rebuild_mastery_panel()
	_mastery_panel.visible = true


func _close_mastery_panel_and_continue() -> void:
	_mastery_panel.visible = false
	_hide_combo_tooltip()
	if _mastery_return_to_map:
		_mastery_return_to_map = false
		_finish_post_reward_to_map()


func _finish_post_reward_to_map() -> void:
	_can_use_mastery_now = false
	if _reward_panel != null:
		_reward_panel.visible = false
	if _node_panel != null:
		_node_panel.visible = false
	if _last_battle_was_boss:
		_last_battle_was_boss = false
		state.advance_act()
		_status_label.text = "Hạ gục Boss! Tiến sang Màn %d." % state.act
	_refresh_map()
	_map_panel.visible = true
	_refresh()


func _rebuild_mastery_panel() -> void:
	for child in _mastery_box.get_children():
		child.queue_free()
	_hide_combo_tooltip()

	var hdr_row := HBoxContainer.new()
	hdr_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_row.add_theme_constant_override("separation", 10)
	if _ui_textures.has("btn_thang_tien_green"):
		hdr_row.add_child(_icon_rect(_ui_textures["btn_thang_tien_green"], Vector2(30, 30)))
	var hdr_lbl := _label(
		"Thăng Tiến Võ Học (còn %d điểm)" % state.pending_mastery_points,
		28, Color(1.0, 0.90, 0.55))
	hdr_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	hdr_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_row.add_child(hdr_lbl)
	_mastery_box.add_child(hdr_row)

	if state.pending_mastery_points <= 0:
		_mastery_box.add_child(_label("Đã sử dụng hết điểm Thăng tiến hiện có.", 20, Color(0.86, 0.88, 0.84)))
		var close_btn := _button("Tiếp tục: mở bản đồ" if _mastery_return_to_map else "Đóng", "", 22)
		close_btn.pressed.connect(_close_mastery_panel_and_continue)
		_mastery_box.add_child(close_btn)
		return

	if _mastery_selected_deck_idx < 0:
		_mastery_box.add_child(_label(
			"Bước 1: Bấm trực tiếp vào 1 lá bài trong bộ bài để thăng tiến (hoặc bấm Để dành lượt sau):",
			19, Color(0.90, 0.92, 0.86)))
		# Hiển thị dạng lưới lá bài thu nhỏ phân nhóm theo hệ vũ khí & Thức, giống hệt Chồng rút / Chồng bỏ.
		var groups := [
			{"key": PRDeck.SUIT_KIEM, "label": "⚔ Kiếm", "color": PRDeck.SUIT_COLORS[PRDeck.SUIT_KIEM]},
			{"key": PRDeck.SUIT_QUYEN, "label": "✊ Quyền", "color": PRDeck.SUIT_COLORS[PRDeck.SUIT_QUYEN]},
			{"key": PRDeck.SUIT_AM_KHI, "label": "✦ Ám Khí", "color": PRDeck.SUIT_COLORS[PRDeck.SUIT_AM_KHI]},
			{"key": PRDeck.SUIT_NONE, "label": "❖ Thần Thông", "color": PRDeck.WILD_COLOR},
		]
		for g in groups:
			var suit_key := int(g["key"])
			var entries: Array = []
			for idx in range(state.deck_cards.size()):
				var card: Dictionary = state.deck_cards[idx]
				var s := PRDeck.SUIT_NONE if int(card.get("rank", 0)) == 0 else int(card.get("suit", 0))
				if s == suit_key:
					entries.append({"idx": idx, "card": card})
			if entries.is_empty():
				continue
			entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
				var ca: Dictionary = a["card"]
				var cb: Dictionary = b["card"]
				var ra := int(ca.get("rank", 0))
				var rb := int(cb.get("rank", 0))
				if ra != rb:
					return ra < rb
				return PRDeck.card_power(ca) < PRDeck.card_power(cb))

			_mastery_box.add_child(_label("%s (%d lá)" % [String(g["label"]), entries.size()], 19, Color(0.95, 0.92, 0.80)))
			var flow := HFlowContainer.new()
			flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			flow.add_theme_constant_override("h_separation", 12)
			flow.add_theme_constant_override("v_separation", 12)
			for entry in entries:
				var deck_idx := int(entry["idx"])
				var card: Dictionary = entry["card"]
				var eligibility := state.can_mastery_card(card)
				var can_pick := bool(eligibility["ok"])
				var lock_reason := String(eligibility["reason"])
				var mini_card := _build_mini_card(card)
				if not can_pick:
					mini_card.modulate = Color(0.55, 0.55, 0.58, 0.76)
					var lock_lbl := _label("🔒 " + lock_reason, 11, Color(1.0, 0.46, 0.46))
					lock_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
					lock_lbl.add_theme_constant_override("outline_size", 3)
					lock_lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.04, 0.95))
					lock_lbl.position = Vector2(2, 142)
					lock_lbl.size = Vector2(106, 22)
					lock_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
					mini_card.add_child(lock_lbl)
				var click_btn := Button.new()
				click_btn.flat = true
				click_btn.focus_mode = Control.FOCUS_NONE
				click_btn.disabled = not can_pick
				click_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if can_pick else Control.CURSOR_FORBIDDEN
				click_btn.set_anchors_preset(Control.PRESET_FULL_RECT)
				var buffs := _card_buff_lines(card)
				var chip_desc := ("\n".join(buffs) if not buffs.is_empty() else "Chưa khắc cổ ngữ / Tinh Thông.") + \
					("\nBấm để chọn thăng tiến lá này." if can_pick else ("\n🔒 Không thể chọn: %s." % lock_reason))
				var r_val := int(card.get("rank", 0))
				var s_val := int(card.get("suit", 0))
				_attach_hover_tooltip(click_btn, "◈ " + PRDeck.card_full_name(card), chip_desc,
					"◇ " + ("Vạn năng" if r_val == 0 else String(PRDeck.SUIT_NAMES[clampi(s_val, 0, PRDeck.WEAPON_COUNT - 1)])),
					"⚔ %d  ·  %d★" % [PRDeck.card_power(card), int(card.get("star_tier", 0))], "top")
				click_btn.pressed.connect(func() -> void:
					_hide_combo_tooltip()
					_mastery_selected_deck_idx = deck_idx
					_mastery_choices = state.generate_mastery_choices(state.deck_cards[deck_idx])
					_rebuild_mastery_panel())
				mini_card.add_child(click_btn)
				flow.add_child(mini_card)
			_mastery_box.add_child(flow)
	else:
		var c: Dictionary = state.deck_cards[_mastery_selected_deck_idx]
		var step2_hdr := _label(
			"Bước 2: Chọn 1 trong 3 hướng Tinh Thông cho %s (Công %d):" % [
				PRDeck.card_full_name(c), PRDeck.card_power(c)],
			22, Color(0.95, 0.94, 0.90))
		step2_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_mastery_box.add_child(step2_hdr)

		var preview_center := CenterContainer.new()
		var card_holder := Control.new()
		card_holder.custom_minimum_size = Vector2(150, 228)
		var preview_mini := _build_mini_card(c)
		preview_mini.scale = Vector2(1.36, 1.36)
		card_holder.add_child(preview_mini)
		preview_center.add_child(card_holder)
		_mastery_box.add_child(preview_center)

		# Trình bày 3 hướng Tinh Thông thành 3 khối block ngang giống chọn Chúc phúc trong Phần thưởng.
		var blocks_row := HBoxContainer.new()
		blocks_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		blocks_row.alignment = BoxContainer.ALIGNMENT_CENTER
		blocks_row.add_theme_constant_override("separation", 18)
		var block_colors := [Color(0.45, 0.88, 0.56), Color(0.38, 0.80, 0.98), Color(0.96, 0.72, 0.36)]
		for ci in range(_mastery_choices.size()):
			var choice: Dictionary = _mastery_choices[ci]
			var accent: Color = block_colors[ci % block_colors.size()]
			blocks_row.add_child(_make_blessing_block(
				"✦ %s" % String(choice["name"]),
				accent,
				String(choice["description"]),
				func() -> void:
					state.apply_mastery_choice(_mastery_selected_deck_idx, choice)
					AudioMan.play_sfx("reward")
					_mastery_selected_deck_idx = -1
					_mastery_choices = []
					_status_label.text = "Đã khắc Tinh Thông: %s!" % String(choice["name"])
					_refresh()
					if state.pending_mastery_points <= 0:
						_close_mastery_panel_and_continue()
					else:
						_rebuild_mastery_panel()))
		_mastery_box.add_child(blocks_row)

	var footer_row := HBoxContainer.new()
	footer_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer_row.alignment = BoxContainer.ALIGNMENT_CENTER
	footer_row.add_theme_constant_override("separation", 16)
	if _mastery_selected_deck_idx >= 0:
		var back_btn := _button("← Chọn lá bài khác\nQuay lại Bước 1", "Quay lại danh sách lá bài.", 18)
		back_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		back_btn.custom_minimum_size = Vector2(0, 64)
		back_btn.pressed.connect(func() -> void:
			_mastery_selected_deck_idx = -1
			_rebuild_mastery_panel())
		footer_row.add_child(back_btn)
	var cancel_text := "Bỏ qua — Để dành (%d điểm)\nMở bản đồ" % state.pending_mastery_points \
		if _mastery_return_to_map else "Để dành lượt sau\nGiữ lại %d điểm" % state.pending_mastery_points
	var cancel_btn := _button(cancel_text, "Bỏ qua lần này, giữ nguyên điểm Thăng tiến để tăng dồn ở lần sau.", 18)
	cancel_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cancel_btn.custom_minimum_size = Vector2(0, 64)
	cancel_btn.pressed.connect(_close_mastery_panel_and_continue)
	footer_row.add_child(cancel_btn)
	_mastery_box.add_child(footer_row)


func _show_blessing_card_popup(info: Dictionary) -> void:
	var card: Dictionary = info.get("card", {})
	if card.is_empty():
		return
	var bname := String(info.get("blessing_name", "Cổ Ngữ"))
	var summary := String(info.get("summary", "Đã nâng cấp lá bài!"))
	_show_acquire_popup("✦ " + bname,
		"%s (Công %d · %d★)" % [PRDeck.card_full_name(card), PRDeck.card_power(card), int(card.get("star_tier", 0))],
		summary, null, card)


## Popup trực quan thống nhất khi nhận BẤT KỲ thứ gì mới: Cổ vật, Đan dược/Item, Lá bài, Điểm Thăng tiến...
func _show_acquire_popup(title_text: String, subtitle_text: String, desc_text: String,
		icon_tex: Texture2D = null, card: Dictionary = {}, on_ok: Callable = Callable(),
		ok_label: String = "Nhận / Đã hiểu") -> void:
	for child in _blessing_card_box.get_children():
		child.queue_free()
	var title := _label(title_text, 26, Color(1.0, 0.90, 0.52))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_blessing_card_box.add_child(title)

	var center := CenterContainer.new()
	if not card.is_empty():
		var holder := Control.new()
		holder.custom_minimum_size = Vector2(150, 228)
		var mini := _build_mini_card(card)
		mini.scale = Vector2(1.36, 1.36)
		holder.add_child(mini)
		center.add_child(holder)
	elif icon_tex != null:
		var ic_frame := PanelContainer.new()
		_apply_unified_popup_style(ic_frame, 18, 18)
		ic_frame.add_child(_icon_rect(icon_tex, Vector2(92, 92)))
		center.add_child(ic_frame)
	_blessing_card_box.add_child(center)

	if subtitle_text != "":
		var sub_lbl := _label(subtitle_text, 21, Color(0.98, 0.96, 0.90))
		sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_blessing_card_box.add_child(sub_lbl)
	if desc_text != "":
		var desc_lbl := _label(desc_text, 18, Color(0.76, 0.95, 0.76))
		desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_blessing_card_box.add_child(desc_lbl)

	var ok_btn := _button(ok_label, "", 21)
	ok_btn.custom_minimum_size = Vector2(220, 48)
	ok_btn.pressed.connect(func() -> void:
		_blessing_card_popup.visible = false
		_hide_combo_tooltip()
		if on_ok.is_valid():
			on_ok.call())
	_blessing_card_box.add_child(ok_btn)

	_blessing_card_popup.visible = true
	_blessing_card_popup.pivot_offset = _blessing_card_popup.size * 0.5
	_blessing_card_popup.scale = Vector2(0.84, 0.84)
	_blessing_card_popup.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_blessing_card_popup, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_blessing_card_popup, "modulate:a", 1.0, 0.18)
	Fx.burst(_blessing_card_popup.position + _blessing_card_popup.size * 0.5, "gold", 22)
	AudioMan.play_sfx("reward")


# ---------------------------------------------------------------- actions

func _on_card_pressed(index: int) -> void:
	if _combat_busy:
		return
	AudioMan.play_sfx("card_select", "UI", -12.0)
	if selected.has(index):
		selected.erase(index)
	elif selected.size() < state.play_limit:
		selected.append(index)
		selected.sort()
	else:
		_status_label.text = "Tối đa đánh %d lá trong lượt này." % state.play_limit
	_apply_selection_animations()


func _on_redraw_pressed() -> void:
	if _combat_busy:
		return
	if not state.redraw(selected):
		_status_label.text = "Không đổi bài được: hết lượt đổi hoặc chưa chọn lá."
		return
	_combat_busy = true
	_hide_card_tooltip()
	_hide_combo_tooltip()
	var changed: Array[int] = state.last_redrawn_indices.duplicate()
	selected.clear()
	_status_label.text = ""
	AudioMan.play_sfx("card_flip")

	# Bước 1: Thu gọn & trượt xuống CHỈ ĐÚNG các lá vừa đổi; các lá giữ nguyên đứng im tuyệt đối 100%.
	var out_tw := create_tween()
	out_tw.set_parallel(true)
	var has_out := false
	for idx in changed:
		if idx >= 0 and idx < _card_roots.size() and is_instance_valid(_card_roots[idx]):
			var cr: Control = _card_roots[idx]
			has_out = true
			out_tw.tween_property(cr, "scale:x", 0.04, 0.14) \
				.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			out_tw.tween_property(cr, "position:y", cr.position.y + 46.0, 0.14) \
				.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			out_tw.tween_property(cr, "modulate:a", 0.18, 0.14)
	if has_out:
		await out_tw.finished

	# Bước 2: Thay thế CHỈ ĐÚNG các slot trong `changed` (không phá hủy hay vẽ lại lá không đổi).
	var hand_count := state.hand.size()
	var center_offset := float(hand_count - 1) * 0.5
	var card_size := _current_hand_card_size(hand_count)
	var in_tw := create_tween()
	in_tw.set_parallel(true)
	var has_in := false
	for idx in changed:
		if idx < 0 or idx >= hand_count:
			continue
		var old_slot := _hand_box.get_child(idx) if idx < _hand_box.get_child_count() else null
		var built := _build_card_slot(idx, state.hand[idx], false, card_size, center_offset)
		var new_slot: Control = built["slot"]
		var new_root: Control = built["card_root"]
		var target_y := new_root.position.y
		new_root.scale.x = 0.04
		new_root.position.y = target_y - 30.0
		new_root.modulate = Color(1.55, 1.48, 1.15, 0.90)
		_hand_box.add_child(new_slot)
		_hand_box.move_child(new_slot, idx)
		if old_slot:
			_hand_box.remove_child(old_slot)
			old_slot.queue_free()
		_card_roots[idx] = new_root
		if idx < _card_frames.size():
			_card_frames[idx] = built["frame_rect"]
		_card_wild_badges[idx] = built["wild_badge"]
		_card_icon_bars[idx] = built["icon_bar"]
		if idx < _last_card_combo_sigs.size():
			_last_card_combo_sigs[idx] = ""

		has_in = true
		in_tw.tween_property(new_root, "scale:x", 1.0, 0.24) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		in_tw.tween_property(new_root, "position:y", target_y, 0.24) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		in_tw.tween_property(new_root, "modulate", Color(1, 1, 1, 1), 0.32) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	_draw_button.text = "▭+%d" % state.draw_pile.size()
	_discard_button.text = "▭✕%d" % state.discard_pile.size()
	_redraw_label.text = "Đổi bài\n%d/%d" % [state.redraws_left, state.redraw_cap]
	_update_preview_and_highlights()
	if has_in:
		await in_tw.finished
	_combat_busy = false


func _sync_combat_bars() -> void:
	_player_hp.max_value = state.max_hp
	_player_hp.value = state.hp
	_player_hp_text.text = "%d / %d" % [state.hp, state.max_hp]
	var p_shield := PRStatusEffects.shield_total(state.shield_layers)
	_player_shield_label.text = "🛡 %d" % p_shield if p_shield > 0 else ""
	_player_shield_label.visible = p_shield > 0
	var e_max := int(state.enemy.get("max_hp", 1))
	var e_name := String(state.enemy.get("name", ""))
	_enemy_hp.max_value = e_max
	_enemy_hp.value = state.enemy_hp
	_enemy_hp_text.text = "%s  ·  %d / %d" % [e_name, state.enemy_hp, e_max]
	var e_shield := PRStatusEffects.shield_total(state.enemy_shield_layers)
	_enemy_shield_label.text = "🛡 %d" % e_shield if e_shield > 0 else ""
	_enemy_shield_label.visible = e_shield > 0


## Chuỗi giao tranh từng chiêu khi TẮT "Tự tính sát thương":
## Mỗi chiêu: đếm số giãn cách ĐỀU 0 -> dmg_chiêu trong đúng 1.0s (10 nấc đều), nháy sáng Cổ Vật ảnh hưởng,
## sau đó Hero lao lên CHÉM QUÁI 1 phát đúng dmg_chiêu đó (tụt máu quái từng nhát), rồi mới sang chiêu tiếp theo!
func _play_per_combo_attack_sequence(result: Dictionary, played_indices: Array[int],
		elements: Array, enemy_hp_start: int, enemy_shield_start: int) -> void:
	_refresh_center_preview_icons(played_indices, result, true, true)
	await get_tree().process_frame
	if _preview_badges_in_order.is_empty():
		return

	var played_cards: Array = result.get("cards", [])
	var cat_base := _cat_label.position
	var enemy_base := _enemy_label.position
	var enemy_hit_pos := Vector2(enemy_base.x + 220.0, enemy_base.y + 45.0)
	var tam_mult := int(result.get("tam_hop_multiplier", 1))
	var pierce := PRStatusEffects.pierces_shield(state.player_stacks)

	var total_target := int(result.get("total_before_shield", 0))
	# Chụp bản sao cục bộ danh sách chuỗi đòn để miễn nhiễm tuyệt đối với mọi thay đổi UI ngoài ý muốn.
	var sequence: Array = _preview_badges_in_order.duplicate()
	var count := sequence.size()
	var dealt_so_far := 0
	var vis_hp := enemy_hp_start
	var vis_shield := enemy_shield_start
	var e_max := int(state.enemy.get("max_hp", 1))
	var hits_executed := 0

	for idx in range(count):
		var entry: Dictionary = sequence[idx]
		var badge: Control = entry["badge"]
		var line: Dictionary = entry["line"]
		hits_executed += 1
		var combo_name := String(line.get("name", ""))
		# Chí mạng & sát thương tính RIÊNG LẺ cho từng đòn đánh!
		var line_crit := bool(line.get("is_crit", false))
		var hit_dmg := 0
		if idx == count - 1:
			hit_dmg = maxi(0, total_target - dealt_so_far)
		else:
			hit_dmg = maxi(0, int(line.get("final_damage", int(round(float(line.get("damage", 0.0)))))))
		dealt_so_far += hit_dmg

		# Bắt đầu chiêu mới: phóng to icon chiêu + nháy sáng Cổ Vật ảnh hưởng + reset ô số về 0.
		if is_instance_valid(badge):
			var pop := create_tween().bind_node(badge)
			pop.set_parallel(true)
			pop.tween_property(badge, "scale", Vector2(1.32, 1.32), 0.16) \
				.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			pop.tween_property(badge, "modulate", Color(1.60, 1.50, 1.05, 1.0), 0.16)
		if is_instance_valid(_preview_dmg_label):
			_preview_dmg_label.text = "⚔ 0"
			_preview_dmg_label.add_theme_color_override("font_color",
				Color(1.0, 0.58, 0.36) if line_crit else Color(1.0, 0.93, 0.62))
		_status_label.text = "%s (%d/%d)..." % [combo_name, idx + 1, count]
		_pulse_matching_relics(line, played_cards)
		if bool(result.get("all_five_used_active", false)) and _relic_slots.has("bac_thay_vo_thuat"):
			_pulse_relic_node(_relic_slots["bac_thay_vo_thuat"], "+50% Sát thương!")
		if tam_mult > 1:
			for rid in _relic_slots.keys():
				if String(rid).begins_with("tam_hop_"):
					_pulse_relic_node(_relic_slots[rid], "×%d Tam Hợp!" % tam_mult)

		# Đếm số GIÃN CÁCH ĐỀU từ 0 -> hit_dmg với tốc độ ×2 mới (0.25s, 8 nấc đều).
		var ticks := 8
		var tick_sec := 0.25 / float(ticks)
		for step in range(1, ticks + 1):
			await get_tree().create_timer(tick_sec).timeout
			var display_val := hit_dmg if step == ticks else int(round(float(hit_dmg) * float(step) / float(ticks)))
			if is_instance_valid(_preview_dmg_label):
				_preview_dmg_label.text = "⚔ %d" % display_val
			if step == 1 or step == ticks:
				AudioMan.play_ui("ui_hover")

		_status_label.text = ("⚡ CHÍ MẠNG! %s: ⚔ %d sát thương!" if line_crit else "%s: ⚔ %d sát thương!") % [combo_name, hit_dmg]
		await get_tree().create_timer(0.10).timeout

		# Chạy trọn vẹn chiêu VFX 1:1 chuẩn HTML — âm thanh & số sát thương đồng bộ đúng khoảnh khắc & vị trí va chạm quái!
		var dom_suit := _dominant_suit_for_line(line, played_cards)
		var hero_origin := _cat_label.position + Vector2(150.0, 120.0)
		var boss_center := _enemy_label.position + Vector2(160.0, 125.0)
		var vis_state := {"hp": vis_hp, "shield": vis_shield}
		var on_hit_sync := func(impact_pos: Vector2) -> void:
			Fx.combat_hit(impact_pos, [line], hit_dmg, 1, line_crit, tam_mult, elements if idx == count - 1 else [])
			Fx.hit_flash(_enemy_label, Color(1.0, 0.55, 0.40) if line_crit else Color.WHITE)
			if idx == count - 1:
				for element in elements:
					AudioMan.play_sfx(String(element))
				if tam_mult > 1:
					AudioMan.play_sfx("tam_hop")
			# Trừ máu/giáp hiển thị của quái đúng khoảnh khắc va chạm!
			var rem_hit := hit_dmg
			var cur_shield := int(vis_state["shield"])
			if not pierce and cur_shield > 0:
				var abs_hit := mini(cur_shield, rem_hit)
				cur_shield -= abs_hit
				rem_hit -= abs_hit
			var cur_hp := maxi(0, int(vis_state["hp"]) - rem_hit)
			vis_state["hp"] = cur_hp
			vis_state["shield"] = cur_shield
			_enemy_hp.max_value = e_max
			_enemy_hp.value = cur_hp
			_enemy_hp_text.text = "%s  ·  %d / %d" % [String(state.enemy.get("name", "")), cur_hp, e_max]
			_enemy_shield_label.text = "🛡 %d" % cur_shield if cur_shield > 0 else ""
			_enemy_shield_label.visible = cur_shield > 0
		await Fx.play_wuxia_skill_and_wait(String(line.get("id", "don_kich")), dom_suit, hero_origin, boss_center, _bamboo_bg, line_crit, on_hit_sync)
		vis_hp = int(vis_state["hp"])
		vis_shield = int(vis_state["shield"])

		var recoil := create_tween()
		recoil.set_parallel(true)
		recoil.tween_property(_enemy_label, "position:x", enemy_base.x + 34.0, 0.09) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		recoil.tween_property(_cat_label, "position:x", cat_base.x, 0.28) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		await recoil.finished
		var enemy_recover := create_tween()
		enemy_recover.tween_property(_enemy_label, "position:x", enemy_base.x, 0.16) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		await enemy_recover.finished

		# Hạ sáng icon chiêu đã đánh xong, nghỉ nhẹ 0.22s rồi mới qua chiêu tiếp theo.
		if is_instance_valid(badge):
			var settle := create_tween().bind_node(badge)
			settle.set_parallel(true)
			settle.tween_property(badge, "scale", Vector2.ONE, 0.14)
			settle.tween_property(badge, "modulate", Color(0.72, 0.72, 0.72, 0.85), 0.14)
		if idx < count - 1:
			await get_tree().create_timer(0.22).timeout
	_append_combat_sequence_log(hits_executed, count, dealt_so_far, total_target)


func _append_combat_sequence_log(executed: int, expected: int, dealt: int, total: int) -> void:
	var f := FileAccess.open(COMBAT_LOG_PATH, FileAccess.READ_WRITE)
	if f:
		f.seek_end()
		f.store_string("    -> seq_hits=%d/%d dealt=%d/%d\n" % [executed, expected, dealt, total])
		f.close()


func _dominant_suit_for_line(line: Dictionary, played_cards: Array) -> int:
	var counts := [0, 0, 0]
	var idxs: Array = line.get("card_indices", [])
	var source_cards: Array = []
	if not idxs.is_empty():
		for ci in idxs:
			var idx_i := int(ci)
			if idx_i >= 0 and idx_i < played_cards.size():
				source_cards.append(played_cards[idx_i])
	if source_cards.is_empty():
		source_cards = played_cards
	for c in source_cards:
		if int(c.get("rank", 0)) == 0:
			continue
		var s := int(c.get("suit", 0))
		if s >= 0 and s < 3:
			counts[s] += 1
	var max_cnt := maxi(counts[0], maxi(counts[1], counts[2]))
	if max_cnt <= 0:
		return randi() % 3
	var tied: Array[int] = []
	for s_i in range(3):
		if counts[s_i] == max_cnt:
			tied.append(s_i)
	return tied[randi() % tied.size()]


func _pulse_matching_relics(line: Dictionary, played_cards: Array) -> void:
	var cid := String(line.get("id", ""))
	var grp := String(line.get("group", ""))
	var idxs: Array = line.get("card_indices", [])
	for rid in _relic_slots.keys():
		var relic := PRRelics.get_relic(String(rid))
		if relic.is_empty():
			continue
		var kind := String(relic.get("kind", ""))
		var tag := ""
		match kind:
			"combo_mult":
				if String(relic.get("combo_id", "")) == cid:
					tag = "+%.1f×" % float(relic.get("amount", 0.0))
			"group_mult":
				if String(relic.get("group", "")) == grp:
					tag = "+%.1f×" % float(relic.get("amount", 0.0))
			"combo_points_all":
				tag = "+%d Điểm" % int(relic.get("amount", 0))
			"card_category_points":
				var cat := String(relic.get("category", ""))
				var hits := 0
				for ci in idxs:
					var ii := int(ci)
					if ii >= 0 and ii < played_cards.size() and PRDeck.card_categories(played_cards[ii]).has(cat):
						hits += 1
				if hits > 0:
					tag = "+%d Công" % (hits * int(relic.get("amount", 0)))
		if tag != "":
			_pulse_relic_node(_relic_slots[rid], tag)


## Hiệu ứng Cổ Vật bồi kèm combo: phóng to + chớp sáng vàng rực + nổ hạt vàng + chữ nổi bay lên!
func _pulse_relic_node(node: Control, tag_text: String = "") -> void:
	if not is_instance_valid(node):
		return
	var tw := create_tween().bind_node(node)
	tw.set_parallel(true)
	tw.tween_property(node, "scale", Vector2(1.28, 1.28), 0.14) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(node, "modulate", Color(2.1, 1.85, 0.80, 1.0), 0.14)
	tw.chain().set_parallel(true)
	tw.tween_property(node, "scale", Vector2.ONE, 0.30).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(node, "modulate", Color.WHITE, 0.30).set_trans(Tween.TRANS_QUAD)

	var center := node.get_global_rect().get_center()
	Fx.burst(center, "gold", 16)
	AudioMan.play_sfx("reward", "UI", -14.0)
	if tag_text != "":
		var pop_lbl := _label(tag_text, 20, Color(1.0, 0.94, 0.42))
		pop_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
		pop_lbl.add_theme_constant_override("outline_size", 4)
		pop_lbl.add_theme_color_override("font_outline_color", Color(0.12, 0.08, 0.04, 0.95))
		pop_lbl.position = Vector2(center.x + 56.0, center.y - 16.0)
		pop_lbl.z_index = 85
		pop_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(pop_lbl)
		var ltw := create_tween().bind_node(pop_lbl)
		ltw.set_parallel(true)
		ltw.tween_property(pop_lbl, "position:y", center.y - 62.0, 0.72) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		ltw.tween_property(pop_lbl, "modulate:a", 0.0, 0.72) \
			.set_delay(0.28)
		ltw.chain().tween_callback(pop_lbl.queue_free)


func _on_play_pressed() -> void:
	if _combat_busy or state.hp <= 0 or state.enemy_hp <= 0:
		return
	_combat_busy = true
	_hide_card_tooltip()
	_hide_combo_tooltip()
	var is_defend := selected.is_empty()
	var elements: Array = []  # Tạm loại hiệu ứng nguyên tố Băng/Hỏa/Lôi (giữ ý tưởng trong docs/ideas.md).

	# --- PHA 1: NGƯỜI CHƠI RA CHIÊU HOẶC THỦ ---
	var played_indices: Array[int] = selected.duplicate()
	var enemy_hp_before := state.enemy_hp
	var enemy_shield_before := PRStatusEffects.shield_total(state.enemy_shield_layers)
	var result := state.resolve_player_action(selected)
	_append_combat_debug_log(result, played_indices)
	selected.clear()
	var cat_base := _cat_label.position
	var enemy_base := _enemy_label.position
	var player_hit_pos := Vector2(cat_base.x + 120.0, cat_base.y + 45.0)
	var enemy_hit_pos := Vector2(enemy_base.x + 220.0, enemy_base.y + 45.0)

	if not is_defend:
		# Dù bật hay tắt "Tự tính sát thương" (preview trước khi đánh), khi đã bấm Ra Chiêu
		# luôn chạy chuỗi đếm đều 1.0s + chém từng phát theo từng Hợp Chiêu!
		await _play_per_combo_attack_sequence(result, played_indices, elements, enemy_hp_before, enemy_shield_before)
		_refresh_center_preview_icons([], {})
		_status_label.text = ("⚡ Chí mạng! Tổng -%d sát thương" % int(result["total_before_shield"])) \
			if bool(result.get("is_crit", false)) \
			else ("⚔ Hoàn tất ra chiêu! Tổng -%d sát thương" % int(result["total_before_shield"]))
	else:
		var guard_tw := create_tween()
		guard_tw.tween_property(_cat_label, "position:x", cat_base.x - 18.0, 0.12) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		guard_tw.tween_property(_cat_label, "position:x", cat_base.x, 0.18) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		AudioMan.play_sfx("shield")
		Fx.play_wuxia_skill_by_id("defend_shield_cast", player_hit_pos, enemy_hit_pos)
		_status_label.text = "🛡 Thủ! Nhận +%d Giáp (1 lượt)." % int(result.get("shield_gain", 0))
		await guard_tw.finished

	if int(result.get("shield_gain", 0)) > 0:
		Fx.burst(player_hit_pos, "shield", 26 if is_defend else 20)
	if int(result.get("heal_from_cards", 0)) > 0:
		Fx.burst(player_hit_pos, "heal", 20)
		Fx.play_wuxia_skill_by_id("heal_lotus_bloom", player_hit_pos, enemy_hit_pos)
	_sync_combat_bars()

	# Nếu quái đã gục -> chờ ngắn cho thấy rõ chiến thắng rồi mở thưởng.
	if bool(result["enemy_defeated"]):
		await get_tree().create_timer(0.55).timeout
		var exp_msg := " (+%d EXP Tinh Thông)" % int(result.get("exp_gained", 0))
		var lv_gained := int(result.get("mastery_levels_gained", 0))
		if lv_gained > 0:
			exp_msg += " · ✦ LÊN CẤP THĂNG TIẾN (+%d điểm — dùng sau khi nhận thưởng hoặc để dành)!" % lv_gained
		_status_label.text = "Thắng trận!" + exp_msg
		Fx.reward_burst(Vector2(960, 420))
		AudioMan.play_sfx("reward")
		AudioMan.set_music_intensity(0.15)
		_combat_busy = false
		_refresh()
		_show_reward()
		Fx.register_shake_targets([_cat_label, _enemy_label])
		Fx.register_wuxia_actors(_hero_view, _boss_view, _bamboo_bg)
		return

	# --- KHOẢNG NGHỈ CHỜ QUÁI PHẢN CÔNG (THỂ HIỆN RÕ NHỊP GIAO TRANH QUA LẠI) ---
	_status_label.text = "👾 %s chuẩn bị phản công..." % String(state.enemy.get("name", "Quái"))
	await get_tree().create_timer(0.45).timeout

	# Quái lùi nhẹ lấy đà (wind-up) trước khi lao đánh.
	var windup := create_tween()
	windup.tween_property(_enemy_label, "position:x", enemy_base.x + 30.0, 0.22) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await windup.finished

	# --- PHA 2: QUÁI PHẢN CÔNG & SANG LƯỢT MỚI ---
	var enemy_action := state.resolve_enemy_turn()
	var step: Dictionary = enemy_action.get("step", {})
	var kind := String(step.get("kind", "attack"))
	if kind == "attack":
		var enemy_lunge := create_tween()
		enemy_lunge.tween_property(_enemy_label, "position:x", enemy_base.x - 280.0, 0.14) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		await enemy_lunge.finished

		var absorbed := int(enemy_action.get("shield_absorbed", 0))
		var dmg_taken := int(enemy_action.get("damage_to_player", 0))
		var is_boss_enemy := String(state.enemy.get("tier", "monster")) == "boss"
		Fx.play_wuxia_skill_by_id("boss_heavy_slam" if is_boss_enemy else "enemy_claw_strike", enemy_hit_pos, player_hit_pos)
		if absorbed > 0:
			Fx.shield_block(player_hit_pos, absorbed)
			AudioMan.play_sfx("shield")
		if dmg_taken > 0:
			Fx.hit_flash(_cat_label, Color(1.0, 0.42, 0.38))
			Fx.damage_number(Vector2(cat_base.x + 120.0, cat_base.y - 20.0), dmg_taken,
				Color(1.0, 0.45, 0.40), 48)
			AudioMan.play_sfx("crit" if bool(enemy_action.get("is_crit", false)) else "hit")
		_sync_combat_bars()

		var cat_recoil := create_tween()
		cat_recoil.set_parallel(true)
		cat_recoil.tween_property(_cat_label, "position:x", cat_base.x - 32.0, 0.08) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		cat_recoil.tween_property(_enemy_label, "position:x", enemy_base.x, 0.28) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		await cat_recoil.finished
		var cat_recover := create_tween()
		cat_recover.tween_property(_cat_label, "position:x", cat_base.x, 0.16) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		await cat_recover.finished

		if bool(enemy_action.get("revived_van_kiep", false)):
			var rev_hp := int(enemy_action.get("revived_hp", state.hp))
			Fx.reward_burst(player_hit_pos)
			Fx.burst(player_hit_pos, "heal", 36)
			AudioMan.play_sfx("reward")
			_sync_combat_bars()
			_status_label.text = "✦ VẠN KIẾP BẤT PHỤC! Hồi sinh ngay với +%d HP (1/4 máu tối đa — đã dùng 1/1)!" % rev_hp
		elif dmg_taken > 0 and absorbed > 0:
			_status_label.text = "👾 %s tấn công! Giáp chặn %d, nhận -%d máu." % [String(state.enemy.get("name", "Quái")), absorbed, dmg_taken]
		elif absorbed > 0:
			_status_label.text = "🛡 Chặn trọn đòn của %s (%d Giáp)!" % [String(state.enemy.get("name", "Quái")), absorbed]
		else:
			_status_label.text = "👾 %s đánh trúng -%d máu!" % [String(state.enemy.get("name", "Quái")), dmg_taken]
	else:
		var back_tw := create_tween()
		back_tw.tween_property(_enemy_label, "position:x", enemy_base.x, 0.18) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		await back_tw.finished
		if kind == "shield":
			Fx.burst(enemy_hit_pos, "shield", 22)
			AudioMan.play_sfx("shield")
			_status_label.text = "👾 %s dựng +%d Giáp." % [String(state.enemy.get("name", "Quái")), int(step.get("amount", 0))]
		elif kind == "heal":
			Fx.burst(enemy_hit_pos, "heal", 22)
			AudioMan.play_sfx("heal")
			_status_label.text = "👾 %s hồi +%d máu." % [String(state.enemy.get("name", "Quái")), int(step.get("amount", 0))]
		elif kind == "element":
			Fx.burst(player_hit_pos, String(step.get("element", "fire")), 20)
			AudioMan.play_sfx(String(step.get("element", "hit")))
			_status_label.text = "👾 %s gây hiệu ứng %s!" % [String(state.enemy.get("name", "Quái")), String(step.get("element", ""))]
		_sync_combat_bars()

	await get_tree().create_timer(0.32).timeout
	# Phòng vệ tuyệt đối: nếu quái đã về 0 HP sau pha phản công / đầu lượt -> kết thúc trận thắng ngay, không bao giờ kẹt 0 HP.
	if state.enemy_hp <= 0 or bool(enemy_action.get("enemy_defeated", false)):
		var exp_msg2 := " (+%d EXP Tinh Thông)" % int(enemy_action.get("exp_gained", 0))
		var lv_gained2 := int(enemy_action.get("mastery_levels_gained", 0))
		if lv_gained2 > 0:
			exp_msg2 += " · ✦ LÊN CẤP THĂNG TIẾN (+%d điểm)!" % lv_gained2
		_status_label.text = "Thắng trận!" + exp_msg2
		Fx.reward_burst(Vector2(960, 420))
		AudioMan.play_sfx("reward")
		AudioMan.set_music_intensity(0.15)
		_combat_busy = false
		_refresh()
		_show_reward()
		Fx.register_shake_targets([_cat_label, _enemy_label])
		Fx.register_wuxia_actors(_hero_view, _boss_view, _bamboo_bg)
		return
	if state.hp <= 0:
		_status_label.text = "Mèo gục rồi! Kỷ lục trận: ⚔ %d / lượt · Kỷ lục cả run: ⚔ %d / lượt. Bấm ⚙ để chơi lại." % [
			state.battle_max_turn_damage, state.run_max_turn_damage]
	_combat_busy = false
	_refresh()
	Fx.register_shake_targets([_cat_label, _enemy_label])
	Fx.register_wuxia_actors(_hero_view, _boss_view, _bamboo_bg)


func _on_gear_pressed() -> void:
	_settings_panel.visible = not _settings_panel.visible
	if _settings_panel.visible:
		PRCardJuice.pop(_settings_panel, 1.03, 0.18)


func _toggle_pile_panel(kind: String) -> void:
	if _pile_panel.visible and _pile_panel_kind == kind:
		_pile_panel.visible = false
		_pile_panel_kind = ""
		return
	_pile_panel_kind = kind
	_refresh_pile_panel(kind)
	_pile_panel.visible = true
	PRCardJuice.pop(_pile_panel, 1.02, 0.15)


func _refresh_pile_panel(kind: String) -> void:
	for child in _pile_box.get_children():
		child.queue_free()
	var is_draw := kind == "draw"
	var is_deck := kind == "deck"
	var pile: Array = state.deck_cards if is_deck else (state.draw_pile if is_draw else state.discard_pile)
	var title_text := ("▭ Bộ bài hiện tại — %d/%d lá" % [pile.size(), PRDeck.MAX_DECK_SIZE]) if is_deck \
		else (("▭ Chồng rút — %d lá còn lại" % pile.size()) if is_draw \
		else ("▭ Chồng bỏ — %d lá đã bỏ" % pile.size()))
	_pile_box.add_child(_label(title_text, 26, Color(1.0, 0.91, 0.56)))

	if is_draw and not state.allow_view_draw_pile:
		_pile_box.add_child(_label(
			"Tính năng xem bài còn lại trong Chồng rút đang TẮT.\nMở Cài đặt (⚙) và bật \"Cho phép xem bài còn lại trong Chồng rút\" nếu muốn xem danh sách bài.",
			20, Color(0.92, 0.88, 0.78)))
		_pile_box.add_child(_label("Bấm ra ngoài khung để đóng.", 15, Color(0.70, 0.70, 0.66)))
		return

	var sub_text := "Toàn bộ các lá đang nằm trong bộ bài của bạn (phân nhóm theo hệ vũ khí & Thức)." if is_deck \
		else ("Sắp xếp theo hệ vũ khí & Thức (không tiết lộ thứ tự rút kế tiếp)." if is_draw \
		else "Các lá đã đánh hoặc đã đổi. Khi Chồng rút hết sẽ tự xào lại thành Chồng rút mới.")
	_pile_box.add_child(_label(sub_text, 16, Color(0.78, 0.82, 0.76)))

	if pile.is_empty():
		_pile_box.add_child(_label(
			"Bộ bài hiện đang trống." if is_deck else ("Chồng rút hiện đang trống." if is_draw else "Chưa có lá bài nào trong Chồng bỏ."),
			20, Color(0.86, 0.86, 0.82)))
		_pile_box.add_child(_label("Bấm ra ngoài khung để đóng.", 15, Color(0.70, 0.70, 0.66)))
		return

	# Nhóm bài theo 3 hệ vũ khí + Thần Thông, bên trong xếp theo Thức tăng dần (1..5).
	var groups := [
		{"key": PRDeck.SUIT_KIEM, "label": "⚔ Kiếm", "color": PRDeck.SUIT_COLORS[PRDeck.SUIT_KIEM]},
		{"key": PRDeck.SUIT_QUYEN, "label": "✊ Quyền", "color": PRDeck.SUIT_COLORS[PRDeck.SUIT_QUYEN]},
		{"key": PRDeck.SUIT_AM_KHI, "label": "✦ Ám Khí", "color": PRDeck.SUIT_COLORS[PRDeck.SUIT_AM_KHI]},
		{"key": PRDeck.SUIT_NONE, "label": "❖ Thần Thông", "color": PRDeck.WILD_COLOR},
	]
	for g in groups:
		var suit_key := int(g["key"])
		var items: Array = []
		for card in pile:
			var s := PRDeck.SUIT_NONE if int(card.get("rank", 0)) == 0 else int(card.get("suit", 0))
			if s == suit_key:
				items.append(card)
		if items.is_empty():
			continue
		items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			var ra := int(a.get("rank", 0))
			var rb := int(b.get("rank", 0))
			if ra != rb:
				return ra < rb
			return PRDeck.card_power(a) < PRDeck.card_power(b))

		var hdr := _label("%s (%d lá)" % [String(g["label"]), items.size()], 19, Color(0.95, 0.92, 0.80))
		_pile_box.add_child(hdr)
		var grid := HFlowContainer.new()
		grid.add_theme_constant_override("h_separation", 12)
		grid.add_theme_constant_override("v_separation", 12)
		for card in items:
			var mini_card := _build_mini_card(card)
			grid.add_child(mini_card)
		_pile_box.add_child(grid)

	_pile_box.add_child(_label("Bấm ra ngoài khung để đóng.", 15, Color(0.70, 0.70, 0.66)))


## Dựng lá bài thu nhỏ (110x168) dùng cho popup Chồng rút / Chồng bỏ: giữ nguyên nền, khung sao, góc số & pip bài tây.
func _build_mini_card(card: Dictionary) -> Control:
	var msize := Vector2(110, 168)
	var root := Control.new()
	root.custom_minimum_size = msize
	root.size = msize
	root.mouse_filter = Control.MOUSE_FILTER_STOP

	var suit_ink := PRDeck.card_color(card)
	var rank_val := int(card.get("rank", 0))
	var suit_val := int(card.get("suit", 0))

	var mini_wild_bg: Texture2D = _wild_bg_texture_for_card(card) if rank_val == 0 else null
	if rank_val == 0 and mini_wild_bg != null:
		var bgw := TextureRect.new()
		bgw.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bgw.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		bgw.texture = mini_wild_bg
		bgw.set_anchors_preset(Control.PRESET_FULL_RECT)
		bgw.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(bgw)
	elif _card_textures.has("bg"):
		var bg := TextureRect.new()
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		bg.texture = _card_textures["bg"]
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		bg.modulate = PRDeck.card_bg_tint(card)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(bg)
	else:
		var fb := ColorRect.new()
		fb.color = PRDeck.card_bg_tint(card)
		fb.set_anchors_preset(Control.PRESET_FULL_RECT)
		fb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(fb)

	var frame_tex := _frame_texture_for_card(card, 0)
	if frame_tex:
		var fr := TextureRect.new()
		fr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		fr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		fr.texture = frame_tex
		fr.set_anchors_preset(Control.PRESET_FULL_RECT)
		fr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(fr)

	var suit_key := "suit_%d" % suit_val
	if rank_val != 0:
		var num_lbl := _label(str(rank_val), 22, suit_ink)
		num_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
		num_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		num_lbl.position = Vector2(5, 11)
		num_lbl.size = Vector2(30, 26)
		num_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(num_lbl)
		if _ui_textures.has(suit_key):
			var sr := _icon_rect(_ui_textures[suit_key], Vector2(18, 18))
			sr.position = Vector2(11, 35)
			root.add_child(sr)
		else:
			var sym := String(PRDeck.SUIT_SYMBOLS[clampi(suit_val, 0, PRDeck.WEAPON_COUNT - 1)])
			var il := _label(sym, 18, suit_ink)
			il.autowrap_mode = TextServer.AUTOWRAP_OFF
			il.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			il.position = Vector2(5, 35)
			il.size = Vector2(30, 22)
			il.mouse_filter = Control.MOUSE_FILTER_IGNORE
			root.add_child(il)

	var sbonus := PRDeck.card_extra_power(card)
	if rank_val != 0 and sbonus > 0:
		var sbl := _label("+%d" % sbonus, 14, Color(0.16, 0.54, 0.22))
		sbl.autowrap_mode = TextServer.AUTOWRAP_OFF
		sbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		sbl.add_theme_constant_override("outline_size", 3)
		sbl.add_theme_color_override("font_outline_color", Color(1.0, 0.98, 0.90, 0.92))
		sbl.position = Vector2(msize.x - 55.0, 20)
		sbl.size = Vector2(36, 20)
		sbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(sbl)

	# Pip bài tây thu nhỏ ở lòng giữa lá bài (riêng Thần Thông hiện thẳng tổng Công ở chính tâm Bát Quái).
	var area_x := msize.x * 0.19
	var area_y := msize.y * 0.34
	var area_w := msize.x * 0.62
	var area_h := msize.y * 0.48
	if rank_val == 0:
		var wild_num := _label(str(PRDeck.card_power(card)), 40, Color(1.0, 0.90, 0.48))
		wild_num.autowrap_mode = TextServer.AUTOWRAP_OFF
		wild_num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		wild_num.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		wild_num.add_theme_constant_override("outline_size", 5)
		wild_num.add_theme_color_override("font_outline_color", Color(0.06, 0.12, 0.10, 0.96))
		wild_num.position = Vector2(0, msize.y * 0.50 - 26.0)
		wild_num.size = Vector2(msize.x, 52.0)
		wild_num.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(wild_num)
	else:
		var layouts := {
			1: [Vector2(0.50, 0.50)],
			2: [Vector2(0.50, 0.22), Vector2(0.50, 0.78)],
			3: [Vector2(0.50, 0.14), Vector2(0.50, 0.50), Vector2(0.50, 0.86)],
			4: [Vector2(0.24, 0.22), Vector2(0.76, 0.22), Vector2(0.24, 0.78), Vector2(0.76, 0.78)],
			5: [Vector2(0.22, 0.16), Vector2(0.78, 0.16), Vector2(0.50, 0.50), Vector2(0.22, 0.84), Vector2(0.78, 0.84)],
		}
		var pts: Array = layouts.get(clampi(rank_val, 1, 5), [Vector2(0.50, 0.50)])
		var psz := 38.0 if rank_val == 1 else (26.0 if rank_val == 2 else (23.0 if rank_val <= 4 else 21.0))
		for p_raw in pts:
			var p: Vector2 = p_raw
			var px: float = area_x + area_w * p.x - psz * 0.5
			var py: float = area_y + area_h * p.y - psz * 0.5
			if _ui_textures.has(suit_key):
				var pip := _icon_rect(_ui_textures[suit_key], Vector2(psz, psz))
				pip.position = Vector2(px, py)
				root.add_child(pip)

	var buffs := _card_buff_lines(card)
	var chip_desc := "\n".join(buffs) if not buffs.is_empty() else "Chưa khắc cổ ngữ / Tinh Thông."
	_attach_hover_tooltip(root, "◈ " + PRDeck.card_full_name(card), chip_desc,
		"◇ " + ("Vạn năng" if rank_val == 0 else String(PRDeck.SUIT_NAMES[clampi(suit_val, 0, PRDeck.WEAPON_COUNT - 1)])),
		"⚔ %d  ·  %d★" % [PRDeck.card_power(card), int(card.get("star_tier", 0))], "top")
	return root


func _on_consumable_pressed(item_id: String, slot_index: int = -1) -> void:
	if _combat_busy:
		return
	if not state.use_consumable(item_id, slot_index):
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
	if not _can_travel_on_map():
		_status_label.text = "⚔ Phải hạ gục quái / hoàn tất nút hiện tại mới có thể đi tiếp trên bản đồ!"
		return
	_map_panel.visible = false
	_node_panel.visible = false
	_can_use_mastery_now = false
	_last_battle_was_boss = false
	var max_col := int(state.map_data.get("column_count", 9)) - 1
	state.map_column = mini(state.map_column + 1, max_col)
	selected.clear()
	match String(node["type"]):
		"monster":
			var pool := PREnemies.MONSTER_POOL
			state.start_battle(pool[state.rng.randi_range(0, pool.size() - 1)])
			_refresh()
		"elite":
			state.start_battle(PREnemies.ELITE_POOL[0])
			_refresh()
		"boss":
			state.start_battle(PREnemies.BOSS_ID)
			_refresh()
		"chest":
			_can_use_mastery_now = true
			_open_chest_node()
		"statue":
			_can_use_mastery_now = true
			_open_statue_node()
		"black_market":
			_can_use_mastery_now = true
			_open_black_market_panel()
		"shop":
			_can_use_mastery_now = true
			_open_shop_node_panel()
		"camp":
			_can_use_mastery_now = true
			_open_camp_node_panel()
		"event":
			_can_use_mastery_now = true
			_open_event_node_panel()
		_:
			state.start_battle(PREnemies.MONSTER_POOL[0])
			_refresh()


func _close_node_and_open_map() -> void:
	_node_panel.visible = false
	_hide_combo_tooltip()
	_refresh_map()
	_map_panel.visible = true
	_refresh()


func _add_node_footer_buttons(allow_mastery_shortcut: bool = true) -> void:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	if allow_mastery_shortcut and state.pending_mastery_points > 0:
		var m_btn := _button("✦ Thăng tiến Võ học\nCòn %d điểm" % state.pending_mastery_points,
			"Đang ngoài giao tranh — bấm để nâng cấp lá bài ngay lập tức!", 18)
		m_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		m_btn.custom_minimum_size = Vector2(0, 64)
		m_btn.pressed.connect(func() -> void:
			_node_panel.visible = false
			_open_mastery_panel(true))
		row.add_child(m_btn)
	var cont := _button("Đi tiếp\nMở bản đồ", "Chọn nút tiếp theo trên bản đồ Màn %d." % state.act, 18)
	cont.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cont.custom_minimum_size = Vector2(0, 64)
	cont.pressed.connect(_close_node_and_open_map)
	row.add_child(cont)
	_node_box.add_child(row)


func _open_chest_node() -> void:
	var pool := PRRelics.available_pool(
		PRRelics.has_tam_hop_song_boi(state.relic_ids), "normal", state.relic_ids, state.relic_levels)
	if pool.is_empty():
		_close_node_and_open_map()
		return
	var relic: Dictionary = pool[state.rng.randi_range(0, pool.size() - 1)]
	var rid := String(relic["id"])
	var res := state.add_or_upgrade_relic(rid)
	var lv := int(res.get("level", 1))
	var heading := "⬆ Rương Kho Báu — Nâng Cấp Cổ Vật!" if bool(res.get("upgraded", false)) else "✦ Rương Kho Báu — Nhận Cổ Vật Mới!"
	_refresh()
	_show_acquire_popup(heading,
		PRRelics.relic_display_name(rid, lv),
		PRRelics.relic_description(rid, lv),
		_ui_textures.get("btn_chest", null), {}, _close_node_and_open_map, "Nhận → Mở bản đồ")


func _open_statue_node() -> void:
	state.pending_mastery_points += 1
	_refresh()
	for child in _node_box.get_children():
		child.queue_free()
	var hdr := _label("✦ Tượng Võ Học Cổ Đại", 30, Color(1.0, 0.92, 0.62))
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_node_box.add_child(hdr)
	var ic_c := CenterContainer.new()
	if _ui_textures.has("btn_thang_tien_green"):
		ic_c.add_child(_icon_rect(_ui_textures["btn_thang_tien_green"], Vector2(84, 84)))
	_node_box.add_child(ic_c)
	var desc := _label("Bạn vừa lĩnh ngộ +1 điểm Thăng Tiến Võ Học (hiện có %d điểm).\nCó thể thăng tiến ngay lập tức hoặc để dành cho lượt sau." % state.pending_mastery_points,
		20, Color(0.92, 0.95, 0.88))
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_node_box.add_child(desc)
	_add_node_footer_buttons(true)
	_node_panel.visible = true
	AudioMan.play_sfx("reward")


func _open_camp_node_panel() -> void:
	for child in _node_box.get_children():
		child.queue_free()
	var hdr := _label("🔥 Trại Nghỉ Rừng Nấm", 30, Color(1.0, 0.92, 0.62))
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_node_box.add_child(hdr)
	var sub := _label("Chọn 1 hoạt động nghỉ dưỡng trước chặng tiếp theo:", 19, Color(0.88, 0.90, 0.84))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_node_box.add_child(sub)
	var heal := int(round(float(state.max_hp) * 0.30))
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 24)
	var rest_blk := _make_blessing_block("✚ Nghỉ Ngơi\n+%d HP" % heal, Color(0.36, 0.88, 0.52),
		"Hồi ngay 30%% máu tối đa (%d HP)." % heal, func() -> void:
			state.hp = mini(state.max_hp, state.hp + heal)
			AudioMan.play_sfx("heal")
			_refresh()
			_show_acquire_popup("✚ Nghỉ Ngơi Hoàn Tất", "+%d HP" % heal,
				"HP hiện tại: %d / %d" % [state.hp, state.max_hp],
				_ui_textures.get("item_dan_hoi_mau", null), {}, _close_node_and_open_map, "Đi tiếp → Mở bản đồ"))
	_attach_hover_tooltip(rest_blk, "Nghỉ Ngơi", "Hồi ngay 30% HP tối đa mà không tốn tài nguyên.", "Trại nghỉ", "+%d HP" % heal, "top")
	row.add_child(rest_blk)
	var train_blk := _make_blessing_block("✦ Tĩnh Tâm Luyện Khí\n+45 EXP Võ Học", Color(0.38, 0.80, 0.98),
		"Nhận 45 EXP Tinh Thông Võ Học. Nếu lên cấp có thể Thăng tiến ngay!", func() -> void:
			var lv := state.gain_mastery_exp(45)
			AudioMan.play_sfx("reward")
			_refresh()
			if lv > 0:
				_open_statue_after_levelup("✦ Tĩnh Tâm Đột Phá!", "Lên +%d cấp Tinh Thông Võ Học! Có thể Thăng tiến ngay." % lv)
			else:
				_show_acquire_popup("✦ Tĩnh Tâm Hoàn Tất", "+45 EXP Tinh Thông Võ Học",
					"Tiến độ hiện tại: Cấp %d (%d/%d EXP)" % [state.mastery_level, state.mastery_exp, state.current_exp_requirement()],
					_ui_textures.get("btn_thang_tien_green", null), {}, _close_node_and_open_map, "Đi tiếp → Mở bản đồ"))
	_attach_hover_tooltip(train_blk, "Tĩnh Tâm Luyện Khí", "Tích lũy 45 EXP Tinh Thông Võ Học; lên cấp sẽ dùng được ngay ngoài giao tranh.", "Trại nghỉ", "+45 EXP", "top")
	row.add_child(train_blk)
	_node_box.add_child(row)
	_node_panel.visible = true


func _open_statue_after_levelup(title_txt: String, desc_txt: String) -> void:
	for child in _node_box.get_children():
		child.queue_free()
	var hdr := _label(title_txt, 30, Color(1.0, 0.92, 0.62))
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_node_box.add_child(hdr)
	var ic_c := CenterContainer.new()
	if _ui_textures.has("btn_thang_tien_green"):
		ic_c.add_child(_icon_rect(_ui_textures["btn_thang_tien_green"], Vector2(84, 84)))
	_node_box.add_child(ic_c)
	var desc := _label(desc_txt, 20, Color(0.74, 0.96, 0.78))
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_node_box.add_child(desc)
	_add_node_footer_buttons(true)
	_node_panel.visible = true


func _open_event_node_panel() -> void:
	for child in _node_box.get_children():
		child.queue_free()
	var events := [
		{
			"title": "📜 Bia Đá Võ Lâm Cổ",
			"desc": "Giữa rừng nấm phủ sương, một tấm bia đá cổ phát sáng yếu ớt với ba ấn ký bí ẩn...",
			"choices": [
				{"name": "Lĩnh Ngộ Kiếm Ý", "color": Color(0.45, 0.88, 0.56),
					"desc": "Nhận +40 EXP Tinh Thông Võ Học.", "tip": "An toàn, tích lũy EXP lên cấp Võ học (lên cấp tăng điểm được ngay).",
					"act": func() -> void:
						var lv := state.gain_mastery_exp(40)
						_refresh()
						if lv > 0:
							_open_statue_after_levelup("✦ Lĩnh Ngộ Đột Phá!", "Nhận +40 EXP & lên +%d cấp Thăng Tiến Võ Học!" % lv)
						else:
							_show_acquire_popup("📜 Lĩnh Ngộ Thành Công", "+40 EXP Tinh Thông Võ Học",
								"Cấp %d (%d/%d EXP)" % [state.mastery_level, state.mastery_exp, state.current_exp_requirement()],
								_ui_textures.get("btn_thang_tien_green", null), {}, _close_node_and_open_map, "Đi tiếp → Mở bản đồ")},
				{"name": "Hiến Huyết Khai Ấn", "color": Color(0.96, 0.52, 0.42),
					"desc": "Mất 180 HP, nhận ngay +90 EXP Tinh Thông Võ Học!", "tip": "Đổi máu lấy lượng lớn EXP — dễ bứt cấp Thăng tiến ngay.",
					"act": func() -> void:
						state.hp = maxi(1, state.hp - 180)
						var lv := state.gain_mastery_exp(90)
						_refresh()
						if lv > 0:
							_open_statue_after_levelup("✦ Khai Ấn Đột Phá!", "Mất 180 HP, nhận +90 EXP & lên +%d cấp Thăng Tiến!" % lv)
						else:
							_show_acquire_popup("📜 Khai Ấn Thành Công", "-180 HP · +90 EXP Võ Học",
								"Cấp %d (%d/%d EXP)" % [state.mastery_level, state.mastery_exp, state.current_exp_requirement()],
								_ui_textures.get("btn_thang_tien_green", null), {}, _close_node_and_open_map, "Đi tiếp → Mở bản đồ")},
				{"name": "Thu Thập Linh Thạch", "color": Color(1.0, 0.84, 0.36),
					"desc": "Nhặt lấy +75 🪙 dưới chân bia đá rồi rời đi.", "tip": "Nhận ngay 75 đồng xu vàng để mua sắm ở Cửa hàng / Chợ đen.",
					"act": func() -> void:
						state.gold += 75
						_refresh()
						_show_acquire_popup("🪙 Thu Thập Thành Công", "+75",
							"Số dư hiện tại: %d" % state.gold,
							_ui_textures.get("res_gold", null), {}, _close_node_and_open_map, "Đi tiếp → Mở bản đồ")},
			],
		},
		{
			"title": "🌿 Suối Linh Khí Rừng Sâu",
			"desc": "Dòng suối trong vắt tỏa hương đan dược — bạn định làm gì tại đây?",
			"choices": [
				{"name": "Uống Nước Suối", "color": Color(0.36, 0.88, 0.52),
					"desc": "Hồi ngay +280 HP.", "tip": "Phục hồi sinh lực an toàn.",
					"act": func() -> void:
						state.hp = mini(state.max_hp, state.hp + 280)
						_refresh()
						_show_acquire_popup("🌿 Suối Linh Khí", "+280 HP",
							"HP hiện tại: %d / %d" % [state.hp, state.max_hp],
							_ui_textures.get("item_dan_hoi_mau", null), {}, _close_node_and_open_map, "Đi tiếp → Mở bản đồ")},
				{"name": "Chiết Lấy Đan Dược", "color": Color(0.38, 0.80, 0.98),
					"desc": "Nhận 1 Đan Hồi Máu (hoặc +50 🪙 nếu túi đầy).", "tip": "Bổ sung vật phẩm tiêu hao dùng trong trận.",
					"act": func() -> void:
						var item := {"id": "dan_hoi_mau", "name": "Đan Hồi Máu", "icon": "💊", "description": "Dùng không tốn lượt: hồi ngay 300 HP."}
						var added := state.add_consumable(item)
						if not added:
							state.gold += 50
						_refresh()
						_show_acquire_popup("💊 Nhận Vật Phẩm" if added else "🪙 Túi Đầy — Quy Đổi",
							"Đan Hồi Máu" if added else "+50",
							String(item["description"]) if added else "Túi đã đầy, nhận +50 đồng xu thay thế.",
							_ui_textures.get("item_dan_hoi_mau" if added else "res_gold", null), {}, _close_node_and_open_map, "Đi tiếp → Mở bản đồ")},
				{"name": "Ngồi Thiền Bên Suối", "color": Color(0.86, 0.58, 0.96),
					"desc": "Nhận +35 EXP Võ Học & +100 Max HP.", "tip": "Tăng cả máu tối đa lẫn kinh nghiệm Võ học.",
					"act": func() -> void:
						state.max_hp += 100
						state.hp += 100
						var lv := state.gain_mastery_exp(35)
						_refresh()
						if lv > 0:
							_open_statue_after_levelup("✦ Thiền Định Đột Phá!", "+100 Max HP & lên +%d cấp Thăng Tiến Võ Học!" % lv)
						else:
							_show_acquire_popup("🌿 Thiền Định Hoàn Tất", "+100 Max HP · +35 EXP",
								"HP tối đa: %d · Võ học Cấp %d" % [state.max_hp, state.mastery_level],
								_ui_textures.get("btn_thang_tien_green", null), {}, _close_node_and_open_map, "Đi tiếp → Mở bản đồ")},
			],
		},
	]
	var ev: Dictionary = events[state.rng.randi_range(0, events.size() - 1)]
	var hdr := _label(String(ev["title"]), 30, Color(1.0, 0.92, 0.62))
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_node_box.add_child(hdr)
	var sub := _label(String(ev["desc"]), 19, Color(0.90, 0.92, 0.86))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_node_box.add_child(sub)
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	for ch in ev["choices"]:
		var blk := _make_blessing_block(String(ch["name"]), ch["color"], String(ch["desc"]), ch["act"])
		_attach_hover_tooltip(blk, String(ch["name"]), String(ch["tip"]), "Sự kiện", "", "top")
		row.add_child(blk)
	_node_box.add_child(row)
	_node_panel.visible = true


func _open_shop_node_panel() -> void:
	var shop_items := [
		{"id": "dan_hoi_mau", "name": "Đan Hồi Máu", "icon": "💊", "tex": "item_dan_hoi_mau", "price": 30, "description": "Dùng không tốn lượt: hồi ngay 300 HP."},
		{"id": "dan_giap", "name": "Đan Giáp", "icon": "🛡", "tex": "item_dan_giap", "price": 30, "description": "Dùng không tốn lượt: nhận ngay 200 Giáp trong 1 lượt."},
		{"id": "dan_doi_bai", "name": "Đan Đổi Bài", "icon": "⟳", "tex": "item_dan_doi_bai", "price": 35, "description": "Dùng không tốn lượt: cộng ngay +2 lượt Đổi bài."},
		{"id": "dan_bao_kich", "name": "Đan Bạo Kích", "icon": "⚡", "tex": "item_dan_bao_kich", "price": 40, "description": "Dùng không tốn lượt: lượt tới chắc chắn Chí mạng."},
	]
	var rpool := PRRelics.available_pool(
		PRRelics.has_tam_hop_song_boi(state.relic_ids), "normal", state.relic_ids, state.relic_levels)
	var shop_relic: Dictionary = rpool[state.rng.randi_range(0, rpool.size() - 1)] if not rpool.is_empty() else {}
	var bought_state := {"relic_bought": false}
	_rebuild_shop_panel(shop_items, shop_relic, bought_state)


func _rebuild_shop_panel(shop_items: Array, shop_relic: Dictionary, bought_state: Dictionary) -> void:
	for child in _node_box.get_children():
		child.queue_free()
	var hdr := _label("🏮 Cửa Hàng Đan Dược & Cổ Vật  (Hiện có: %d 🪙)" % state.gold, 28, Color(1.0, 0.92, 0.62))
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_node_box.add_child(hdr)

	var item_row := HBoxContainer.new()
	item_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	item_row.alignment = BoxContainer.ALIGNMENT_CENTER
	item_row.add_theme_constant_override("separation", 12)
	for it in shop_items:
		var price := int(it["price"])
		var can_buy := state.gold >= price and state.consumables.size() < state.item_slot_count
		var blk := _make_blessing_block("%s\n%d 🪙" % [String(it["name"]), price],
			Color(0.38, 0.84, 0.96) if can_buy else Color(0.45, 0.45, 0.45),
			String(it["description"]),
			func() -> void:
				if state.gold < price or state.consumables.size() >= state.item_slot_count:
					return
				if state.add_consumable({"id": it["id"], "name": it["name"], "icon": it["icon"], "description": it["description"]}):
					state.gold -= price
					AudioMan.play_sfx("coin")
					_refresh()
					_rebuild_shop_panel(shop_items, shop_relic, bought_state)
					_show_acquire_popup("💊 Mua Thành Công!", String(it["name"]), String(it["description"]),
						_ui_textures.get(String(it["tex"]), null)))
		blk.custom_minimum_size = Vector2(205, 220)
		blk.disabled = not can_buy
		_attach_hover_tooltip(blk, String(it["name"]),
			String(it["description"]) + ("\n(Túi đã đầy %d/%d ô)" % [state.consumables.size(), state.item_slot_count] if state.consumables.size() >= state.item_slot_count else ""),
			"Cửa hàng", "Giá: %d 🪙" % price, "top")
		item_row.add_child(blk)
	_node_box.add_child(item_row)

	if not shop_relic.is_empty() and not bool(bought_state["relic_bought"]):
		var rprice := 90
		var rcan := state.gold >= rprice
		var srid := String(shop_relic["id"])
		var is_upg := state.relic_ids.has(srid)
		var next_lv := (state.get_relic_level(srid) + 1) if is_upg else 1
		var rlabel := PRRelics.relic_display_name(srid, next_lv)
		var rdesc := PRRelics.relic_description(srid, next_lv)
		var prefix := "⬆ Nâng Cấp Cổ Vật" if is_upg else "✦ Mua Cổ Vật"
		var rbtn := _button("%s: %s (%d 🪙)\n%s" % [prefix, rlabel, rprice, rdesc.split("\n")[0]], rdesc, 18)
		rbtn.disabled = not rcan
		rbtn.custom_minimum_size = Vector2(0, 74)
		rbtn.pressed.connect(func() -> void:
			if state.gold < rprice:
				return
			state.gold -= rprice
			var res := state.add_or_upgrade_relic(srid)
			var lv := int(res.get("level", 1))
			bought_state["relic_bought"] = true
			AudioMan.play_sfx("coin")
			_refresh()
			_rebuild_shop_panel(shop_items, shop_relic, bought_state)
			_show_acquire_popup("⬆ Nâng Cấp Cổ Vật!" if bool(res.get("upgraded", false)) else "✦ Nhận Cổ Vật Mới!",
				PRRelics.relic_display_name(srid, lv), PRRelics.relic_description(srid, lv),
				_ui_textures.get("btn_chest", null)))
		_node_box.add_child(rbtn)

	_add_node_footer_buttons(true)
	_node_panel.visible = true


func _open_black_market_panel() -> void:
	var stock_cards := PRRewards.generate_card_options(state.rng, 3, state.act, true, false)
	var bought_flags: Array[bool] = [false, false, false]
	_rebuild_black_market_panel(stock_cards, bought_flags)


func _rebuild_black_market_panel(stock_cards: Array, bought_flags: Array[bool]) -> void:
	for child in _node_box.get_children():
		child.queue_free()
	var hdr := _label("🏴 Chợ Đen Võ Lâm  (Hiện có: %d 🪙 · Bộ bài: %d/%d)" % [state.gold, state.deck_cards.size(), PRDeck.MAX_DECK_SIZE],
		26, Color(1.0, 0.90, 0.56))
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_node_box.add_child(hdr)

	var card_row := HBoxContainer.new()
	card_row.alignment = BoxContainer.ALIGNMENT_CENTER
	card_row.add_theme_constant_override("separation", 30)
	for i in range(stock_cards.size()):
		var card: Dictionary = stock_cards[i]
		var price := 35 + int(card.get("star_tier", 0)) * 15
		var col := VBoxContainer.new()
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		col.add_theme_constant_override("separation", 8)
		var holder := Control.new()
		holder.custom_minimum_size = Vector2(165, 252)
		var mc := _build_mini_card(card)
		mc.scale = Vector2(1.5, 1.5)
		if bought_flags[i]:
			mc.modulate = Color(0.45, 0.45, 0.45, 0.60)
		holder.add_child(mc)
		var click_btn := Button.new()
		click_btn.flat = true
		click_btn.focus_mode = Control.FOCUS_NONE
		click_btn.disabled = bought_flags[i] or state.gold < price
		click_btn.set_anchors_preset(Control.PRESET_FULL_RECT)
		var r_val := int(card.get("rank", 0))
		var s_val := int(card.get("suit", 0))
		var suit_name := "Thần Thông" if r_val == 0 else String(PRDeck.SUIT_NAMES[clampi(s_val, 0, PRDeck.WEAPON_COUNT - 1)])
		var counts := state.count_cards_by_rank_and_suit(card)
		_attach_hover_tooltip(click_btn, "◈ " + PRDeck.card_full_name(card),
			"Đã có trong bộ bài:\n%d Lá bài %s.\n%d Lá bài hệ %s.\nGiá mua: %d 🪙." % [
				int(counts["same_rank"]), PRDeck.rank_label(r_val), int(counts["same_suit"]), suit_name, price],
			"Chợ đen", "⚔ %d · %d★" % [PRDeck.card_power(card), int(card.get("star_tier", 0))], "top")
		var cap_i := i
		click_btn.pressed.connect(func() -> void:
			if bought_flags[cap_i] or state.gold < price:
				return
			state.gold -= price
			state.add_card_to_deck(card)
			bought_flags[cap_i] = true
			AudioMan.play_sfx("coin")
			_refresh()
			_rebuild_black_market_panel(stock_cards, bought_flags)
			_show_acquire_popup("🏴 Mua Bài Thành Công!", PRDeck.card_full_name(card),
				"Đã thêm vào bộ bài (%d/%d lá)." % [state.deck_cards.size(), PRDeck.MAX_DECK_SIZE], null, card))
		holder.add_child(click_btn)
		col.add_child(holder)
		var plbl := _label("Đã mua" if bought_flags[i] else "Mua: %d 🪙" % price, 18,
			Color(0.55, 0.85, 0.55) if bought_flags[i] else (Color(1.0, 0.88, 0.42) if state.gold >= price else Color(0.92, 0.42, 0.42)))
		plbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(plbl)
		card_row.add_child(col)
	_node_box.add_child(card_row)

	_add_node_footer_buttons(true)
	_node_panel.visible = true


func _show_reward() -> void:
	var tier := String(state.enemy.get("tier", "monster"))
	var is_elite := tier == "elite"
	_last_battle_was_boss = tier == "boss"
	_can_use_mastery_now = false
	_pending_reward = PRRewards.generate(state.rng, state.blessing_ids, is_elite, state.act, false, _last_battle_was_boss)
	if tier == "elite" or tier == "boss":
		var relic_pool := PRRelics.available_pool(
			PRRelics.has_tam_hop_song_boi(state.relic_ids), tier, state.relic_ids, state.relic_levels)
		if not relic_pool.is_empty():
			var dropped: Dictionary = relic_pool[state.rng.randi_range(0, relic_pool.size() - 1)]
			var drid := String(dropped["id"])
			var dres := state.add_or_upgrade_relic(drid)
			_pending_reward["relic_drop"] = dropped
			_pending_reward["relic_drop_result"] = dres
	_reward_gold_done = false
	_reward_part1_done = false
	_reward_part3_done = false
	_reward_view = "index"
	_rebuild_reward_panel()
	_reward_panel.visible = true
	if _pending_reward.has("relic_drop"):
		var rd: Dictionary = _pending_reward["relic_drop"]
		var drid2 := String(rd.get("id", ""))
		var dres2: Dictionary = _pending_reward.get("relic_drop_result", {})
		var dlv := int(dres2.get("level", 1))
		_show_acquire_popup("⬆ Nâng Cấp Cổ Vật!" if bool(dres2.get("upgraded", false)) else "✦ Rơi Cổ Vật Mới!",
			PRRelics.relic_display_name(drid2, dlv),
			PRRelics.relic_description(drid2, dlv), _ui_textures.get("btn_chest", null))


func _make_gold_skip_button(prefix_text: String, amount: int, tip: String) -> Button:
	var btn := Button.new()
	btn.focus_mode = Control.FOCUS_NONE
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(0, 68)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if tip != "":
		_attach_hover_tooltip(btn, prefix_text, tip, "", "+%d" % amount, "top")
	var col := VBoxContainer.new()
	col.set_anchors_preset(Control.PRESET_FULL_RECT)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 3)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lbl := _label(prefix_text, 17, Color(0.96, 0.94, 0.88))
	lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(lbl)
	var row2 := HBoxContainer.new()
	row2.alignment = BoxContainer.ALIGNMENT_CENTER
	row2.add_theme_constant_override("separation", 5)
	row2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _ui_textures.has("res_gold"):
		row2.add_child(_icon_rect(_ui_textures["res_gold"], Vector2(20, 20)))
	var amt_lbl := _label("+%d" % amount, 19, Color(1.0, 0.88, 0.42))
	amt_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	amt_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row2.add_child(amt_lbl)
	col.add_child(row2)
	btn.add_child(col)
	return btn


func _make_reward_reroll_button(on_reroll: Callable) -> Button:
	var btn := Button.new()
	btn.focus_mode = Control.FOCUS_NONE
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(0, 68)
	btn.disabled = state.reward_rerolls_left <= 0
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_attach_hover_tooltip(btn, "Đổi lại phần thưởng",
		"Dùng 1 lượt đổi lại để làm mới các lựa chọn phần thưởng (còn %d lượt)." % state.reward_rerolls_left,
		"Đổi thưởng", "", "top")
	var col := VBoxContainer.new()
	col.set_anchors_preset(Control.PRESET_FULL_RECT)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 3)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var line1 := HBoxContainer.new()
	line1.alignment = BoxContainer.ALIGNMENT_CENTER
	line1.add_theme_constant_override("separation", 6)
	line1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _ui_textures.has("btn_redraw"):
		line1.add_child(_icon_rect(_ui_textures["btn_redraw"], Vector2(22, 22)))
	var txt_col := Color(0.96, 0.94, 0.88) if state.reward_rerolls_left > 0 else Color(0.55, 0.55, 0.55)
	var lbl1 := _label("Đổi lại", 17, txt_col)
	lbl1.autowrap_mode = TextServer.AUTOWRAP_OFF
	lbl1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line1.add_child(lbl1)
	col.add_child(line1)
	var lbl2 := _label("Còn %d lượt" % state.reward_rerolls_left, 16,
		Color(0.74, 0.92, 0.78) if state.reward_rerolls_left > 0 else Color(0.55, 0.55, 0.55))
	lbl2.autowrap_mode = TextServer.AUTOWRAP_OFF
	lbl2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(lbl2)
	btn.add_child(col)
	btn.pressed.connect(on_reroll)
	return btn


func _make_reward_index_row(icon_key: String, fallback_sym: String, title_text: String,
		sub_text: String, done: bool, gold_amount: int = -1) -> Button:
	var btn := Button.new()
	btn.focus_mode = Control.FOCUS_NONE
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(880, 96)
	btn.disabled = done
	btn.mouse_default_cursor_shape = Control.CURSOR_ARROW if done else Control.CURSOR_POINTING_HAND
	btn.modulate = Color(0.62, 0.64, 0.60, 0.72) if done else Color(1, 1, 1, 1)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.16, 0.14, 0.11, 0.95) if not done else Color(0.12, 0.12, 0.11, 0.70)
	st.border_color = Color(0.86, 0.72, 0.36, 0.90) if not done else Color(0.38, 0.40, 0.36, 0.55)
	st.set_border_width_all(2)
	st.set_corner_radius_all(8)
	btn.add_theme_stylebox_override("normal", st)
	var st_h := st.duplicate()
	st_h.bg_color = Color(0.24, 0.20, 0.14, 0.98)
	st_h.border_color = Color(1.0, 0.88, 0.48, 1.0)
	btn.add_theme_stylebox_override("hover", st_h)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_BEGIN
	row.add_theme_constant_override("separation", 18)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if icon_key != "" and _ui_textures.has(icon_key):
		var ic := _icon_rect(_ui_textures[icon_key], Vector2(46, 46))
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(ic)
	else:
		var sym_l := _label(fallback_sym, 34, Color(1.0, 0.88, 0.48))
		sym_l.autowrap_mode = TextServer.AUTOWRAP_OFF
		sym_l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		sym_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(sym_l)

	var txt_col := VBoxContainer.new()
	txt_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	txt_col.alignment = BoxContainer.ALIGNMENT_CENTER
	txt_col.add_theme_constant_override("separation", 4)
	txt_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if gold_amount >= 0:
		var t_row := HBoxContainer.new()
		t_row.add_theme_constant_override("separation", 8)
		t_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var t_lbl := _label("+%d" % gold_amount, 28, Color(1.0, 0.88, 0.40))
		t_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
		t_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t_row.add_child(t_lbl)
		txt_col.add_child(t_row)
	else:
		var t_lbl := _label(title_text, 25, Color(1.0, 0.93, 0.70))
		t_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
		t_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		txt_col.add_child(t_lbl)
	var s_lbl := _label(sub_text, 17, Color(0.82, 0.84, 0.78))
	s_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	s_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	txt_col.add_child(s_lbl)
	row.add_child(txt_col)

	var status_lbl := _label("✓ Đã nhận" if done else "Bấm để mở →", 19,
		Color(0.55, 0.88, 0.55) if done else Color(1.0, 0.88, 0.48))
	status_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	status_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	status_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(status_lbl)

	margin.add_child(row)
	btn.add_child(margin)
	return btn


func _make_blessing_block(title_text: String, accent: Color, desc_text: String, on_pick: Callable) -> Button:
	var btn := Button.new()
	btn.focus_mode = Control.FOCUS_NONE
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(270, 270)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.15, 0.14, 0.12, 0.96)
	st.border_color = accent
	st.set_border_width_all(2)
	st.set_corner_radius_all(10)
	btn.add_theme_stylebox_override("normal", st)
	var st_h := st.duplicate()
	st_h.bg_color = Color(0.22, 0.19, 0.14, 0.98)
	st_h.border_color = Color(1.0, 0.92, 0.55, 1.0)
	btn.add_theme_stylebox_override("hover", st_h)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 18)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 14)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t_lbl := _label(title_text, 23, accent)
	t_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(t_lbl)
	var sep := ColorRect.new()
	sep.color = Color(accent.r, accent.g, accent.b, 0.35)
	sep.custom_minimum_size = Vector2(0, 1)
	sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(sep)
	var d_lbl := _label(desc_text, 18, Color(0.93, 0.92, 0.88))
	d_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	d_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	d_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(d_lbl)
	var pick_lbl := _label("Bấm để chọn", 16, Color(1.0, 0.88, 0.48))
	pick_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pick_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(pick_lbl)
	margin.add_child(col)
	btn.add_child(margin)
	btn.pressed.connect(on_pick)
	return btn


func _rebuild_reward_panel() -> void:
	for child in _reward_box.get_children():
		child.queue_free()
	_hide_combo_tooltip()

	if _reward_view == "blessing" and not _reward_part1_done:
		_build_reward_blessing_detail()
		return
	if _reward_view == "cards" and not _reward_part3_done:
		_build_reward_cards_detail()
		return
	_reward_view = "index"

	var hdr := _label("Chiến Lợi Phẩm", 32, Color(1.0, 0.92, 0.65))
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_reward_box.add_child(hdr)

	if state.battle_max_turn_damage > 0:
		var hit_part := ("  ·  Chiêu mạnh nhất: %s (⚔ %d)" % [state.battle_max_hit_combo_name, state.battle_max_hit_damage]) \
			if state.battle_max_hit_combo_name != "" else ""
		var stat_lbl := _label(
			"🏆 Sát thương cao nhất trận: ⚔ %d / lượt%s  (Kỷ lục run: ⚔ %d)" % [
				state.battle_max_turn_damage, hit_part, state.run_max_turn_damage],
			17, Color(0.74, 0.95, 0.80))
		stat_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_reward_box.add_child(stat_lbl)

	if _pending_reward.has("relic_drop"):
		var rd: Dictionary = _pending_reward["relic_drop"]
		var r_lbl := _label("✦ Rơi Cổ Vật: %s — %s" % [String(rd.get("name", "")), String(rd.get("description", ""))],
			18, Color(1.0, 0.86, 0.44))
		r_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_reward_box.add_child(r_lbl)

	# 1. Chỉ mục 1: Nhận Vàng ngay (icon đồng xu vàng thay chữ Vàng).
	var gold_amt := int(_pending_reward.get("gold", 0))
	var gold_row := _make_reward_index_row("res_gold", "🪙", "",
		"Bấm để nhận ngay phần thưởng." if not _reward_gold_done else "Đã nhận vào túi.",
		_reward_gold_done, gold_amt)
	gold_row.pressed.connect(func() -> void:
		if _reward_gold_done:
			return
		state.gold += gold_amt
		_reward_gold_done = true
		AudioMan.play_sfx("coin")
		Fx.burst(_reward_panel.position + Vector2(480, 160), "gold", 18)
		_rebuild_reward_panel()
		_refresh())
	_reward_box.add_child(gold_row)

	# 2. Chỉ mục 2: Chọn Chúc phúc (3 khối bốc ngẫu nhiên cân bằng từ bể Cổ Ngữ + Hồi Máu + Tăng Máu Tối Đa).
	var bl_blocks: Array = _pending_reward.get("blessing_blocks", [])
	var bl_preview_parts: Array[String] = []
	for blk in bl_blocks:
		match String(blk.get("type", "")):
			"blessing":
				bl_preview_parts.append(String((blk["blessing"] as Dictionary).get("name", "Cổ Ngữ")))
			"heal":
				bl_preview_parts.append("Hồi +%d HP" % int(blk.get("amount", 0)))
			"max_hp":
				bl_preview_parts.append("Max HP +%d" % int(blk.get("amount", 0)))
	var bl_sub := " · ".join(bl_preview_parts) if not bl_preview_parts.is_empty() else "Chọn 1 Chúc phúc ngẫu nhiên."
	var blessing_row := _make_reward_index_row("btn_star", "✦", "Chọn Chúc Phúc",
		bl_sub if not _reward_part1_done else "Đã hoàn tất phần Chúc phúc.",
		_reward_part1_done)
	blessing_row.pressed.connect(func() -> void:
		_reward_view = "blessing"
		_rebuild_reward_panel())
	_reward_box.add_child(blessing_row)

	# 3. Chỉ mục 3: Chọn 1 Lá bài thưởng (bấm vào mở 3 lá cỡ to).
	var card_row_btn := _make_reward_index_row("btn_chest", "🃏", "Chọn 1 Lá Bài Mới",
		"Chọn 1 trong 3 lá bài thưởng vào bộ bài (%d/%d lá)." % [state.deck_cards.size(), PRDeck.MAX_DECK_SIZE] if not _reward_part3_done else "Đã hoàn tất phần chọn bài.",
		_reward_part3_done)
	card_row_btn.pressed.connect(func() -> void:
		_reward_view = "cards"
		_rebuild_reward_panel())
	_reward_box.add_child(card_row_btn)

	# Khi hoàn tất cả 3 mục (hoặc đã xong Chúc phúc + Bài thưởng): mở quyền Thăng tiến & Đi tiếp.
	if _reward_gold_done and _reward_part1_done and _reward_part3_done:
		_can_use_mastery_now = true
		if state.pending_mastery_points > 0:
			var reminder_text := "✦ Bạn đang có %d điểm Thăng tiến Võ học! Dùng ngay bây giờ hoặc bỏ qua để dành lượt sau." % state.pending_mastery_points
			var r_msg := _label(reminder_text, 19, Color(0.55, 0.95, 0.62))
			r_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			_reward_box.add_child(r_msg)
			var action_row := HBoxContainer.new()
			action_row.alignment = BoxContainer.ALIGNMENT_CENTER
			action_row.add_theme_constant_override("separation", 16)
			var mastery_now_btn := _button("✦ Thăng tiến Võ học (%d điểm)" % state.pending_mastery_points,
				"Chọn lá bài trong bộ bài để khắc Tinh Thông.", 22)
			mastery_now_btn.pressed.connect(func() -> void:
				_reward_panel.visible = false
				_open_mastery_panel(true))
			action_row.add_child(mastery_now_btn)
			var skip_mastery_btn := _button("Bỏ qua (để dành) → Mở bản đồ",
				"Giữ nguyên %d điểm Thăng tiến sang lần sau." % state.pending_mastery_points, 20)
			skip_mastery_btn.pressed.connect(func() -> void:
				_reward_panel.visible = false
				_finish_post_reward_to_map())
			action_row.add_child(skip_mastery_btn)
			_reward_box.add_child(action_row)
		else:
			var continue_button := _button("Đi tiếp: mở bản đồ",
				"Chọn nút tiếp theo trên bản đồ Màn %d." % state.act, 24)
			continue_button.pressed.connect(func() -> void:
				_reward_panel.visible = false
				_finish_post_reward_to_map())
			_reward_box.add_child(continue_button)


func _build_reward_blessing_detail() -> void:
	var hdr := _label("Chọn Chúc Phúc", 30, Color(1.0, 0.92, 0.65))
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_reward_box.add_child(hdr)

	# 3 khối block xếp THEO CHIỀU NGANG — bốc ngẫu nhiên cân bằng từ toàn bộ bể Chúc Phúc.
	var blocks_row := HBoxContainer.new()
	blocks_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	blocks_row.alignment = BoxContainer.ALIGNMENT_CENTER
	blocks_row.add_theme_constant_override("separation", 18)

	var bl_blocks: Array = _pending_reward.get("blessing_blocks", [])
	for blk in bl_blocks:
		var btype := String(blk.get("type", ""))
		if btype == "blessing":
			var blessing: Dictionary = blk["blessing"]
			var bid := String(blessing["id"])
			var b_block := _make_blessing_block(
				"✦ Cổ Ngữ\n%s" % String(blessing["name"]),
				Color(0.45, 0.88, 0.56),
				String(blessing["description"]),
				func() -> void:
					_hover_preview_blessing_id = ""
					var affected := state.apply_blessing(bid)
					_reward_part1_done = true
					_reward_view = "index"
					_rebuild_reward_panel()
					_refresh()
					if not affected.is_empty():
						_show_blessing_card_popup(affected))
			b_block.mouse_entered.connect(func() -> void:
				_hover_preview_blessing_id = bid
				_refresh_combo_highlights(_last_eval_preview))
			b_block.mouse_exited.connect(func() -> void:
				if _hover_preview_blessing_id == bid:
					_hover_preview_blessing_id = ""
					_refresh_combo_highlights(_last_eval_preview))
			blocks_row.add_child(b_block)
		elif btype == "heal":
			var heal_amt := int(blk.get("amount", 200))
			blocks_row.add_child(_make_blessing_block(
				"✚ Hồi Máu\n+%d HP" % heal_amt,
				Color(0.36, 0.84, 0.48),
				"Hồi ngay %d máu hiện tại cho nhân vật." % heal_amt,
				func() -> void:
					state.hp = mini(state.max_hp, state.hp + heal_amt)
					AudioMan.play_sfx("heal")
					_reward_part1_done = true
					_reward_view = "index"
					_rebuild_reward_panel()
					_refresh()))
		elif btype == "max_hp":
			var mhp_amt := int(blk.get("amount", 120))
			blocks_row.add_child(_make_blessing_block(
				"♥ Tăng Máu Tối Đa\n+%d Max HP" % mhp_amt,
				Color(0.94, 0.62, 0.36),
				"Tăng vĩnh viễn +%d HP tối đa và hồi tương ứng." % mhp_amt,
				func() -> void:
					state.max_hp += mhp_amt
					state.hp += mhp_amt
					AudioMan.play_sfx("heal")
					_reward_part1_done = true
					_reward_view = "index"
					_rebuild_reward_panel()
					_refresh()))

	_reward_box.add_child(blocks_row)

	# Hàng nút đáy 2 dòng rộng rãi chia cột: Đổi lại | Bỏ qua phần thưởng | Quay lại.
	var bottom_row := HBoxContainer.new()
	bottom_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom_row.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom_row.add_theme_constant_override("separation", 16)
	bottom_row.add_child(_make_reward_reroll_button(func() -> void:
		if state.reward_rerolls_left <= 0:
			return
		state.reward_rerolls_left -= 1
		var is_elite := String(state.enemy.get("tier", "monster")) == "elite"
		var fresh := PRRewards.generate(state.rng, state.blessing_ids, is_elite, state.act, false, _last_battle_was_boss)
		_pending_reward["part1_options"] = fresh["part1_options"]
		_pending_reward["blessing_blocks"] = fresh["blessing_blocks"]
		_pending_reward["heal_amount"] = fresh["heal_amount"]
		_pending_reward["max_hp_amount"] = fresh["max_hp_amount"]
		AudioMan.play_sfx("card_flip")
		_rebuild_reward_panel()))
	var skip_btn := _make_gold_skip_button("Bỏ qua phần thưởng", int(_pending_reward["skip_gold"]),
		"Bỏ qua phần Chúc phúc để nhận thêm thưởng.")
	skip_btn.pressed.connect(func() -> void:
		_hover_preview_blessing_id = ""
		state.gold += int(_pending_reward["skip_gold"])
		AudioMan.play_sfx("coin")
		_reward_part1_done = true
		_reward_view = "index"
		_rebuild_reward_panel()
		_refresh())
	bottom_row.add_child(skip_btn)
	var back_btn := _button("← Quay lại\nPhần thưởng", "Quay về danh sách phần thưởng.", 17)
	back_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back_btn.custom_minimum_size = Vector2(0, 68)
	back_btn.pressed.connect(func() -> void:
		_hover_preview_blessing_id = ""
		_refresh_combo_highlights(_last_eval_preview)
		_reward_view = "index"
		_rebuild_reward_panel())
	bottom_row.add_child(back_btn)
	_reward_box.add_child(bottom_row)


func _build_reward_cards_detail() -> void:
	var hdr := _label("Chọn 1 Lá", 30, Color(1.0, 0.92, 0.65))
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_reward_box.add_child(hdr)

	# 3 lá bài kích cỡ TO (+10% -> 194×296, scale 1.76x) xếp ngang thoáng đẹp.
	var card_row := HBoxContainer.new()
	card_row.alignment = BoxContainer.ALIGNMENT_CENTER
	card_row.add_theme_constant_override("separation", 28)
	for card in _pending_reward["card_options"]:
		var card_col := VBoxContainer.new()
		card_col.alignment = BoxContainer.ALIGNMENT_CENTER
		card_col.add_theme_constant_override("separation", 8)
		var holder := Control.new()
		holder.custom_minimum_size = Vector2(194, 296)
		var big_card := _build_mini_card(card)
		big_card.scale = Vector2(1.76, 1.76)
		holder.add_child(big_card)

		var click_btn := Button.new()
		click_btn.flat = true
		click_btn.focus_mode = Control.FOCUS_NONE
		click_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		click_btn.set_anchors_preset(Control.PRESET_FULL_RECT)
		var r_val := int(card.get("rank", 0))
		var s_val := int(card.get("suit", 0))
		var suit_name := "Thần Thông" if r_val == 0 else String(PRDeck.SUIT_NAMES[clampi(s_val, 0, PRDeck.WEAPON_COUNT - 1)])
		var counts := state.count_cards_by_rank_and_suit(card)
		var buffs := _card_buff_lines(card)
		var desc_lines: Array[String] = []
		if not buffs.is_empty():
			desc_lines.append("\n".join(buffs))
		if r_val == 0:
			desc_lines.append("Đã có trong bộ bài:\n%d Lá bài Thần Thông." % int(counts["same_rank"]))
		else:
			desc_lines.append("Đã có trong bộ bài:\n%d Lá bài %s.\n%d Lá bài hệ %s." % [
				int(counts["same_rank"]), PRDeck.rank_label(r_val), int(counts["same_suit"]), suit_name])
		desc_lines.append("Bấm để chọn thêm vào bộ bài.")
		_attach_hover_tooltip(click_btn, "◈ " + PRDeck.card_full_name(card),
			"\n".join(desc_lines),
			"◇ " + ("Vạn năng" if r_val == 0 else suit_name),
			"⚔ %d  ·  %d★" % [PRDeck.card_power(card), int(card.get("star_tier", 0))], "top")
		click_btn.pressed.connect(func() -> void:
			_hide_combo_tooltip()
			state.add_card_to_deck(card)
			AudioMan.play_sfx("card_flip")
			_reward_part3_done = true
			_reward_view = "index"
			_rebuild_reward_panel()
			_refresh())
		holder.add_child(click_btn)
		card_col.add_child(holder)

		var cap_lbl := _label("%d★ · Công %d" % [int(card.get("star_tier", 0)), PRDeck.card_power(card)], 18, Color(0.96, 0.90, 0.68))
		cap_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		card_col.add_child(cap_lbl)
		card_row.add_child(card_col)
	_reward_box.add_child(card_row)

	# Hàng nút đáy 2 dòng rộng rãi chia cột đều: Xem bộ bài | Đổi lại | Bỏ qua phần thưởng | Quay lại.
	var bottom_row := HBoxContainer.new()
	bottom_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom_row.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom_row.add_theme_constant_override("separation", 14)

	var view_deck_btn := _button("Xem bộ bài\n%d / %d" % [state.deck_cards.size(), PRDeck.MAX_DECK_SIZE],
		"Xem toàn bộ lá bài hiện có trong bộ bài.", 17)
	view_deck_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	view_deck_btn.custom_minimum_size = Vector2(0, 68)
	view_deck_btn.pressed.connect(func() -> void:
		_toggle_pile_panel("deck"))
	bottom_row.add_child(view_deck_btn)

	bottom_row.add_child(_make_reward_reroll_button(func() -> void:
		if state.reward_rerolls_left <= 0:
			return
		state.reward_rerolls_left -= 1
		var is_elite := String(state.enemy.get("tier", "monster")) == "elite"
		_pending_reward["card_options"] = PRRewards.generate_card_options(state.rng, 3, state.act, is_elite, false)
		AudioMan.play_sfx("card_flip")
		_rebuild_reward_panel()))

	var skip3 := _make_gold_skip_button("Bỏ qua phần thưởng", int(_pending_reward["skip_gold"]),
		"Bỏ qua chọn bài mới để nhận thêm thưởng.")
	skip3.pressed.connect(func() -> void:
		state.gold += int(_pending_reward["skip_gold"])
		AudioMan.play_sfx("coin")
		_reward_part3_done = true
		_reward_view = "index"
		_rebuild_reward_panel()
		_refresh())
	bottom_row.add_child(skip3)

	var back_btn := _button("← Quay lại\nPhần thưởng", "Quay về danh sách phần thưởng.", 17)
	back_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back_btn.custom_minimum_size = Vector2(0, 68)
	back_btn.pressed.connect(func() -> void:
		_reward_view = "index"
		_rebuild_reward_panel())
	bottom_row.add_child(back_btn)

	_reward_box.add_child(bottom_row)
