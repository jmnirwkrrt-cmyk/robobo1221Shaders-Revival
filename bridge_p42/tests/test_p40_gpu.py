import os
os.environ['PYOPENGL_PLATFORM']='egl'
from pathlib import Path
import moderngl,numpy as np,json
c=moderngl.create_standalone_context(backend='egl',require=210)
r=Path(__file__).resolve().parents[2]/'p40/shaders'
bridge=(r/'lib/revival/forgeBridge.glsl').read_text()
header='#version 120\n#define REVIVAL_BRIDGE_RGB_MODE 2\n#define REVIVAL_AR2_NATIVE_SKY_CAPTURE 1\n#define REVIVAL_AR2_NATIVE_SKY_START 340.0\n#define REVIVAL_AR2_NATIVE_SKY_END 456.0\n#define REVIVAL_AR2_SKY_BLEND 1\n'
vs='#version 120\nattribute vec2 pos;void main(){gl_Position=vec4(pos,0,1);}'
fs=header+bridge+'\nuniform vec3 point;void main(){gl_FragColor=revivalBridgeLighting(point,vec3(0,1,0));}'
p=c.program(vertex_shader=vs,fragment_shader=fs)
vbo=c.buffer(np.array([-1,-1,3,-1,-1,3],dtype='f4').tobytes());vao=c.simple_vertex_array(p,vbo,'pos')
out=c.texture((1,1),4,dtype='f4');fb=c.framebuffer([out]);fb.use();c.viewport=(0,0,1,1)
p['revivalBridgeProtocolVersion']=4;p['revivalBridgeLightCount']=1
positions=np.zeros((16,4),dtype='f4');colors=np.ones((16,4),dtype='f4');p['revivalBridgeLightColors'].write(colors.tobytes())
results={}
def lamp(point,xyz):
 p['point']=point;positions[0]=(*xyz,16);p['revivalBridgeLightPosRadius'].write(positions.tobytes());vao.render();return np.frombuffer(out.read(),dtype='f4').copy()
a=lamp((2.5,64,2.5),(2.5,66,2.5));assert a[0]>.5
old=lamp((2.5,64,2.5),(12002.5,66,-7997.5));assert old[0]==0
new=lamp((2.5,64,2.5),(12002.5-12000,66,-7997.5+8000));assert np.allclose(a,new)
results['origin_light']=a.tolist();results['P38_shift_mismatch']=old.tolist();results['P40_shift_corrected']=new.tolist()
p2=c.program(vertex_shader=vs,fragment_shader=header+bridge+'\nvoid main(){gl_FragColor=vec4(revivalBridgeDenseLowClouds(),revivalBridgeDenseHighClouds(),revivalAtmosphereOpticalWeight(revivalBridgeAir(),1.0),1);}')
v2=c.simple_vertex_array(p2,vbo,'pos');p2['revivalBridgeProtocolVersion']=4;p2['revivalBridgeAtmosphereValid']=1
for air in [0,.29,.33,1,2,2.5]:
 p2['revivalBridgeAtmosphereLocalDensity']=air;v2.render();v=np.frombuffer(out.read(),dtype='f4').copy();results['pressure_'+str(air)]=v.tolist()
 if air>=2:assert v[0]==1
 if air>=2.5:assert v[1]==1
 if air<.5:assert v[2]==0
print(json.dumps(results,indent=2))
