shader_type canvas_item;
// AAA Screen-Space Compositor (port 1:1 từ Animation - v2.html v1.4 Part 5/10).
// Hỗ trợ đủ 7 chế độ biến dạng không gian:
//   0 = Passthrough
//   1 = SplitScreen (tách đôi màn hình + trượt 2 nửa)
//   2 = BlackHoleWarp (hố đen hút 11 vòng xoáy)
//   3 = SpiralRip (xoáy rách 9 lớp)
//   4 = LocalTwist (xoáy cục bộ quanh tâm)
//   5 = MultiDirRip (xé không gian đa hướng)
//   6 = TimeFreeze (đóng băng thời không)
// Cộng thêm: Impact Frame 3 pha (B&W -> Difference Invert -> Whiteout),
// Manga Speedlines, True RGB Chromatic Aberration, Letterbox.
// Được giới hạn vùng arena_clip_y (mặc định 0.66) để KHÔNG làm méo hay che khuất lá bài & HUD!

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear_mipmap;

uniform int mode = 0;
uniform vec2 center_uv = vec2(0.68, 0.42);
uniform float angle = 0.0;
uniform float strength = 0.0;
uniform float spin_angle = 0.0;
uniform float twist_radius = 0.22;
uniform float spin_dir = 1.0;
uniform int rip_dirs = 6;
uniform float time_freeze_amt = 0.0;

uniform vec4 core_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 edge_color : source_color = vec4(0.22, 0.74, 0.97, 1.0);
uniform vec4 accent_color : source_color = vec4(0.66, 0.36, 0.98, 1.0);

