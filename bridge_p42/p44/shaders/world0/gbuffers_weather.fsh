#version 120
#define REVIVAL_WORLD0
#include "/lib/options/options.glsl"
#ifdef REVIVAL_FORGE_BRIDGE
#include "/lib/revival/forgeBridge.glsl"
#endif
#include "/lib/util/fastMath.glsl"

varying vec4 texcoord;
uniform sampler2D texture;

void main(){
#ifdef REVIVAL_FORGE_BRIDGE
    if(revivalBridgeCumulus()<=.001)discard;
#endif

/* DRAWBUFFERS:7 */

	gl_FragData[0] = texture2D(texture, texcoord.st);
}