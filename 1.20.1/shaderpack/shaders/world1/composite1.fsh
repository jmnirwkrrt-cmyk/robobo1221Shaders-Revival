#version 120
#define REVIVAL_OTHER_DIMENSION
#define REVIVAL_END_DIMENSION
// P07: AR2 sky-ray diagnostic (0 original depth ray, 1 independent ray).
#define REVIVAL_AR2_SKY_RAY_MODE 1 //[0 1]
#include "/lib/util/fastMath.glsl"

#include "/lib/util/colorRange.glsl"

#define DYNAMIC_HANDLIGHT

//-------------------------------------------------//

#include "/lib/options/options.glsl"
#include "/lib/revival/skyFrame.glsl"
#include "/lib/revival/magicEffects.glsl"
// P12: explicitly set automatic mode in each loaded dimension program.
#if REVIVAL_SKY_MODE == 4
    #undef REVIVAL_EFFECTIVE_SKY_MODE
    #define REVIVAL_EFFECTIVE_SKY_MODE 3
#endif


/*

//----------------------------------------------------------------------------------------------------------------------------------------------------//

Standard shader configuration.

const float 	wetnessHalflife 			= 70.0; //[0.0 10.0 20.0 30.0 40.0 50.0 60.0 70.0 80.0 90.0 100.0 110.0 120.0 130.0 140.0]
const float 	drynessHalflife 			= 70.0; //[0.0 10.0 20.0 30.0 40.0 50.0 60.0 70.0 80.0 90.0 100.0 110.0 120.0 130.0 140.0]

const int 		noiseTextureResolution  	= 1024;

const float		sunPathRotation				= -40.0; //[-50.0 -40.0 -30.0 -20.0 -10.0 0.01 10.0 20.0 30.0 40.0 50.0]

const float 	ambientOcclusionLevel 		= 1.0; //[0.0 0.25 0.5 0.75 1.0]

const float		eyeBrightnessHalflife		= 16.0; //[1.0 2.0 3.0 4.0 5.0 6.0 7.0 8.0 9.0 10.0 11.0 12.0 13.0 14.0 16.0 18.0 20.0 24.0 28.0 32.0 ]

const bool 		gcolorMipmapEnabled			= true;
const bool 		gaux2MipmapEnabled			= true;
const bool 		gaux4MipmapEnabled			= true;
const bool 		gnormalMipmapEnabled		= true;

//----------------------------------------------------------------------------------------------------------------------------------------------------//

Texture Formats

const int 		gcolorFormat				= RGBA16;
const int 		gaux1Format					= RGB10_A2;
const int 		gaux2Format					= RGBA16;
const int 		gaux3Format					= RGB10_A2;
const int 		gaux4Format					= RGB10_A2;
const int 		gnormalFormat				= RGBA16;
const int 		compositeFormat				= RGBA16;
*/

//----------------------------------------------------------------------------------------------------------------------------------------------------//

//-------------------------------------------------//

varying vec4 texcoord;

varying vec3 lightVector;
varying vec3 sunVec;
varying vec3 moonVec;
varying vec3 upVec;
varying vec3 revivalAtmosphereUp;

varying float handLightMult;

uniform sampler2D gcolor;
uniform sampler2D composite;
uniform sampler2D gdepthtex;
uniform sampler2D depthtex1;
uniform sampler2D gdepth;
uniform sampler2D gaux1;
uniform sampler2D gaux2;
uniform sampler2D gaux4;
uniform sampler2D gnormal;
uniform sampler2D noisetex;

uniform sampler2D shadowtex1;
uniform sampler2D shadowtex0;
uniform sampler2D shadowcolor0;

uniform mat4 gbufferModelViewInverse;
uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferProjection;
uniform mat4 shadowModelView;
uniform mat4 shadowProjection;

uniform vec3 cameraPosition;

uniform ivec2 eyeBrightnessSmooth;

uniform float rainStrength;
uniform float wetness;
uniform float frameTimeCounter;

uniform float viewWidth;
uniform float viewHeight;

uniform float far;
uniform float near;

uniform int isEyeInWater;
uniform int worldTime;
uniform int worldDay;
uniform int heldItemId;
uniform int heldItemId2;
uniform int moonPhase;
uniform float revivalColdBiome;
uniform float nightVision;
uniform vec3 skyColor;

const float pi = 3.141592653589793238462643383279502884197169;

float comp = 1.0-near/far/far;

float timefract = worldTime;


mat2 time = mat2(vec2(
				((clamp(timefract, 23000.0f, 25000.0f) - 23000.0f) / 1000.0f) + (1.0f - (clamp(timefract, 0.0f, 2000.0f)/2000.0f)),
				((clamp(timefract, 0.0f, 2000.0f)) / 2000.0f) - ((clamp(timefract, 9000.0f, 12000.0f) - 9000.0f) / 3000.0f)),

				vec2(

				((clamp(timefract, 9000.0f, 12000.0f) - 9000.0f) / 3000.0f) - ((clamp(timefract, 12000.0f, 12750.0f) - 12000.0f) / 750.0f),
				((clamp(timefract, 12000.0f, 12750.0f) - 12000.0f) / 750.0f) - ((clamp(timefract, 23000.0f, 24000.0f) - 23000.0f) / 1000.0f))
);	//time[0].xy = sunrise and noon. time[1].xy = sunset and mindight.

float transition_fading = 1.0-(
    clamp(0.00333333*timefract - 40.,0.0,1.0)-
    clamp(0.00333333*timefract - 43.3333,0.0,1.0)+
    clamp(0.005*timefract - 110.,0.0,1.0)-
    clamp(0.005*timefract - 117.,0.0,1.0)
);

float getEyeBrightnessSmooth = 1.0 - pow3(clamp(eyeBrightnessSmooth.y / 220.0f,0.0,1.0));

//Unpack textures.
vec3 color = 			texture2D(gcolor, texcoord.st).rgb;
vec3 normal = 			texture2D(gnormal, texcoord.st).rgb * 2.0 - 1.0;
vec3 compositeNormals = texture2D(composite, texcoord.st).rgb * 2.0 - 1.0;
vec4 aux = 				texture2D(gaux1, texcoord.st);
vec4 aux2 = 			texture2D(gdepth, texcoord.st);
vec4 forWardAlbedo = 	texture2D(gaux2, texcoord.st);
float pixeldepth = 		texture2D(gdepthtex, texcoord.st).x;
float pixeldepth2 = 	texture2D(depthtex1, texcoord.st).x;

float land = 			float(pixeldepth2 < comp);
float land2 = 			float(pixeldepth < comp);

float translucent = 	float(aux.g > 0.09 && aux.g < 0.11);
// Material tag for textured/unlit particles in the P09 g-buffer.
// The 0.63 material flag is alpha-blended with the old G-buffer for
// smoke and translucent muzzle flashes. The P09 narrow interval missed many
// fragments, causing them to receive terrain shadows at certain view angles.
// No solid terrain materials use this intermediate band in the current pack.
float revivalIsParticle = float(aux.g > 0.55 && aux.g < 0.70);
float emissive =         float((aux.g > 0.34 && aux.g < 0.36) || (aux.g > 0.399 && aux.g < 0.45));
float iswater = 		float(aux2.g > 0.12 && aux2.g < 0.28);
float istransparent = 	float(aux2.g > 0.28 && aux2.g < 0.32);
float hand = 			float(aux2.g > 0.85 && aux2.g < 0.87);

#include "/lib/util/spaceConversions.glsl"
#ifdef REVIVAL_FORGE_BRIDGE
#include "/lib/revival/forgeBridge.glsl"
#endif

float expDepth(float dist){
	return (far * (dist - near)) / (dist * (far - near));
}

float getDepth(float depth) {
    return (near * far) / (near * depth + (far * (1.0 - depth)));
}

float ld(float dist) {
    return (2.0 * near) / (far + near - dist * (far - near));
}

vec4 bilateralTexture(sampler2D sample, vec2 position, float lod){

	const vec2 offset[4] = vec2[4](
		vec2(1.0, 0.0),
		vec2(0.0, 1.0),
		vec2(-1.0, 0.0),
		vec2(0.0, -1.0)
	);

	float totalWeight = 0.0;
	vec4 result = vec4(0.0);

	float linearDepth = ld(pixeldepth2);
	vec2 offsetMult = 5.0 / vec2(viewWidth, viewHeight);

	for (int i = 0; i < 4; i++){

		vec2 coord = offset[i] * offsetMult + position;

		vec3 offsetNormal = texture2D(gnormal, coord, lod).rgb * 2.0 - 1.0;
		float normalWeight = pow32(abs(dot(offsetNormal, normal)));

		float offsetDepth = ld(texture2D(depthtex1, coord).r);
		float depthWeight = 1.0 / (abs(linearDepth - offsetDepth) + 1e-8);

		float weight = normalWeight * depthWeight;

		result = texture2D(sample, coord, lod) * weight + result;

		totalWeight += weight;
	}

	result /= max(totalWeight, 1.0e-7);

	return max(result, 0.0);
}

float getEmissiveLightmap(vec4 lightmaps, bool isSolid){

	float lightmap = lightmaps.r * 2.03;
	
	lightmap		= pow(lightmap, 0.5 * EMISSIVE_LIGHT_ATTEN);
	lightmap 		= 1.0 / (1.0 - lightmap) - 1.0;
	lightmap 		= clamp(lightmap, 0.0, 100000.0);
	
	lightmap 		*= 0.08 * (1.0 + mix(getEyeBrightnessSmooth,1.0,time[1].y) / 0.08) * 0.03;
	
	lightmap		= mix(lightmap, 1.0, float(isSolid) * emissive); //Prevent glowstone and all emissive stuff to clip with the lightmap
	lightmap		= mix(lightmap, 1.0, float(isSolid) * handLightMult * hand);

	return lightmap * EMISSIVE_LIGHT_MULT;
}

float getSkyLightmap(float l){
	return pow(l, 0.5 * skyLightAtten);
}

vec3 fragpos = toScreenSpace(gbufferProjectionInverse, vec3(texcoord.st, pixeldepth));
vec3 uPos = fNormalize(fragpos);

vec3 fragpos2 = toScreenSpace(gbufferProjectionInverse, vec3(texcoord.st, pixeldepth2));

vec3 worldPosition = toWorldSpace(gbufferModelViewInverse, fragpos).rgb;
vec3 worldPosition2 = toWorldSpace(gbufferModelViewInverse, fragpos2).rgb;

