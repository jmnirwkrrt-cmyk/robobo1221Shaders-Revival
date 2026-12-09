const int 		shadowMapResolution 		= 4096; //[512 1024 2048 4096]	
const float 	shadowDistance 				= 130.0;

#define COLOURED_SHADOWS
#define SHADOW_FILTER

#define shadowDarkness 2.0 //[0.5 1.0 1.5 2.0 2.5 3.0 3.5 4.0 4.5 5.0] Intensity of ambient color on the shadows
#define sunlightAmount 2.0 //[0.5 1.0 1.5 2.0 2.5 3.0 3.5 4.0 4.5 5.0] Intensity of the sunlight and the moonlight

#define SHADOW_DISTORTION 0.85


// P09: correctly handled OptiFine night vision / an optional NVG emulation.
#define REVIVAL_NIGHT_VISION_MODE 1 //[0 1 2] // 0=off, 1=potion, 2=force enabled (modded NVG test)
#define REVIVAL_NIGHT_VISION_STRENGTH 0.75 //[0.25 0.40 0.55 0.75 1.0 1.25 1.5]

// P09: particle treatment and preservation of modded smoke/flashes.
#define REVIVAL_PARTICLE_FIX
#define REVIVAL_PARTICLE_BRIGHTNESS 1.0 //[0.5 0.65 0.8 1.0 1.2 1.4]
#define REVIVAL_PARTICLE_OPACITY 1.15 //[0.75 1.0 1.15 1.3 1.5 2.0]
// P33: mode 0 = P32 skip of water refraction over particle-tagged pixels;
// mode 1 = preserve the water pipeline instead of making its fog/distortion disappear.
#define REVIVAL_PARTICLE_WATER_MODE 1 //[0 1]
// 0 = P32 dim particle ambient, 1 = brighter neutral ambient, 2 = unlit diagnostic.
#define REVIVAL_PARTICLE_LIGHT_MODE 1 //[0 1 2]
// 1 = material flags, 2 = raw material and water tags. Only for troubleshooting.
#define REVIVAL_PARTICLE_DEBUG 0 //[0 1 2]

// P34 shader-only: discard scarcely visible neutral sprites BEFORE they write
// color, normals or material flags. This is a conservative workaround for
// translucent smoke overwriting the water G-buffer.
// 0=none; 1=only faint neutral fragments; 2=aggressive test.
#define REVIVAL_PARTICLE_FAINT_CULL 0 //[0 1 2]
#define REVIVAL_PARTICLE_FAINT_ALPHA 0.22 //[0.10 0.15 0.22 0.30 0.40 0.55]
#define REVIVAL_PARTICLE_FAINT_CHROMA 0.12 //[0.04 0.08 0.12 0.18 0.25]
// Experimental: permit translucent normals/material data to blend rather than
// forcibly overwriting them at alpha=1. Some OptiFine GL blend paths ignore
// source alpha for specific attachments; OFF until confirmed in game.
#define REVIVAL_PARTICLE_GBUFFER_ALPHA 1 //[0 1]
// Fog correction only for ICE drawn via gbuffers_water when the camera is underwater.
#define REVIVAL_ICE_WATER_FOG 1 //[0 1]
#define REVIVAL_ICE_WATER_FOG_STRENGTH 0.35 //[0.0 0.15 0.25 0.35 0.5 0.75 1.0]
// P35: tint ice from both sides, regardless of whether the camera is submerged.
#define REVIVAL_FOLIAGE_MATTE 1 //[0 1] // Prevent reflective wet foliage & POM glints at night.
#define REVIVAL_ICE_MATTE 1 //[0 1]
#define REVIVAL_ICE_DEBUG 0 //[0 1] // 1=bright magenta vanilla ice diagnostic (not packed ice)
#define REVIVAL_ICE_MATTE_OPACITY 0.96 //[0.40 0.55 0.68 0.75 0.82 0.86 0.90 0.96]
#define REVIVAL_ICE_MATTE_TINT 0.95 //[0.0 0.25 0.4 0.5 0.55 0.66 0.8 0.9]


