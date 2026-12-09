// D-053 · PSX screen effect (chunky pixels, 15-bit color, 4x4 dither, grain, vignette).
// ALABARDA's own implementation of the parameters documented by "PSX - Godot Shader" (Francisco
// Cidade, CC0); the pack's original file can replace this one, the uniform names are the same.
// Use on a full-rect ColorRect in a CanvasLayer drawn below the HUD.
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform float screen_amount : hint_range(0.0, 1.0) = 1.0;
uniform float screen_pixel_size : hint_range(1.0, 8.0) = 2.5;
uniform float screen_color_bits : hint_range(1.0, 8.0) = 6.0;
uniform float screen_dither : hint_range(0.0, 1.0) = 0.3;
uniform float grain : hint_range(0.0, 0.3) = 0.07;
uniform float vignette : hint_range(0.0, 1.0) = 0.2;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 size = max(screen_pixel_size, 1.0) * SCREEN_PIXEL_SIZE;
	vec2 cell = floor(SCREEN_UV / size);
	vec2 centre = (cell + 0.5) * size;
	vec3 original = texture(screen_tex, SCREEN_UV).rgb;
	vec3 color = texture(screen_tex, centre).rgb;
	if (screen_color_bits < 8.0) {
		const float bayer[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
		ivec2 b = ivec2(mod(cell, 4.0));
		float threshold = (bayer[b.y * 4 + b.x] + 0.5) / 16.0 - 0.5;
		float levels = exp2(screen_color_bits) - 1.0;
		color = floor(color * levels + 0.5 + threshold * screen_dither) / levels;
	}
	color += (hash(cell + fract(TIME) * 61.0) - 0.5) * grain;
	vec2 d = SCREEN_UV - 0.5;
	color *= 1.0 - vignette * smoothstep(0.2, 0.75, dot(d, d) * 2.0);
	COLOR = vec4(mix(original, clamp(color, 0.0, 1.0), screen_amount), 1.0);
}