vec3 getEmessiveGlow(vec3 color, vec3 emissivetColor, vec3 emissiveMap, float emissive){

	emissiveMap = (emissivetColor * 20.0) * (sqrt(dot(color, color)) * emissive) + emissiveMap;

	return emissiveMap;
}

#ifdef DYNAMIC_HANDLIGHT
	float getHandItemLightFactor(vec3 fragpos, vec3 normal){
		float handItemLightFactor = sqrt(dot(fragpos, fragpos));

			  handItemLightFactor = (1.0 - smoothstep(0.0, 12.0, handItemLightFactor)) * 0.46;
			  handItemLightFactor *= pow2(clamp(mix(1.0, max(dot(-normalize(fragpos),normal),0.0), handItemLightFactor), 0.0, 1.0));
		
			  handItemLightFactor = getEmissiveLightmap(vec4(handItemLightFactor), true);
	
		
		return handItemLightFactor * max(handLightMult,
#ifdef REVIVAL_FORGE_BRIDGE
        float(revivalBridgeBlueHeld)
#else
        0.0
#endif
        );
	}

	float handItemLightFactor = getHandItemLightFactor(fragpos2, normal);
	float emissiveLM = getEmissiveLightmap(aux, true) + handItemLightFactor;
#else
	float emissiveLM = getEmissiveLightmap(aux, true);
#endif

float OrenNayar(vec3 v, vec3 l, vec3 n, float r) {
    if(r<=0.0001)return max(0.0,dot(normalize(n),normalize(l)));
    
    r *= r;
    
    float NdotL = dot(n,l);
    float NdotV = dot(n,v);
    
    float t = max(NdotL,NdotV);
    float g = max(0.0, dot(v - n * NdotV, l - n * NdotL));
    float c = g/max(abs(t),.0001) - g*t;
    
    float a = 0.285 / (r+0.57) + 0.5;
    float b = 0.45 * r / (r+0.09);

    return max(0.0, NdotL) * ( b * c + a);

}

#include "/lib/util/etc/nightDesat.glsl"
#include "/lib/util/noise.glsl"
#include "/lib/util/etc/cloudCoverage.glsl"
#include "/lib/lightColor.glsl"
#include "/lib/util/dither.glsl"
#include "/lib/util/phases.glsl"
#include "/lib/fragment/position/shadowPos.glsl"
#include "/lib/fragment/shading/shadows.glsl"
// ID mapping in 1.12.2 vanilla inventory (as already used by P13 hands).
vec3 revivalHeldLampTint() {
#ifdef REVIVAL_FORGE_BRIDGE
    if(revivalBridgeBlueHeld==1)return vec3(.08,.3,1.0);
#endif
    if (heldItemId == 169 || heldItemId2 == 169) return vec3(0.60, 0.86, 1.12); // sea lantern
    if (heldItemId == 138 || heldItemId2 == 138 || heldItemId == 198 || heldItemId2 == 198)
        return vec3(0.78, 0.91, 1.03); // beacon / end rod
    if (heldItemId == 76 || heldItemId2 == 76 || heldItemId == 75 || heldItemId2 == 75)
        return vec3(1.06, 0.16, 0.08); // redstone torch
    if (heldItemId == 89 || heldItemId2 == 89) return vec3(1.0, 0.66, 0.23); // glowstone
    return emissiveLightColor;
}
#include "/lib/fragment/shading/shadingForward.glsl"
#include "/lib/fragment/sky/skyGradient.glsl"
#include "/lib/fragment/sky/calcClouds.glsl"
#include "/lib/fragment/sky/calcStars.glsl"
#include "/lib/fragment/sky/revivalAurora.glsl"
#include "/lib/fragment/sky/revivalRainbow.glsl"
#include "/lib/fragment/gaux2Forward.glsl"
#include "/lib/displacement/normalDisplacement/waterBump.glsl"
#include "/lib/fragment/caustics.glsl"
#include "/lib/fragment/waterFog.glsl"

float getSubSurfaceScattering(){
	float cosV = pow10(clamp(dot(uPos.xyz, lightVector), 0.0, 1.0)) * 4.0;
		  cosV /= cosV * 0.01 + 1.0;

	return clamp(cosV, 0.0, 90.0);
}

#ifdef GLOBAL_ILLUMINATION
	vec3 getGlobalIllumination(vec2 uv){

		const float lod = 2.5;

		vec3 globalIllumination = bilateralTexture(gaux4, uv, lod).rgb;
		globalIllumination=clamp(globalIllumination,vec3(0.0),vec3(.95));
        globalIllumination /= max(vec3(.05),1.0-globalIllumination);
		
		return getDesaturation(globalIllumination, min(emissiveLM, 1.0));
	}
#endif

vec3 shadows = getShadow(pixeldepth2, normal, 2.0, true, false);

float revivalNightVision() {
#if REVIVAL_NIGHT_VISION_MODE == 0
    return 0.0;
#elif REVIVAL_NIGHT_VISION_MODE == 2
    return 1.0;
#else
    return clamp(nightVision, 0.0, 1.0);
#endif
}

// Reconstruct a modest neutral ambient term for genuine NV effects. This is
// applied *before* the final tonemap, so dark textures retain their detail.
vec3 revivalParticleShading(vec3 albedo) {
    float sky = clamp(aux.z, 0.0, 1.0);
    float lamp = clamp(aux.r * 2.0, 0.0, 1.0);
#if REVIVAL_PARTICLE_LIGHT_MODE == 0
    float ambient = clamp(0.28 + 0.25 * sky + 0.48 * lamp, 0.20, 1.05);
#elif REVIVAL_PARTICLE_LIGHT_MODE == 1
    // White smoke is not a shadow decal. Prevent the old terrain light
    // calculation from nearly blackening a neutral translucent particle.
    float ambient = clamp(0.64 + 0.15 * sky + 0.22 * lamp, 0.62, 1.05);
#else
    // Diagnostic: no ambient darkening. Useful to isolate alpha compositing.
    float ambient = 1.0;
#endif
    return albedo * (ambient * REVIVAL_PARTICLE_BRIGHTNESS +
                     revivalNightVision() * REVIVAL_NIGHT_VISION_STRENGTH * 0.6);
}

vec3 getShading(vec3 color){

	float skyLightMap = getSkyLightmap(aux.z);
    #ifdef REVIVAL_CAVE_LIGHT_FIX
        // Vanilla skylight is zero in sealed caves; the shadow map alone is
        // not proof of exposure to the sky (it can fall outside its range).
        float revivalSkyVisibility = smoothstep(0.0, 0.16, clamp(aux.z, 0.0, 1.0));
    #endif

	float diffuse = mix(OrenNayar(fragpos.rgb, lightVector, normal, 0.0), 1.0, translucent * 0.5) * (revivalSunVisibility * transition_fading);
		  diffuse = diffuse * mix(1.0, pow(skyLightMap, 0.25) * 0.9 + 0.1, isEyeInWater * (1.0 - iswater));
		  diffuse = clamp(diffuse*1.01-0.01, 0.0, 1.0);

#if defined(REVIVAL_COLORED_HANDLIGHT) && defined(DYNAMIC_HANDLIGHT)
    // P20: calculate the vanilla BLOCK light and the HANDHELD light separately.
    // Never add a blue/red tint on top of an already-warm torch contribution.
    float vanillaBlockLM = getEmissiveLightmap(aux, true);
    vec3 vanillaBlockLight = vanillaBlockLM * mix(emissiveLightColor, vec3(1.0), vanillaBlockLM * 0.05);
    vec3 handheldLampColor = mix(emissiveLightColor, revivalHeldLampTint(),
                                 clamp(REVIVAL_COLORED_HANDLIGHT_STRENGTH, 0.0, 1.0));
    vec3 emissiveLightmap = vanillaBlockLight + handItemLightFactor * handheldLampColor;
#else
    vec3 emissiveLightmap = emissiveLM * mix(emissiveLightColor, vec3(1.0), emissiveLM * 0.05);
#endif
#ifdef REVIVAL_FORGE_BRIDGE
    vec4 bridgeLamp = revivalBridgeLighting(cameraPosition + worldPosition,
        normalize(mat3(gbufferModelViewInverse) * normal), emissive<0.5 && hand<0.5);
    vec4 diffuseSample = vec4(0.0);
    if(emissive<0.5 && hand<0.5)diffuseSample = revivalBridgeDiffuseSample(cameraPosition+worldPosition,
        normalize(mat3(gbufferModelViewInverse)*normal));
    vec3 diffuseRGB=diffuseSample.rgb;
    float diffusePeak=max(diffuseRGB.r,max(diffuseRGB.g,diffuseRGB.b));
    if(diffusePeak>0.001 && emissive<0.5 && hand<0.5){
        float blockLM=getEmissiveLightmap(aux,true);
        vec3 oldBlock=blockLM*mix(emissiveLightColor,vec3(1.0),blockLM*0.05);
        emissiveLightmap=max(emissiveLightmap-oldBlock,vec3(0.0))+
            mix(oldBlock,diffuseRGB/diffusePeak*dot(oldBlock,vec3(.2126,.7152,.0722)),diffuseSample.a);
    }
    // P37: replace the *chromaticity* of vanilla block light, not merely add
    // a second coloured halo to a warm lightmap. The original luminance stays
    // familiar while tinted glass affects bridgeLamp.rgb via the voxel DDA.
    float bridgePeak = max(bridgeLamp.rgb.r, max(bridgeLamp.rgb.g, bridgeLamp.rgb.b));
    if (bridgeLamp.a > 0.00001 && bridgePeak > 0.00001 && emissive < 0.5 && hand < 0.5) {
        float blockLM = getEmissiveLightmap(aux, true);
        vec3 oldBlock = blockLM * mix(emissiveLightColor, vec3(1.0), blockLM * 0.05);
        float oldLuminance = dot(oldBlock, vec3(0.2126, 0.7152, 0.0722));
        vec3 bridgeChroma = bridgeLamp.rgb / bridgePeak;
        float bridgePower = clamp(bridgePeak * 0.75 * EMISSIVE_LIGHT_MULT, 0.0, 1.25);
        float resultingIntensity = max(oldLuminance, bridgePower);
        vec3 replacement = bridgeChroma * resultingIntensity;
        float authority = clamp(bridgeLamp.a * 5.0 * REVIVAL_BRIDGE_RGB_STRENGTH, 0.0, 1.0);
        emissiveLightmap = mix(emissiveLightmap, replacement, authority);
    }
#endif
    emissiveLightmap = getEmessiveGlow(color,emissiveLightmap, emissiveLightmap, emissive);

	float lightAbsorption = smoothstep(-0.1, 0.5, dot(upVec, sunVec));

	vec3 lightCol = mix(sunlight * lightAbsorption, moonlight, time[1].y) * max(dynamicCloudCoverage * 2.4 - 1.4, 0.0) * sunlightAmount;
	vec3 sunlightDirect = lightCol * (shadows * diffuse) * (1.0 + (getSubSurfaceScattering() * translucent));
#ifdef REVIVAL_FORGE_BRIDGE
    if(revivalBridgeBodyCount>0)sunlightDirect+=revivalBridgeBodyLighting(normal,lightVector,shadows,transpose(mat3(gbufferModelViewInverse)))*sunlightAmount;
#endif
    #ifdef REVIVAL_CAVE_LIGHT_FIX
        sunlightDirect *= revivalSkyVisibility;
    #endif

	vec3 indirectLight = mix(ambientlight, lightCol * lightAbsorption, mix(mix(mix(0.175, 0.0, rainStrength),0.0,time[1].y), 0.0, 1.0 - skyLightMap)) * (0.14 * skyLightMap * shadowDarkness) + (minLight * (1.0 - skyLightMap)
    #ifdef REVIVAL_CAVE_LIGHT_FIX
        * REVIVAL_CAVE_FLOOR
    #endif
    );
	
	vec3 globalIllumination = vec3(0.0);

	#if defined WATER_CAUSTICS && !defined PROJECTED_CAUSTICS
		sunlightDirect = waterCaustics(sunlightDirect, fragpos2);
	#endif
	
	#ifdef GLOBAL_ILLUMINATION
		globalIllumination = getGlobalIllumination(texcoord.st) * (lightCol * transition_fading) * revivalSunVisibility;
        #ifdef REVIVAL_CAVE_LIGHT_FIX
            // This GI pass samples surface shadow-color textures. Limit
            // sunlight GI bleed where Minecraft reports no skylight.
            globalIllumination *= mix(0.03, 1.0, smoothstep(0.01, 0.42, clamp(aux.z, 0.0, 1.0)));
        #endif
	#endif

    // The vanilla nightVision uniform is available to OptiFine 1.12.2.
    // Do not rely on final-pass gamma: it cannot recover black cave albedo.
    vec3 revivalNightLight = vec3(revivalNightVision() * REVIVAL_NIGHT_VISION_STRENGTH);
    return ((sunlightDirect + indirectLight) + globalIllumination + emissiveLightmap + revivalNightLight) * color;
}

