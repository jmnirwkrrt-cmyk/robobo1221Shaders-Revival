#version 120

#include "lib/util/fastMath.glsl"

#include "lib/options/options.glsl"
#ifdef REVIVAL_FORGE_BRIDGE
#include "lib/revival/forgeBridge.glsl"
#endif

const vec3 intervalMult = vec3(0.5, 0.5, 1.0)/POM_MAP_RES * 16.0 / OCCLUSION_POINTS * POM_DEPTH;
const float MAX_OCCLUSION_DISTANCE = POM_DISTANCE;
const float MIX_OCCLUSION_DISTANCE = POM_DISTANCE - POM_DISTANCE_MIX_FACTOR * POM_DISTANCE;
const int   MAX_OCCLUSION_POINTS   = OCCLUSION_POINTS;

varying vec4 texcoord;
varying vec4 lmcoord;
varying vec4 color;
varying vec4 vtexcoordam;
varying vec4 vtexcoord;

varying vec3 normal;
varying vec3 viewVector;
varying mat3 tbnMatrix;

varying vec3 wpos;

varying float mat;
varying float dist;
varying float revivalMatteMask;
varying float revivalDoorSurface;
varying float revivalSolidIce;

uniform sampler2D texture;
uniform sampler2D normals;
uniform sampler2D specular;
uniform sampler2D noisetex;

uniform vec3 upPosition;

uniform float wetness;
uniform float frameTimeCounter;

#include "lib/displacement/normalDisplacement/terrainBump.glsl"

#ifdef RAIN_PUDDLES
	#include "lib/fragment/rainPuddles.glsl"
#endif

const float mincoord = 1.0/4096.0;

vec4 readTexture(vec2 coord)
{
	return texture2D(texture,fract(coord)*vtexcoordam.pq+vtexcoordam.st);
}

vec4 readNormal(vec2 coord)
{
	return texture2D(normals,fract(coord)*vtexcoordam.pq+vtexcoordam.st);
}

