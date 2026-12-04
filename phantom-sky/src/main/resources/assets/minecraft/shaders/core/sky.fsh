#version 330

// Phantom Sky -- replaces the vanilla sky-disc fragment shader (core/sky) with the
// "Phantom Mist" sky: a gray mist crossed by thin, bright white veins.
//
// The noise/tonemap helpers and ys_phantommist() below are taken from SkyFX by 2660master
// (GPL-3.0-or-later), as shipped in SoberClient. See NOTICE.md.

#moj_import <minecraft:dynamictransforms.glsl>

in vec3 skyDir;

out vec4 fragColor;

// ---- settings you can tweak -------------------------------------------------------------
// Frozen "time" for the pattern. Change it to get a different arrangement of veins.
const float SKY_TIME = 0.0;
// 1 = pure black background with white lines, 0 = the original gray mist background.
#define BLACK_BACKGROUND 1
// 1 = dim the sky at night (uses vanilla's sky color as the day/night signal), 0 = always bright.
#define NIGHT_DIM 1
// How bright the sky stays at night when NIGHT_DIM is 1 (0.0 = black, 1.0 = no dimming).
const float NIGHT_LEVEL = 0.10;
// -----------------------------------------------------------------------------------------

const float ys_PI = 3.14159265;

float ys_hash13(vec3 p3) {
	p3 = fract(p3 * 0.1031);
	p3 += dot(p3, p3.zyx + 31.32);
	return fract((p3.x + p3.y) * p3.z);
}

float ys_noise3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	vec3 u = f * f * (3.0 - 2.0 * f);
	float n000 = ys_hash13(i);
	float n100 = ys_hash13(i + vec3(1.0, 0.0, 0.0));
	float n010 = ys_hash13(i + vec3(0.0, 1.0, 0.0));
	float n110 = ys_hash13(i + vec3(1.0, 1.0, 0.0));
	float n001 = ys_hash13(i + vec3(0.0, 0.0, 1.0));
	float n101 = ys_hash13(i + vec3(1.0, 0.0, 1.0));
	float n011 = ys_hash13(i + vec3(0.0, 1.0, 1.0));
	float n111 = ys_hash13(i + vec3(1.0, 1.0, 1.0));
	return mix(
		mix(mix(n000, n100, u.x), mix(n010, n110, u.x), u.y),
		mix(mix(n001, n101, u.x), mix(n011, n111, u.x), u.y),
		u.z
	);
}

float ys_fbm3(vec3 p, int octaves) {
	float value = 0.0;
	float amplitude = 0.5;
	for (int i = 0; i < 8; i++) {
		if (i >= octaves) break;
		value += amplitude * ys_noise3(p);
		p = vec3(p.y * 1.6 + p.z * 1.2, p.z * 1.6 - p.x * 1.2, p.x * 1.6 + p.y * 1.2) * 1.03 + vec3(5.2, 1.3, 7.7);
		amplitude *= 0.5;
	}
	return value;
}

vec3 ys_tonemap(vec3 c) {
	c = max(c, vec3(0.0));
	vec3 over = max(c - 0.8, vec3(0.0));
	return min(c, vec3(0.8)) + 0.2 * (1.0 - exp(-over / 0.2));
}

vec3 ys_phantommist(vec3 dir, float t) {
    vec3 p = dir * 0.95;
    vec3 warp = vec3(
        ys_fbm3(p * 1.3 + vec3(0.0, t * 0.02, 0.0), 4),
        ys_fbm3(p * 1.3 + vec3(4.1, -t * 0.018, 2.3), 4),
        ys_fbm3(p * 1.3 + vec3(7.4, 1.9, t * 0.015), 4));
    vec3 w = p + (warp - 0.5) * 2.2;
    float n = ys_fbm3(w * 1.6 + vec3(t * 0.01), 5);
    float ridge = 1.0 - abs(2.0 * n - 1.0);
    float n2 = ys_fbm3(w * 2.7 + vec3(3.3, t * 0.015, 1.1), 4);
    float ridge2 = 1.0 - abs(2.0 * n2 - 1.0);
    vec3 base = mix(vec3(0.13, 0.14, 0.16), vec3(0.2, 0.21, 0.235), smoothstep(0.25, 0.75, warp.y));
    float haze = smoothstep(0.35, 0.75, ys_fbm3(p * 0.9 - vec3(t * 0.008), 4));
    vec3 col = base + vec3(0.07, 0.075, 0.085) * haze;
#if BLACK_BACKGROUND
    col = vec3(0.0);
#endif
    float filament = pow(ridge, 70.0) * 0.8 + pow(ridge2, 110.0) * 0.35;
    float glow = pow(ridge, 14.0) * 0.12 + pow(ridge2, 18.0) * 0.04;
    col += vec3(0.82, 0.85, 0.9) * (filament + glow);
    return col;
}

void main() {
    // The vanilla "dark disc" (below the horizon) is drawn black through the same shader.
    // Keep that behaviour so the underside of the world is not painted with the pattern.
    if (skyDir.y <= 0.0) {
        fragColor = ColorModulator;
        return;
    }

    vec3 dir = normalize(skyDir);
    vec3 col = ys_tonemap(ys_phantommist(dir, SKY_TIME));

#if NIGHT_DIM
    float luma = dot(ColorModulator.rgb, vec3(0.299, 0.587, 0.114));
    col *= mix(NIGHT_LEVEL, 1.0, smoothstep(0.02, 0.30, luma));
#endif

    fragColor = vec4(col, 1.0);
}