#ifdef VOLUMETRIC_LIGHT

float getVolumetricRays(){
	const float increment = 4.0 / VL_QUALITY;
	float startRay = 0.2;
	const float endRay = VL_DISTANCE;

	startRay += dither * increment;
#ifdef REVIVAL_VL_LINEAR_RAY
    // All view-to-shadow transforms up to biasedShadows are affine. Their
    // origin and direction are constant for this pixel, even underwater.
    // Preserve the non-linear shadow distortion per sample below.
    vec3 revivalShadowOrigin = toShadowSpace(vec3(0.0));
    vec3 revivalViewRay = toScreenSpace(gbufferProjectionInverse,
                                       vec3(texcoord.st, expDepth(1.0)));
    vec3 revivalShadowDirection = toShadowSpace(revivalViewRay) - revivalShadowOrigin;
#endif


	float weight = -increment / (startRay - 128.0);
	float ray = 0.0;

	while (startRay < endRay){
		if (startRay > getDepth(pixeldepth)) break;

#ifdef REVIVAL_VL_LINEAR_RAY
        vec3 rayMarchedPosition = revivalShadowOrigin + revivalShadowDirection * startRay;
#else
		vec3 rayMarchedPosition = toScreenSpace(gbufferProjectionInverse, vec3(texcoord.st, expDepth(startRay)));
	         rayMarchedPosition = toShadowSpace(rayMarchedPosition);
#endif
		     rayMarchedPosition = biasedShadows(rayMarchedPosition);
			 rayMarchedPosition.b += 0.0005;

		// A ray outside the actual shadow atlas must not sample its edge
        // texture, which produced phantom shafts and unstable crack rays.
        float shadowSampleBack = 0.0;
        if (rayMarchedPosition.x > 0.002 && rayMarchedPosition.x < 0.998 &&
            rayMarchedPosition.y > 0.002 && rayMarchedPosition.y < 0.998 &&
            rayMarchedPosition.z > 0.0 && rayMarchedPosition.z < 1.0) {
            shadowSampleBack = shadowStep(shadowtex1, rayMarchedPosition);
        }

		#if defined PROJECTED_CAUSTICS && defined WATER_CAUSTICS
			float shadowSampleFront = 0.0;
            if (rayMarchedPosition.x > 0.002 && rayMarchedPosition.x < 0.998 &&
                rayMarchedPosition.y > 0.002 && rayMarchedPosition.y < 0.998 &&
                rayMarchedPosition.z > 0.0 && rayMarchedPosition.z < 1.0) {
                shadowSampleFront = shadowStep(shadowtex0, rayMarchedPosition);
            }
			float colorSample = length(texture2D(shadowcolor0, rayMarchedPosition).rgb * 10.0);

			ray += mix(shadowSampleFront, shadowSampleBack, colorSample);
		#else
			ray += shadowSampleBack;
		#endif

		startRay += increment;
	}

	return ray * weight * (1.0 - isEyeInWater * 0.5);
}


#else

float getVolumetricRays(){
	return 0.0;
}

#endif

#ifdef VOLUMETRIC_CLOUDS

float getVolumetricCloudNoise(vec3 p, float structure, float layerCover, float deck){
#if REVIVAL_CLOUD_RENDERER == 0
    // P24: REAL P17 / Extreme classic 3D morphology. Preserve the four noise
    // octaves, quadratic density response and their unwarped coordinates.
    // P20's independent weather still controls dynamicCloudCoverageMult,
    // but no 2D column mask or discontinuous cloud-cell scale is applied.
    float wind = abs(frameTimeCounter - 0.5);
    p.xz += wind;
    // First deck has larger horizontal cells than the second one, with no
    // stretching on Y and no extra noise octave (retains classic morphology).
    if (deck < 0.5) p.xz /= max(REVIVAL_CLOUD_LOWER_SCALE, 1.0);
    p *= 0.02;
    float noise = noise3D(vec3(p.x - wind * 0.01, p.y, p.z - wind * 0.015));
    noise += 0.2857142857142857 * noise3D(p * 3.5);
    noise += 0.1632653061224490 * abs(noise3D(p * 6.125) * 2.0 - 1.0);
    noise += 0.0816326530612245 * abs(noise3D(p * 12.25) * 2.0 - 1.0);
    // Keep precipitation from mandating overcast; use actual weather profiles.
    noise = pow2(max(1.0 - noise * 1.5 * dynamicCloudCoverageMult, 0.0)) * 0.0303030;
    return clamp(noise * 10.0, 0.0, 1.0);
#else

    float wind = abs(frameTimeCounter - 0.5);
#ifdef REVIVAL_CLOUD_SHAPE_BREAKUP
    // Very mild warp only. Large synchronized offsets were making elongated
    // webbing rather than the rounded masses of original Extreme.
    p.xz += (structure - 0.5) * vec2(17.0, -13.0);
#endif
    p.xz += wind;
	
    // P22: recover the original Robobo large-scale 3-D mass morphology.
    // P21 scaled *all three axes* and made the already-thin cloud strata
    // look like horizontal magic-noise threads. Apply size only horizontally.
    float revivalSizeDistribution = mix(1.0 - REVIVAL_CLOUD_CELL_VARIATION,
          1.0 + REVIVAL_CLOUD_CELL_VARIATION, smoothstep(0.20, 0.80, structure));
    p.xz *= 0.02 / max(REVIVAL_CLOUD_CELL_SIZE * revivalSizeDistribution, 0.40);
    p.y *= 0.02;

	float noise = noise3D(vec3(p.x - wind * 0.01, p.y, p.z - wind * 0.015));
		  noise = 0.28571428571428571428571428571429 * noise3D(p * 3.5) + noise;
		  noise = 0.16326530612244897959183673469388 * abs(noise3D(p * 6.125) * 2.0 - 1.0) + noise;
		  noise = 0.08163265306122448979591836734694 * abs(noise3D(p * 12.25) * 2.0 - 1.0) + noise;

#if REVIVAL_WEATHER_DECOUPLE == 1
    // P22: instead of the P20 narrow binary cloudSignal cutoff, use a smooth
    // polynomial density field like Robobo 7.1. Weather changes the isosurface
    // threshold continuously; opacity is applied ONCE in the compositing loop.
    // Clear skies remain clear without flattening populated weather patterns.
    float cover = clamp(layerCover, 0.0, 1.0);
#if REVIVAL_CLOUD_VOLUME_MODEL == 1
    // P23: Reintroduce the actual Extreme 7.1 density transfer (quadratic
    // response to fractal 3D noise), while keeping P20 weather template
    // selection. Vary the threshold slowly by cloud column: distinct masses,
    // not the 2D line-like threshold field of P20/P22.
    float localCover = clamp(cover + (structure - 0.5) * 0.14, 0.0, 1.0);
    float threshold = 1.5 * mix(1.84, 0.76, localCover) /
                      max(VOLUMETRIC_CLOUDS_COVERAGE, 0.10);
    float baseDensity = pow(max(1.0 - noise * threshold, 0.0), 2.0);
    // Same order of magnitude as the original 0.303 factor. Apply density
    // only once in the compositing loop, as in P20 onward.
    return baseDensity * 0.285 * smoothstep(0.018, 0.11, cover);
#else
    // P22 density, retained for A/B comparison in OptiFine.
    float threshold = mix(2.05, 0.87, cover);
    float cloudBody = pow(max(1.0 - noise * threshold, 0.0), 2.0);
    return cloudBody * 0.027 * smoothstep(0.045, 0.20, cover);
#endif
#else
    noise *= 1.0 - rainStrength * 0.5;
    noise = pow2(max(1.0 - noise * 1.5 * dynamicCloudCoverageMult, 0.0)) * 0.0303030;
#ifdef REVIVAL_CLOUD_SHAPE_BREAKUP
    float clusters = mix(1.0, smoothstep(0.24, 0.78, structure), REVIVAL_CLOUD_CLUSTER_STRENGTH);
    noise *= clusters;
#endif
    return clamp(noise * 10.0, 0.0, 1.0);
#endif
#endif // REVIVAL_CLOUD_RENDERER == 0
}

