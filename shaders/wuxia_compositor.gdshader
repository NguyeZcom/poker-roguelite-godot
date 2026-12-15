shader_type canvas_item;
// Godot 4 Screen-Space Compositor — Port 1:1 từ HTML VFX Workbench (dòng 2456-2640).
// Hỗ trợ đủ 4 chế độ biến dạng màn hình thật trên screen_texture:
//   mode 0 = Idle (passthrough)
//   mode 1 = SplitScreen (cắt đôi & trượt màn hình)
//   mode 2 = BlackHoleWarp (11 vòng xoắn hút hố đen + lõi đen viền phát sáng)
//   mode 3 = SpiralRip (9 tầng cung tròn xoay ngược chiều xé màn + viền cung sáng)
// Kèm RGB Chromatic Aberration, Impact Frame đen-trắng ngược sáng & Letterbox điện ảnh.

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform int mode = 0;
uniform vec2 target_uv = vec2(0.68, 0.45);
uniform float cut_angle = -0.32;
uniform float strength = 0.0;
uniform float spin = 0.0;
uniform float max_gap_uv = 0.024;
uniform float chromatic_pulse = 0.0;
uniform float impact_invert = 0.0;
uniform float letterbox_uv = 0.0;
uniform float aspect = 1.77778;
uniform vec4 core_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 edge_color : source_color = vec4(0.22, 0.74, 0.97, 1.0);
uniform vec4 accent_color : source_color = vec4(0.51, 0.55, 0.97, 1.0);

vec2 to_aspect(vec2 d) {
	return vec2(d.x * aspect, d.y);
}

vec2 from_aspect(vec2 d) {
	return vec2(d.x / aspect, d.y);
}

vec2 rot2(vec2 v, float a) {
	float c = cos(a);
	float s = sin(a);
	return vec2(v.x * c - v.y * s, v.x * s + v.y * c);
}

