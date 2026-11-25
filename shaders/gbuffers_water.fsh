#version 120
#include "lib/util/fastMath.glsl"
#include "lib/options/options.glsl"
#include "lib/revival/magicEffects.glsl"

vec4 waterColor = vec4(1.0,1.0,1.0,0.11);

#define PARALLAX_WATER //Makes waves on water look 3D
	#define PW_DEPTH 1.0 //[0.5 1.0 1.5 2.0 2.5 3.0]
	#define PW_POINTS 4 //[2 4 6 8 16 32]

varying vec4 texcoord;
varying vec4 lmcoord;
varying vec4 color;

varying vec3 normal;

varying vec3 viewVector;
varying vec3 wpos;
varying mat3 tbnMatrix;

varying float dist;
varying float mat;

uniform sampler2D texture;

uniform float frameTimeCounter;

#include "lib/util/noise.glsl"
#include "lib/displacement/normalDisplacement/waterBump.glsl"

#ifdef PARALLAX_WATER
vec3 getParallaxDisplacement(vec3 posxz, float iswater) {

	float waveZ = mix(2.0,0.25,iswater);
	float waveM = 2.0 * iswater;

	vec2 offset = viewVector.xy * (12.5 * PW_DEPTH) / dist / float(PW_POINTS);
	
	for(int i = 0; i < PW_POINTS; i++){
		posxz.xz = getWaterBump(posxz.xz - posxz.y, waveM, waveZ, iswater) * offset + posxz.xz;
	}
	return posxz;
}
#endif

void main(){
	float iswater = float(mat > 0.1 && mat < 0.29);
	
	vec3 posxz = wpos.xyz;
	
	#ifdef PARALLAX_WATER	
		posxz = getParallaxDisplacement(posxz, iswater);
	#endif

	vec4 albedo = texture2D(texture, texcoord.st);
		 albedo = mix(albedo * color, waterColor, iswater);
#if REVIVAL_ICE_MATTE == 1
    // P35: make vanilla ice milky directly in the transparent pass. Previous
    // underwater-only correction could not affect ice viewed from above water.
    float revivalIceHere = float(abs(mat - 0.305) < 0.002);
    // Pale blue-white scattering approximation; no missing depth is required.
    // Natural translucent ice: muted deep-cyan blue, unlike solid packed ice.
    vec3 revivalIceTint = vec3(0.004, 0.018, 0.081);
    albedo.rgb = mix(albedo.rgb, revivalIceTint,
                     revivalIceHere * REVIVAL_ICE_MATTE_TINT);
    albedo.a = max(albedo.a,
                   revivalIceHere * REVIVAL_ICE_MATTE_OPACITY);
#if REVIVAL_ICE_DEBUG == 1
    // Magenta = vanilla/frosted ice was classified correctly in gbuffers_water.
    albedo = mix(albedo, vec4(1.0, 0.0, 0.9, 1.0), revivalIceHere);
#endif
#endif
	
	#if REVIVAL_PORTAL_EFFECTS == 1
    if(abs(mat-.315)<.002){albedo.rgb+=revivalPortalPattern(wpos,frameTimeCounter);albedo.a=max(albedo.a,.7);}
#endif
    vec3 bump;
		bump = getWaveHeight(posxz.xz - posxz.y,iswater);
	
	const float bumpmult = 0.2;
	
	bump = bump * vec3(bumpmult, bumpmult, bumpmult) + vec3(0.0f, 0.0f, 1.0f - bumpmult);
						  
	vec4 normalTangentSpace = vec4(normalize(bump * tbnMatrix) * 0.5 + 0.5, 1.0);
	
	#include "lib/fragment/position/lmCoord.glsl"
	
/* DRAWBUFFERS:531 */

	gl_FragData[0] = albedo;
	gl_FragData[1] = normalTangentSpace;
	gl_FragData[2] = vec4(lightmaps.x, mat, lightmaps.y, 1.0);
	
}