#version 120
#define REVIVAL_WORLD0
#include "/lib/util/fastMath.glsl"
#include "/lib/options/options.glsl"
#include "/lib/revival/skyFrame.glsl"

varying vec4 texcoord;

varying vec3 upVec;

varying vec3 lightVector;
varying vec3 sunVec;
varying vec3 moonVec;

uniform vec3 sunPosition;
uniform vec3 shadowLightPosition;
uniform mat4 gbufferModelView;
uniform mat4 shadowModelViewInverse;
uniform vec3 upPosition;

uniform int worldTime;

float timefract = worldTime;

void main()
{
    lightVector = revivalShadowDirectionEye(gbufferModelView, shadowModelViewInverse, shadowLightPosition);
	gl_Position = ftransform();
	texcoord = gl_MultiTexCoord0;
	
    #ifdef REVIVAL_AR2_COHERENT_SKY
        upVec = revivalCameraUp(gbufferModelView, upPosition);
        sunVec = revivalSunEye(sunPosition, shadowLightPosition, upVec,
                               gbufferModelView, shadowModelViewInverse, worldTime);
        moonVec = -sunVec;
    #else
        // P10 comparison mode, unmodified OptiFine vector inputs.
        sunVec = sunPosition * 0.01;
        moonVec = -sunPosition * 0.01;
        upVec = upPosition * 0.01;
    #endif // REVIVAL_AR2_COHERENT_SKY
	
	if (worldTime < 12700 || worldTime > 23250) {
		lightVector = sunVec;
	}

	else {
		lightVector = moonVec;
	}
}