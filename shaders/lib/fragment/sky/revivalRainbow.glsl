// Robobo Revival P18: original analytical rainbow (no external shader code).
// Approximate first bow: red outside ~42 degrees, violet inside ~40 degrees.
// Direction opposite the visible sun; on top of sky but behind world geometry.
vec3 revivalRainbow(vec3 viewEye, vec3 sunEye, vec3 upEye,
                    float daylight, float moisture, float heightFade) {
    vec3 up = normalize(upEye);
    vec3 view = normalize(viewEye);
    // P19: do not draw under the actual horizon, regardless of AR2 sky depth.
    float vertical = dot(view, up);
    if (vertical < -0.004) return vec3(0.0);
    vec3 sun = normalize(sunEye);
    float sunHeight = clamp(dot(sun, up), -1.0, 1.0);
    vec3 horizontalSun = sun - sunHeight * up;
    float horizLen = length(horizontalSun);
    if (horizLen < 0.0001) horizontalSun = vec3(1.0, 0.0, 0.0);
    else horizontalSun /= horizLen;
    // Real primary bows are below the horizon with a high Sun. Optional
    // artistic elevation limit retains the correct *azimuth* opposite the Sun
    // but keeps some of the arc visible from the ground (Complementary-like).
#if REVIVAL_RAINBOW_ELEVATION_MODE == 1
    float effectiveSunHeight = min(max(sunHeight, 0.0), sin(radians(REVIVAL_RAINBOW_MAX_SUN_ELEVATION)));
#else
    float effectiveSunHeight = max(sunHeight, 0.0);
#endif
    vec3 antiSolarCenter = normalize(-horizontalSun * sqrt(max(1.0 - effectiveSunHeight * effectiveSunHeight, 0.0)) - up * effectiveSunHeight);
    float cosAntiSun = clamp(dot(view, antiSolarCenter), -1.0, 1.0);
    // Skip work in the overwhelming majority of the sky dome.
    if (cosAntiSun < 0.580 || cosAntiSun > 0.820) return vec3(0.0);
    float angle = degrees(acos(cosAntiSun));
    // Smooth overlapping spectral bands, not a hard RGB ring.
    float red   = exp(-pow((angle - 42.05) / 0.80, 2.0));
    float green = exp(-pow((angle - 41.05) / 0.75, 2.0));
    float blue  = exp(-pow((angle - 40.00) / 0.85, 2.0));
    vec3 bow = vec3(red * 1.05 + green * 0.04,
                    green * 0.72 + red * 0.16,
                    blue * 0.85 + green * 0.09);
#ifdef REVIVAL_RAINBOW_SECONDARY
    if (cosAntiSun > 0.580 && cosAntiSun < 0.690) {
        float red2  = exp(-pow((angle - 50.7) / 0.95, 2.0));
        float blue2 = exp(-pow((angle - 52.3) / 1.05, 2.0));
        bow += 0.18 * vec3(red2 + blue2 * 0.20,
                            red2 * 0.33 + blue2 * 0.26,
                            blue2 + red2 * 0.12);
    }
#endif
    float horizonFade = smoothstep(-0.012, 0.020, vertical);
    return bow * REVIVAL_RAINBOW_INTENSITY * daylight * moisture * horizonFade * (1.0 - heightFade);
}
