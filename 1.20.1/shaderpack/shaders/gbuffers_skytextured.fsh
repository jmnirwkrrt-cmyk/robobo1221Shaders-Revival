#version 120
#include "lib/options/options.glsl"
varying vec2 revivalSkyUV;
varying vec4 revivalSkyTint;
uniform sampler2D texture;
uniform int revivalBridgeCapturingSky;
/* DRAWBUFFERS:04 */
void main() {
if(revivalBridgeCapturingSky==1){
    vec4 texel = texture2D(texture, revivalSkyUV) * revivalSkyTint;
    if (texel.a <= 0.025) discard;
    gl_FragData[0] = texel;
    // Store a non-world sky mark in gaux1.a for composite1.
    gl_FragData[1] = vec4(0.0, 0.0, 0.0, 0.5);
}else{
    // Avoid a second, flickering sky layer in the g-buffer.
    discard;
}
}