// P13 sky modes: 0=classic; 1=robobo+dimension tint;
// 2=dimension sky with robobo sun/moon; 3=vacuum; 4=automatic.
// Auto uses robobo for the root/Overworld even if OptiFine skips world0.
// Other-dimension overrides are packaged for common numeric dimension IDs.
// Additional IDs can be generated using the bundled script.
// Optional diagnostic confirms which dimension shader is actually loaded.
//#define REVIVAL_DIMENSION_DEBUG
#ifdef REVIVAL_DIMENSION_DEBUG
#endif
#define REVIVAL_SKY_RAY_METHOD 1 //[0 1] // 0=P10 inverse projection; 1=stable analytic projection
#define REVIVAL_SUN_SOURCE 2 //[0 1 2 3 4] // 0=OptiFine, 1=shadow camera, 2=P12 clock, 3=active light, 4=matrix validated
#define REVIVAL_SUN_DEPTH_THRESHOLD 0.995 //[0.0 0.95 0.98 0.995 0.998 0.999]

#define REVIVAL_SKY_TIME_STABLE // Time-of-day lighting must not depend on camera pitch.
#define REVIVAL_SKY_DEPTH_DEBUG 0 //[0 1 2] // 1=sky mask, 2=sky horizon and solar ray
#define REVIVAL_SKY_MODE 4 //[0 1 2 3 4]
#if REVIVAL_SKY_MODE == 4
    #ifdef REVIVAL_OTHER_DIMENSION
        #define REVIVAL_EFFECTIVE_SKY_MODE 2
    #else
        #define REVIVAL_EFFECTIVE_SKY_MODE 1
    #endif
#else
    #define REVIVAL_EFFECTIVE_SKY_MODE REVIVAL_SKY_MODE
#endif
#define REVIVAL_SKY_TINT_STRENGTH 0.65 //[0.0 0.25 0.5 0.65 0.8 1.0]

// Robobo Revival P03 options. All changes are independently reversible.
#define REVIVAL_CAVE_LIGHT_FIX
#define REVIVAL_CAVE_FLOOR 0.15 //[0.0 0.15 0.35 0.6 1.0]
#define REVIVAL_AURORA
#define REVIVAL_AURORA_INTENSITY 0.75 //[0.0 0.25 0.5 0.75 1.0 1.5 2.0]
// Aurora modes: 0=every night, 1=snowy, 2=full moon, 3=both, 4=either
#define REVIVAL_AURORA_CONDITION 4 //[0 1 2 3 4]
// Coherent camera-space frame for both view ray and sun/up directions.
// Helps avoid inverted day/night colours at camera zenith.
#define REVIVAL_AR2_COHERENT_SKY
// OptiFine 1.12 boolean option recognition requires #ifdef in the same file.
#ifdef REVIVAL_AR2_COHERENT_SKY
#endif
#define REVIVAL_AR2_SKY_VECTOR_FIX // Rebuild and validate sky frame for AR2.
#define REVIVAL_AR2_ZENITH_GUARD // Safeguard below-horizon rays when camera points overhead.
#define REVIVAL_AR2_ZENITH_MIN 0.08 //[0.02 0.04 0.08 0.12 0.2] // Stabilize air-mass denominator only at horizon.
#define REVIVAL_AR2_SKY_DEPTH_FIX // Prevent vanilla sky geometry from corrupting depth.
#define REVIVAL_AR2_SYNC_SUN // Align the robobo solar disc to the actual shadow direction.
#define REVIVAL_SKY_SAFE_MATH // Prevent zenith singularities and bad sky color values.
#define REVIVAL_SUN_RESTORE // Own solar disc, independent of AR2 texture geometry.
#define REVIVAL_SUN_BRIGHTNESS 1.0 //[0.0 0.5 0.75 1.0 1.25 1.5 2.0]
// Resource pack controls inspired by Complementary's UX, but newly implemented for robobo.
#define REVIVAL_NORMAL_FORMAT 0 //[0 1 2] // 0=legacy RGB, 1=labPBR XY+Z, 2=flat (ignore _n)
#define REVIVAL_NORMAL_STRENGTH 0.55 //[0.0 0.25 0.40 0.55 0.65 0.8 1.0 1.25 1.5 2.0]
//#define REVIVAL_NORMAL_Y_FLIP // For resource packs with the opposite green-channel convention.
// P05: normal map layout and specular map layout are independent.
// 0=oldPBR/SEUS, 1=labPBR 1.3, 2=disable resource-pack reflections.
#define REVIVAL_SPECULAR_FORMAT 0 //[0 1 2]
#define REVIVAL_SPECULAR_SCALE 0.50 //[0.0 0.1 0.2 0.3 0.4 0.5 0.65 0.8 1.0 1.25]
#define REVIVAL_PBR_REFLECTION_SHARPNESS 8.0 //[1.0 1.5 2.0 3.0 4.0 6.0 8.0]
#define REVIVAL_PBR_ROUGH_BLUR 2.0 //[0.0 1.0 2.0 3.0 4.0 5.0]
#define REVIVAL_PBR_DIELECTRIC_F0 0.04 //[0.02 0.03 0.04 0.05 0.06 0.08]
#define REVIVAL_PBR_METAL_REFLECTIONS 0.65 //[0.0 0.25 0.5 0.65 0.8 1.0]
// Atmospheric haze should fall off at the zenith rather than covering the entire dome.
#define REVIVAL_ZENITH_HAZE_FIX
#define REVIVAL_ZENITH_HAZE_MULT 0.25 //[0.0 0.1 0.25 0.5 0.75 1.0]
#define REVIVAL_HORIZON_HAZE_MULT 0.68 //[0.0 0.3 0.5 0.68 0.85 1.0 1.2]
#define REVIVAL_HORIZON_FADE_ANGLE 0.23 //[0.12 0.18 0.23 0.30 0.38 0.50]
#define REVIVAL_2D_CLOUD_COVER_LIMIT 1.0 //[0.0 0.25 0.5 0.75 1.0]

