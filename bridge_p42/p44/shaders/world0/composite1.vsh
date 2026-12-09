#version 120
#define REVIVAL_WORLD0
// P08: 0=normalized atmospheric up; 1=legacy magnitude, bounded to unit length.
#define REVIVAL_ATMOSPHERE_UP_MODE 1 //[0 1]
#include "/lib/util/fastMath.glsl"
#include "/lib/options/options.glsl"
#include "/lib/revival/skyFrame.glsl"

varying vec4 texcoord;

varying vec3 lightVector;
varying vec3 sunVec;
varying vec3 moonVec;
varying vec3 upVec;
varying vec3 revivalAtmosphereUp;

varying float handLightMult;

uniform vec3 sunPosition;
uniform vec3 shadowLightPosition;
uniform mat4 gbufferModelView;
uniform mat4 shadowModelViewInverse;
uniform vec3 upPosition;

uniform int worldTime;
uniform int heldItemId;
uniform int heldItemId2;

float timefract = worldTime;

void main()
{

    #ifdef REVIVAL_AR2_COHERENT_SKY
        upVec = revivalCameraUp(gbufferModelView, upPosition);
        sunVec = revivalSunEye(sunPosition, shadowLightPosition, upVec,
                               gbufferModelView, shadowModelViewInverse, worldTime);
        moonVec = -sunVec;
        revivalAtmosphereUp = upVec;
    #else
        // P10 comparison mode, unmodified OptiFine vector inputs.
        sunVec = sunPosition * 0.01;
        moonVec = -sunPosition * 0.01;
        upVec = upPosition * 0.01;
        revivalAtmosphereUp = upVec;
    #endif // REVIVAL_AR2_COHERENT_SKY
	
	if (worldTime < 12700 || worldTime > 23250) {
		lightVector = sunVec;
	}

	else {
		lightVector = moonVec;
	}

    lightVector = revivalShadowDirectionEye(gbufferModelView, shadowModelViewInverse, shadowLightPosition);
	gl_Position = ftransform();
	texcoord = gl_MultiTexCoord0;
	
	handLightMult = 0.0;

	handLightMult = 0.1 * float(heldItemId == 76 || heldItemId == 94 || heldItemId2 == 76 || heldItemId2 == 94 || heldItemId == 385 || heldItemId2 == 385);

	handLightMult = 0.9 * float(heldItemId == 89 || heldItemId2 == 89 || heldItemId == 91 || heldItemId2 == 91 || heldItemId == 138 || heldItemId2 == 138 || heldItemId == 169 || heldItemId2 == 169
	|| heldItemId == 198 || heldItemId2 == 198 || heldItemId == 327 || heldItemId2 == 327 || heldItemId == 50 || heldItemId2 == 50 || heldItemId == 10 || heldItemId == 11 || heldItemId == 51
	|| heldItemId2 == 10 || heldItemId2 == 11 || heldItemId2 == 51) + handLightMult;
}