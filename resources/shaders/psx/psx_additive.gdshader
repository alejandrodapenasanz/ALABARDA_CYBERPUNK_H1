// D-053 · PSX material adding its light to what is behind. See psx_common.gdshaderinc.
shader_type spatial;
render_mode vertex_lighting, blend_add, depth_draw_never, cull_disabled, unshaded;
#define PSX_ALPHA
#include "res://resources/shaders/psx/psx_common.gdshaderinc"
