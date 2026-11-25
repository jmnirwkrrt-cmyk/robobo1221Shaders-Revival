#version 120
uniform sampler2D skyTexture;
uniform int hasTexture;
uniform int bodyKind;
uniform float bodyPower;
varying vec2 skyUV;
varying vec4 skyTint;
void main() {
    vec4 texel = hasTexture == 1 ? texture2D(skyTexture, skyUV) : vec4(1.0);
    vec4 color = texel * skyTint;
    if (bodyKind == 1) {
        // AR2 supplies angular size, orbital orientation, stellar tint and luminosity.
        float r = length(skyUV * 2.0 - 1.0);
        float disc = 1.0 - smoothstep(0.68, 0.73, r);
        float corona = exp(-max(r-0.70,0.0)*14.0) * (1.0-smoothstep(.92,1.0,r));
        color.rgb = pow(max(skyTint.rgb,vec3(0.0)),vec3(2.2)) *
                    (disc * 5.0 + corona * 0.65) * clamp(sqrt(bodyPower),0.2,5.0);
        color.a = max(disc,corona*.25) * clamp(skyTint.a,0.0,1.0);
        gl_FragColor = color;
    } else {
        if (color.a < 0.001) discard;
        gl_FragColor = vec4(pow(max(color.rgb, vec3(0.0)), vec3(2.2)), color.a);
    }
}
