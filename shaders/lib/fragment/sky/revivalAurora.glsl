// Robobo Revival P02 - original procedural aurora, GLSL 1.20 / OpenGL 2.1.
// World-space ribbons remain fixed in space as the player turns and moves.
vec3 revivalAurora(vec3 worldRay, vec3 cameraWorld, float clock, float nighttime, float rain){
    #ifdef REVIVAL_AURORA
        float elevation = worldRay.y;
        if (elevation < 0.055 || cameraWorld.y > 280.0) return vec3(0.0);
        float fade = smoothstep(0.065, 0.22, elevation) * (1.0 - smoothstep(0.80, 0.99, elevation));
        float visibility = fade * nighttime * (1.0 - clamp(rain, 0.0, 1.0)) * REVIVAL_AURORA_INTENSITY;
        if (visibility < 0.00001) return vec3(0.0);
        float height = max(300.0 - cameraWorld.y, 12.0);
        vec2 point = cameraWorld.xz + worldRay.xz * (height / max(elevation, 0.055));
        float t = clock * 0.028;
        float roll = point.x * 0.0022 + 0.53 * sin(point.y * 0.003 + t * 0.22)
                   + 0.19 * sin(point.y * 0.011 - t * 0.14);
        float stripe = pow(max(0.0, cos(roll * 6.2831853)), 14.0);
        float stripe2 = pow(max(0.0, cos((roll + 0.27) * 6.2831853)), 20.0);
        float ripples = 0.65 + 0.35 * sin(point.y * 0.022 + point.x * 0.008 - t);
        float purpleMix = smoothstep(-0.15, 0.8, sin(point.y * 0.0033 + t * 0.18));
        vec3 ribbon = mix(vec3(0.025, 0.48, 0.19), vec3(0.19, 0.08, 0.42), purpleMix);
#if REVIVAL_EP_AURORA_PALETTE == 1
        ribbon = mix(vec3(0.02,0.45,0.60), vec3(0.12,0.10,0.75), purpleMix);
#elif REVIVAL_EP_AURORA_PALETTE == 2
        ribbon = mix(vec3(0.50,0.025,0.07), vec3(0.55,0.18,0.025), purpleMix);
#elif REVIVAL_EP_AURORA_PALETTE == 3
        ribbon = mix(vec3(0.48,0.05,0.38), vec3(0.16,0.04,0.62), purpleMix);
#endif
#ifdef REVIVAL_FORGE_BRIDGE
        if(revivalBridgeDimension != 1)
            visibility *= clamp(revivalBridgeAir(), 0.0, 1.0);
#endif
        // Low-intensity light contribution in the shader's linear-color stage.
        return ribbon * (stripe + stripe2 * 0.36) * (0.08 * ripples * visibility);
    #else
        return vec3(0.0);
    #endif
}
