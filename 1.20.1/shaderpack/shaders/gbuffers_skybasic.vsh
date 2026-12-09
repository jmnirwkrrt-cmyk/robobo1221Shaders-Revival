#version 120
varying vec4 revivalSkyTint;
void main(){gl_Position=ftransform();revivalSkyTint=gl_Color;}
