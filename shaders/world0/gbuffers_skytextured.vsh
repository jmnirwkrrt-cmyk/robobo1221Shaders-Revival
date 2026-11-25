#version 120
#define REVIVAL_WORLD0
varying vec2 revivalSkyUV;
varying vec4 revivalSkyTint;
void main() {
    gl_Position = ftransform();
    revivalSkyUV = gl_MultiTexCoord0.xy;
    revivalSkyTint = gl_Color;
}
