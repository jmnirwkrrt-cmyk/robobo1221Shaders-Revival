#version 120
#define REVIVAL_WORLD0

varying vec4 texcoord;

void main() {
	gl_Position = ftransform();
	
	texcoord = gl_MultiTexCoord0;
}