#include "lib/revival/magicEffects.glsl"
void main(){

	vec2 adjustedTexCoord = texcoord.st;

	vec3 viewVector = normalize(tbnMatrix * viewVector);

	#ifdef POM
	if (dist < MAX_OCCLUSION_DISTANCE && revivalDoorSurface < .5
#if REVIVAL_FOLIAGE_MATTE == 1
        && mat > 0.12
#endif
    ) {
		float heightMap = readNormal(vtexcoord.st).a;

		if ( viewVector.z < 0.0 && heightMap < 0.99 && heightMap > 0.01)
	{
		vec3 interval = viewVector.xyz * intervalMult;
		vec3 coord = vec3(vtexcoord.st, 1.0);
		for (int loopCount = 0; (loopCount < int(MAX_OCCLUSION_POINTS)) && (readNormal(coord.st).a < coord.p); ++loopCount) {
			coord = coord+interval;
		}
		if (coord.t < mincoord) {
			if (readTexture(vec2(coord.s,mincoord)).a == 0.0) {
				coord.t = mincoord;
				discard;
			}
		}
		adjustedTexCoord = mix(fract(coord.st)*vtexcoordam.pq+vtexcoordam.st , adjustedTexCoord , max(dist-MIX_OCCLUSION_DISTANCE,0.0)/(MAX_OCCLUSION_DISTANCE-MIX_OCCLUSION_DISTANCE));
	}

	}
	#endif

	#include "lib/fragment/position/lmCoord.glsl"

	vec2 posxz = wpos.xz - wpos.y;
	
	#ifdef RAIN_PUDDLES
        // P31: original Extreme 7.1 wetness, skylight and upward-face mask.
        float rainpuddles = getRainPuddles(wpos) * smoothstep(0.8, 0.9, lightmaps.y)
                          * clamp(dot(normalize(upPosition), normal), 0.0, 1.0);
#if REVIVAL_FOLIAGE_MATTE == 1
        rainpuddles *= step(0.12, mat); // leaves, vines and grass never form flat puddles
#endif
    #else
        float rainpuddles = 0.0; // fixed inverted toggle
    #endif

	vec4 albedo = texture2D(texture, adjustedTexCoord.st) * color;
#if REVIVAL_SOLID_ICE_EFFECT == 1
    if (revivalSolidIce > 0.5) {
        vec3 blueIce = vec3(0.12,0.32,0.53);
        albedo.rgb = mix(albedo.rgb, blueIce, REVIVAL_SOLID_ICE_TINT);
    }
#endif
    if(revivalDoorSurface>.5){
        float doorAlpha=texture2D(texture,texcoord.st).a;
        if(doorAlpha<.5)discard;
        albedo.a=1.0;
    }
#if REVIVAL_PORTAL_EFFECTS == 1
    if(abs(mat-.435)<.004)albedo.rgb+=revivalPortalPattern(wpos,frameTimeCounter);
#endif

    vec3 bump = vec3(0.0, 0.0, 1.0);
    #if REVIVAL_NORMAL_FORMAT != 2
        vec3 nRaw = texture2D(normals, adjustedTexCoord.st).rgb;
        vec2 normalXY = nRaw.rg * 2.0 - 1.0;
        #ifdef REVIVAL_NORMAL_Y_FLIP
            normalXY.y = -normalXY.y;
        #endif
        normalXY *= REVIVAL_NORMAL_STRENGTH;
        #if REVIVAL_NORMAL_FORMAT == 1
            // LabPBR blue is material AO, not a Z normal component.
            normalXY *= min(1.0, 0.999 / max(length(normalXY), 0.0001));
            bump = normalize(vec3(normalXY, sqrt(max(1.0 - dot(normalXY, normalXY), 0.0001))));
        #else
            // Legacy RGB normals; keep the original texture's Z channel.
            bump = normalize(vec3(normalXY, max(nRaw.b * 2.0 - 1.0, 0.01)));
        #endif
    #endif
	
#if REVIVAL_SOLID_ICE_EFFECT == 1
    if (revivalSolidIce > 0.5) {
        // Large-scale shape from the resourcepack's normal map still wins;
        // micro-ridges add detail even without a supplied normal texture.
        vec2 uv = wpos.xz * 0.29;
        vec2 nx = vec2(texture2D(noisetex, uv).r,
                       texture2D(noisetex, uv + vec2(0.021,0.013)).g)-0.5;
        bump = normalize(bump + vec3(nx * REVIVAL_SOLID_ICE_BUMP, 0.0));
    }
#endif

    #if defined(SPECULAR_MAPPING) && REVIVAL_SPECULAR_FORMAT != 2
        vec3 specRaw = clamp(texture2D(specular, adjustedTexCoord).rgb, 0.0, 1.0);
        float materialSmoothness = specRaw.r;
        float materialF0 = REVIVAL_PBR_DIELECTRIC_F0;
        float materialMetal = 0.0;
        #if REVIVAL_SPECULAR_FORMAT == 1
            // LabPBR v1.3: red=perceptual smoothness, green=linear F0
            // for values 0..229, hardcoded-metal IDs for 230..255.
            materialMetal = step(229.5 / 255.0, specRaw.g);
            materialF0 = mix(min(specRaw.g, 229.0 / 255.0), 0.8, materialMetal);
        #else
            // oldPBR (SEUS convention): red=smoothness, green=metallic.
            materialMetal = clamp(specRaw.g, 0.0, 1.0);
            materialF0 = mix(REVIVAL_PBR_DIELECTRIC_F0, 0.8, materialMetal);
        #endif
        // If there is no meaningful specular map (RGB=0), do not invent
        // reflections from the dielectric default F0. A white fallback is
        // also common in old packs: do not interpret it as a solid metal.
        float meaningfulMap = step(1.0 / 255.0, max(specRaw.r, max(specRaw.g, specRaw.b)));
        float whiteFallback = step(0.999, min(specRaw.r, min(specRaw.g, specRaw.b)));
        materialSmoothness *= meaningfulMap * (1.0 - whiteFallback);
        materialMetal *= meaningfulMap * (1.0 - whiteFallback);
        vec3 specularity = vec3(materialSmoothness, materialF0, materialMetal);
        // Force diffuse natural soils even if the resource pack encoded a
        // strong _s gloss value (often from incorrect oldPBR channel layouts).
        specularity *= revivalMatteMask * (1.0-revivalDoorSurface);
    #else
        vec3 specularity = vec3(0.0);
    #endif
	
    // P31: wet normals are calculated by the original animated terrain
    // ripple procedure. No extra mirrored water film is composited later.
#ifdef RAIN_PUDDLES
    float bumpmult = 0.5 * (1.0 - clamp(rainpuddles * 1.5, 0.0, 1.0));
    bump = bump * bumpmult + vec3(0.0, 0.0, 1.0 - bumpmult);
    bump += getTerrainHeight(posxz) * (0.05 * rainpuddles);
#endif
    vec4 normalTangentSpace = vec4(normalize(bump * tbnMatrix) * 0.5 + 0.5, 1.0);

/* DRAWBUFFERS:0246 */

	gl_FragData[0] = albedo;
	gl_FragData[1] = normalTangentSpace;
	gl_FragData[2] = vec4(lightmaps.x, mat, lightmaps.y, 1.0);
	#ifdef SPECULAR_MAPPING
		gl_FragData[3] = vec4(specularity, 1.0);
	#endif
	
}