#version 120
varying vec2 beamUV;
varying vec4 beamColor;
varying vec3 beamNormal;
void main(){
    gl_Position=ftransform();beamUV=gl_MultiTexCoord0.xy;beamColor=gl_Color;
    beamNormal=normalize(gl_NormalMatrix*vec3(0.0,0.0,1.0));
}
