#version 330

#moj_import <minecraft:fog.glsl>
#moj_import <minecraft:light.glsl>
#moj_import <minecraft:dynamictransforms.glsl>
#moj_import <minecraft:projection.glsl>

uniform sampler2D Sampler0;

in float sphericalVertexDistance;
in float cylindricalVertexDistance;
#ifdef PER_FACE_LIGHTING
in vec4 vertexPerFaceColorBack;
in vec4 vertexPerFaceColorFront;
#else
in vec4 vertexColor;
#endif
in vec4 lightMapColor;
in vec4 overlayColor;
in vec2 texCoord0;

out vec4 fragColor;

flat in int hat;
in vec4 hatP0;
in vec4 hatP1;
in vec4 hatP2;
in vec4 hatP3;
in vec4 hatColor;
noperspective in vec2 hatNdc;

const vec4 HAT_FACE[38] = vec4[38](vec4(8.0000,0.0000,16.0000,8.0000),vec4(6.0000,0.0000,14.0000,6.0000),vec4(8.0000,0.0000,14.0000,8.0000),vec4(3.0000,0.0000,7.0000,3.0000),vec4(4.0000,0.0000,10.0000,4.0000),vec4(5.0000,0.0000,10.0000,5.0000),vec4(37.0000,0.0000,42.0000,5.0000),vec4(7.0000,5.0000,15.0000,11.0000),vec4(9.0000,6.0000,22.0000,15.0000),vec4(7.0000,0.0000,14.0000,7.0000),vec4(7.0000,13.0000,13.0000,20.0000),vec4(6.0000,14.0000,14.0000,20.0000),vec4(28.0000,0.0000,35.0000,7.0000),vec4(16.0000,0.0000,32.0000,16.0000),vec4(32.0000,0.0000,64.0000,32.0000),vec4(16.0000,0.0000,32.0000,16.0000),vec4(8.0000,0.0000,16.0000,8.0000),vec4(44.0000,46.0000,49.0000,56.0000),vec4(14.0000,0.0000,16.0000,4.0000),vec4(10.0000,0.0000,17.0000,10.0000),vec4(9.0000,0.0000,15.0000,6.0000),vec4(5.0000,1.0000,13.0000,6.0000),vec4(9.0000,13.0000,16.0000,22.0000),vec4(45.0000,15.0000,48.0000,17.0000),vec4(19.0000,15.0000,32.0000,26.0000),vec4(5.0000,0.0000,10.0000,5.0000),vec4(12.0000,0.0000,24.0000,12.0000),vec4(6.0000,0.0000,14.0000,6.0000),vec4(2.0000,7.0000,6.0000,9.0000),vec4(8.0000,0.0000,16.0000,8.0000),vec4(14.0000,0.0000,16.0000,3.0000),vec4(25.0000,0.0000,27.0000,3.0000),vec4(6.0000,0.0000,8.0000,6.0000),vec4(6.0000,20.0000,8.0000,26.0000),vec4(8.0000,0.0000,16.0000,8.0000),vec4(17.0000,22.0000,22.0000,27.0000),vec4(3.0000,27.0000,6.0000,30.0000),vec4(3.0000,0.0000,6.0000,3.0000));
// width, depth, centre along the head, height at the head top
const vec4 HAT_FIT[38] = vec4[38](vec4(1.2500,1.2500,0.5000,13.2000),vec4(1.2500,1.5000,0.5000,13.2000),vec4(1.4333,1.1250,0.5000,12.8000),vec4(1.3500,1.6667,0.5000,11.6000),vec4(1.2667,1.6500,0.5000,13.0000),vec4(1.2800,1.2800,0.5000,11.9000),vec4(1.2800,1.2800,0.5000,11.9000),vec4(1.1250,1.4000,0.4500,12.8000),vec4(1.0769,1.3889,0.5000,13.0000),vec4(1.2571,1.2571,0.5000,13.2000),vec4(1.2667,1.1429,0.4200,12.4000),vec4(1.2500,1.4333,0.5000,12.2000),vec4(1.2571,1.2571,0.5000,11.9000),vec4(1.1250,1.1250,0.5000,13.2000),vec4(1.1562,1.1562,0.5000,13.4000),vec4(1.1562,1.1562,0.5000,13.4000),vec4(1.2500,1.2500,0.5000,13.2000),vec4(1.4000,0.7000,0.2200,12.2000),vec4(1.7000,0.9000,0.6000,12.0000),vec4(1.0857,0.7600,0.6600,12.2000),vec4(1.2333,1.2333,0.5000,12.2000),vec4(1.0000,1.4000,0.5000,12.0000),vec4(0.9143,0.7111,0.4000,11.4000),vec4(1.4000,2.0000,0.5000,12.0000),vec4(1.1154,1.2273,0.5000,13.0000),vec4(1.2800,1.2800,0.5000,12.6000),vec4(1.1667,1.1667,0.5000,13.2000),vec4(1.0000,1.3333,0.5000,12.0000),vec4(1.1500,2.0000,0.5000,11.6000),vec4(1.5000,1.5000,0.5000,7.6000),vec4(1.5000,1.0667,0.5000,12.0000),vec4(1.5000,1.0667,0.5000,12.0000),vec4(1.4000,0.4667,0.7500,12.0000),vec4(1.4000,0.4667,0.7500,12.0000),vec4(1.1250,1.1250,0.5000,12.6000),vec4(1.2000,1.2000,0.5000,12.4000),vec4(1.3333,1.3333,0.5000,12.0000),vec4(1.2000,1.2000,0.5000,12.0000));
const float HAT_TILT[38] = float[38](0.0000,0.0000,0.0000,0.0000,0.0000,0.0000,0.0000,0.0000,0.0000,0.0000,0.3142,0.0000,0.0000,0.0000,0.0000,0.0000,0.0000,0.6981,0.0000,0.0000,0.0000,0.0000,0.0000,0.0000,0.0000,0.0000,0.0000,0.0000,0.0000,0.0000,0.0000,0.0000,0.0000,0.0000,0.0000,0.0000,0.0000,0.0000);
const vec3 BOX_A[7] = vec3[7](vec3(0.0000,10.6000,0.0000),vec3(1.2000,14.0000,1.2000),vec3(1.9000,15.6000,2.0000),vec3(4.0000,17.6000,3.0000),vec3(8.2000,17.9000,4.0000),vec3(13.2000,14.6000,5.0000),vec3(14.6000,10.8000,5.6000));
const vec3 BOX_B[7] = vec3[7](vec3(16.0000,14.2000,16.0000),vec3(14.8000,16.6000,14.8000),vec3(14.0000,19.0000,14.0000),vec3(14.2000,21.0000,13.0000),vec3(16.0000,21.4000,12.0000),vec3(17.6000,19.2000,11.0000),vec3(19.4000,15.6000,10.4000));
const vec3 BOX_O[7] = vec3[7](vec3(8.0000,8.0000,8.0000),vec3(8.0000,8.0000,8.0000),vec3(8.0000,16.0000,8.0000),vec3(9.0000,18.0000,8.0000),vec3(11.0000,19.0000,8.0000),vec3(15.0000,18.0000,8.0000),vec3(17.0000,14.0000,8.0000));
const vec3 BOX_R[7] = vec3[7](vec3(1.0000,0.0000,1.0000),vec3(1.0000,0.0000,0.0000),vec3(0.9848,-0.1736,0.0000),vec3(0.9239,-0.3827,0.0000),vec3(0.7660,-0.6428,0.0000),vec3(0.9613,-0.2756,0.0000),vec3(0.9703,-0.2419,1.0000)); // cos, sin, is fur

