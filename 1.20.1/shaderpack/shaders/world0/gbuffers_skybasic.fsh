#version 120
#define REVIVAL_WORLD0
#include "/lib/options/options.glsl"

/* DRAWBUFFERS:4 */

void main(){
    #ifdef REVIVAL_AR2_SKY_DEPTH_FIX
        // The atmosphere is reconstructed in composite1; the old empty
        // skybasic fragment shader could still write a depth value.
        discard;
    #endif
}