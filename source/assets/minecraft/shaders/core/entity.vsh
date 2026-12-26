#version 330

#moj_import <minecraft:light.glsl>
#moj_import <minecraft:fog.glsl>
#moj_import <minecraft:dynamictransforms.glsl>
#moj_import <minecraft:projection.glsl>

in vec3 Position;
in vec4 Color;
in vec2 UV0;
in ivec2 UV1;
in ivec2 UV2;
in vec3 Normal;

uniform sampler2D Sampler0;
uniform sampler2D Sampler1;
uniform sampler2D Sampler2;

out float sphericalVertexDistance;
out float cylindricalVertexDistance;
#ifdef PER_FACE_LIGHTING
out vec4 vertexPerFaceColorBack;
out vec4 vertexPerFaceColorFront;
#else
out vec4 vertexColor;
#endif
out vec4 lightMapColor;
out vec4 overlayColor;
out vec2 texCoord0;

flat out int hat;
out vec4 hatP0;
out vec4 hatP1;
out vec4 hatP2;
out vec4 hatP3;
out vec4 hatColor;
noperspective out vec2 hatNdc;

// Santa hats: marker in the corner texels of a head's top face -> profile id
int hatId(ivec4 t) {
    if ((t.r & 7) != 5 || (t.g & 7) != 3 || t.a < 236 || t.a > 245) return -1;
    int id = (t.a - 236) * 4 + (t.b & 3);
    return id < 38 ? id : -1;
}

const vec4 HAT_FACE[38] = vec4[38](vec4(8.0000,0.0000,16.0000,8.0000),vec4(6.0000,0.0000,14.0000,6.0000),vec4(8.0000,0.0000,14.0000,8.0000),vec4(3.0000,0.0000,7.0000,3.0000),vec4(4.0000,0.0000,10.0000,4.0000),vec4(5.0000,0.0000,10.0000,5.0000),vec4(37.0000,0.0000,42.0000,5.0000),vec4(7.0000,5.0000,15.0000,11.0000),vec4(9.0000,6.0000,22.0000,15.0000),vec4(7.0000,0.0000,14.0000,7.0000),vec4(7.0000,13.0000,13.0000,20.0000),vec4(6.0000,14.0000,14.0000,20.0000),vec4(28.0000,0.0000,35.0000,7.0000),vec4(16.0000,0.0000,32.0000,16.0000),vec4(32.0000,0.0000,64.0000,32.0000),vec4(16.0000,0.0000,32.0000,16.0000),vec4(8.0000,0.0000,16.0000,8.0000),vec4(44.0000,46.0000,49.0000,56.0000),vec4(14.0000,0.0000,16.0000,4.0000),vec4(10.0000,0.0000,17.0000,10.0000),vec4(9.0000,0.0000,15.0000,6.0000),vec4(5.0000,1.0000,13.0000,6.0000),vec4(9.0000,13.0000,16.0000,22.0000),vec4(45.0000,15.0000,48.0000,17.0000),vec4(19.0000,15.0000,32.0000,26.0000),vec4(5.0000,0.0000,10.0000,5.0000),vec4(12.0000,0.0000,24.0000,12.0000),vec4(6.0000,0.0000,14.0000,6.0000),vec4(2.0000,7.0000,6.0000,9.0000),vec4(8.0000,0.0000,16.0000,8.0000),vec4(14.0000,0.0000,16.0000,3.0000),vec4(25.0000,0.0000,27.0000,3.0000),vec4(6.0000,0.0000,8.0000,6.0000),vec4(6.0000,20.0000,8.0000,26.0000),vec4(8.0000,0.0000,16.0000,8.0000),vec4(17.0000,22.0000,22.0000,27.0000),vec4(3.0000,27.0000,6.0000,30.0000),vec4(3.0000,0.0000,6.0000,3.0000));
const float HAT_R[38] = float[38](1.6797,1.6797,1.6055,0.8695,1.2672,1.0609,1.0609,1.6055,2.5625,1.4734,1.4141,1.6797,1.4734,3.2109,12.4725,6.2363,1.6797,1.6914,0.7359,1.7359,1.2523,1.5312,1.5297,0.6633,2.5996,1.0609,2.4453,1.5312,0.8102,1.8281,0.5891,0.5891,0.9109,0.9109,1.6055,1.0312,0.6484,0.6188);

void main() {
    gl_Position = ProjMat * ModelViewMat * vec4(Position, 1.0);

    sphericalVertexDistance = fog_spherical_distance(Position);
    cylindricalVertexDistance = fog_cylindrical_distance(Position);

#ifdef PER_FACE_LIGHTING
    vec2 light = minecraft_compute_light(Light0_Direction, Light1_Direction, Normal);
    vertexPerFaceColorBack = minecraft_mix_light_separate(-light, Color);
    vertexPerFaceColorFront = minecraft_mix_light_separate(light, Color);
#elif defined(NO_CARDINAL_LIGHTING)
    vertexColor = Color;
#else
    vertexColor = minecraft_mix_light(Light0_Direction, Light1_Direction, Normal, Color);
#endif
#ifndef EMISSIVE
    lightMapColor = texelFetch(Sampler2, UV2 / 16, 0);
#endif
    overlayColor = texelFetch(Sampler1, UV1, 0);

    texCoord0 = UV0;
#ifdef APPLY_TEXTURE_MATRIX
    texCoord0 = (TextureMat * vec4(UV0, 0.0, 1.0)).xy;
#endif

    hat = -1;
    hatP0 = hatP1 = hatP2 = hatP3 = vec4(0.0);
    hatColor = Color;
    hatNdc = vec2(0.0);
    int k = gl_VertexID & 3;
    vec2 size = vec2(textureSize(Sampler0, 0));
    ivec2 uv = ivec2(floor(UV0 * size + 0.5));
    ivec2 t = uv - ivec2((k == 0 || k == 3) ? 1 : 0, k >= 2 ? 1 : 0);
    if (t.x >= 0 && t.y >= 0 && t.x < int(size.x) && t.y < int(size.y)) {
        int id = hatId(ivec4(texelFetch(Sampler0, t, 0) * 255.0 + 0.5));
        if (id >= 0) {
            vec4 f = HAT_FACE[id];
            vec2 want = vec2((k == 0 || k == 3) ? f.z : f.x, k >= 2 ? f.w : f.y);
            if (distance(vec2(uv), want) < 0.1) {
                hat = id;
                vec4 p = vec4(Position, 1.0);
                if (k == 0) hatP0 = p; else if (k == 1) hatP1 = p; else if (k == 2) hatP2 = p; else hatP3 = p;
                vec4 view = ModelViewMat * p;
                view.xy += HAT_R[id] * vec2((k == 0 || k == 3) ? 1.0 : -1.0, k < 2 ? 1.0 : -1.0);
                gl_Position = ProjMat * view;
                gl_Position.w = max(gl_Position.w, 0.02);
                hatNdc = gl_Position.xy / gl_Position.w;
            }
        }
    }
}