float hatNoise(vec3 c) {
    return fract(sin(dot(c, vec3(12.9898, 78.233, 37.719))) * 43758.5453);
}

// colour of the hat (or the head top under it) on this pixel
bool santaHat(out vec4 color, out vec3 pos) {
    vec3 p0, p1, p2;
    if (hatP1.w > hatP3.w) {
        p0 = hatP0.xyz / hatP0.w; p1 = hatP1.xyz / hatP1.w; p2 = hatP2.xyz / hatP2.w;
    } else {
        p0 = hatP0.xyz / hatP0.w; p2 = hatP2.xyz / hatP2.w; p1 = p0 + p2 - hatP3.xyz / hatP3.w;
    }
    vec3 X = p0 - p1;
    vec3 F = p2 - p1;
    vec3 ex = normalize(X);
    vec3 ez = normalize(F);
    vec3 ey = normalize(cross(ez, ex));
    mat4 inv = inverse(ProjMat * ModelViewMat);
    vec4 a = inv * vec4(hatNdc, -1.0, 1.0);
    vec4 b = inv * vec4(hatNdc, 1.0, 1.0);
    vec3 ro = a.xyz / a.w;
    vec3 rd = normalize((b.xyz * a.w - a.xyz * b.w) * (b.w * a.w < 0.0 ? -1.0 : 1.0));

    float best = 1e9;
    vec3 normal = ey;
    vec4 base = vec4(0.0);

    // the head's own top face
    float den = dot(rd, ey);
    if (abs(den) > 1e-6) {
        float t = dot(p1 - ro, ey) / den;
        vec3 h = ro + rd * t - p1;
        vec2 q = vec2(dot(h, X) / dot(X, X), dot(h, F) / dot(F, F));
        if (t > 0.0 && q.x >= 0.0 && q.y >= 0.0 && q.x < 1.0 && q.y < 1.0) {
            vec4 f = HAT_FACE[hat];
            vec4 c = texelFetch(Sampler0, ivec2(floor(mix(f.xy, f.zw, q))), 0);
            if (c.a > 0.1) {
                best = t;
                base = vec4(c.rgb, 1.0);
            }
        }
    }

    // the hat, in its own model units
    vec4 fit = HAT_FIT[hat];
    float ct = cos(HAT_TILT[hat]);
    float st = sin(HAT_TILT[hat]);
    vec3 up = ey * ct - ez * st;
    vec3 fw = ez * ct + ey * st;
    float sx = length(X) * fit.x / 16.0;
    float sz = length(F) * fit.y / 16.0;
    float sy = (sx + sz) * 0.5;
    vec3 c0 = p1 + X * 0.5 + F * fit.z;
    vec3 o = ro - c0;
    vec3 lo = vec3(dot(o, ex) / sx + 8.0, dot(o, up) / sy + fit.w, dot(o, fw) / sz + 8.0);
    vec3 ld = vec3(dot(rd, ex) / sx, dot(rd, up) / sy, dot(rd, fw) / sz);
    for (int i = 0; i < 7; i++) {
        vec3 r = BOX_R[i];
        vec3 q = lo - BOX_O[i];
        q = vec3(q.x * r.x + q.y * r.y, q.y * r.x - q.x * r.y, q.z) + BOX_O[i];
        vec3 d = vec3(ld.x * r.x + ld.y * r.y, ld.y * r.x - ld.x * r.y, ld.z);
        d = vec3(abs(d.x) < 1e-7 ? 1e-7 : d.x, abs(d.y) < 1e-7 ? 1e-7 : d.y, abs(d.z) < 1e-7 ? 1e-7 : d.z);
        vec3 t1 = (BOX_A[i] - q) / d;
        vec3 t2 = (BOX_B[i] - q) / d;
        vec3 tn = min(t1, t2);
        vec3 tf = max(t1, t2);
        float t = max(max(tn.x, tn.y), tn.z);
        if (t > 0.0 && t < best && t <= min(min(tf.x, tf.y), tf.z)) {
            best = t;
            vec3 n = t == tn.x ? vec3(-sign(d.x), 0.0, 0.0) : t == tn.y ? vec3(0.0, -sign(d.y), 0.0) : vec3(0.0, 0.0, -sign(d.z));
            float s = hatNoise(floor(q + d * t - n * 0.01) + float(i) * 7.0);
            base = r.z > 0.5 ? vec4(vec3(0.90, 0.91, 0.94) + 0.09 * s, 1.0) : vec4(mix(vec3(0.62, 0.05, 0.07), vec3(0.84, 0.12, 0.13), s), 1.0);
            n = vec3(n.x * r.x - n.y * r.y, n.y * r.x + n.x * r.y, n.z);
            normal = normalize(ex * n.x + up * n.y + fw * n.z);
        }
    }
    if (best > 1e8) return false;
    pos = ro + rd * best;
#ifdef NO_CARDINAL_LIGHTING
    color = base * hatColor;
#else
    color = base * minecraft_mix_light(Light0_Direction, Light1_Direction, normal, hatColor);
#endif
    return true;
}