uniform float chromatic_pulse = 0.0;
uniform float impact_phase = 0.0;
uniform float speedlines_amt = 0.0;
uniform float letterbox_ratio = 0.0;
uniform float arena_clip_y = 0.67;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px_size = SCREEN_PIXEL_SIZE;
	float aspect = px_size.y / max(px_size.x, 0.00001);

	// Giữ sạch vùng lá bài bên dưới (trên arena_clip_y mới áp biến dạng màn hình)
	float arena_mask = smoothstep(arena_clip_y + 0.04, arena_clip_y - 0.03, uv.y);

	vec2 sample_uv = uv;
	vec3 additive_glow = vec3(0.0);
	float dark_mask = 0.0;

	if (mode == 1 && strength > 0.001) {
		vec2 d = uv - center_uv;
		vec2 d_corr = vec2(d.x * aspect, d.y);
		vec2 dir = vec2(cos(angle), sin(angle));
		vec2 nrm = vec2(-dir.y, dir.x);
		float dist = dot(d_corr, nrm);
		float side = dist >= 0.0 ? 1.0 : -1.0;
		float shift_uv = (strength * 0.034) * arena_mask;
		vec2 slide = vec2(dir.x / aspect, dir.y) * (side * shift_uv * 1.15);
		vec2 spread = vec2(nrm.x / aspect, nrm.y) * (side * shift_uv * 0.42);
		sample_uv = clamp(uv - slide - spread, vec2(0.001), vec2(0.999));

		float ad = abs(dist);
		float seam_core = smoothstep(0.012 * (0.4 + strength * 0.8), 0.0, ad);
		float seam_edge = smoothstep(0.048 * (0.4 + strength * 0.8), 0.0, ad);
		additive_glow += (edge_color.rgb * seam_edge * 0.95 + core_color.rgb * seam_core * 1.35) * arena_mask;
	}
	else if (mode == 2 && strength > 0.001) {
		vec2 d = uv - center_uv;
		vec2 d_corr = vec2(d.x * aspect, d.y);
		float r = length(d_corr);
		float max_r = 0.56;
		if (r < max_r) {
			float norm_r = r / max_r;
			float pull = pow(1.0 - norm_r, 1.75) * strength * arena_mask;
			float swirl = pull * 3.8 + spin_angle * 0.35 * (1.0 - norm_r);
			float ca = cos(swirl);
			float sa = sin(swirl);
			vec2 rot_d = vec2(d_corr.x * ca - d_corr.y * sa, d_corr.x * sa + d_corr.y * ca);
			rot_d *= mix(1.0, 0.32, pull * 0.65);
			sample_uv = clamp(center_uv + vec2(rot_d.x / aspect, rot_d.y), vec2(0.001), vec2(0.999));

			float horizon = smoothstep(0.11 * (0.6 + strength * 0.4), 0.03, r);
			dark_mask = horizon * 0.94 * arena_mask;
			float rim = smoothstep(0.16, 0.085, r) * smoothstep(0.035, 0.085, r);
			float rings = 0.5 + 0.5 * sin(r * 110.0 - spin_angle * 5.0);
			additive_glow += (edge_color.rgb * (rim * 1.45 + rings * pull * 0.48) + core_color.rgb * rim * 0.72) * arena_mask;
		}
	}
	else if (mode == 3 && strength > 0.001) {
		vec2 d = uv - center_uv;
		vec2 d_corr = vec2(d.x * aspect, d.y);
		float r = length(d_corr);
		float max_r = 0.65;
		if (r < max_r) {
			float norm_r = r / max_r;
			float band = floor(norm_r * 9.0);
			float band_phase = mod(band, 2.0) * 2.0 - 1.0;
			float twist = (1.0 - norm_r) * strength * (2.6 * band_phase) + spin_angle * 0.25 * band_phase;
			twist *= arena_mask;
			float ca = cos(twist);
			float sa = sin(twist);
			vec2 rot_d = vec2(d_corr.x * ca - d_corr.y * sa, d_corr.x * sa + d_corr.y * ca);
			sample_uv = clamp(center_uv + vec2(rot_d.x / aspect, rot_d.y), vec2(0.001), vec2(0.999));

			float edge_line = abs(fract(norm_r * 9.0) - 0.5);
			float tear_glow = smoothstep(0.12, 0.0, edge_line) * (1.0 - norm_r) * strength;
			additive_glow += (mix(edge_color.rgb, accent_color.rgb, norm_r) * tear_glow * 1.25 + core_color.rgb * tear_glow * 0.55) * arena_mask;
		}
	}
	else if (mode == 4 && strength > 0.001) {
		// LocalTwist: xoáy cục bộ quanh tâm
		vec2 d = uv - center_uv;
		vec2 d_corr = vec2(d.x * aspect, d.y);
		float r = length(d_corr);
		float max_r = max(0.08, twist_radius);
		if (r < max_r) {
			float f = pow(1.0 - r / max_r, 1.5) * strength * arena_mask;
			float ang = f * 4.5 * spin_dir + spin_angle * 0.4 * f;
			float ca = cos(ang);
			float sa = sin(ang);
			vec2 rot_d = vec2(d_corr.x * ca - d_corr.y * sa, d_corr.x * sa + d_corr.y * ca);
			sample_uv = clamp(center_uv + vec2(rot_d.x / aspect, rot_d.y), vec2(0.001), vec2(0.999));
			float ring_g = smoothstep(0.04, 0.0, abs(r - max_r * 0.55)) * strength;
			additive_glow += edge_color.rgb * (ring_g * 0.95 + f * 0.35) * arena_mask;
		}
	}
	else if (mode == 5 && strength > 0.001) {
		// MultiDirRip: xé không gian nhiều múi tỏa tâm
		vec2 d = uv - center_uv;
		vec2 d_corr = vec2(d.x * aspect, d.y);
		float r = length(d_corr);
		float theta = atan(d_corr.y, d_corr.x);
		float sector = floor((theta + 3.14159265) / (6.2831853 / float(max(3, rip_dirs))));
		float s_dir = mod(sector, 2.0) * 2.0 - 1.0;
		float push = strength * 0.026 * s_dir * smoothstep(0.68, 0.05, r) * arena_mask;
		vec2 rad = normalize(d_corr + vec2(0.0001));
		sample_uv = clamp(uv - vec2(rad.x / aspect, rad.y) * push, vec2(0.001), vec2(0.999));
		float seam = abs(sin(theta * float(max(3, rip_dirs)) * 0.5));
		float glow = smoothstep(0.08, 0.0, seam) * smoothstep(0.65, 0.04, r) * strength;
		additive_glow += (edge_color.rgb * glow * 1.15 + core_color.rgb * glow * 0.65) * arena_mask;
	}

	// True RGB Chromatic Aberration (chỉ tác động vùng chiến trường)
	float ca_amt = (chromatic_pulse * 0.011 + (mode > 0 ? strength * 0.004 : 0.0)) * arena_mask;
	vec3 col;
	if (ca_amt > 0.0004) {
		vec2 ca_dir = normalize(uv - center_uv + vec2(0.0001)) * ca_amt;
		float r_ch = texture(screen_tex, clamp(sample_uv + ca_dir, vec2(0.001), vec2(0.999))).r;
		float g_ch = texture(screen_tex, sample_uv).g;
		float b_ch = texture(screen_tex, clamp(sample_uv - ca_dir, vec2(0.001), vec2(0.999))).b;
		col = vec3(r_ch, g_ch, b_ch);
	} else {
		col = texture(screen_tex, sample_uv).rgb;
	}

	col = mix(col, vec3(0.01, 0.015, 0.04), dark_mask);
	col += additive_glow;

	// TimeFreeze tint (đóng băng thời không xanh-bạc lạnh)
	if (time_freeze_amt > 0.01) {
		float gray = dot(col, vec3(0.299, 0.587, 0.114));
		vec3 frozen = mix(vec3(gray), vec3(gray * 0.72, gray * 0.88, gray * 1.18), 0.75);
		col = mix(col, frozen, time_freeze_amt * 0.78 * arena_mask);
	}

	// Manga Speedlines quanh mép chiến trường
	if (speedlines_amt > 0.01 && arena_mask > 0.02) {
		vec2 sd = uv - center_uv;
		vec2 sd_c = vec2(sd.x * aspect, sd.y);
		float sr = length(sd_c);
		float sang = atan(sd_c.y, sd_c.x);
		float rays = pow(max(0.0, sin(sang * 46.0 + spin_angle * 12.0)), 6.0);
		float outer = smoothstep(0.22, 0.62, sr);
		col += mix(core_color.rgb, edge_color.rgb, 0.45) * rays * outer * speedlines_amt * 0.55 * arena_mask;
	}

	// Impact Frame 3 pha (Sakuga):
	// Phase 1 (0..1): Trắng-đen tương phản cực đại
	// Phase 2 (1..2): Đảo màu difference + Manga Speedlines
	// Phase 3 (2..3): Chớp trắng lóa thu về
	if (impact_phase > 0.01 && arena_mask > 0.02) {
		if (impact_phase < 1.0) {
			float lum = dot(col, vec3(0.299, 0.587, 0.114));
			vec3 bw = vec3(step(0.26, lum));
			col = mix(col, bw, clamp(impact_phase, 0.0, 1.0) * 0.88 * arena_mask);
		} else if (impact_phase < 2.0) {
			vec3 inv = abs(vec3(1.0) - col);
			col = mix(col, inv, 0.86 * arena_mask);
		} else {
			float f = clamp(3.0 - impact_phase, 0.0, 1.0);
			col = mix(col, vec3(1.0), f * 0.65 * arena_mask);
		}
	}

	// Letterbox điện ảnh trên đỉnh (chỉ che dải trên cùng, không che lá bài dưới)
	if (letterbox_ratio > 0.001 && uv.y < letterbox_ratio) {
		col = mix(col, vec3(0.01, 0.015, 0.025), 0.92);
	}

	COLOR = vec4(col, 1.0);
}