#define emissiveLightColor vec3(1.0, 0.4, 0.07) // Original torch color
// P19: true local colored radiance from supported HANDHELD lights. Placed
// sources still need light-source position data (not supplied by vanilla OF).
#define REVIVAL_COLORED_HANDLIGHT
// Opt-in: visible installed lamp pixels can tint nearby visible surfaces.
// Approximate screen-space only. NOT propagation through walls or around corners.
//#define REVIVAL_VISIBLE_RGB_BOUNCE
#define REVIVAL_VISIBLE_RGB_STRENGTH 0.7 //[0.0 0.25 0.45 0.7 1.0 1.5]
#define REVIVAL_COLORED_HANDLIGHT_STRENGTH 1.0 //[0.0 0.4 0.6 0.8 1.0 1.3 1.6]

#define EMISSIVE_LIGHT_ATTEN 1.0 //[0.25 0.5 1.0 1.5 2.0 2.5 3.0 3.5 4.0 4.5 5.0]
#define EMISSIVE_LIGHT_MULT 1.0 //[0.25 0.5 1.0 2.0 4.0 6.0 8.0 10.0 12.0 14.0 16.0 18.0 20.0]

#define SKY_LIGHT_ATTEN 3.0 //[1.0 2.0 3.0 4.0 5.0 6.0 7.0 8.0 9.0]
#define MIN_LIGHT 0.004 //[0.0 0.002 0.004 0.008 0.016] Minimum light there is on the surface.


#define VOLUMETRIC_LIGHT
	#define VL_QUALITY 	2.0	//[0.5 1.0 1.5 2.0 2.5 3.0 3.5 4.0]	  		// Quality of the Volumetric Light. 1.0 is default, 10.0 recommended for quality, 20.0 best quality you can get. But eats a lot of FPS
	#define VL_DISTANCE 32.0 //[16.0 32.0 64.0 128.0 256.0 512.0]		// The draw distance of Volumetric Light

