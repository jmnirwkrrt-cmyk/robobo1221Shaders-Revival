#version 120
#define REVIVAL_WORLD0
#include "/lib/util/fastMath.glsl"

varying vec4 texcoord;

void main(){
	gl_Position = ftransform();
	
	texcoord = gl_MultiTexCoord0;
}