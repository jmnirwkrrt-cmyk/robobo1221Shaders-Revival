#version 120
#include "lib/options/options.glsl"
uniform sampler2D texture;
uniform float frameTimeCounter;
varying vec2 beamUV;
varying vec4 beamColor;
varying vec3 beamNormal;
void main(){
    vec4 beam=texture2D(texture,beamUV)*beamColor;
#if REVIVAL_BEACON_FLAMES == 1
    float flow=sin(beamUV.x*22.0+sin(beamUV.y*8.0-frameTimeCounter*4.0)*1.8);
    float flame=pow(max(flow,0.0),5.0);
    float pulse=.5+.5*sin(beamUV.y*15.0-frameTimeCounter*7.0+beamUV.x*9.0);
    beam.rgb*=.8+flame*1.3+pulse*.35;
    beam.a*=.65+.35*max(flame,pulse);
#endif
/* DRAWBUFFERS:0246 */
    gl_FragData[0]=beam;
    gl_FragData[1]=vec4(beamNormal*.5+.5,1.0);
    gl_FragData[2]=vec4(1.0,.35,1.0,1.0);
    gl_FragData[3]=vec4(0.0);
}