#define VL_INTENSITY 1.0 //[0.5 1.0 1.5 2.0 3.0 4.0 5.0]
	#define VL_INTENSITY_SUNRISE 1.0 //[0.5 1.0 1.5 2.0 3.0 4.0 5.0]
	#define VL_INTENSITY_NOON 1.0 //[0.5 1.0 1.5 2.0 3.0 4.0 5.0]
	#define VL_INTENSITY_SUNSET 1.0 //[0.5 1.0 1.5 2.0 3.0 4.0 5.0]
	#define VL_INTENSITY_MIDNIGHT 1.0 //[0.5 1.0 1.5 2.0 3.0 4.0 5.0]

	
#define WATER_CAUSTICS   
	//#define PROJECTED_CAUSTICS //Makes caustics accurate with the shadow its casting from. But makes your game run alot slower!
	#define CAUSTIC_MULT 1.0 //[1.0 2.0 3.0 4.0 5.0]

	
#define SPECULAR_MAPPING	//Only works with specular adjusted resource packs (like chroma hills)!

#define RAIN_PUDDLES
#define REVIVAL_PUDDLE_DEBUG 0 //[0 1 2] // 1=mask/rain/wetness, 2=encoded surface mask


#define POM
	#define POM_MAP_RES 128 //[8 16 32 128 256 512 1024 2048 4096 9192]
	#define POM_DEPTH 3.0 //[0.5 1.0 1.5 2.0 2.5 3.0 3.5 4.0 4.5 5.0]
	#define OCCLUSION_POINTS 32 //[8 16 32 64 128]
	#define POM_DISTANCE 20.0 //[10.0 20.0 30.0 40.0 50.0 60.0 80.0 100.0 140.0 180.0 220.0 260.0 300.0]
	#define POM_DISTANCE_MIX_FACTOR 0.2 //[0.01 0.025 0.05 0.1 0.15 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]


#define VOLUMETRIC_CLOUDS
#define REVIVAL_VL_LINEAR_RAY // P16: precompute straight godray path in shadow space
#define REVIVAL_CLOUD_LINEAR_RAY // P16: precompute world-space direction for volumetric clouds
// P18: independent, slowly evolving overcast; rain need not cover the whole sky.
#define REVIVAL_WEATHER_DECOUPLE 1 //[0 1]
// P20: 0=smooth automatic synoptic templates, 1=clear, 2=mostly clear,
// 3=scattered, 4=broken, 5=overcast, 6=rainy-looking (visual only).
#define REVIVAL_WEATHER_PROFILE 0 //[0 1 2 3 4 5 6]
#define REVIVAL_WEATHER_VARIATION 0.55 //[0.0 0.2 0.35 0.55 0.75 1.0]
// P30: biome humidity affects AUTO weather only, gently, with no hard cutoff.
#define REVIVAL_BIOME_CLOUD_INFLUENCE 0.10 //[0.0 0.05 0.10 0.15 0.20 0.30]

#define REVIVAL_OVERCAST_BASE 0.35 //[0.20 0.35 0.50 0.65 0.80]
#define REVIVAL_RAIN_CLOUD_LINK 0.75 //[0.0 0.10 0.20 0.35 0.50 0.75 1.0]
#define REVIVAL_RAIN_OVERCAST_BIAS 0.95 //[0.50 0.70 0.85 0.95 1.0]
// Vary the center altitude of cloud masses without changing the camera ray frame.
// P20: two independent cloud strata replace excessively warped single slab.
#define REVIVAL_UPPER_CLOUD_LAYER

