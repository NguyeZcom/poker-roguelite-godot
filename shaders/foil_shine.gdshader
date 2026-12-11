shader_type canvas_item;
// Poker Roguelite juice shader — native Godot, no external asset.
uniform float shine_strength : hint_range(0.0, 1.0) = 0.55;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float band = smoothstep(0.18, 0.0, abs(fract(UV.x * 0.9 + UV.y * 0.45 - TIME * 0.18) - 0.5) - 0.28);
	vec3 rainbow = 0.5 + 0.5 * cos(6.28318 * (UV.x + UV.y + TIME * 0.05) + vec3(0.0, 2.1, 4.2));
	COLOR = vec4(c.rgb + rainbow * band * shine_strength * c.a, c.a) * COLOR;
}
