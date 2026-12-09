// Analytic expanding rings; no resource-pack normals and no material UVs.
vec2 revivalRainHash(vec2 p) {
    return fract(sin(vec2(dot(p,vec2(127.1,311.7)),dot(p,vec2(269.5,183.3))))*43758.5453);
}
vec3 revivalRainFilmNormal(vec3 p, float clock, float rain) {
    vec2 grid = p.xz * 1.4;
    vec2 base = floor(grid);vec2 slope = vec2(0.0);
    for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){
        vec2 cell=base+vec2(float(x),float(y));vec2 h=revivalRainHash(cell);
        float cycle=clock*.72+h.x*9.0;float age=fract(cycle);
        vec2 drop=cell+revivalRainHash(cell+floor(cycle)*13.7);
        vec2 delta=grid-drop;float radius=length(delta);
        float front=radius-age*.90;
        float window=exp(-front*front*180.0)*smoothstep(.02,.10,age)*(1.0-smoothstep(.55,1.0,age));
        slope+=delta/max(radius,.01)*cos(front*48.0)*window*.18;
    }
    return normalize(vec3(-slope.x*rain,1.0,-slope.y*rain));
}
