vec3 revivalPortalPattern(vec3 p,float clock){
    float phase=sin(p.y*5.0+sin(p.x*3.0+p.z*3.0-clock)*2.0-clock*2.0);
    float filament=pow(max(0.0,phase),12.0);
    float swirl=.5+.5*sin((p.x+p.z)*6.0+p.y*2.0-clock*1.3);
    return mix(vec3(.12,.015,.3),vec3(.65,.12,1.0),swirl)*(.5+filament*1.8);
}
vec3 revivalEndSky(vec3 dir,float clock){
    vec3 r=normalize(dir);float band=exp(-pow((r.y+.12*sin(r.x*4.0+clock*.015))/.24,2.0));
    float cloud=.5+.5*sin(r.x*13.0+sin(r.z*17.0+clock*.018)*2.0+sin(r.y*31.0)*.7);
    vec2 cell=floor(r.xz/(abs(r.y)+.28)*240.0);
    float hash=fract(sin(dot(cell,vec2(12.9898,78.233)))*43758.5453);
    float star=pow(max(0.0,(hash-.995)/.005),3.0)*(.7+.3*sin(clock*.6+hash*100.0));
    vec2 coord=r.xz/(abs(r.y)+.28)*240.0;
    vec2 q=fract(coord)-.5;
    float core=exp(-dot(q,q)*95.0);
#if REVIVAL_END_STAR_FLAMES == 1
    float tongue=exp(-abs(q.x+sin(clock*3.0+cell.y)*q.y*.18)*18.0)*exp(-max(q.y+.3,0.0)*4.0);
    star*=core*2.0+tongue*2.0;
#else
    star*=core;
#endif
    float curtain=pow(max(0.0,sin(r.x*14.0+r.z*8.0+sin(r.y*9.0+clock*.04))),18.0)*band;
    return vec3(.005,.002,.012)+mix(vec3(.018,.005,.05),vec3(.055,.018,.08),cloud)*band+
           vec3(.10,.025,.20)*curtain+vec3(.45,.32,.7)*star;
}
