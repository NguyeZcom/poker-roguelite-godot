shader_type canvas_item;
// Poker Roguelite juice shader — native Godot, no external asset.
uniform vec4 outline_color : source_color = vec4(1.0, 0.8, 0.3, 1.0);
uniform float glow : hint_range(0.0, 1.0) = 0.6;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float edge = 0.0;
	edge = max(edge, texture(TEXTURE, UV + vec2(TEXTURE_PIXEL_SIZE.x * 2.0, 0.0)).a);
	edge = max(edge, texture(TEXTURE, UV - vec2(TEXTURE_PIXEL_SIZE.x * 2.0, 0.0)).a);
	edge = max(edge, texture(TEXTURE, UV + vec2(0.0, TEXTURE_PIXEL_SIZE.y * 2.0)).a);
	edge = max(edge, texture(TEXTURE, UV - vec2(0.0, TEXTURE_PIXEL_SIZE.y * 2.0)).a);
	vec3 rgb = mix(outline_color.rgb, c.rgb, c.a);
	float a = max(c.a, edge * glow * (1.0 - c.a));
	COLOR = vec4(rgb, a) * COLOR;
}
