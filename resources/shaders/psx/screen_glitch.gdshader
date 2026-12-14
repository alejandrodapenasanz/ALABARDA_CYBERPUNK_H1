shader_type canvas_item;
// D-079/D-080 · The cyborg's vision fails: full-screen glitch over the 3D view (the HUD text and crosshair
// are drawn after it, so they stay readable). Driven by CyborgDamageFx:
// - burst (0..1) + hit_seed: ONE strong glitch right after every hit, whatever the health (a fixed
//   pattern per hit, so it reads as a single glitch, not a flurry);
// - intensity (0 at 50 % health .. 1 at 0 %): a PERMANENT glitch below 50 % that makes the view harder
//   to read the lower the health: slices always jittering, RGB split, static, broken blocks, a rolling
//   dark band and a washed-out picture; plus stronger glitch events now and then.
// Brightness changes are kept moderate (photosensitivity) and the whole effect can be turned off in
// Esc -> OPTIONS -> SCREEN GLITCH.

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform float intensity : hint_range(0.0, 1.0) = 0.0;
uniform float burst : hint_range(0.0, 1.0) = 0.0;
uniform float hit_seed = 0.0;

const float TICKS_PER_S = 14.0;

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
    vec2 uv = SCREEN_UV;
    float tick = floor(TIME * TICKS_PER_S);
    float i = intensity;
    // Stronger events on top of the permanent glitch, more often the lower the health.
    float event = step(hash(vec2(tick, 1.7)), 0.1 + 0.45 * i) * step(0.001, i);
    float strength = max(i * (0.45 + 0.55 * event), burst);

    // Permanent jitter (re-rolled every tick): a share of the slices slide sideways.
    float slices = mix(8.0, 34.0, hash(vec2(tick, 4.1)));
    float slice = floor(uv.y * slices);
    float pick = hash(vec2(slice, tick));
    float share = 0.12 + 0.5 * i;
    float jump = pick > 1.0 - share ? hash(vec2(tick, slice + 9.0)) - 0.5 : 0.0;
    uv.x += jump * (0.03 + 0.1 * i) * (0.25 + 0.75 * i) * step(0.001, i) * (0.6 + 0.8 * event);

    // The hit glitch: one fixed pattern per hit (hit_seed), big slices thrown sideways.
    float hit_slices = mix(5.0, 12.0, hash(vec2(hit_seed, 3.3)));
    float hit_slice = floor(SCREEN_UV.y * hit_slices);
    float hit_pick = hash(vec2(hit_slice, hit_seed));
    if (hit_pick > 0.45) {
        uv.x += (hash(vec2(hit_seed, hit_slice + 5.0)) - 0.5) * 0.14 * burst;
    }
    // A rare vertical roll when the view is badly damaged.
    if (i > 0.6 && hash(vec2(tick, 8.8)) > 0.93) {
        uv.y = fract(uv.y + (hash(vec2(tick, 6.6)) - 0.5) * 0.08 * i);
    }

    // RGB split: always on below 50 %, wide on events and hits.
    float split = (0.0015 + 0.003 * i) * step(0.001, i) + 0.012 * i * event + 0.014 * burst;
    vec3 col;
    col.r = texture(screen_tex, uv + vec2(split, 0.0)).r;
    col.g = texture(screen_tex, uv).g;
    col.b = texture(screen_tex, uv - vec2(split, 0.0)).b;

    // Broken blocks: little rectangles drop to the HUD red or to black.
    vec2 block = floor(SCREEN_UV * vec2(24.0, 18.0));
    float b = hash(block + vec2(tick * 0.37, hit_seed));
    float broken = 0.02 + 0.16 * i * i + 0.08 * burst;
    if (b > 1.0 - broken * step(0.001, strength)) {
        float lum = dot(col, vec3(0.3, 0.59, 0.11));
        col = hash(block + tick) > 0.5 ? vec3(lum * 1.5 + 0.1, lum * 0.2, lum * 0.2) : col * 0.15;
    }

    // Static noise and a washed-out, darker picture: the lower the health, the harder to see.
    float noise = hash(floor(SCREEN_UV * vec2(320.0, 180.0)) + tick);
    col = mix(col, vec3(noise), 0.06 * i + 0.3 * i * i + 0.1 * burst);
    float lum = dot(col, vec3(0.3, 0.59, 0.11));
    col = mix(col, vec3(lum), 0.45 * i);
    col *= 1.0 - 0.25 * i;

    // Rolling dark band (bad signal).
    float roll = fract(SCREEN_UV.y * 0.8 - TIME * 0.22);
    col *= 1.0 - (0.15 + 0.3 * i) * i * smoothstep(0.85, 1.0, roll);
    // Light flicker on events and hits (kept moderate).
    col *= 1.0 - (event * i + burst) * 0.18 * hash(vec2(tick, 2.3));
    COLOR = vec4(col, 1.0);
}
