uniform float sunAngle; // OptiFine celestial phase; independent of AR2 day length.
// Revival P12: consistent time and directions across the entire sky dome.
// Day/night intensity derives from worldTime ONLY; it must not change when
// camera pitch changes or AR2 tampers with the incoming sun vector.
// OptiFine sunPosition and shadowLightPosition are EYE-SPACE positions.
// This function accepts the matrix for fallback only; never transform the
// eye-space sunPosition a second time.
vec3 revivalCameraUp(mat4 mv, vec3 rawUp) {
    vec3 candidate = mat3(mv) * vec3(0.0, 1.0, 0.0);
    if (dot(candidate, candidate) < 0.000001) candidate = rawUp;
    if (dot(candidate, candidate) < 0.000001) candidate = vec3(0.0, 1.0, 0.0);
    return normalize(candidate);
}
float revivalSunDaylightCos(int clockTime) {
    // Vanilla daylight progression, approximately linear in clock ticks.
    // At noon 6000 -> 1, midnight 18000 -> -1. Unlike dot(sun,up),
    // this cannot switch hemisphere when the player looks at the zenith.
    // P36: previous approximation crossed the horizon at tick 12000, while
    // the rest of robobo kept direct sunlight until roughly 12700. This made
    // the atmosphere turn dark while the solar disk was still visible.
    float solarPhase = cos((float(clockTime) - 6000.0) * (6.28318530718 / 24000.0));
    return clamp(solarPhase * 0.85 + 0.15, -1.0, 1.0);
}
float revivalSunDayFraction(int clockTime) {
    // P36: fade the *disk* away BEFORE OptiFine changes the active
    // shadow caster at 12700/23250. Do not expose the solar disk after the
    // shadow map switches to the Moon. The atmosphere keeps its own smooth
    // twilight curve in revivalSunDaylightCos().
    float t = mod(float(clockTime), 24000.0);
    float sunset = 1.0 - smoothstep(12000.0, 12700.0, t);
    float dawn = smoothstep(23250.0, 23950.0, t);
    return clamp(max(sunset, dawn), 0.0, 1.0);
}
vec3 revivalClockSun(mat4 mv, int clockTime) {
    // 6000 ticks = noon; 18000 ticks = midnight.
    float angle = (float(clockTime) - 6000.0) * (6.28318530718 / 24000.0);
    return normalize(mat3(mv) * vec3(-sin(angle), cos(angle), 0.0));
}
// P13: recover the actual direction of the directional light used to render
// the shadow map.  OptiFine's shadow view looks toward -Z, so its local +Z
// axis points *towards* the light.  Transform that world-space axis once into
// camera space.  This is invariant to camera pitch/yaw, unlike a constructed
// clock-only sun direction.
vec3 revivalShadowDirectionEye(mat4 cameraView, mat4 shadowViewInverse,
                               vec3 fallbackActiveLight) {
    vec3 shadowWorld = mat3(shadowViewInverse) * vec3(0.0, 0.0, 1.0);
    float d = dot(shadowWorld, shadowWorld);
    if (d < 0.01 || d > 100.0) {
        return normalize(fallbackActiveLight + vec3(0.00001,0.0,0.0));
    }
    vec3 eye = mat3(cameraView) * (shadowWorld * inversesqrt(d));
    float e = dot(eye,eye);
    return e > 0.00001 ? eye * inversesqrt(e)
                       : normalize(fallbackActiveLight + vec3(0.00001,0.0,0.0));
}

vec3 revivalSunEye(vec3 optiSun, vec3 activeShadowLight, vec3 upward,
                   mat4 cameraView, mat4 shadowViewInverse, int clockTime) {
    #if REVIVAL_SUN_SOURCE == 1 || REVIVAL_SUN_SOURCE == 2
        return revivalClockSun(cameraView, clockTime);
    #endif
    bool night = sunAngle > 0.5;
    vec3 active = revivalShadowDirectionEye(cameraView, shadowViewInverse,
                                            activeShadowLight);
    // shadowLightPosition tracks the Moon at night, whereas sunPosition
    // always denotes the Sun. Keep the sky and directional lighting coherent.
    #if REVIVAL_SUN_SOURCE == 0
        // OptiFine sun uniform, retained as a diagnostic/reference.
        return dot(optiSun, optiSun) > 1.0e-5 ? normalize(optiSun)
                                                 : (night ? -active : active);
    #elif REVIVAL_SUN_SOURCE == 2
        // P12 clock-based direction, retained for direct comparison.
        return revivalClockSun(cameraView, clockTime);
    #elif REVIVAL_SUN_SOURCE == 3
        // OptiFine's active shadow light uniform, without camera matrix.
        return dot(activeShadowLight,activeShadowLight) > 1.0e-5
             ? (night ? -normalize(activeShadowLight) : normalize(activeShadowLight))
             : (night ? -active : active);
    #elif REVIVAL_SUN_SOURCE == 4
        // Matrix direction unless it is opposite the actual OptiFine sun;
        // this is useful for testing a driver with a flipped shadow Z axis.
        vec3 candidate = night ? -active : active;
        return dot(optiSun,optiSun) > 1.0e-5 && dot(normalize(optiSun),candidate) < -0.5
             ? -candidate : candidate;
    #else
        // P13 default: derive the light direction from the shadow camera.
        return night ? -active : active;
    #endif
}

vec3 revivalSkyRay(vec2 uv, mat4 projection, mat4 projectionInverse) {
    #if REVIVAL_SKY_RAY_METHOD == 0
        // Legacy inverse-projection path, susceptible to unstable far-plane W.
        vec4 p = projectionInverse * vec4(uv*2.0-1.0, 1.0, 1.0);
        return normalize(p.xyz / (abs(p.w) < 0.000001 ? 0.000001 : p.w));
    #else
        // Camera-space direction calculated directly from perspective FOV.
        // No depth read, far-plane division, or AR2 sky geometry involved.
        vec2 scale = vec2(projection[0][0],projection[1][1]);
        scale = vec2(abs(scale.x)>0.000001?scale.x:1.0,
                     abs(scale.y)>0.000001?scale.y:1.0);
        return normalize(vec3((uv*2.0-1.0)/scale, -1.0));
    #endif
}
