// Revival Bridge v2. No mod -> version 0 -> unchanged P26 fallback.
uniform float revivalBridgeProtocolVersion;
uniform int revivalBridgeAtmosphereValid;
uniform float revivalBridgeAtmosphereDensity;
uniform float revivalBridgeAtmosphereLocalDensity;
uniform float revivalBridgeAtmosphereHeight;
uniform float revivalBridgeGravity;
uniform float revivalBridgeTemperature;
uniform int revivalBridgeLightCount;
uniform vec4 revivalBridgeLightPosRadius[16];
uniform vec4 revivalBridgeLightColors[16];
uniform int revivalBridgeVolumeReady;
uniform vec3 revivalBridgeVolumeOrigin;
uniform sampler3D revivalBridgeVoxels;
uniform sampler3D revivalBridgeDiffuse;
uniform int revivalBridgeBlueHeld;
uniform sampler2D revivalBridgeSky;
uniform int revivalBridgeSkyReady;
float revivalBridgeAir() {
    return revivalBridgeProtocolVersion >= 2.0 && revivalBridgeAtmosphereValid == 1
        ? clamp(revivalBridgeAtmosphereLocalDensity, 0.0, 4.0) : 1.0;
}
// P38: density is normalized to Earth-like pressure by the Java bridge.
// At 0.3 the atmosphere appears as a VERY THIN band at the horizon, rather
// than a whole blue hemisphere; below 0.27 the optical contribution is 0.
float revivalAtmosphereOpticalWeight(float air, float skyElevation) {
    // The RGB output represents atmospheric scattering, not cloud opacity.
    // At pressure 0.30 we should see a slim twilight band even with a dark
    // zenith; previous smoothstep(.275,.84) gave only ~0.5% strength there.
    float density = smoothstep(0.275, 0.35, max(air, 0.0));
    float fullDome = smoothstep(0.50, 0.86, max(air, 0.0));
    float width = mix(0.027, 0.24, fullDome);
    float horizon = 1.0 - smoothstep(width * 0.15, width,
                                   max(skyElevation, 0.0));
    return clamp(density * mix(horizon, 1.0, fullDome), 0.0, 1.0);
}
float revivalBridgeDenseLowClouds() {
    return revivalBridgeProtocolVersion >= 3.0 && revivalBridgeAtmosphereValid == 1
        ? smoothstep(1.2, 2.0, revivalBridgeAir()) : 0.0;
}
float revivalBridgeDenseHighClouds() {
    return revivalBridgeProtocolVersion >= 3.0 && revivalBridgeAtmosphereValid == 1
        ? smoothstep(1.8, 2.5, revivalBridgeAir()) : 0.0;
}
// Exact grid traversal: one spectral multiplication per crossed cell, not per sample.
// Solid cells block; unloaded cells block; surfaces are biased out of their own cell.
vec4 revivalBridgeTrace(vec3 p, vec3 lamp) {
    vec3 a = p - revivalBridgeVolumeOrigin;
    vec3 b = lamp - revivalBridgeVolumeOrigin;
    vec3 cell = floor(a), endCell = floor(b);
    vec3 delta = b - a;
    vec3 stepDir = sign(delta);
    vec3 inv = 1.0 / max(abs(delta), vec3(0.000001));
    vec3 boundary = cell + step(vec3(0.0), delta);
    vec3 next = abs(boundary - a) * inv;
    vec3 transmit = vec3(1.0);
    for (int k = 0; k < 384; ++k) {
        if (all(equal(cell, endCell))) return vec4(transmit, 1.0); // emissive solid block itself
        if (any(lessThan(cell, vec3(0.0))) || any(greaterThanEqual(cell, vec3(revivalBridgeProtocolVersion>=5.0?128.0:32.0)))) return vec4(0.0);
        vec4 material=vec4(1.0,1.0,1.0,0.0);
        if(k>0)material=texture3D(revivalBridgeVoxels,(cell+0.5)/(revivalBridgeProtocolVersion>=5.0?128.0:32.0));
        // The initial cell can be the opaque block being shaded because
        // G-buffer reconstruction has sub-voxel precision. Do not treat the
        // receiver itself as a wall. All subsequent cells still block and
        // stained glass on the path still filters RGB spectrally.
        if (k > 0 && material.a > 0.5) return vec4(0.0);
        if (k > 0) transmit *= material.rgb;
        // Crossing tied boundaries together avoids phantom cells at edges/corners.
        float crossing = min(next.x, min(next.y, next.z));
        vec3 axis = vec3(lessThanEqual(next, vec3(crossing + 0.000001)));
        cell += axis * stepDir;
        next += axis * inv;
    }
    return vec4(0.0);
}
vec3 revivalBridgeTransmission(vec3 p, vec3 lamp) { return revivalBridgeTrace(p, lamp).rgb; }
vec4 revivalBridgeLighting(vec3 worldPoint, vec3 worldNormal, bool needed) {
    if (revivalBridgeProtocolVersion < 2.0 || revivalBridgeLightCount == 0 || REVIVAL_BRIDGE_RGB_MODE == 0) return vec4(0.0);
    if (REVIVAL_BRIDGE_RGB_MODE == 1 && revivalBridgeVolumeReady == 0) return vec4(0.0);
    vec3 total = vec3(0.0); float coverage = 0.0;
    vec3 geometric=cross(dFdx(worldPoint),dFdy(worldPoint));
    geometric=dot(geometric,geometric)>1e-10?normalize(geometric):worldNormal;
    if(dot(geometric,worldNormal)<0.0)geometric=-geometric;
    vec3 p = worldPoint + geometric * 0.08;
    if(!needed)return vec4(0.0);
    for (int i = 0; i < 16; ++i) {
        if (i >= revivalBridgeLightCount) break;
        vec4 source = revivalBridgeLightPosRadius[i];
        vec3 d = source.xyz - p;
        float radius=max(source.w,0.001);
        float distanceSquared=dot(d,d);
        if(distanceSquared>=radius*radius)continue;
        float dist = sqrt(distanceSquared);
        float falloff = max(1.0 - dist / max(source.w, 0.001), 0.0);
        if (falloff <= 0.0) continue;
        float facing = max(dot(worldNormal, d / max(dist, 0.001)), 0.0);
        // Mode 2 proves whether the actual lamp positions/colors arrive in the
        // shader. It deliberately ignores walls and glass; do not use as a
        // gameplay default.
        vec4 trace = REVIVAL_BRIDGE_RGB_MODE == 2 ? vec4(1.0) : revivalBridgeTrace(p, source.xyz);
        vec3 trans = trace.rgb;
        float energy = falloff * falloff * (0.25 + 0.75 * facing);
        total += revivalBridgeLightColors[i].rgb * trans * energy;
        coverage += energy * trace.a * max(revivalBridgeLightColors[i].r,max(revivalBridgeLightColors[i].g,revivalBridgeLightColors[i].b));
    }
    return vec4(total, coverage);
}
vec4 revivalBridgeLighting(vec3 p,vec3 n){return revivalBridgeLighting(p,n,true);}
// Flood RGB describes block-light transport around corners; it changes colour,
// never the vanilla lightmap's brightness or skylight.
vec4 revivalBridgeDiffuseSample(vec3 p, vec3 normal){
    if(revivalBridgeProtocolVersion<5.0 || revivalBridgeVolumeReady==0)return vec4(0.0);
    vec3 cell=(p+normal*0.6-revivalBridgeVolumeOrigin)/128.0;
    if(any(lessThan(cell,vec3(0.0)))||any(greaterThanEqual(cell,vec3(1.0))))return vec4(0.0);
    vec4 light=texture3D(revivalBridgeDiffuse,cell);
    float peak=max(light.r,max(light.g,light.b));
    // P43 stores remaining scalar light level (0..15) in alpha.
    // Recover intrinsic source strength so dim accent lights remain subtle.
    float strength=revivalBridgeProtocolVersion>=6.0?clamp(peak/max(light.a*17.0,.00001),0.0,1.0):1.0;
    return vec4(light.rgb,strength);
}
vec3 revivalBridgeDiffuseColor(vec3 p,vec3 normal){return revivalBridgeDiffuseSample(p,normal).rgb;}
// The isolated AR2 framebuffer contains the *objects*, not an opaque sky.
// Its transparent pixels must preserve the atmospheric background of robobo.
// NativeSky v4 already outputs linear HDR (bridgeSky.fsh applies gamma decode),
// so do NOT linearize its RGB a second time.
float revivalBridgeSkyOpacity(vec2 uv) {
    if (revivalBridgeProtocolVersion < 2.0 || revivalBridgeSkyReady == 0) return 0.0;
    if(revivalBridgeAir()>=0.3)return 0.0;
    return clamp(texture2D(revivalBridgeSky, uv).a, 0.0, 1.0);
}
vec3 revivalBridgeRenderSky(vec3 background, vec2 uv, float cameraAltitude) {
    if (revivalBridgeProtocolVersion < 2.0 || revivalBridgeSkyReady == 0) return background;
    // Fail closed: no opaque AR background in a breathable/thin atmosphere.
    if(revivalBridgeAir()>=0.3)return background;
    vec4 layer = texture2D(revivalBridgeSky, uv);
    float opacity = clamp(layer.a, 0.0, 1.0);
    // P38 full-sky transition: the optional bridge begins including the AR2
    // atmosphere/background at camera Y >= START. Rather than forcing the AR
    // background onto robobo immediately, fade only the OPAQUE captured sky.
    // Captured planets continue to use their normal alpha at low altitude.
    // This is an approximation: a single framebuffer cannot distinguish an
    // opaque planet pixel from an opaque background after capture.
    if (revivalBridgeAtmosphereValid == 1 && revivalBridgeAir() < 0.3) {
        float reveal = 1.0 - smoothstep(0.0, 0.3, revivalBridgeAir());
        opacity *= reveal;
        layer.rgb *= reveal;
    }
    // NativeSky renders AR2 using its normal GL blending into a transparent
    // RGBA16F framebuffer. In the common SRC_ALPHA/ONE_MINUS_SRC_ALPHA mode,
    // the framebuffer RGB is ALREADY multiplied by source alpha. The P31
    // mix() formula multiplied it by alpha a second time. Keep both methods
    // selectable until real AR2 captures establish the blend convention.
#if REVIVAL_AR2_SKY_BLEND == 1
    return max(background * (1.0 - opacity) + layer.rgb, vec3(0.0));
#else
    return mix(background, max(layer.rgb, vec3(0.0)), opacity);
#endif
}
#define REVIVAL_BRIDGE_API_DEFINED
uniform int revivalBridgeDimension;
uniform float revivalBridgeHumidity;
uniform int revivalBridgeBodyCount;
uniform vec4 revivalBridgeBodyDirection[8];
uniform vec4 revivalBridgeBodyLight[8];
float revivalBridgeMoisture(){
    return revivalBridgeProtocolVersion >= 3.0 && revivalBridgeAtmosphereValid == 1 ? clamp(revivalBridgeHumidity,0.0,1.0) : 0.6;
}
// Physical atmospheric thickness is independent of a biome's humidity.
// Do not hard-cut all clouds when walking into a dry biome. Only automatic
// synoptic weather uses humidity (and with a weak continuous contribution).
float revivalBridgeCumulus(){
    return revivalBridgeProtocolVersion >= 3.0 && revivalBridgeAtmosphereValid == 1 ?
        smoothstep(.50,.90,revivalBridgeAir()) : 1.0;
}
float revivalBridgeCirrus(){return smoothstep(0.34,0.78,revivalBridgeAir());}
float revivalBridgeHaze(){return smoothstep(.3,1.0,revivalBridgeAir())*min(revivalBridgeAir(),3.0);}
// P40: metadata remains eye-space. Add secondary bodies only; preserve the
// existing shadowed solar term. A separate shadow camera is needed to shadow
// an off-axis secondary star correctly, so never reuse the main map for it.
vec3 revivalBridgeBodyLighting(vec3 normalEye,vec3 shadowDir,vec3 shadow,mat3 cameraView){
    vec3 light=vec3(0.0);
    for(int i=0;i<8;i++){
        if(i>=revivalBridgeBodyCount)break;
        vec3 dir=normalize(revivalBridgeBodyDirection[i].xyz);
        if(dot(dir,shadowDir)>0.98)continue;
        float facing=max(dot(normalize(normalEye),dir),0.0);
        light+=pow(max(revivalBridgeBodyLight[i].rgb,vec3(0.0)),vec3(2.2))*
               min(revivalBridgeBodyLight[i].a,0.12)*facing;
    }
    return light;
}

uniform float revivalBridgeAtmosphereTop;
