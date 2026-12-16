class_name PRWuxiaVfxLayer
extends Node2D
## Lớp quản trị VFX 65 chiêu chuẩn Data-Driven vfx_timeline_v1 + Bloom HDR (SubViewport riêng).
## Bọc PRVfxTimelinePlayer bên trong SubViewport trong suốt rồi hòa trộn bằng shaders/vfx_bloom.gdshader
## để tạo hào quang rực rỡ giống 1:1 compositeVfxWithBloom() mà KHÔNG làm nhòe chữ/lá bài.

signal skill_finished
signal boss_hit(is_finisher: bool, power: float, hit_pos: Vector2)

var speed_multiplier: float = 1.50:
	set(v):
		speed_multiplier = clampf(v, 0.5, 3.0)
		if is_instance_valid(player):
			player.speed_multiplier = speed_multiplier

var player: PRVfxTimelinePlayer
var _fx: Node = null
var _backdrop: Node = null
var _vp: SubViewport
var _bloom_rect: TextureRect


func _ready() -> void:
	_vp = SubViewport.new()
	_vp.size = Vector2i(1920, 1080)
	_vp.transparent_bg = true
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_vp.handle_input_locally = false
	add_child(_vp)

	player = PRVfxTimelinePlayer.new()
	player.speed_multiplier = speed_multiplier
	player.skill_finished.connect(func() -> void: skill_finished.emit())
	player.boss_hit.connect(func(fin: bool, pwr: float, pos: Vector2) -> void: boss_hit.emit(fin, pwr, pos))
	_vp.add_child(player)

	_bloom_rect = TextureRect.new()
	_bloom_rect.texture = _vp.get_texture()
	_bloom_rect.position = Vector2.ZERO
	_bloom_rect.size = Vector2(1920, 1080)
	_bloom_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bloom_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_bloom_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bloom_sh := load("res://shaders/vfx_bloom.gdshader") as Shader
	if bloom_sh:
		var mat := ShaderMaterial.new()
		mat.shader = bloom_sh
		mat.set_shader_parameter("bloom_intensity", 0.72)
		mat.set_shader_parameter("bloom_radius", 4.5)
		_bloom_rect.material = mat
	add_child(_bloom_rect)


func bind_actors(fx_node: Node, hero_node: Node, boss_node: Node, backdrop_node: Node) -> void:
	_fx = fx_node
	_backdrop = backdrop_node
	if is_instance_valid(player):
		player.bind_actors(fx_node, hero_node, boss_node, backdrop_node)


static func pick_skill_for_combo(combo_id: String, dominant_suit: int) -> Dictionary:
	var sid := PRVfxTimelinePlayer.pick_skill_id_for_combo(combo_id, dominant_suit)
	var sk := PRVfxTimelinePlayer.get_skill_data(sid)
	var dom_raw: Variant = sk.get("domain", "")
	var disp_raw: Variant = sk.get("discipline", "sword")
	return {
		"id": sid,
		"name": String(sk.get("name", sid)),
		"discipline": "sword" if disp_raw == null else String(disp_raw),
		"tier": sk.get("tier", 0),
		"dur": float(sk.get("duration", 1.2)),
		"domain": "" if dom_raw == null else String(dom_raw),
	}


func is_playing() -> bool:
	return is_instance_valid(player) and player.is_playing()


func start_skill(info: Dictionary, origin: Vector2, boss_center: Vector2, is_crit: bool = false) -> Dictionary:
	return start_skill_by_id(String(info.get("id", "sword_0")), origin, boss_center, is_crit)


func start_skill_by_id(skill_id: String, origin: Vector2, boss_center: Vector2, is_crit: bool = false) -> Dictionary:
	if not is_instance_valid(player):
		return {}
	return player.start_skill_by_id(skill_id, origin, boss_center, is_crit)