// Cirrus above classic cumulus; default spacing 3x that of P24.
// Used by the 2D cirrus plane in calcClouds.glsl, not just experimental 3D.
// P26: secondary CLASSIC volumetric deck. Cirrus stays at its original Y=600.
#define REVIVAL_SECOND_VOLUME_LAYER
#define REVIVAL_CLOUD_UPPER_OFFSET 336.0 //[112.0 168.0 224.0 280.0 336.0 392.0 448.0 560.0]
#define REVIVAL_CLOUD_UPPER_THICKNESS 0.8 //[0.5 0.65 0.8 1.0 1.25]
#define REVIVAL_CLOUD_UPPER_OPACITY 0.48 //[0.15 0.25 0.35 0.48 0.65 0.8 1.0]
#define REVIVAL_CLOUD_UPPER_COVERAGE 0.38 //[0.0 0.18 0.25 0.38 0.5 0.65 0.8]
#define REVIVAL_CLOUD_LOWER_SCALE 1.5 //[1.0 1.2 1.35 1.5 1.7 2.0]
#define REVIVAL_CLOUD_HEIGHT_VARIATION
#define REVIVAL_CLOUD_HEIGHT_VARIANCE 18.0 //[0.0 8.0 12.0 18.0 26.0 36.0 52.0 64.0]
#define REVIVAL_CLOUD_SHAPE_BREAKUP // Irregular cloud masses instead of filament networks.
#define REVIVAL_CLOUD_CLUSTER_STRENGTH 0.55 //[0.0 0.25 0.40 0.55 0.70 0.85 1.0]
// P18 original rainbow: daylight, opposite the Sun, usually after rainfall.
#define REVIVAL_RAINBOWS
#define REVIVAL_RAINBOW_MODE 1 //[0 1 2] // 0 off, 1 after rain, 2 daytime test
#define REVIVAL_RAINBOW_INTENSITY 0.70 //[0.20 0.35 0.50 0.70 1.0 1.3 1.6]
#define REVIVAL_RAINBOW_ELEVATION_MODE 1 //[0 1] // 0=physical, 1=visible also with high midday Sun.
#define REVIVAL_RAINBOW_MAX_SUN_ELEVATION 26.0 //[8.0 12.0 17.0 23.0 26.0 30.0 42.0]
#define REVIVAL_RAINBOW_SECONDARY // Faint opposite-order secondary bow
#define REVIVAL_CLOUD_EXTENDED_RANGE // P17: cloud slab traversal independent of terrain render distance.
// P21: larger irregular cloud cells, with slowly varying natural sizes.
// The old vertical variation remains bounded to avoid thread-like formations.
// P23: 1=original Extreme-style cloud density transfer + fuller 3D vertical
// distribution; 0=P22 for direct before/after comparison.
// 0 = the last visually satisfactory P17 / original Extreme cloud algorithm.
// 1 = experimental P23 two-layer density, available only for comparison.
#define REVIVAL_CLOUD_RENDERER 0 //[0 1]
#define REVIVAL_CLOUD_VOLUME_MODEL 1 //[0 1]
#define REVIVAL_CLOUD_CELL_SIZE 1.30 //[1.0 1.15 1.30 1.50 1.75 2.0 2.4]
#define REVIVAL_CLOUD_CELL_VARIATION 0.15 //[0.0 0.15 0.25 0.35 0.50 0.65]

// P21: Reuse the original volumetric-light visibility buffer under water.
// This does not add another shadow-map raymarch or change above-water godrays.
#define REVIVAL_UNDERWATER_SHAFTS
#define REVIVAL_UNDERWATER_SHAFT_STRENGTH 2.0 //[0.0 0.45 0.65 1.0 1.35 1.65 2.0 2.5 3.0]
#define REVIVAL_UNDERWATER_SHAFT_RIPPLES 0.35 //[0.0 0.2 0.35 0.5 0.7]

// Future OptiFine/Forge uniform contract. OFF without a compatible Java bridge.
// Source: lib/revival/forgeBridge.glsl; requires protocol version >= 1.0.
#define REVIVAL_FORGE_BRIDGE

// Per-dimension manual atmosphere preview. True pressure-based automation
// requires a Forge-to-OptiFine uniform bridge from AR2 getAtmosphereDensity().
// 0=current AR2/Revival behavior, 1=thin atmosphere, 2=vacuum.
#define REVIVAL_AR2_ATMOSPHERE_PROFILE 0 //[0 1 2]

