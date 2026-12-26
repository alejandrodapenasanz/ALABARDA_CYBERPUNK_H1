shader_type spatial;
// D-091 · Dead Eye target outline: inverted hull drawn as GeometryInstance3D.material_overlay on the
// enemy greybox meshes. Grows each vertex away from the mesh centre (box meshes are centred on their
// own node, so corners stay closed) by a width that follows the camera distance, so the white rim
// keeps a similar screen thickness near and far. Normal depth test: walls hide it (no wallhack).
render_mode unshaded, cull_front, shadows_disabled, depth_draw_opaque, fog_disabled;

uniform vec4 outline_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
// Metres of growth per metre of camera distance, clamped to [min_width, max_width].
uniform float width_per_metre = 0.006;
uniform float min_width = 0.018;
uniform float max_width = 0.12;

void vertex() {
	float distance = max(-(MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).z, 0.1);
	float width = clamp(distance * width_per_metre, min_width, max_width);
	vec3 away = length(VERTEX) > 0.0001 ? normalize(VERTEX) : NORMAL;
	VERTEX += away * width;
}

void fragment() {
	ALBEDO = outline_color.rgb;
}
