// D-053 · PSX material, ALABARDA's own implementation of the parameter set documented in the README
// of "PSX - Godot Shader" (Francisco Cidade, CC0). The pack's shader code was not present in
// assets/SHADER (its files hold other content), so this is written from that documentation only.
// D-054 · Defaults are the psx_shader look (PS1-PS2 middle ground); albedo_tex_smooth is extra.

uniform sampler2D albedo_tex : source_color, filter_nearest_mipmap, repeat_enable, hint_default_white;
// Same texture as albedo_tex with smooth filtering, for texture_filter = Bilinear (PS2-like).
uniform sampler2D albedo_tex_smooth : source_color, filter_linear_mipmap, repeat_enable, hint_default_white;
uniform vec4 albedo_color : source_color = vec4(1.0);
uniform float vertex_color_mix : hint_range(0.0, 1.0) = 0.0;
uniform int texture_filter : hint_enum("Nearest", "N64 3-point", "Bilinear") = 2;
uniform vec2 uv_scale = vec2(1.0);
uniform vec2 uv_offset = vec2(0.0);
uniform vec2 uv_scroll = vec2(0.0);
uniform float affine : hint_range(0.0, 1.0) = 0.0;
uniform float affine_limit : hint_range(0.0, 8.0) = 8.0;
uniform float pixel_size : hint_range(1.0, 8.0) = 2.0;
uniform float snap_strength : hint_range(0.0, 1.0) = 0.25;
uniform float jitter : hint_range(0.0, 4.0) = 0.0;
uniform float jitter_rate : hint_range(1.0, 60.0) = 12.0;
uniform float lit : hint_range(0.0, 1.0) = 1.0;
uniform float glow : hint_range(0.0, 1.0) = 0.0;
uniform sampler2D emission_tex : source_color, filter_nearest_mipmap, repeat_enable, hint_default_black;
uniform float emission_strength : hint_range(0.0, 8.0) = 0.0;
uniform sampler2D matcap_tex : source_color, filter_linear, hint_default_black;
uniform float matcap_amount : hint_range(0.0, 1.0) = 0.0;
uniform int billboard : hint_enum("Off", "Full", "Upright") = 0;
uniform float fog_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec4 fog_color : source_color = vec4(0.05, 0.05, 0.08, 1.0);
uniform float fog_start = 10.0;
uniform float fog_end = 60.0;
uniform float color_bits : hint_range(1.0, 8.0) = 8.0;
uniform float dither_amount : hint_range(0.0, 1.0) = 0.0;
uniform float cutout : hint_range(0.0, 1.0) = 0.0;

varying vec3 affine_uv;   // (uv * w, w): interpolated perspective-correctly, divided = affine uv
varying float fog_factor;
varying vec2 matcap_uv;

float psx_hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void vertex() {
	if (billboard == 1) {
		MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
		MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
	} else if (billboard == 2) {
		vec3 up = vec3(0.0, 1.0, 0.0);
		vec3 right = normalize(cross(up, INV_VIEW_MATRIX[2].xyz));
		vec3 back = normalize(cross(right, up));
		MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(right, 0.0), vec4(up, 0.0), vec4(back, 0.0), MODEL_MATRIX[3]);
		MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
	}
	vec2 uv = UV * uv_scale + uv_offset + uv_scroll * TIME;
	UV = uv;
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec4 clip = PROJECTION_MATRIX * view;
	// Snap to the console pixel grid (plus optional jitter) in screen space.
	vec2 grid = VIEWPORT_SIZE / max(pixel_size, 1.0);
	vec2 ndc = clip.xy / clip.w;
	vec2 snapped = round(ndc * grid * 0.5) / (grid * 0.5);
	if (jitter > 0.0) {
		float tick = floor(TIME * jitter_rate);
		vec2 seed = VERTEX.xy * 17.0 + VERTEX.z * 31.0 + tick;
		snapped += (vec2(psx_hash(seed), psx_hash(seed + 7.31)) - 0.5) * 2.0 * jitter / (grid * 0.5);
	}
	ndc = mix(ndc, snapped, snap_strength);
	POSITION = vec4(ndc * clip.w, clip.z, clip.w);
	affine_uv = vec3(uv * clip.w, clip.w);
	float distance = length(view.xyz);
	fog_factor = fog_amount * clamp((distance - fog_start) / max(fog_end - fog_start, 0.001), 0.0, 1.0);
	vec3 n = normalize(MODELVIEW_NORMAL_MATRIX * NORMAL);
	matcap_uv = vec2(n.x, -n.y) * 0.5 + 0.5;
}

vec4 psx_sample(vec2 uv) {
	if (texture_filter == 0) {
		return texture(albedo_tex, uv);
	}
	if (texture_filter == 2) {
		return texture(albedo_tex_smooth, uv);
	}
	// N64 three-point filter on hard texels.
	vec2 size = vec2(textureSize(albedo_tex, 0));
	vec2 texel = uv * size - 0.5;
	vec2 f = fract(texel);
	vec2 base = (floor(texel) + 0.5) / size;
	vec2 step_uv = 1.0 / size;
	vec2 corner = f.x + f.y > 1.0 ? vec2(1.0) : vec2(0.0);
	vec4 a = texture(albedo_tex, base + corner * step_uv);
	vec4 b = texture(albedo_tex, base + vec2(1.0 - corner.x, corner.y) * step_uv);
	vec4 c = texture(albedo_tex, base + vec2(corner.x, 1.0 - corner.y) * step_uv);
	vec2 d = abs(f - corner);
	return a + d.x * (b - a) + d.y * (c - a);
}

vec3 psx_quantize(vec3 color, vec2 frag) {
	float levels = exp2(color_bits) - 1.0;
	if (color_bits >= 8.0) {
		return color;
	}
	const float bayer[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	ivec2 cell = ivec2(mod(floor(frag / max(pixel_size, 1.0)), 4.0));
	float threshold = (bayer[cell.y * 4 + cell.x] + 0.5) / 16.0 - 0.5;
	return floor(color * levels + 0.5 + threshold * dither_amount) / levels;
}

void fragment() {
	vec2 affine_coord = affine_uv.xy / affine_uv.z;
	vec2 delta = affine_coord - UV;
	float len = length(delta);
	if (len > affine_limit && affine_limit < 8.0) {
		delta *= affine_limit / len;
	}
	vec2 uv = UV + delta * affine;
	vec4 texel = psx_sample(uv);
	vec4 color = texel * albedo_color * mix(vec4(1.0), COLOR, vertex_color_mix);
	if (color.a < cutout) {
		discard;
	}
	vec3 surface = clamp(psx_quantize(color.rgb, FRAGCOORD.xy), 0.0, 1.0);
	vec3 metal = texture(matcap_tex, matcap_uv).rgb * surface;
	ALBEDO = surface * lit * (1.0 - matcap_amount);
	EMISSION = surface * (glow + (1.0 - lit)) * (1.0 - matcap_amount) + metal * matcap_amount
			+ texture(emission_tex, uv).rgb * emission_strength;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
	#ifdef PSX_ALPHA
	ALPHA = color.a;
	#endif
	FOG = vec4(fog_color.rgb, fog_factor);
}
