// D-053 · PSX material blended by the texture alpha. See psx_common.gdshaderinc.
shader_type spatial;
render_mode vertex_lighting, blend_mix, depth_draw_opaque, cull_back, diffuse_lambert, specular_disabled;
#define PSX_ALPHA
#include "res://resources/shaders/psx/psx_common.gdshaderinc"
