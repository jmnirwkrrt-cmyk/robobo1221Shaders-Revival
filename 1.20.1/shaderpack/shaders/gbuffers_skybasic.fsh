#version 120
uniform int revivalBridgeCapturingSky;
varying vec4 revivalSkyTint;
/* DRAWBUFFERS:0 */
void main(){if(revivalBridgeCapturingSky!=1)discard;gl_FragData[0]=revivalSkyTint;}
