#version 330

#moj_import <minecraft:fog.glsl>
#moj_import <minecraft:dynamictransforms.glsl>
#moj_import <minecraft:globals.glsl>

in float sphericalVertexDistance;
in float cylindricalVertexDistance;
in vec3 skyDir;

out vec4 fragColor;

float auHash(vec2 p) {
    p = fract(p * vec2(123.34, 345.45));
    p += dot(p, p + 34.345);
    return fract(p.x * p.y);
}

float auNoise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
    return mix(mix(auHash(i), auHash(i + vec2(1.0, 0.0)), f.x),
               mix(auHash(i + vec2(0.0, 1.0)), auHash(i + vec2(1.0, 1.0)), f.x), f.y);
}

// how strongly a curtain covers point p of the sky, seen from below
float auCurtain(vec2 p, float t) {
    vec2 q = p * 0.55;
    q += 1.5 * vec2(auNoise(q * 0.8 + vec2(t * 0.020, 3.1)), auNoise(q * 0.8 + vec2(7.7, -t * 0.016)));
    q += 0.35 * vec2(auNoise(q * 2.3 + t * 0.045), auNoise(q * 2.3 + vec2(11.0, t * 0.05)));
    float ridge = 1.0 - abs(2.0 * auNoise(vec2(q.x * 0.45, q.y * 1.25 + t * 0.006)) - 1.0);
    float line = pow(ridge, 11.0);
    float rays = 0.45 + 0.55 * auNoise(vec2(q.x * 19.0 + t * 0.12, q.y * 2.0));
    float patches = smoothstep(0.30, 0.70, auNoise(p * 0.16 + vec2(t * 0.008, 20.0)));
    return line * rays * patches;
}

vec3 aurora(vec3 dir) {
    float t = GameTime * 1200.0;
    vec3 sum = vec3(0.0);
    float jitter = auHash(gl_FragCoord.xy * 0.37);
    const int STEPS = 36;
    for (int i = 0; i < STEPS; i++) {
        float k = (float(i) + jitter) / float(STEPS);
        float height = 1.0 + 0.75 * k;
        float d = auCurtain(dir.xz * (height / (dir.y + 0.06)), t);
        // bright green foot, teal middle, violet and pink top
        vec3 tint = mix(vec3(0.10, 1.00, 0.45), vec3(0.12, 0.70, 0.75), smoothstep(0.05, 0.40, k));
        tint = mix(tint, vec3(0.58, 0.20, 0.85), smoothstep(0.30, 0.90, k));
        float fade = smoothstep(0.0, 0.07, k) * exp(-2.9 * k);
        sum += tint * d * fade;
    }
    return sum * (7.5 / float(STEPS)) * smoothstep(0.04, 0.34, dir.y);
}

void main() {
    fragColor = apply_fog(ColorModulator, sphericalVertexDistance, cylindricalVertexDistance, 0.0, FogSkyEnd, FogSkyEnd, FogSkyEnd, FogColor);
    // only the upper sky, only when it is dark
    float sky = max(ColorModulator.r, max(ColorModulator.g, ColorModulator.b));
    float night = 1.0 - smoothstep(0.03, 0.16, sky);
    if (skyDir.y > 0.0 && night > 0.001) {
        vec3 light = aurora(normalize(skyDir)) * night;
        fragColor.rgb += 1.0 - exp(-light);
    }
}
