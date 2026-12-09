#version 120
varying vec2 revivalSkyUV;
varying vec4 revivalSkyTint;
void main() {
    gl_Position = ftransform();
    revivalSkyUV = gl_MultiTexCoord0.xy;
    revivalSkyTint = gl_Color;
}
