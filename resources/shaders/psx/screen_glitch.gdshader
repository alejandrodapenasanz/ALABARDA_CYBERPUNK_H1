shader_type canvas_item;
// D-079 · The cyborg's vision fails as health drops: full-screen glitch over the 3D view (the HUD text and
// crosshair are drawn after it, so they stay readable). Driven by CyborgDamageFx:
// - intensity (0 at 50 % health .. 1 at 0 %): glitch events get more frequent and stronger;
// - burst (0..1): a short spike right after every hit, whatever the health.
// An event lasts one tick (1/14 s): horizontal slices jump sideways, RGB splits, a few slices drop to red
// and the picture dims a little. Between events a faint RGB split and a rolling dark band stay on while
// health is low. Brightness changes are kept small (photosensitivity) and the whole effect can be turned
// off in Esc -> OPTIONS -> SCREEN GLITCH.

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform float intensity : hint_range(0.0, 1.0) = 0.0;
uniform float burst : hint_range(0.0, 1.0) = 0.0;

const float TICKS_PER_S = 14.0;

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
    vec2 uv = SCREEN_UV;
    float tick = floor(TIME * TICKS_PER_S);
    float level = max(intensity, burst);
    // Is this tick a glitch event? Always during a burst; with low health, more often the lower it is.
    float chance = burst > 0.05 ? 1.0 : 0.04 + 0.5 * pow(intensity, 1.5);
    float event = step(hash(vec2(tick, 1.7)), chance) * step(0.001, level);
    // Slices of random height jump sideways.
    float slices = mix(6.0, 30.0, hash(vec2(tick, 4.1)));
    float slice = floor(uv.y * slices);
    float pick = hash(vec2(slice, tick));
    float jump = pick > 0.62 ? hash(vec2(tick, slice + 9.0)) - 0.5 : 0.0;
    uv.x += jump * 0.09 * level * event;
    // RGB split: faint all the time at low health, wide during an event.
    float split = (0.0015 * intensity + 0.012 * event * level);
    vec3 col;
    col.r = texture(screen_tex, uv + vec2(split, 0.0)).r;
    col.g = texture(screen_tex, uv).g;
    col.b = texture(screen_tex, uv - vec2(split, 0.0)).b;
    // A few slices drop to the red of the HUD.
    if (event > 0.0 && pick > 0.94) {
        float lum = dot(col, vec3(0.3, 0.59, 0.11));
        col = mix(col, vec3(lum * 1.6 + 0.08, lum * 0.25, lum * 0.22), 0.7 * level);
    }
    // Rolling dark band (bad signal) while health is low.
    float roll = fract(SCREEN_UV.y * 0.8 - TIME * 0.22);
    col *= 1.0 - 0.18 * intensity * smoothstep(0.88, 1.0, roll);
    // Light flicker on events (kept small).
    col *= 1.0 - event * level * 0.22 * hash(vec2(tick, 2.3));
    COLOR = vec4(col, 1.0);
}
