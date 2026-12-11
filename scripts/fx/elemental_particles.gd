class_name PRElementalParticles
extends RefCounted
## Palettes + CPUParticles2D configuration. CPU particles chosen for
## GL Compatibility stability on PC; swap to GPUParticles2D if profiling
## on target hardware proves it faster. Budgets: <=48 particles/burst.
const PALETTES := {
	"hoa": [Color(1.0, 0.45, 0.10), Color(1.0, 0.75, 0.20), Color(0.85, 0.15, 0.05)],
	"bang": [Color(0.55, 0.90, 1.0), Color(0.85, 0.98, 1.0), Color(0.25, 0.55, 0.95)],
	"loi": [Color(1.0, 0.90, 0.25), Color(0.75, 0.45, 1.0), Color(1.0, 1.0, 0.85)],
	"shield": [Color(0.45, 0.85, 1.0), Color(0.85, 0.97, 1.0)],
	"heal": [Color(0.45, 1.0, 0.55), Color(0.85, 1.0, 0.80)],
	"coin": [Color(1.0, 0.80, 0.20), Color(1.0, 0.95, 0.55)],
	"confetti": [Color(1, 0.45, 0.45), Color(0.45, 0.85, 1), Color(0.55, 1, 0.55), Color(1, 0.85, 0.35)],
	"hit": [Color(1.0, 0.85, 0.45), Color(1.0, 0.55, 0.25), Color.WHITE],
	"tam_hop": [Color(1.0, 0.75, 0.25), Color(0.65, 0.40, 1.0), Color(1.0, 0.45, 0.75), Color.WHITE],
}
static func palette(kind: String) -> Array:
	return PALETTES.get(kind, PALETTES["hit"])
static func configure(p: CPUParticles2D, kind: String, amount: int = 28) -> void:
	var colors: Array = palette(kind)
	p.amount = clampi(amount, 4, 48)
	p.one_shot = true
	p.explosiveness = 0.92
	p.lifetime = 0.75
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.initial_velocity_min = 140.0
	p.initial_velocity_max = 420.0
	p.gravity = Vector2(0, 520)
	p.damping_min = 60.0
	p.damping_max = 160.0
	p.scale_amount_min = 3.0
	p.scale_amount_max = 7.0
	p.color = colors[0]
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	gradient.colors = PackedColorArray([colors[0], colors[mini(1, colors.size() - 1)], Color(colors[0], 0.0)])
	p.color_ramp = gradient
	match kind:
		"hoa":
			p.direction = Vector2(0, -1); p.spread = 55.0; p.gravity = Vector2(0, -260)
		"bang":
			p.initial_velocity_max = 260.0; p.gravity = Vector2(0, 180)
		"loi":
			p.lifetime = 0.38; p.initial_velocity_max = 640.0; p.gravity = Vector2.ZERO
		"confetti":
			p.lifetime = 1.35; p.spread = 70.0; p.gravity = Vector2(0, 620)
		"coin":
			p.gravity = Vector2(0, 760)