vec3 getVolumetricCloudPosition(float depth)
{
	vec3 position = toScreenSpace(gbufferProjectionInverse, vec3(texcoord.st, expDepth(depth)));
	     position = toWorldSpace(gbufferModelViewInverse, position);

	return position + cameraPosition;
}

vec4 getVolumetricCloudsColor(vec3 wpos, float revivalCloudLayer){
#ifdef REVIVAL_FORGE_BRIDGE
    if(revivalBridgeCumulus()<=.001)return vec4(0.0);
    if(revivalBridgeProtocolVersion>=4.0 && revivalBridgeAtmosphereValid==1 && wpos.y>revivalBridgeAtmosphereTop-80.0)return vec4(0.0);
#endif
	
#if REVIVAL_CLOUD_RENDERER == 0
    // Restore coherent original volumetric mass from the last known-good P17.
    // Thin high-altitude cirrus remains in calcClouds.glsl; do not force this
    // lower cumulus generator to produce a second, flattened 3D cloud layer.
    // P26: two INDEPENDENT volumes made by the proven P17/P24 classic
    // 3D density function. No noise stretching or cirrus substitution.
    float height = VOLUMETRIC_CLOUDS_HEIGHT;
    float layerCover = revivalCloudiness;
    float layerThickness = VOLUMETRIC_CLOUDS_THICKNESS;
#ifdef REVIVAL_SECOND_VOLUME_LAYER
    if (revivalCloudLayer > 0.5) {
        height += REVIVAL_EFFECTIVE_UPPER_OFFSET;
        layerThickness *= REVIVAL_CLOUD_UPPER_THICKNESS;
        layerCover = revivalUpperCloudiness;
    }
#endif
#ifdef REVIVAL_FORGE_BRIDGE
    // Dense atmospheres: persistent lower cumulus at >=1.2 bar, and only
    // extremely dense atmospheres develop a similarly thick upper deck.
    if (revivalCloudLayer > 0.5)
        layerCover = max(layerCover, revivalBridgeDenseHighClouds());
    else
        layerCover = max(layerCover, revivalBridgeDenseLowClouds());
#endif
    if (layerCover < 0.045) return vec4(0.0);
#else
    float height = VOLUMETRIC_CLOUDS_HEIGHT;
    // P20 layers share the ray march but have separate vertical shapes.
    float layerCover = revivalCloudiness;
    float layerThickness = VOLUMETRIC_CLOUDS_THICKNESS;
#ifdef REVIVAL_UPPER_CLOUD_LAYER
#if REVIVAL_WEATHER_DECOUPLE == 1
    bool upperLayer = (wpos.y > (VOLUMETRIC_CLOUDS_HEIGHT + REVIVAL_EFFECTIVE_UPPER_OFFSET * 0.52));
    if (upperLayer) {
        height += REVIVAL_EFFECTIVE_UPPER_OFFSET;
        layerThickness *= 0.38;
        layerCover = revivalUpperCloudiness;
    } else {
        layerThickness *= 0.72;
    }
    if (layerCover < 0.025) return vec4(0.0);
#endif
#endif
#endif // REVIVAL_CLOUD_RENDERER == 0
    // Low-frequency coverage field for each cloud column.
    // A rotated / non-axis-aligned UV avoids too-obvious repetition.
    float structure = 0.5;
#if REVIVAL_CLOUD_RENDERER != 0
    vec2 cloudWind = vec2(frameTimeCounter * 0.000009, frameTimeCounter * 0.000004);
    vec2 cloudUV = mat2(0.8090, -0.5878, 0.5878, 0.8090) * wpos.xz * 0.000095 + cloudWind;
    structure = texture2D(noisetex, cloudUV).r;
#ifdef REVIVAL_CLOUD_HEIGHT_VARIATION
    // Asymmetric: cloud towers rise much farther than the bases drop.
#if REVIVAL_WEATHER_DECOUPLE == 1
    // Vertical warping is deliberately small, so clouds do not become
    // stringy horizontal threads at high user-defined variance values.
    height += (smoothstep(0.20, 0.85, structure) - 0.50) *
               min(REVIVAL_CLOUD_HEIGHT_VARIANCE, 40.0) * 0.65;
#else
    height += (smoothstep(0.04, 0.96, structure) - 0.16) * REVIVAL_CLOUD_HEIGHT_VARIANCE;
#endif
#endif
#endif // REVIVAL_CLOUD_RENDERER != 0
	float distRatio = layerThickness;  	//Distance between top and bottom of the cloud in block * 10.

	float maxHeight = (distRatio * 0.5) + height;
	float minHeight = height - (distRatio * 0.5);

	if (wpos.y < minHeight || wpos.y > maxHeight){
		return vec4(0.0);
	} else {

		float sunViewCos = max(dot(sunVec, uPos.xyz), 0.0);
			//Inverse Square Root
			//Min it to prevent black dot bug on the sun
			sunViewCos = min((0.5 / sqrt(1.0 - sunViewCos)) - 0.5, 100000.0);
			//Reinhard to prevent over exposure
			sunViewCos /= 1.0 + sunViewCos * 0.01; 

		float moonViewCos = max(dot(moonVec, uPos.xyz), 0.0);
			//Inverse Square Root
			//Min it to prevent black dot bug on the moon
			moonViewCos = min((0.5 / sqrt(1.0 - moonViewCos)) - 0.5, 100000.0);
			//Reinhard to prevent over exposure
			moonViewCos /= 1.0 + moonViewCos * 0.01; 

		float sunUpCos = clamp(dot(sunVec, upVec) * 0.9 + 0.1, 0.0, 1.0);
		float MoonUpCos = clamp(dot(moonVec, upVec) * 0.9 + 0.1, 0.0, 1.0);
        #ifdef REVIVAL_SKY_TIME_STABLE
            sunUpCos = clamp(revivalSunDaylightCos(worldTime)*0.9+0.1,0.0,1.0);
            MoonUpCos = clamp(-revivalSunDaylightCos(worldTime)*0.9+0.1,0.0,1.0);
        #endif

        float cloudAlpha = getVolumetricCloudNoise(wpos, structure, layerCover, revivalCloudLayer);
#if REVIVAL_CLOUD_RENDERER == 0 && defined(REVIVAL_SECOND_VOLUME_LAYER)
        // The lower classic layer keeps its exact original density transfer.
        // The upper cloud deck has independent weather coverage.
        if (revivalCloudLayer > 0.5) cloudAlpha *= clamp(layerCover * 1.8, 0.0, 1.0);
#endif
		// Original pow12 became visibly thread-like when combined with the
        // low-opacity two-layer P20 clouds. Preserve tapered cloud bases
        // while giving the cloudy/overcast profiles actual vertical volume.
#if REVIVAL_CLOUD_RENDERER == 0
        float cloudTreshHold = pow12(1.0 - clamp(distance(wpos.y, height) /
                                          max(distRatio * 0.5, 0.001), 0.0, 1.0));
#elif REVIVAL_WEATHER_DECOUPLE == 1
        float verticalFraction = clamp(distance(wpos.y, height) /
                                       max(distRatio * 0.5, 0.001), 0.0, 1.0);
#if REVIVAL_CLOUD_VOLUME_MODEL == 1
        // P23: squared bell profile, not fourth power of a linear taper.
        // The P22 falloff at half-layer height was 0.0625; this is 0.5625,
        // retaining genuine vertical volume rather than thin horizontal bands.
        float cloudTreshHold = pow(max(1.0 - verticalFraction * verticalFraction, 0.0), 2.0);
#else
        float cloudTreshHold = pow(max(1.0 - verticalFraction, 0.0), 4.0);
#endif
#else
        float cloudTreshHold = pow12(1.0f - clamp(distance(wpos.y, height) / (distRatio / 2.0f), 0.0f, 1.0f));
#endif

#ifdef REVIVAL_FORGE_BRIDGE
        // Continuous pressure-driven stratus: coverage alone cannot fill holes
        // in the noise field. Keep corrugation but put a floor under density.
        float deck = revivalCloudLayer > 0.5 ? revivalBridgeDenseHighClouds() : revivalBridgeDenseLowClouds();
        cloudAlpha = mix(cloudAlpha, max(cloudAlpha, 0.85), deck);
        float vertical = clamp(abs(wpos.y-height)/max(distRatio*0.5,0.001),0.0,1.0);
        cloudTreshHold = mix(cloudTreshHold, pow(1.0-vertical*vertical,2.0), deck);
#endif
		cloudAlpha *= cloudTreshHold;

		float absorption = clamp((-(minHeight - wpos.y) / distRatio), 0.0f, 1.0f);

		float sunLightAbsorption = pow3(absorption * 0.86) * dynamicCloudCoverage;

		vec3 dayTimeColor = (sunlight * 20.0) * sunUpCos;
			 dayTimeColor = sunlight * (sunlight * sunViewCos) * (64.0 * sqrt(sunLightAbsorption) * sunUpCos) + dayTimeColor;

		vec3 nightTimeColor = (moonlight * 20.0) * MoonUpCos;
			 nightTimeColor = (moonlight * moonViewCos) * (8.0 * sqrt(sunLightAbsorption) * MoonUpCos) + nightTimeColor;

		vec3 rainColor = (ambientlight * 64.0) * (sunLightAbsorption * (sqrt(sunUpCos) * 0.9 + 0.1)) + ambientlight;

		vec3 totalCloudColor = (dayTimeColor + nightTimeColor) * sunLightAbsorption;
			 #if REVIVAL_WEATHER_DECOUPLE == 1
             totalCloudColor = mix(totalCloudColor, rainColor,
                     clamp(revivalOvercast * 0.72 + rainStrength * 0.12, 0.0, 1.0));
#else
             totalCloudColor = mix(totalCloudColor, rainColor, rainStrength);
#endif

		vec3 cloudColor = mix(totalCloudColor,
                ambientlight * (0.25 + rainStrength * 0.20 + revivalOvercast * 0.35) * dynamicCloudCoverage,
                pow4(1.0 - absorption / 2.8)) * 0.5;

		return vec4(cloudColor, cloudAlpha);
	}
}

// Backward-compatible single-layer call, used by the original raymarch.
vec4 getVolumetricCloudsColor(vec3 wpos) {
    return getVolumetricCloudsColor(wpos, 0.0);
}

