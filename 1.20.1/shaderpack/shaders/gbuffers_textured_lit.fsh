#version 120

#include "lib/util/fastMath.glsl"
#include "lib/options/options.glsl"

varying vec4 texcoord;
varying vec4 lmcoord;
varying vec4 color;
varying vec3 revivalParticleNormal;

uniform sampler2D texture;

void main(){

	vec4 albedo = texture2D(texture, texcoord.st) * color;
	
	#include "lib/fragment/position/lmCoord.glsl"

/* DRAWBUFFERS:0126 */
#ifdef REVIVAL_PARTICLE_FIX
#if REVIVAL_PARTICLE_FAINT_CULL > 0
    // Test source alpha and chroma before touching ANY G-buffer attachment.
    // The test uses the native texture color, not the already shaded output.
    float revivalVisibleAlpha = clamp(albedo.a * REVIVAL_PARTICLE_OPACITY, 0.0, 1.0);
    float revivalColorSpread = max(max(albedo.r, albedo.g), albedo.b)
                             - min(min(albedo.r, albedo.g), albedo.b);
    float revivalBrightness = dot(max(albedo.rgb, vec3(0.0)), vec3(0.2126, 0.7152, 0.0722));
    if (revivalVisibleAlpha < REVIVAL_PARTICLE_FAINT_ALPHA &&
        revivalColorSpread < REVIVAL_PARTICLE_FAINT_CHROMA) discard;
#if REVIVAL_PARTICLE_FAINT_CULL == 2
    // More aggressive debugging option: reject dark neutral semi-transparent smoke.
    if (revivalVisibleAlpha < 0.58 && revivalBrightness < 0.25 &&
        revivalColorSpread < REVIVAL_PARTICLE_FAINT_CHROMA * 1.5) discard;
#endif
#endif
    // P09: The historical shader wrote no normal for unlit/lit particles,
    // leaving gnormal from the previous surface.  Provide a view-aligned
    // normal and mark this material as an unlit/soft particle (0.63).
    // Source alpha is preserved for the actual sprite color target.
    vec3 spriteN = revivalParticleNormal;
    if (dot(spriteN, spriteN) < 0.001) spriteN = vec3(0.0, 0.0, 1.0);
    gl_FragData[0] = vec4(albedo.rgb, clamp(albedo.a * REVIVAL_PARTICLE_OPACITY, 0.0, 1.0));
    // Optional alpha weighting of secondary attachments when blending supports it.
    float revivalGbufferAlpha = REVIVAL_PARTICLE_GBUFFER_ALPHA == 1 ?
        clamp(albedo.a, 0.0, 1.0) : 1.0;
    gl_FragData[1] = vec4(normalize(spriteN) * 0.5 + 0.5, revivalGbufferAlpha);
    gl_FragData[2] = vec4(lightmaps.x, 0.63, lightmaps.y, revivalGbufferAlpha);
    gl_FragData[3] = vec4(0.0, 0.0, 0.0, 1.0);
#else
    gl_FragData[0] = albedo;
    gl_FragData[1] = vec4(0.5, 0.5, 1.0, 1.0);
    gl_FragData[2] = vec4(lightmaps.x, 1.0, lightmaps.y, 1.0);
    gl_FragData[3] = vec4(0.0, 0.0, 0.0, 1.0);
#endif
	
}