void fragment() {
	// Letterbox điện ảnh trên/dưới
	if (letterbox_uv > 0.001 && (SCREEN_UV.y < letterbox_uv || SCREEN_UV.y > 1.0 - letterbox_uv)) {
		COLOR = vec4(0.005, 0.008, 0.02, 1.0);
	} else if (mode == 0 && chromatic_pulse <= 0.005 && impact_invert <= 0.005) {
		COLOR = vec4(0.0, 0.0, 0.0, 0.0);
	} else {
		vec2 sample_uv = SCREEN_UV;
		vec3 overlay_add = vec3(0.0);
		float overlay_mix = 0.0;
		vec3 overlay_col = vec3(0.0);
		bool dark_gap = false;

		if (mode == 1 && strength > 0.005) {
			// --- MODE 1: drawSplitScreen (dòng 2456 HTML) ---
			vec2 dir = vec2(cos(cut_angle), sin(cut_angle));
			vec2 normal = vec2(-dir.y, dir.x);
			vec2 rel = to_aspect(SCREEN_UV - target_uv);
			float dist = dot(rel, normal);
			float side = dist >= 0.0 ? 1.0 : -1.0;
			float slide = strength * max_gap_uv;
			vec2 shift_a = (dir * (slide * 0.85) + normal * (slide * 0.32)) * side;
			if (abs(dist) < slide * 0.28) {
				dark_gap = true;
			} else {
				sample_uv = SCREEN_UV - from_aspect(shift_a);
			}
			float edge_glow = smoothstep(0.022, 0.0, abs(dist));
			float core_glow = smoothstep(0.005, 0.0, abs(dist));
			overlay_add += mix(edge_color.rgb, accent_color.rgb, 0.35) * edge_glow * 0.85 * min(1.0, strength);
			overlay_add += core_color.rgb * core_glow * min(1.0, strength);
		} else if (mode == 2 && strength > 0.005) {
			// --- MODE 2: drawBlackHoleWarp (11 vòng xoắn hút, dòng 2475 HTML) ---
			vec2 rel = to_aspect(SCREEN_UV - target_uv);
			float dist = length(rel);
			float max_r = 0.34;
			if (dist < max_r) {
				float ratio = clamp(dist / max_r, 0.0, 1.0);
				// Lượng tử hóa 11 vòng giống hệt HTML
				float ring_ratio = ceil(ratio * 11.0) / 11.0;
				float twist = strength * (1.3 - ring_ratio) * 1.9 + spin * 0.12;
				float shrink = max(0.35, 1.0 - strength * (1.0 - ring_ratio) * 0.30);
				vec2 warped = rot2(rel, -twist) / shrink;
				sample_uv = target_uv + from_aspect(warped);
			}
			// Lõi đen đặc + quầng chuyển core -> edge (dòng 2494-2504 HTML)
			float core_r = 0.075 * strength;
			float outer_r = core_r * 3.2;
			if (dist < outer_r) {
				float t = clamp(dist / outer_r, 0.0, 1.0);
				if (t < 0.44) {
					overlay_mix = 1.0;
					overlay_col = vec3(0.0, 0.0, 0.0);
				} else if (t < 0.64) {
					float k = (t - 0.44) / 0.20;
					overlay_mix = 1.0;
					overlay_col = mix(vec3(0.0), core_color.rgb, k);
				} else if (t < 0.82) {
					float k = (t - 0.64) / 0.18;
					overlay_mix = mix(1.0, 0.85, k);
					overlay_col = mix(core_color.rgb, edge_color.rgb, k);
				} else {
					float k = (t - 0.82) / 0.18;
					overlay_mix = (1.0 - k) * 0.85;
					overlay_col = edge_color.rgb;
				}
			}
		} else if (mode == 3 && strength > 0.005) {
			// --- MODE 3: drawSpiralRip (9 tầng cung tròn xoay ngược chiều, dòng 2532 HTML) ---
			vec2 rel = to_aspect(SCREEN_UV - target_uv);
			float dist = length(rel);
			float max_r = 0.56;
			if (dist < max_r) {
				float ang = atan(rel.y, rel.x);
				float layer_f = floor((1.0 - dist / max_r) * 9.0);
				int layer_i = int(clamp(layer_f, 0.0, 8.0));
				float start_a = spin + float(layer_i) * 0.72;
				float rel_a = mod(ang - start_a + 6.2831853, 6.2831853);
				if (rel_a < 4.46) {
					float sign_l = (layer_i % 2 == 0) ? 1.0 : -1.0;
					float angle_off = strength * sign_l * 0.50;
					sample_uv = target_uv + from_aspect(rot2(rel, -angle_off));
					// Viền cung sáng tại mép mỗi tầng
					float layer_r = max_r * (1.0 - float(layer_i) / 9.0);
					float rim = smoothstep(0.011, 0.0, abs(dist - layer_r));
					if (rel_a < 4.02) {
						vec3 rim_col = (layer_i % 2 == 0) ? core_color.rgb : edge_color.rgb;
						overlay_add += rim_col * rim * strength * 0.95;
					}
				}
			}
		}

		vec3 col;
		if (dark_gap) {
			col = vec3(0.004, 0.008, 0.024);
		} else {
			vec2 clamped_uv = clamp(sample_uv, vec2(0.001), vec2(0.999));
			if (chromatic_pulse > 0.01) {
				float co = chromatic_pulse * 0.0055;
				float r = texture(screen_texture, clamp(clamped_uv + vec2(co, 0.0), vec2(0.001), vec2(0.999))).r;
				float g = texture(screen_texture, clamped_uv).g;
				float b = texture(screen_texture, clamp(clamped_uv - vec2(co, 0.0), vec2(0.001), vec2(0.999))).b;
				col = vec3(r, g, b);
			} else {
				col = texture(screen_texture, clamped_uv).rgb;
			}
		}

		col = mix(col, overlay_col, overlay_mix);
		col += overlay_add;

		// Impact Frame ngược sáng đen-trắng tương phản cao (2-3 frame khi Đại Nổ)
		if (impact_invert > 0.01) {
			float lum = dot(col, vec3(0.299, 0.587, 0.114));
			vec3 bw = lum > 0.42 ? vec3(0.02, 0.02, 0.04) : vec3(0.98, 0.98, 1.0);
			col = mix(col, bw, impact_invert * 0.92);
		}

		COLOR = vec4(col, 1.0);
	}
}
