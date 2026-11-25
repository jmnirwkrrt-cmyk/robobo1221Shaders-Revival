// P30: humidity is a gentle synoptic hint, not a binary cloud gate.
// Manual profiles never consult biome humidity. Bridge P29 already smooths
// its camera humidity over time; keep its effect small enough to avoid jumps.
float revivalClimateCover(float coverage){
#if REVIVAL_WEATHER_PROFILE == 0 && REVIVAL_WEATHER_DECOUPLE == 1
  #ifdef REVIVAL_BRIDGE_API_DEFINED
    if(revivalBridgeProtocolVersion>=3.0 && revivalBridgeAtmosphereValid==1) {
        float moisture = clamp(revivalBridgeMoisture(), 0.0, 1.0);
        float shift = (moisture - 0.5) * 2.0 * REVIVAL_BIOME_CLOUD_INFLUENCE;
        return clamp(coverage + shift, 0.0, 1.0);
    }
  #endif
#endif
    return coverage;
}
// Robobo Revival P20: deterministic visual weather templates, independent of
// Minecraft's precipitation; a real rain event biases, not forces overcast.
// This file is compiled AFTER noise.glsl; compatible with OptiFine 1.12.2.
float revivalWeatherClock = float(worldDay) + float(worldTime) / 24000.0;

float revivalWeatherTemplateCover(float profile) {
    if (profile < 0.5) return 0.012; // clear
    if (profile < 1.5) return 0.14;  // mostly clear
    if (profile < 2.5) return 0.32;  // scattered cumulus
    if (profile < 3.5) return 0.55;  // broken
    if (profile < 4.5) return 0.80;  // overcast
    return 0.93;                    // stormy cloud field
}

#if REVIVAL_WEATHER_DECOUPLE == 1
    #if REVIVAL_WEATHER_PROFILE == 0
    // Time-domain smoothstep blends whole templates over ~1 day. No reload
    // resets; worldDay+worldTime naturally advances through night and day.
    float revivalSynopticClock = revivalWeatherClock * 0.28;
    float revivalSynopticDay = floor(revivalSynopticClock);
    float revivalSynopticPhase = fract(revivalSynopticClock);
    float revivalSynopticBlend = smoothstep(0.22, 0.86, revivalSynopticPhase);
    float revivalSynopticA = floor(rand1D(revivalSynopticDay * 1.71 + 13.1) * 5.0);
    float revivalSynopticB = floor(rand1D((revivalSynopticDay + 1.0) * 1.71 + 13.1) * 5.0);
    float revivalWeatherTemplate = mix(revivalWeatherTemplateCover(revivalSynopticA),
                                       revivalWeatherTemplateCover(revivalSynopticB),
                                       revivalSynopticBlend);
    #else
    float revivalWeatherTemplate = revivalWeatherTemplateCover(float(REVIVAL_WEATHER_PROFILE - 1));
    #endif
    float revivalWeatherNoise = 2.0 * noise1D(revivalWeatherClock * 0.71 + 91.7) - 1.0;
    // Explicit weather profiles must remain unchanged by biome rainfall or
    // precipitation. Only automatic mode incorporates live rain and humidity.
    float revivalBaseCover = revivalClimateCover(clamp(revivalWeatherTemplate +
        (REVIVAL_OVERCAST_BASE - 0.35) * 0.32 +
        REVIVAL_WEATHER_VARIATION * revivalWeatherNoise * 0.10, 0.0, 1.0));
    // P31: rain usually means overcast, but its first moments may still
    // allow sunbreaks. No biome or rainfall influence on forced profiles.
    #if REVIVAL_WEATHER_PROFILE == 0
        float revivalRainCloudBlend = smoothstep(0.10, 0.82, rainStrength);
        float revivalRainMinimumCover = mix(0.74, 0.92,
                                    clamp(REVIVAL_RAIN_CLOUD_LINK, 0.0, 1.0));
        float revivalCloudiness = mix(revivalBaseCover,
               max(revivalBaseCover, revivalRainMinimumCover),
               revivalRainCloudBlend * REVIVAL_RAIN_OVERCAST_BIAS);
    #else
        float revivalCloudiness = revivalBaseCover;
    #endif
    // Separate thin high wisps from the lower cumulus profile. Clear means clear.
    float revivalUpperCloudiness = clamp(revivalCloudiness * REVIVAL_CLOUD_UPPER_COVERAGE, 0.0, 0.75);
    float revivalOvercast = smoothstep(0.68, 0.95, revivalCloudiness);
    float revivalClearSkyFactor = 1.0 - smoothstep(0.08, 0.55, revivalCloudiness);
    float getCloudCoverage(){
        return mix(1.84, 0.76, revivalCloudiness);
    }
#else
    // P19 legacy rainy weather (available when decoupling is switched off).
    float revivalCloudiness = rainStrength;
    float revivalUpperCloudiness = 0.0;
    float revivalOvercast = rainStrength;
    float revivalClearSkyFactor = 1.0 - rainStrength;
    float getCloudCoverage(){
    #if defined(VOLUMETRIC_CLOUDS) && defined(DYNAMIC_WEATHER)
        float noiseFactor = abs(0.5 - float(moonPhase) * 0.125
                                 + float(worldTime) * 0.00000520833333334) * 2.0;
        return mix(clamp(1.75 - noise1D(noiseFactor * 50.0) * 1.75, 0.0, 1.0)
                       * 0.35 + 0.65, 1.0, rainStrength);
    #else
        return 1.0;
    #endif
    }
#endif
#if REVIVAL_WEATHER_DECOUPLE == 1
float revivalSunVisibility = clamp(1.0 - revivalOvercast * 0.62 - rainStrength * 0.10, 0.2, 1.0);
#else
float revivalSunVisibility = 1.0 - rainStrength;
#endif
float dynamicCloudCoverageMult = getCloudCoverage() / VOLUMETRIC_CLOUDS_COVERAGE;
float dynamicCloudCoverage = clamp(dynamicCloudCoverageMult, 0.0, 1.0);
