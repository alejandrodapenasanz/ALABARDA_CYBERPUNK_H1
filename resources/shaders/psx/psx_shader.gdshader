// D-053/D-054 · psx_shader: PSX material, opaque, one side. See psx_common.gdshaderinc.
shader_type spatial;
render_mode vertex_lighting, cull_back, diffuse_lambert, specular_disabled;
#include "res://resources/shaders/psx/psx_common.gdshaderinc"
