shader_type canvas_item;
// Bloom HDR nhẹ & rực giống 1:1 compositeVfxWithBloom() trong Animation - v2.html v1.4.
// Áp lên TextureRect hiển thị SubViewport VFX (hòa trộn Additive, không làm nhòe chữ/lá bài).

uniform float bloom_intensity = 0.72;
uniform float bloom_radius = 4.5;

void fragment() {
	vec2 px = TEXTURE_PIXEL_SIZE * bloom_radius;
	vec4 base = texture(TEXTURE, UV);

	// 12-tap radial Gaussian approximation
	vec4 glow = vec4(0.0);
	glow += texture(TEXTURE, UV + vec2( px.x,  0.0)) * 0.10;
	glow += texture(TEXTURE, UV + vec2(-px.x,  0.0)) * 0.10;
	glow += texture(TEXTURE, UV + vec2( 0.0,  px.y)) * 0.10;
	glow += texture(TEXTURE, UV + vec2( 0.0, -px.y)) * 0.10;
	glow += texture(TEXTURE, UV + vec2( px.x * 0.7,  px.y * 0.7)) * 0.08;
	glow += texture(TEXTURE, UV + vec2(-px.x * 0.7,  px.y * 0.7)) * 0.08;
	glow += texture(TEXTURE, UV + vec2( px.x * 0.7, -px.y * 0.7)) * 0.08;
	glow += texture(TEXTURE, UV + vec2(-px.x * 0.7, -px.y * 0.7)) * 0.08;
	glow += texture(TEXTURE, UV + vec2( px.x * 2.0,  0.0)) * 0.07;
	glow += texture(TEXTURE, UV + vec2(-px.x * 2.0,  0.0)) * 0.07;
	glow += texture(TEXTURE, UV + vec2( 0.0,  px.y * 2.0)) * 0.07;
	glow += texture(TEXTURE, UV + vec2( 0.0, -px.y * 2.0)) * 0.07;

	vec3 col = base.rgb + glow.rgb * bloom_intensity;
	float a = clamp(max(base.a, glow.a * bloom_intensity), 0.0, 1.0);
	COLOR = vec4(col, a);
}
