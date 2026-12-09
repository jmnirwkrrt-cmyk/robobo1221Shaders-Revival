import os
os.environ['PYOPENGL_PLATFORM']='egl'
import moderngl,numpy as np,pathlib
c=moderngl.create_standalone_context(backend='egl',require=210)
root=pathlib.Path(__file__).resolve().parents[1]/'p44/shaders'
if not root.exists():root=pathlib.Path(__file__).resolve().parents[2]/'p44/shaders'
b='#define REVIVAL_BRIDGE_RGB_MODE 1\n#define REVIVAL_AR2_NATIVE_SKY_CAPTURE 1\n#define REVIVAL_AR2_NATIVE_SKY_START 340.0\n#define REVIVAL_AR2_NATIVE_SKY_END 456.0\n#define REVIVAL_AR2_SKY_BLEND 1\n'+(root/'lib/revival/forgeBridge.glsl').read_text()
p=c.program(vertex_shader='#version 120\nattribute vec2 pos;void main(){gl_Position=vec4(pos,0,1);}',fragment_shader='#version 120\n'+b+'\nvoid main(){gl_FragColor=revivalBridgeDiffuseSample(vec3(64.5),vec3(0));}')
v=c.buffer(np.array([-1,-1,3,-1,-1,3],dtype='f4').tobytes());vao=c.simple_vertex_array(p,v,'pos');out=c.texture((1,1),4,dtype='f4');f=c.framebuffer([out]);f.use();c.viewport=(0,0,1,1)
p['revivalBridgeProtocolVersion']=6;p['revivalBridgeVolumeReady']=1;p['revivalBridgeVolumeOrigin']=(0,0,0);p['revivalBridgeDiffuse']=0
vol=np.zeros((128,128,128,4),dtype=np.uint8);tex=c.texture3d((128,128,128),4,vol.tobytes());tex.filter=(moderngl.NEAREST,moderngl.NEAREST);tex.use(0)
for value,strength in [((170,73,20,10),1),((1,2,1,2),2/34),((0,0,0,0),0)]:
 vol[64,64,64]=value;tex.write(vol.tobytes());vao.render();result=np.frombuffer(out.read(),dtype=np.float32)
 assert abs(float(result[3])-strength)<.001,(value,result,strength)
 print('PASS diffuse strength',value,float(result[3]))
p['revivalBridgeProtocolVersion']=5;vao.render();assert np.frombuffer(out.read(),dtype=np.float32)[3]==1
print('PASS P42 diffuse protocol fallback')
