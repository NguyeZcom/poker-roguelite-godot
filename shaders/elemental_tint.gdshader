shader_type canvas_item;
// Poker Roguelite juice shader — native Godot, no external asset.
uniform vec4 tint_color : source_color = vec4(1.0, 0.55, 0.2, 1.0);
uniform float tint_amount : hint_range(0.0, 1.0) = 0.35;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float pulse = 0.75 + 0.25 * sin(TIME * 5.0);
	COLOR = vec4(mix(c.rgb, tint_color.rgb, tint_amount * pulse), c.a) * COLOR;
}
