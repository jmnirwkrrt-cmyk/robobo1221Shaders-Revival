#version 120
// Standalone bridge pass. Matrices, vertex UV and tint come directly from AR2.
varying vec2 skyUV;
varying vec4 skyTint;
void main() {
    gl_Position = gl_ModelViewProjectionMatrix * gl_Vertex;
    skyUV = gl_MultiTexCoord0.xy;
    skyTint = gl_Color;
}
