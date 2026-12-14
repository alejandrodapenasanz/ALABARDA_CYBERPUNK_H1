// D-068 · Screen effect with pixel size by distance: large pixels near the camera, fine pixels far
// away, so distant rooms keep their detail. ALABARDA's own shader. Drawn by PsxLook on a full-screen
// quad at the START of the transparent pass (render_priority -128): it reads the opaque image and its
// depth, and transparent objects (3D text, flashes, particles, glass) are drawn on top, unpixelated.
// The HUD is a CanvasLayer and is never affected.
shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform float near_pixel : hint_range(1.0, 12.0) = 3.0;  // in real screen pixels
uniform float far_pixel : hint_range(1.0, 12.0) = 1.0;
uniform float near_dist = 4.0;   // metres: closer than this uses near_pixel
uniform float far_dist = 18.0;   // metres: further than this uses far_pixel
uniform float color_bits : hint_range(1.0, 8.0) = 7.0;
uniform float vignette : hint_range(0.0, 1.0) = 0.2;

void vertex() {
	// QuadMesh 1x1: cover the whole screen whatever the camera.
	POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0);
}

float view_distance(vec2 uv, mat4 inv_projection) {
	float depth = texture(depth_tex, uv).r;
	vec4 view = inv_projection * vec4(uv * 2.0 - 1.0, depth * 2.0 - 1.0, 1.0);  // Compatibility: GL depth range
	return -view.z / view.w;
}

void fragment() {
	vec2 texel = 1.0 / VIEWPORT_SIZE;
	// The size is decided once per coarse cell, so a cell never mixes two sizes.
	vec2 coarse = (floor(SCREEN_UV / (near_pixel * texel)) + 0.5) * near_pixel * texel;
	float t = clamp((view_distance(coarse, INV_PROJECTION_MATRIX) - near_dist) / max(far_dist - near_dist, 0.001), 0.0, 1.0);
	float size = max(1.0, round(mix(near_pixel, far_pixel, t)));
	vec2 centre = (floor(SCREEN_UV / (size * texel)) + 0.5) * size * texel;
	vec3 color = texture(screen_tex, centre).rgb;
	if (color_bits < 8.0) {
		float levels = exp2(color_bits) - 1.0;
		color = floor(color * levels + 0.5) / levels;
	}
	vec2 d = SCREEN_UV - 0.5;
	color *= 1.0 - vignette * smoothstep(0.2, 0.75, dot(d, d) * 2.0);
	ALBEDO = color;
}