#define REVIVAL_CLOUD_MAX_DISTANCE 1024.0 //[1024.0 2048.0 3072.0 4096.0 6144.0 8192.0]
#define REVIVAL_AR2_ALTITUDE_BLEND 1 //[0 1] // Optional Overworld high-altitude transition into space.
#define REVIVAL_AR2_SPACE_START 200.0 //[160.0 180.0 200.0 220.0 240.0 260.0]
#define REVIVAL_AR2_SPACE_END 360.0 //[280.0 320.0 360.0 400.0 480.0 560.0]
// P38: coordinate full AR2 background capture (optional P38 bridge) with
// ascent. Below 340 only celestial objects are captured; above 340 the
// bridge may submit its background. It fades in during the final climb.
#define REVIVAL_AR2_NATIVE_SKY_CAPTURE 0 //[0 1] // 1=ONLY with experimental P38 altitude bridge
#define REVIVAL_AR2_NATIVE_SKY_START 340.0 //[260.0 300.0 320.0 340.0 360.0 400.0]
#define REVIVAL_AR2_NATIVE_SKY_END 440.0 //[360.0 400.0 440.0 480.0 520.0 600.0]

#define REVIVAL_CLOUD_SLAB_CULL // P15: skip cloud ray samples outside vertical density layer
	//#define DYNAMIC_WEATHER 																						//Makes volumetric cloud's coverage different over time. Also effects other shaders such as lighting, fog, etc.
	#define VOLUMETRIC_CLOUDS_DENSITY 50.0 //[10.0 20.0 40.0 50.0 80.0 100.0 150.0 200.0 250.0]						//Density of the volumetric clouds
	#define VOLUMETRIC_CLOUDS_COVERAGE 1.0 //[0.5 0.75 0.85 0.9 0.95 1.0 1.05 1.1 1.15 1.2 1.25 1.5 1.75 2.0]		//Coverage of volumetric clouds. Higher values result in a more clouded day.
	#define VOLUMETRIC_CLOUDS_QUALITY 2.0 //[0.5 1.0 1.5 2.0 2.5 3.0 3.5 4.0]										//The quality of the volumetric clouds. Higher this value up to get better quality volumetric clouds. FPS intensive!
	#define VOLUMETRIC_CLOUDS_HEIGHT 150.0 //[100.0 110.0 120.0 130.0 140.0 150.0 160.0 170.0 180.0 190.0 200.0]	//Height of the volumetric clouds in blocks.
	#define VOLUMETRIC_CLOUDS_THICKNESS 100.0 //[25.0 50.0 75.0 100.0 125.0 150.0 175.0 200.0]						//Thickness of the volumetric clouds in blocks.
	

#define GLOBAL_ILLUMINATION
	#define GI_MULT 1.0	//[0.25 0.5 0.75 1.0 1.25 1.5 1.75 2.0 2.25 2.5 2.75 3.0 3.25 3.5 3.75 4.0] Simple multiplier. Does not effect performace.
	#define GI_RADIUS 4.0 //[0.5 1.0 1.5 2.0 2.5 3.0 3.5 4.0 4.5 5.0 5.5 6.0 6.5 7.0 7.5 8.0] Simple radius multiplier. Does not effect performace. Lowering this might fix under-sampling.
	#define GI_QUALITY 1.0 //[0.5 1.0 1.5 2.0 2.5 3.0 4.0 5.0 6.0] Highering this will improve the GI quality. TOO HIGH NUMBERS CAUSES BAD FPS ISSUES! 


#define WATER_DEPTH_FOG
	#define DEPTH_FOG_DENSITY 0.2 //[0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
	#define UNDERWATER_FOG


#define FOG
	#define FOG_DENSITY_DAY		1.0 //[0.5 1.0 1.5 2.0 2.5 3.0 3.5 4.0 4.5 5.0]
	#define FOG_DENSITY_NIGHT	1.0 //[0.5 1.0 1.5 2.0 2.5 3.0 3.5 4.0 4.5 5.0]
	#define FOG_DENSITY_STORM	1.0 //[0.5 1.0 1.5 2.0 2.5 3.0 3.5 4.0 4.5 5.0]
	#define NO_UNDERGROUND_FOG


const float emissiveLightAtten = EMISSIVE_LIGHT_ATTEN;
const float emissiveLightMult = EMISSIVE_LIGHT_MULT;

