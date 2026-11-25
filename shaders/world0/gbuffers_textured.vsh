#version 120
#define REVIVAL_WORLD0
#include "/lib/util/fastMath.glsl"

varying vec4 texcoord;
varying vec4 lmcoord;
varying vec4 color;
varying vec3 revivalParticleNormal;

void main(){

	gl_Position = ftransform();
	
	texcoord = gl_MultiTexCoord0;
	lmcoord = gl_TextureMatrix[1] * gl_MultiTexCoord1;
	
	color = gl_Color;
    revivalParticleNormal = normalize(gl_NormalMatrix * gl_Normal);
}