void main() {
    gl_FragDepth = gl_FragCoord.z;
    if (hat >= 0) {
        vec4 c;
        vec3 pos;
        if (!santaHat(c, pos)) discard;
        c *= ColorModulator;
#ifndef NO_OVERLAY
        c.rgb = mix(overlayColor.rgb, c.rgb, overlayColor.a);
#endif
#ifndef EMISSIVE
        c *= lightMapColor;
#endif
        vec4 clip = ProjMat * ModelViewMat * vec4(pos, 1.0);
        gl_FragDepth = clamp(clip.z / clip.w * 0.5 + 0.5, 0.0, 1.0);
        fragColor = apply_fog(c, fog_spherical_distance(pos), fog_cylindrical_distance(pos), FogEnvironmentalStart, FogEnvironmentalEnd, FogRenderDistanceStart, FogRenderDistanceEnd, FogColor);
        return;
    }

    vec4 color = texture(Sampler0, texCoord0);
#ifdef ALPHA_CUTOUT
    if (color.a < ALPHA_CUTOUT) {
        discard;
    }
#endif
#ifdef PER_FACE_LIGHTING
    color *= (gl_FrontFacing ? vertexPerFaceColorFront : vertexPerFaceColorBack) * ColorModulator;
#else
    color *= vertexColor * ColorModulator;
#endif
#ifndef NO_OVERLAY
    color.rgb = mix(overlayColor.rgb, color.rgb, overlayColor.a);
#endif
#ifndef EMISSIVE
    color *= lightMapColor;
#endif
    fragColor = apply_fog(color, sphericalVertexDistance, cylindricalVertexDistance, FogEnvironmentalStart, FogEnvironmentalEnd, FogRenderDistanceStart, FogRenderDistanceEnd, FogColor);
}