const float skyLightAtten = SKY_LIGHT_ATTEN;
const float minLight = MIN_LIGHT;
// P25 diagnostic: 0 normal; 1 raw gcolor sky with no clouds; 2 depth/sky mask.
// Helps establish whether AR2 celestial geometry reaches OptiFine G-buffer
// BEFORE attempting unsafe alpha blending / out-of-band Java hooks.
#define REVIVAL_AR2_GBUFFER_DIAGNOSTIC 0 //[0 1 2]

// P27: original implementations of selected Euphoria-style options.
#define REVIVAL_EP_DARK_DESAT 0.0 //[0.0 0.25 0.5 0.75 1.0]
#define REVIVAL_EP_STAR_TWINKLE 0.25 //[0.0 0.1 0.25 0.5 1.0]
#define REVIVAL_EP_AURORA_PALETTE 0 //[0 1 2 3]
// P32: raw isolated AR2 framebuffer probes; preserve 0-4 legacy modes.
#define REVIVAL_BRIDGE_DEBUG 0 //[0 1 2 3 4 5 6 7 8]
// 0 = P31 straight-alpha (RGB multiplied by alpha in blend())
// 1 = premultiplied-alpha (more appropriate for native GL blending to clear FBO)
#define REVIVAL_AR2_SKY_BLEND 1 //[0 1]
// P37: draw robobo's sun after AR's overlay, so opaque AR alpha cannot erase it.
#define REVIVAL_BRIDGE_KEEP_ROBOBO_SUN 1 //[0 1]
// P37 RGB tests: 0=disabled, 1=occlusion via voxel DDA,
// 2=unoccluded reference (temporary diagnostic: light can cross walls).
// P39 diagnostic: show raw lamp count, nearest distance, or bridge RGB result.
// 0=off 1=lamp count red + voxel ready green + bridge version blue;
// 2=distance of nearest lamp (white near source), 3=unoccluded RGB lighting.
#define REVIVAL_RGB_PROBE 0 //[0 1 2 3]
// P39: opaque packed and BoP hard ice gets a consistent icy-blue albedo
// and subtle *procedural* micro-roughness. Does not require resourcepack _n.
#define REVIVAL_SOLID_ICE_EFFECT 1 //[0 1]
#define REVIVAL_SOLID_ICE_BUMP 0.18 //[0.0 0.08 0.12 0.18 0.25 0.4]
#define REVIVAL_SOLID_ICE_TINT 0.7 //[0.0 0.35 0.5 0.7 0.85 1.0]
#define REVIVAL_BRIDGE_RGB_MODE 1 //[0 1 2]
#define REVIVAL_BRIDGE_RGB_STRENGTH 1.0 //[0.0 0.5 0.75 1.0 1.25 1.5 2.0]

// Original robobo rain strength once controlled fog without cloud cover.
#define REVIVAL_RAIN_FOG_RESTORE 1 //[0 1]
#define REVIVAL_RAIN_FOG_STRENGTH 0.85 //[0.0 0.25 0.5 0.65 0.75 0.85 1.0]

#define REVIVAL_CIRRUS_HEIGHT 720.0 //[600.0 720.0 900.0 1200.0]
#define REVIVAL_CIRRUS_STRENGTH 0.55 //[0.25 0.4 0.55 0.75 1.0]
#define REVIVAL_PORTAL_EFFECTS 1 //[0 1]
#define REVIVAL_BEACON_FLAMES 1 //[0 1]
#define REVIVAL_END_STAR_FLAMES 1 //[0 1]
#define REVIVAL_END_EFFECTS 1 //[0 1]

#ifdef REVIVAL_FORGE_BRIDGE
#define REVIVAL_EFFECTIVE_UPPER_OFFSET (revivalBridgeProtocolVersion>=4.0 && revivalBridgeAtmosphereValid==1 ? min(REVIVAL_CLOUD_UPPER_OFFSET,max(32.0,revivalBridgeAtmosphereTop-130.0-VOLUMETRIC_CLOUDS_HEIGHT)) : REVIVAL_CLOUD_UPPER_OFFSET)
#else
#define REVIVAL_EFFECTIVE_UPPER_OFFSET REVIVAL_CLOUD_UPPER_OFFSET
#endif