#if REVIVAL_CLOUD_RENDERER == 0 && defined(REVIVAL_SECOND_VOLUME_LAYER)
// Dedicated slab for each real 3-D cloud deck. The transparent gap between
// decks costs ZERO noise samples; the cirrus plane is independent and unchanged.
vec4 revivalRenderCloudDeck(vec4 accum, float deck,
                           vec3 cloudOrigin, vec3 cloudRay, float surfaceDist) {
    float centerY = VOLUMETRIC_CLOUDS_HEIGHT;
    float thickness = VOLUMETRIC_CLOUDS_THICKNESS;
    if (deck > 0.5) {
        centerY += REVIVAL_EFFECTIVE_UPPER_OFFSET;
        thickness *= REVIVAL_CLOUD_UPPER_THICKNESS;
        float upperCover = revivalUpperCloudiness;
#ifdef REVIVAL_FORGE_BRIDGE
        upperCover = max(upperCover, revivalBridgeDenseHighClouds());
#endif
        if (upperCover < 0.045) return accum;
    } else {
        float lowerCover = revivalCloudiness;
#ifdef REVIVAL_FORGE_BRIDGE
        lowerCover = max(lowerCover, revivalBridgeDenseLowClouds());
#endif
        if (lowerCover < 0.045) return accum;
    }

    float halfThickness = max(thickness * 0.5, 1.0);
    float slabBottom = centerY - halfThickness;
    float slabTop = centerY + halfThickness;
    float rayStart = 2.0;
    float rayEnd = REVIVAL_CLOUD_MAX_DISTANCE;
    float rayY = cloudRay.y;
    if (abs(rayY) < 0.000001) {
        if (cameraPosition.y + cloudOrigin.y < slabBottom ||
            cameraPosition.y + cloudOrigin.y > slabTop) return accum;
    } else {
        float t0 = (slabBottom - cameraPosition.y - cloudOrigin.y) / rayY;
        float t1 = (slabTop - cameraPosition.y - cloudOrigin.y) / rayY;
        rayStart = max(rayStart, min(t0, t1));
        rayEnd = min(rayEnd, max(t0, t1));
        if (rayEnd <= rayStart) return accum;
    }

    float stepLength = max((rayEnd - rayStart) /
                           max(13.0 * VOLUMETRIC_CLOUDS_QUALITY, 1.0), 0.25);
    float t = rayEnd - clamp(dither, 0.0, 1.0) * stepLength;
    // Skip the same far samples which the loop would reject behind terrain.
    // Keep the original sample spacing/phase rather than resampling clouds.
    if(surfaceDist < 1.0e10){
        float a=dot(cloudRay,cloudRay);
        float b=dot(cloudOrigin,cloudRay);
        float c=dot(cloudOrigin,cloudOrigin)-surfaceDist*surfaceDist;
        float disc=b*b-a*c;
        if(disc<0.0 || a<1.0e-12)return vec4(accum.rgb,0.0);
        float exitT=(-b+sqrt(max(disc,0.0)))/a;
        if(t>exitT){
            float rejected=min(ceil((t-exitT)/stepLength),ceil((t-rayStart)/stepLength));
            t-=max(rejected,0.0)*stepLength;
            accum.a=0.0;
        }
    }
    while (t > rayStart) {
        vec3 cloudDelta = cloudOrigin + cloudRay * t;
        float cloudDistance = length(cloudDelta);
        if (surfaceDist < cloudDistance) {
            accum.a = 0.0;
        } else {
            vec4 sampleCloud = getVolumetricCloudsColor(cameraPosition + cloudDelta, deck);
            sampleCloud.a = clamp(sampleCloud.a * VOLUMETRIC_CLOUDS_DENSITY, 0.0, 1.0);
            // The high deck is intentionally less opaque, but uses the SAME
            // classic morphology and the SAME per-slab step density.
            if (deck > 0.5) {
                float upperOpacity = REVIVAL_CLOUD_UPPER_OPACITY;
#ifdef REVIVAL_FORGE_BRIDGE
                upperOpacity = mix(upperOpacity, 0.95, revivalBridgeDenseHighClouds());
#endif
                sampleCloud.a *= upperOpacity;
            }
            sampleCloud.a *= 1.0 - smoothstep(REVIVAL_CLOUD_MAX_DISTANCE * 0.82,
                                              REVIVAL_CLOUD_MAX_DISTANCE, t);
            if (land2 > 0.9 && length(worldPosition) < cloudDistance)
                sampleCloud.rgb = renderGaux2(sampleCloud.rgb, compositeNormals);
            accum.rgb = mix(accum.rgb, sampleCloud.rgb,
                            min(sampleCloud.a * VOLUMETRIC_CLOUDS_DENSITY, 1.0));
            accum.a += sampleCloud.a * VOLUMETRIC_CLOUDS_DENSITY;
        }
        t -= stepLength;
    }
    return accum;
}

vec4 getVolumetricClouds(vec3 color) {
    vec4 result = vec4(pow(color, vec3(2.2)), 0.0);
    vec3 origin = toWorldSpace(gbufferModelViewInverse, vec3(0.0));
    vec3 ray = toWorldSpaceNoMAD(gbufferModelViewInverse,
        toScreenSpace(gbufferProjectionInverse, vec3(texcoord.st, expDepth(1.0))));
    vec3 fixedWorldPosition = mix(worldPosition2, worldPosition,
                                  iswater * (1.0 - isEyeInWater));
    float surfaceDist = land > 0.9 ? length(fixedWorldPosition) : 1.0e12;

    // Draw in BACK-to-FRONT order; when looking down from above both decks,
    // the low deck must be drawn first. No surface or cirrus pass is modified.
    if (cameraPosition.y > VOLUMETRIC_CLOUDS_HEIGHT + REVIVAL_EFFECTIVE_UPPER_OFFSET * 0.5) {
        result = revivalRenderCloudDeck(result, 0.0, origin, ray, surfaceDist);
        result = revivalRenderCloudDeck(result, 1.0, origin, ray, surfaceDist);
    } else {
        result = revivalRenderCloudDeck(result, 1.0, origin, ray, surfaceDist);
        result = revivalRenderCloudDeck(result, 0.0, origin, ray, surfaceDist);
    }
    return result;
}

#else
// P25 legacy raymarch, kept for A/B tests by disabling SECOND_VOLUME_LAYER.

