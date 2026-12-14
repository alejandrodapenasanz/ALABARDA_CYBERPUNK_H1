shader_type canvas_item;
// D-076 · CRT look for the cyborg damage HUD. The HUD is drawn at low resolution (CyborgDamageFx.PIXEL)
// in a transparent SubViewport and shown full screen with nearest filtering, so every element is made of
// fat pixels; this shader adds the vintage monitor on top: per-pixel scanlines, RGB split, phosphor glow,
// flicker and row tearing when a hit lands. The viewport texture is premultiplied alpha.
render_mode blend_premul_alpha;

uniform float aberration = 1.0;  // RGB split, in source pixels
uniform float scanlines = 0.32;  // darkening of the lower half of every source pixel row
uniform float glow = 0.5;        // phosphor bleed around lit pixels
uniform float glitch = 0.0;      // 0..1, a hit just landed
uniform float danger = 0.0;      // 0..1, health is critical

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
    vec2 px = TEXTURE_PIXEL_SIZE;
    vec2 uv = UV;
    float tick = floor(TIME * 24.0);
    // Row tearing: a few rows slide sideways on hits (and now and then while critical).
    float row = floor(uv.y / px.y / 2.0);
    float tear = max(glitch, danger * 0.2);
    if (hash(vec2(row, tick)) > 1.0 - tear * 0.3) {
        uv.x += (hash(vec2(tick, row)) - 0.5) * px.x * 18.0 * tear;
    }
    vec4 c = texture(TEXTURE, uv);
    vec2 shift = vec2(px.x * aberration * (1.0 + glitch * 2.0), 0.0);
    vec4 cr = texture(TEXTURE, uv + shift);
    vec4 cb = texture(TEXTURE, uv - shift);
    vec3 rgb = vec3(cr.r, c.g, cb.b);
    float a = max(c.a, max(cr.a, cb.a) * 0.8);
    // Phosphor glow from the neighbours.
    vec4 g = texture(TEXTURE, uv + vec2(px.x, 0.0)) + texture(TEXTURE, uv - vec2(px.x, 0.0))
            + texture(TEXTURE, uv + vec2(0.0, px.y)) + texture(TEXTURE, uv - vec2(0.0, px.y))
            + texture(TEXTURE, uv + vec2(px.x * 2.0, 0.0)) + texture(TEXTURE, uv - vec2(px.x * 2.0, 0.0));
    g /= 6.0;
    rgb += g.rgb * glow * (1.0 - c.a);
    a = max(a, g.a * glow * 0.6);
    // Scanlines on the pixel grid and a light flicker.
    if (fract(uv.y / px.y) > 0.5) {
        rgb *= 1.0 - scanlines;
    }
    rgb *= 0.92 + 0.08 * hash(vec2(tick, 3.0));
    COLOR = vec4(rgb, a);
}
