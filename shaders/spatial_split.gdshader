shader_type canvas_item;
// Godot 4 Screen-Space Spatial Split & Chromatic Aberration VFX Shader
// Ported from Mèo Kiếm Sĩ Rừng Trúc Chibi VFX Workbench (5.2 Art/VFX).
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform vec2 target_uv = vec2(0.68, 0.48);
uniform float cut_angle = -0.32;
uniform float distortion_strength = 0.0;
uniform float chromatic_offset = 0.004;
uniform vec4 core_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 edge_color : source_color = vec4(0.22, 0.74, 0.97, 1.0);
uniform vec4 accent_color : source_color = vec4(0.51, 0.55, 0.97, 1.0);

void fragment() {
	if (distortion_strength <= 0.0005) {
		COLOR = vec4(0.0, 0.0, 0.0, 0.0);
	} else {
		vec2 dir = vec2(cos(cut_angle), sin(cut_angle));
		vec2 normal = vec2(-dir.y, dir.x);
		float dist = dot(SCREEN_UV - target_uv, normal);
		float side = sign(dist);
		vec2 shifted = clamp(SCREEN_UV + dir * side * distortion_strength + normal * side * (distortion_strength * 0.25), vec2(0.001), vec2(0.999));
		float co = chromatic_offset * min(1.0, distortion_strength * 35.0);
		float r = texture(screen_texture, clamp(shifted + vec2(co, 0.0), vec2(0.001), vec2(0.999))).r;
		float g = texture(screen_texture, shifted).g;
		float b = texture(screen_texture, clamp(shifted - vec2(co, 0.0), vec2(0.001), vec2(0.999))).b;
		vec3 col = vec3(r, g, b);
		float edge = smoothstep(0.022, 0.0, abs(dist));
		float core = smoothstep(0.006, 0.0, abs(dist));
		col = mix(col, core_color.rgb, core * min(1.0, distortion_strength * 40.0));
		col += mix(edge_color.rgb, accent_color.rgb, 0.38) * edge * 0.85 * min(1.0, distortion_strength * 35.0);
		COLOR = vec4(col, 1.0);
	}
}