vec4 getVolumetricClouds(vec3 color){

	vec4 clouds = vec4(pow(color, vec3(2.2)), 0.0);

    float nearPlane = 2.0;
    float farPlane = far;


    // P17: unit of ray parameter is view-space forward distance (NOT blocks of
    // view-distance chunks). The direction is reconstructed at depth=1 block
    // then transformed by the rotation component of the inverse model-view.
    vec3 revivalCloudLocalOrigin = toWorldSpace(gbufferModelViewInverse, vec3(0.0));
    vec3 revivalCloudDirection = toWorldSpaceNoMAD(gbufferModelViewInverse,
        toScreenSpace(gbufferProjectionInverse, vec3(texcoord.st, expDepth(1.0))));

#ifdef REVIVAL_CLOUD_EXTENDED_RANGE
    // Intersect the view ray with the actual cloud-height slab. This avoids
    // marching through empty air, and avoids clipping clouds to OptiFine's
    // opaque world draw distance `far` (typically only a few hundred blocks).
    float cloudBottom = VOLUMETRIC_CLOUDS_HEIGHT - VOLUMETRIC_CLOUDS_THICKNESS * 0.5;
#ifdef REVIVAL_CLOUD_HEIGHT_VARIATION
#if REVIVAL_WEATHER_DECOUPLE == 1
    cloudBottom -= min(REVIVAL_CLOUD_HEIGHT_VARIANCE, 40.0) * 0.33;
#else
    cloudBottom -= REVIVAL_CLOUD_HEIGHT_VARIANCE * 0.17;
#endif
#endif
    float cloudTop = VOLUMETRIC_CLOUDS_HEIGHT + VOLUMETRIC_CLOUDS_THICKNESS * 0.5;
#ifdef REVIVAL_CLOUD_HEIGHT_VARIATION
#if REVIVAL_WEATHER_DECOUPLE == 1
    cloudTop += min(REVIVAL_CLOUD_HEIGHT_VARIANCE, 40.0) * 0.33;
#else
    cloudTop += REVIVAL_CLOUD_HEIGHT_VARIANCE * 0.85;
#endif
#endif
#if REVIVAL_WEATHER_DECOUPLE == 1 && defined(REVIVAL_UPPER_CLOUD_LAYER)
    cloudTop = max(cloudTop, VOLUMETRIC_CLOUDS_HEIGHT + REVIVAL_EFFECTIVE_UPPER_OFFSET +
                            VOLUMETRIC_CLOUDS_THICKNESS * 0.20 + 14.0);
#endif
    float rayY = revivalCloudDirection.y;
    float startT = 2.0;
    float endT = REVIVAL_CLOUD_MAX_DISTANCE;
    if (abs(rayY) < 0.000001) {
        if (cameraPosition.y < cloudBottom || cameraPosition.y > cloudTop)
            return clouds;
    } else {
        float t0 = (cloudBottom - cameraPosition.y - revivalCloudLocalOrigin.y) / rayY;
        float t1 = (cloudTop - cameraPosition.y - revivalCloudLocalOrigin.y) / rayY;
        startT = max(startT, min(t0, t1));
        endT = min(endT, max(t0, t1));
        if (endT <= startT) return clouds;
    }
    // Fixed sample budget, distributed ONLY inside the actual occupied slab.
    // No quality reduction; unlike the old far-based step, the budget is not
    // wasted in empty space. Dither avoids visible marching bands.
    float increment = max((endT - startT) / max(13.0 * VOLUMETRIC_CLOUDS_QUALITY, 1.0), 0.25);
    nearPlane = startT;
    farPlane = endT - clamp(dither, 0.0, 1.0) * increment;
#else
    float increment = far / (13.0 * max(VOLUMETRIC_CLOUDS_QUALITY, 0.000001));
    farPlane = dither * increment + farPlane;
#ifdef REVIVAL_CLOUD_SLAB_CULL
    float slabHalfThickness = VOLUMETRIC_CLOUDS_THICKNESS * 0.5;
#ifdef REVIVAL_CLOUD_HEIGHT_VARIATION
    slabHalfThickness += REVIVAL_CLOUD_HEIGHT_VARIANCE * 0.85;
#endif
    float slabBottom = VOLUMETRIC_CLOUDS_HEIGHT - slabHalfThickness;
    float slabTop = VOLUMETRIC_CLOUDS_HEIGHT + slabHalfThickness;
#if REVIVAL_WEATHER_DECOUPLE == 1 && defined(REVIVAL_UPPER_CLOUD_LAYER)
    slabTop = max(slabTop, VOLUMETRIC_CLOUDS_HEIGHT + REVIVAL_EFFECTIVE_UPPER_OFFSET +
                           VOLUMETRIC_CLOUDS_THICKNESS * 0.20 + 14.0);
#endif
    float raySlopeY = revivalCloudDirection.y;
    if (abs(raySlopeY) < 0.00000001) {
        if (cameraPosition.y < slabBottom || cameraPosition.y > slabTop) return clouds;
    } else {
        float crossing0 = (slabBottom - cameraPosition.y - revivalCloudLocalOrigin.y) / raySlopeY;
        float crossing1 = (slabTop - cameraPosition.y - revivalCloudLocalOrigin.y) / raySlopeY;
        float cloudNear = min(crossing0, crossing1);
        float cloudFar = max(crossing0, crossing1);
        if (cloudFar < nearPlane || cloudNear > farPlane) return clouds;
        float skipped = max(floor((farPlane - cloudFar) / increment), 0.0);
        farPlane -= skipped * increment;
        nearPlane = max(nearPlane, cloudNear - increment);
    }
#endif
#endif

	vec3 fixedWorldPosition = mix(worldPosition2, worldPosition, iswater * (1.0 - isEyeInWater));
    // Sky pixels have no actual opaque geometry, even when AR2 drew a far
    // celestial quad. The old far-depth position hid ALL clouds beyond `far`.
    float worldPositionDistance = (land > 0.9)
        ? length(fixedWorldPosition) : 1.0e12;

	while (farPlane > nearPlane){

#if defined(REVIVAL_CLOUD_LINEAR_RAY) || defined(REVIVAL_CLOUD_EXTENDED_RANGE)
        vec3 revivalCloudDelta = revivalCloudLocalOrigin + revivalCloudDirection * farPlane;
        vec3 wpos = cameraPosition + revivalCloudDelta;
        float volumetricDistance = length(revivalCloudDelta);
#else
		vec3 wpos = getVolumetricCloudPosition(farPlane);

		float volumetricDistance = length(wpos - cameraPosition.xyz);
#endif

		if (worldPositionDistance < volumetricDistance){
			clouds.a = 0.0;
		} else {

			vec4 result = getVolumetricCloudsColor(wpos);
#if REVIVAL_CLOUD_RENDERER == 0
                result.a = clamp(result.a * VOLUMETRIC_CLOUDS_DENSITY, 0.0, 1.0);
#elif REVIVAL_WEATHER_DECOUPLE == 1
                // Physically consistent single opacity accumulation.
                result.a = clamp(result.a * VOLUMETRIC_CLOUDS_DENSITY, 0.0, 0.91);
#else
                result.a = clamp(result.a * VOLUMETRIC_CLOUDS_DENSITY, 0.0, 1.0);
#endif
#ifdef REVIVAL_CLOUD_EXTENDED_RANGE
                // Gradually fade cloud density near the atmospheric visibility
                // limit rather than producing a hard circular cutoff.
                result.a *= 1.0 - smoothstep(REVIVAL_CLOUD_MAX_DISTANCE * 0.82,
                                             REVIVAL_CLOUD_MAX_DISTANCE, farPlane);
#endif

			if (land2 > 0.9 && length(worldPosition) < volumetricDistance){
				result.rgb = renderGaux2(result.rgb, compositeNormals);
			}

#if REVIVAL_CLOUD_RENDERER == 0
            // The original Extreme blending is intentionally retained here:
            // changing it alters the cloud silhouettes and apparent volume.
            clouds.rgb = mix(clouds.rgb, result.rgb,
                             min(result.a * VOLUMETRIC_CLOUDS_DENSITY, 1.0));
            clouds.a = result.a * VOLUMETRIC_CLOUDS_DENSITY + clouds.a;
#elif REVIVAL_WEATHER_DECOUPLE == 1
            clouds.rgb = mix(clouds.rgb, result.rgb, result.a);
            clouds.a = 1.0 - (1.0 - clamp(clouds.a, 0.0, 1.0)) * (1.0 - result.a);
#else
            clouds.rgb = mix(clouds.rgb, result.rgb, min(result.a * VOLUMETRIC_CLOUDS_DENSITY, 1.0));
            clouds.a = result.a * VOLUMETRIC_CLOUDS_DENSITY + clouds.a;
#endif
		}

		farPlane -= increment;
	}

	return clouds;
}
#endif // separate independent volume decks vs P25 legacy raymarch

#endif

#ifdef REVIVAL_VISIBLE_RGB_BOUNCE
// P21 optional RGB approximation for VISIBLE placed lamps only.
// Samples gaux1 material IDs of neighboring pixels and uses the true
// reconstructed view-space distance to limit erroneous distant bleeding.
// No claim to voxel lighting, shadowed light, or light behind the camera.
vec3 revivalVisibleLampBounce() {
    if (land < 0.9 || emissive > 0.5 || length(fragpos) > 64.0) return vec3(0.0);
    float pixelRadius = clamp(38.0 / max(length(fragpos) / 8.0, 1.0), 5.0, 38.0);
    vec2 onePixel = vec2(1.0 / max(viewWidth, 1.0), 1.0 / max(viewHeight, 1.0));
    vec3 illumination = vec3(0.0);
    const vec2 directions[8] = vec2[8](
        vec2(1.0, 0.0), vec2(-1.0, 0.0),
        vec2(0.0, 1.0), vec2(0.0, -1.0),
        vec2(0.7071, 0.7071), vec2(-0.7071, 0.7071),
        vec2(0.7071, -0.7071), vec2(-0.7071, -0.7071));
    for (int ring = 0; ring < 2; ring++) {
        float px = pixelRadius * (ring == 0 ? 0.45 : 0.95);
        for (int i = 0; i < 8; i++) {
            vec2 coord = texcoord.st + directions[i] * px * onePixel;
            if (coord.x < 0.0 || coord.y < 0.0 || coord.x > 1.0 || coord.y > 1.0) continue;
            float matId = texture2D(gaux1, coord).g;
            vec3 tint = vec3(0.0);
            if (abs(matId - 0.405) < 0.004) tint = vec3(0.16, 0.67, 1.0);
            if (abs(matId - 0.415) < 0.004) tint = vec3(1.0, 0.09, 0.045);
            if (abs(matId - 0.425) < 0.004) tint = vec3(0.48, 0.39, 1.0);
            if (dot(tint, tint) < 0.001) continue;
            float neighborDepth = texture2D(gdepthtex, coord).r;
            vec3 neighborPos = toScreenSpace(gbufferProjectionInverse, vec3(coord, neighborDepth));
            float dist = length(fragpos - neighborPos);
            float falloff = pow(max(1.0 - dist / 7.0, 0.0), 2.0);
            illumination += tint * falloff * 0.12;
        }
    }
    return min(illumination * REVIVAL_VISIBLE_RGB_STRENGTH, vec3(0.32));
}
#endif

void main()
{
    // P39: dimension routing works even when OptiFine falls back to root
    // programs instead of loading a world1/world-1 override.
    bool revivalEndWorld = false;
    bool revivalNetherWorld = false;
#ifdef REVIVAL_END_DIMENSION
    revivalEndWorld = true;
#endif
#ifdef REVIVAL_NETHER_DIMENSION
    revivalNetherWorld = true;
#endif
#ifdef REVIVAL_FORGE_BRIDGE
    if (revivalBridgeProtocolVersion >= 2.0) {
        revivalEndWorld = revivalEndWorld || (revivalBridgeDimension == 1);
        revivalNetherWorld = revivalNetherWorld || (revivalBridgeDimension == -1);
    }
#endif

    vec3 revivalRawAlbedo = pow(max(color, vec3(0.0)), vec3(2.2));
#ifdef REVIVAL_PARTICLE_FIX
    // Smoke, fog and muzzle flashes must not pass through the old shader's
    // nighttime gray filter. Their original texture chroma is preserved.
    color = revivalIsParticle > 0.5 ? revivalRawAlbedo :
        getDesaturation(revivalRawAlbedo, max(min(emissiveLM, 1.0), revivalNightVision()));
#else
    color = getDesaturation(revivalRawAlbedo, max(min(emissiveLM, 1.0), revivalNightVision()));
#endif

	vec3 sunMult = vec3(0.0);
	vec3 moonMult = vec3(0.0);

    if (land > 0.9) {
#ifdef REVIVAL_PARTICLE_FIX
        color = revivalIsParticle > 0.5 ? revivalParticleShading(color) : getShading(color);
#else
        color = getShading(color);
#endif
#ifdef REVIVAL_VISIBLE_RGB_BOUNCE
        color += revivalVisibleLampBounce();
#endif
#ifdef REVIVAL_FORGE_BRIDGE
        // Direct RGB is applied to the material inside getShading(), not added to final albedo.
#endif
    }
	else {
        float revivalSpaceBlend = 0.0;
        vec3 revivalRoboboSunOverlay = vec3(0.0);
#if REVIVAL_AR2_ALTITUDE_BLEND == 1 && (defined(REVIVAL_BASE_OVERWORLD) || defined(REVIVAL_WORLD0))
        revivalSpaceBlend = smoothstep(REVIVAL_AR2_SPACE_START,
                     max(REVIVAL_AR2_SPACE_END, REVIVAL_AR2_SPACE_START + 1.0), cameraPosition.y);
#endif

		// P07: the *sky* direction must not come from a depth texture that AR2
            // can modify when drawing its custom sky. This branch uses only
            // the camera projection and screen coordinate.
            vec3 revivalSkyDirection = fragpos2.rgb;
            #if REVIVAL_AR2_SKY_RAY_MODE == 1
                revivalSkyDirection = revivalSkyRay(texcoord.st, gbufferProjection, gbufferProjectionInverse);
            #endif
            //color = pow(color, vec3(2.2)); // Original Minecraft sky alternative.
		
#if REVIVAL_EFFECTIVE_SKY_MODE == 2
        // Render Minecraft's own world sky colour. Unlike the atmospheric
        // scattering code, this respects fog/sky colours supplied by mods.
        color = pow(max(skyColor, vec3(0.0)), vec3(2.2));
#ifdef REVIVAL_FORGE_BRIDGE
        // Automatic mode 2 in other dimensions must still allow pressure-aware
        // atmospheric scattering on AR2 planets; ordinary non-AR worlds keep
        // their native sky colour.
        if (revivalBridgeProtocolVersion >= 3.0 && revivalBridgeAtmosphereValid == 1)
            color = pow(max(getAtmosphericScattering(vec3(0.0), revivalSkyDirection, 1.0,
                ambientlight, sunVec, moonVec, revivalAtmosphereUp, sunMult, moonMult),
                vec3(0.0)), vec3(2.2));
#endif
#elif REVIVAL_EFFECTIVE_SKY_MODE == 3
        // Vacuum: no blue atmosphere, no daytime haze, no bogus horizon.
        // If needed, use a dimension-specific version of this option.
        color = vec3(0.0);
#else
        color = pow(max(getAtmosphericScattering(vec3(0.0), revivalSkyDirection, 1.0,
            ambientlight, sunVec, moonVec, revivalAtmosphereUp, sunMult, moonMult), vec3(0.0)), vec3(2.2));
    #if REVIVAL_EFFECTIVE_SKY_MODE == 1
        // Only change chromaticity. Preserve robobo's brightness and gradients.
        vec3 skyC = max(skyColor, vec3(0.0));
        float skyLuma = dot(skyC, vec3(0.2126, 0.7152, 0.0722));
        vec3 chroma = skyC / max(skyLuma, 0.025);
        vec3 referenceChroma = vec3(0.75, 1.0, 1.35);
        vec3 skyCorrection = clamp(chroma / referenceChroma, vec3(0.4), vec3(2.2));
        float skyAvailable = smoothstep(0.005, 0.07, skyLuma);
        color *= mix(vec3(1.0), skyCorrection,
                     REVIVAL_SKY_TINT_STRENGTH * skyAvailable);
    #endif
#endif
#ifdef REVIVAL_FORGE_BRIDGE
    if (revivalBridgeProtocolVersion >= 2.0 && revivalBridgeAtmosphereValid == 1) {
        float revivalPressure = revivalBridgeAir();
        vec3 revivalRayUp = normalize(revivalSkyDirection);
        float revivalElevation = dot(revivalRayUp, normalize(revivalAtmosphereUp));
        float opticalCoverage = revivalAtmosphereOpticalWeight(revivalPressure, revivalElevation);
        // Very low density => a thin, faint strip near the horizon. No
        // artificial atmospheric dome on airless moons.
        color = mix(vec3(0.00035), color * min(revivalPressure, 1.25), opticalCoverage);
        // Pressure already limits optical coverage; don't erase the 0.3-bar horizon band twice.
        revivalSpaceBlend = 1.0 - clamp(revivalBridgeAtmosphereHeight, 0.0, 1.0);
    }
#endif
// P21 manual sky presets: fade molecular scattering, not sun/moon/star
// geometry. AR2's exact pressure value isn't available to stock OptiFine.
#if REVIVAL_AR2_ATMOSPHERE_PROFILE == 1
    color *= 0.30; // thin atmosphere: dim Rayleigh/Mie sky
#elif REVIVAL_AR2_ATMOSPHERE_PROFILE == 2
    color = vec3(0.00035); // vacuum: no atmospheric sky
#endif
#if REVIVAL_EFFECTIVE_SKY_MODE == 0 || REVIVAL_EFFECTIVE_SKY_MODE == 1
        // Smooth high-altitude atmospheric exit; keep sun/moon, planetary
        // textures, and stars outside this fade by applying it to sky first.
        color = mix(color, vec3(0.00035), revivalSpaceBlend);
#endif
#ifdef REVIVAL_FORGE_BRIDGE
        if(revivalBridgeAtmosphereValid==1 && revivalBridgeAir()<=.001)color=vec3(0.0);
#endif
#if REVIVAL_EFFECTIVE_SKY_MODE != 3
        #ifdef REVIVAL_SUN_RESTORE
            // A self-rendered sun: do not rely on AR2's own sun texture.
            vec3 revivalSkyRay = normalize(revivalSkyDirection);
            float revivalSunFacing = clamp(dot(revivalSkyRay, sunVec), -1.0, 1.0);
            float revivalSunAbove = smoothstep(-0.025, 0.005, dot(normalize(sunVec), normalize(upVec)));
            // Keep the position consistent with sun-direction shadows, rather
            // than an AR2 sky texture or independent time-of-day projection.
            float revivalDisc = smoothstep(0.99965, 0.99988, revivalSunFacing);
            float revivalHalo = pow(max(revivalSunFacing, 0.0), 180.0) * 0.08;
            // Preserve our physically aligned disc until AFTER the bridge sky
            // was composited; AR's opaque sky alpha must not erase robobo's sun.
            revivalRoboboSunOverlay += vec3(3.5, 2.7, 1.7) * (revivalDisc + revivalHalo) *
                     revivalSunAbove * revivalSunVisibility * REVIVAL_SUN_BRIGHTNESS;
        #endif
#endif

        #ifdef STARS
			#ifdef REVIVAL_FORGE_BRIDGE
            if(revivalBridgeSkyOpacity(texcoord.st) < 0.01)
#endif
            color = getStars(color, revivalSkyDirection, land);
        #endif
#ifdef REVIVAL_FORGE_BRIDGE
        color = revivalBridgeRenderSky(color, texcoord.st, cameraPosition.y);
#if REVIVAL_EFFECTIVE_SKY_MODE == 3
        if(revivalBridgeAtmosphereValid==1 && revivalBridgeAir()<0.3)
            color+=vec3(3.5,2.7,1.7)*smoothstep(.99965,.99988,dot(normalize(revivalSkyDirection),normalize(sunVec)))*REVIVAL_SUN_BRIGHTNESS;
#endif
#endif
#if REVIVAL_BRIDGE_KEEP_ROBOBO_SUN == 1
        color += revivalRoboboSunOverlay;
#else
        #ifdef REVIVAL_FORGE_BRIDGE
        color += revivalRoboboSunOverlay * (1.0 - revivalBridgeSkyOpacity(texcoord.st));
        #else
        color += revivalRoboboSunOverlay;
        #endif
#endif
#if REVIVAL_EFFECTIVE_SKY_MODE != 3
        #ifdef REVIVAL_AURORA
            // The moon phase is 0 at full moon (OptiFine, 8-phase cycle).
            // Coldness is a smoothed OptiFine custom uniform evaluated at the camera biome.
            float revivalWinter = clamp(revivalColdBiome, 0.0, 1.0);
            float revivalFullMoon = float(moonPhase == 0);
            float revivalAuroraCondition = 1.0;
            #if REVIVAL_AURORA_CONDITION == 1
                revivalAuroraCondition = revivalWinter;
            #elif REVIVAL_AURORA_CONDITION == 2
                revivalAuroraCondition = revivalFullMoon;
            #elif REVIVAL_AURORA_CONDITION == 3
                revivalAuroraCondition = revivalWinter * revivalFullMoon;
            #elif REVIVAL_AURORA_CONDITION == 4
                revivalAuroraCondition = max(revivalWinter, revivalFullMoon);
            #endif
            if (revivalAuroraCondition > 0.001) {
                vec3 revivalWorldRay = normalize(toWorldSpaceNoMAD(gbufferModelViewInverse, revivalSkyDirection));
                color += revivalAurora(revivalWorldRay, cameraPosition, frameTimeCounter,
                                       smoothstep(0.3, 0.9, time[1].y) * revivalAuroraCondition, rainStrength);
            }
        #endif
		
#endif
#if defined(REVIVAL_END_DIMENSION) && REVIVAL_END_EFFECTS == 1
        color=revivalEndSky(mat3(gbufferModelViewInverse)*revivalSkyDirection,frameTimeCounter);
#ifdef REVIVAL_AURORA
        // End has no day/night cycle: its aurora stays visible in space.
        // Keep the existing black/purple starfield, not the normal atmosphere.
        vec3 endWorldRay = normalize(toWorldSpaceNoMAD(gbufferModelViewInverse,revivalSkyDirection));
        color += 4.0 * revivalAurora(endWorldRay,cameraPosition,frameTimeCounter,1.0,0.0);
#endif
#endif
#if REVIVAL_EFFECTIVE_SKY_MODE != 3
        #ifdef CLOUD_PLANE_2D
            vec3 revivalClearSky = color;
            #if REVIVAL_AR2_ATMOSPHERE_PROFILE != 2
            color = mix(getClouds(color, revivalSkyDirection, land),
                        revivalClearSky, revivalSpaceBlend
#ifdef REVIVAL_FORGE_BRIDGE
                        + (1.0 - revivalSpaceBlend) * (1.0 - revivalBridgeCirrus())
#endif
                        );
            #endif
        #endif
#endif
#if REVIVAL_EFFECTIVE_SKY_MODE != 3
    #ifdef REVIVAL_RAINBOWS
    #if REVIVAL_RAINBOW_MODE != 0
        // Precipitation != overcast. Wetness retains a fading after-rain window.
        float revivalSunUp = clamp(revivalSunDaylightCos(worldTime), 0.0, 1.0);
        float revivalRainbowDay = smoothstep(0.02, 0.22, revivalSunUp) *
                                  (1.0 - smoothstep(0.78, 0.98, revivalSunUp));
        float revivalRainbowMoisture = smoothstep(0.10, 0.65, wetness) *
                    (1.0 - smoothstep(0.55, 0.95, rainStrength));
    #if REVIVAL_RAINBOW_MODE == 2
        revivalRainbowMoisture = 1.0;
        // Manual rainbow test still respects nightfall. Never paint a rainbow
        // into the sky behind leaf silhouettes after sunset.
        revivalRainbowDay *= revivalSunDayFraction(worldTime);
        revivalSpaceBlend = 0.0;
    #endif
        if (revivalRainbowDay > 0.001 && revivalRainbowMoisture > 0.001) {
            color += revivalRainbow(revivalSkyDirection, sunVec, upVec, revivalRainbowDay,
                                    revivalRainbowMoisture, revivalSpaceBlend);
        }
    #endif
    #endif
#endif
#if REVIVAL_EFFECTIVE_SKY_MODE == 0 || REVIVAL_EFFECTIVE_SKY_MODE == 1

#endif
	}

    // P39: do not let the native AR2 atmosphere, Sun, or generic clouds
    // overwrite the End's void sky or paint an Overworld gradient in Nether.
    if (land < 0.5) {
        if (revivalEndWorld) {
            vec3 endWorldRay = normalize(mat3(gbufferModelViewInverse)*revivalSkyRay(texcoord.st,gbufferProjection,gbufferProjectionInverse));
            color = revivalEndSky(endWorldRay, frameTimeCounter);
            color += vec3(3.5,2.7,1.7)*smoothstep(.99965,.99988,dot(revivalSkyRay(texcoord.st,gbufferProjection,gbufferProjectionInverse),normalize(sunVec)))*REVIVAL_SUN_BRIGHTNESS;
#ifdef REVIVAL_AURORA
            // Arctic curtain rendered regardless of Overworld moon cycle.
            color += 4.0 * revivalAurora(endWorldRay,cameraPosition,frameTimeCounter,1.0,0.0);
#endif
        } else if (revivalNetherWorld) {
            color = vec3(0.0001);
        }
    }

	if (land2 > 0.9){
		color = renderGaux2(color, compositeNormals);

		#ifdef WATER_DEPTH_FOG
			if (isEyeInWater < 0.9) color = getWaterDepthFog(color, fragpos, fragpos2);
		#endif
	}

    #ifdef REVIVAL_SKY_SAFE_MATH
        color = max(color, vec3(0.0));
    #endif
    if (land > 0.9 && emissive < 0.5) {
        float epLuma = dot(color, vec3(0.2126, 0.7152, 0.0722));
        float epDark = 1.0 - smoothstep(0.005, 0.12, epLuma);
        color = mix(color, vec3(epLuma), epDark * REVIVAL_EP_DARK_DESAT *
                    (1.0 - revivalNightVision()));
    }
    color = pow(color, vec3(0.4545));

#ifdef VOLUMETRIC_CLOUDS
    #if REVIVAL_AR2_ATMOSPHERE_PROFILE == 2
        vec4 VolumetricClouds = vec4(0.0); // vacuum
    #elif REVIVAL_EFFECTIVE_SKY_MODE == 3
        vec4 VolumetricClouds = vec4(0.0); // no invented high clouds in space
    #else
        vec4 VolumetricClouds = getVolumetricClouds(color);
#if REVIVAL_AR2_ALTITUDE_BLEND == 1 && (defined(REVIVAL_BASE_OVERWORLD) || defined(REVIVAL_WORLD0))
        VolumetricClouds.a *= 1.0 - smoothstep(REVIVAL_AR2_SPACE_START,
                     max(REVIVAL_AR2_SPACE_END, REVIVAL_AR2_SPACE_START + 1.0), cameraPosition.y);
#endif
        // A thin atmosphere naturally loses its thick low cloud deck.
        // High cirrus (2D CLOUD_PLANE_2D) remains separately available.
#if REVIVAL_AR2_ATMOSPHERE_PROFILE == 1
        VolumetricClouds.a *= 0.14;
#endif
#ifdef REVIVAL_FORGE_BRIDGE
        VolumetricClouds.a *= revivalBridgeCumulus();
#endif
        // P39: no ordinary cumulus in Nether/End or air below 0.5 bar.
        if (revivalEndWorld || revivalNetherWorld) VolumetricClouds = vec4(0.0);
#ifdef REVIVAL_FORGE_BRIDGE
        if (revivalBridgeAtmosphereValid == 1 && revivalBridgeAir() < 0.5)
            VolumetricClouds = vec4(0.0);
#endif
        VolumetricClouds /= MAX_COLOR_RANGE;
    #endif
#endif
	
    #if REVIVAL_SKY_DEPTH_DEBUG == 1
        // Red = treated as terrain, green = procedural sky, blue = sky
        // direction above true horizon. Useful for diagnosing AR2 depth.
        vec3 diagRay = revivalSkyRay(texcoord.st, gbufferProjection, gbufferProjectionInverse);
        vec3 diagUp = normalize(upVec);
        color = vec3(land, 1.0-land, clamp(dot(diagRay,diagUp)*0.5+0.5,0.0,1.0));
    #elif REVIVAL_SKY_DEPTH_DEBUG == 2
        vec3 diagRay = revivalSkyRay(texcoord.st, gbufferProjection, gbufferProjectionInverse);
        color = vec3(clamp(dot(diagRay,normalize(upVec))*0.5+0.5,0.0,1.0),
                     clamp(dot(diagRay,normalize(sunVec))*0.5+0.5,0.0,1.0),
                     clamp(revivalSunDaylightCos(worldTime)*0.5+0.5,0.0,1.0));
    #endif
    #ifdef REVIVAL_DIMENSION_DEBUG
        #if REVIVAL_SKY_MODE == 4
            if (texcoord.s < 0.035 && texcoord.t > 0.965) {
                #ifdef REVIVAL_WORLD0
                    color = vec3(0.1, 1.0, 0.1); // green: world0
                #elif defined(REVIVAL_BASE_OVERWORLD)
                    color = vec3(0.1, 0.35, 1.0); // blue: base fallback / Overworld
                #else
                    color = vec3(1.0, 0.1, 0.15); // red: other dimension
                #endif
            }
        #endif
    #endif
#if REVIVAL_AR2_GBUFFER_DIAGNOSTIC == 1
    // Raw pre-composite G-buffer test. Never change how AR2 renders.
    if (land < 0.5) color = texture2D(gcolor, texcoord.st).rgb;
    #ifdef VOLUMETRIC_CLOUDS
        VolumetricClouds = vec4(0.0);
    #endif
#elif REVIVAL_AR2_GBUFFER_DIAGNOSTIC == 2
    // Sky/terrain depth classification (cyan sky, red terrain).
    color = land > 0.5 ? vec3(1.0, 0.08, 0.08) : vec3(0.02, 0.75, 1.0);
    #ifdef VOLUMETRIC_CLOUDS
        VolumetricClouds = vec4(0.0);
    #endif
#endif
#ifdef REVIVAL_FORGE_BRIDGE
#if REVIVAL_RGB_PROBE == 1
    color = vec3(clamp(float(revivalBridgeLightCount)/8.0,0.0,1.0),
                 float(revivalBridgeVolumeReady),
                 clamp(revivalBridgeProtocolVersion/4.0,0.0,1.0))*MAX_COLOR_RANGE;
#elif REVIVAL_RGB_PROBE == 2
    float closest = 10000.0;
    for (int i=0;i<16;i++) {
        if (i>=revivalBridgeLightCount)break;
        closest=min(closest,length(cameraPosition+worldPosition-revivalBridgeLightPosRadius[i].xyz));
    }
    color=vec3(1.0-smoothstep(0.0,20.0,closest))*MAX_COLOR_RANGE;
#elif REVIVAL_RGB_PROBE == 3
    color=revivalBridgeLighting(cameraPosition+worldPosition,
           normalize(mat3(gbufferModelViewInverse)*normal)).rgb * MAX_COLOR_RANGE;
#elif REVIVAL_BRIDGE_DEBUG == 1
    color = revivalBridgeProtocolVersion >= 2.0 ? vec3(0.0,1.0,0.0) : vec3(1.0,0.0,0.0);
#elif REVIVAL_BRIDGE_DEBUG == 2
    color = vec3(revivalBridgeAtmosphereLocalDensity, revivalBridgeAtmosphereHeight, float(revivalBridgeAtmosphereValid));
#elif REVIVAL_BRIDGE_DEBUG == 3
    color = vec3(float(revivalBridgeLightCount)/16.0, float(revivalBridgeVolumeReady), float(revivalBridgeSkyReady));
#elif REVIVAL_BRIDGE_DEBUG == 4
    color=revivalBridgeLighting(cameraPosition+worldPosition,normalize(mat3(gbufferModelViewInverse)*normal)).rgb;
#elif REVIVAL_BRIDGE_DEBUG == 8
    // Red: bridge uniforms present; green: native sky pass completed;
    // blue: atmospheric data present. Unlike 5-7 this is not purple-gated.
    color = vec3(float(revivalBridgeProtocolVersion >= 2.0),
                 float(revivalBridgeSkyReady == 1),
                 float(revivalBridgeAtmosphereValid == 1));
#elif REVIVAL_BRIDGE_DEBUG == 5
    // RAW NativeSky RGB, irrespective of alpha; sky camera independent.
    // Purple = no completed capture. Shows whether the bridge wrote pixels.
    vec4 skyProbe5 = revivalBridgeSkyReady == 1 ? texture2D(revivalBridgeSky,texcoord.st) : vec4(0.0);
    color=revivalBridgeSkyReady == 1
        ? pow(clamp(skyProbe5.rgb,vec3(0.0),vec3(1.0)),vec3(0.454545))
        : vec3(0.65,0.0,0.75);
#elif REVIVAL_BRIDGE_DEBUG == 6
    // RAW native alpha. White = captured opaque celestial pixel, black = zero.
    // Purple = no capture, same convention as RGB view.
    float skyA6=revivalBridgeSkyReady == 1 ? clamp(texture2D(revivalBridgeSky,texcoord.st).a,0.0,1.0) : 0.0;
    color=revivalBridgeSkyReady == 1 ? vec3(skyA6) : vec3(0.65,0.0,0.75);
#elif REVIVAL_BRIDGE_DEBUG == 7
    // Red: RGB signal with alpha ~0 (invisible under normal compositing).
    // Green: RGB with usable alpha. Blue: alpha with little RGB.
    vec4 skyProbe7=revivalBridgeSkyReady == 1 ? texture2D(revivalBridgeSky,texcoord.st) : vec4(0.0);
    float rgb7=clamp(max(max(skyProbe7.r,skyProbe7.g),skyProbe7.b)*8.0,0.0,1.0);
    float a7=clamp(skyProbe7.a,0.0,1.0);
    color=revivalBridgeSkyReady == 1 ? vec3(rgb7*(1.0-a7),rgb7*a7,a7*(1.0-rgb7)) : vec3(0.65,0.0,0.75);
#endif
#if REVIVAL_BRIDGE_DEBUG >= 5 && REVIVAL_BRIDGE_DEBUG <= 7
    color*=MAX_COLOR_RANGE;
#ifdef VOLUMETRIC_CLOUDS
    VolumetricClouds=vec4(0.0);
#endif
#endif
#endif
/* DRAWBUFFERS:015 */
	gl_FragData[0] = vec4(color.rgb / MAX_COLOR_RANGE,
#if REVIVAL_EFFECTIVE_SKY_MODE == 2 || REVIVAL_EFFECTIVE_SKY_MODE == 3
            0.0
#else
            getVolumetricRays()
#ifdef REVIVAL_FORGE_BRIDGE
            * clamp(revivalBridgeAir(), 0.0, 1.0)
#endif
#endif
        );
	gl_FragData[1] = vec4(vec3(forWardAlbedo.a, aux2.gb), shadowsForward);

	#ifdef VOLUMETRIC_CLOUDS
		gl_FragData[2] = VolumetricClouds;
	#endif
}
