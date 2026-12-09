import os
os.environ['PYOPENGL_PLATFORM']='egl'
import moderngl,numpy as np,pathlib,json
c=moderngl.create_standalone_context(backend='egl',require=210)
root=pathlib.Path(__file__).resolve().parents[1]/'p44/shaders'
if not root.exists():root=pathlib.Path(__file__).resolve().parents[2]/'p44/shaders'
bridge=(root/'lib/revival/forgeBridge.glsl').read_text()
bridge='#define REVIVAL_BRIDGE_RGB_MODE 1\n#define REVIVAL_AR2_NATIVE_SKY_CAPTURE 1\n#define REVIVAL_AR2_NATIVE_SKY_START 340.0\n#define REVIVAL_AR2_NATIVE_SKY_END 456.0\n#define REVIVAL_AR2_SKY_BLEND 1\n'+bridge
vs='#version 120\nattribute vec2 pos;void main(){gl_Position=vec4(pos,0,1);}'
fs='#version 120\n'+bridge+'\nuniform vec3 a;uniform vec3 b;void main(){gl_FragColor=vec4(revivalBridgeTransmission(a,b),1);}'
p=c.program(vertex_shader=vs,fragment_shader=fs)
vbo=c.buffer(np.array([-1,-1,3,-1,-1,3],dtype='f4').tobytes());vao=c.simple_vertex_array(p,vbo,'pos')
out=c.texture((1,1),4,dtype='f4');fbo=c.framebuffer([out]);fbo.use();c.viewport=(0,0,1,1)
p['revivalBridgeProtocolVersion']=5;p['revivalBridgeVoxels']=0;p['revivalBridgeVolumeOrigin']=(0,0,0)
volume=np.zeros((128,128,128,4),dtype=np.uint8);volume[:,:,:,:3]=255
tex=c.texture3d((128,128,128),4,volume.tobytes());tex.filter=(moderngl.NEAREST,moderngl.NEAREST);tex.use(0)
def ray(a,b):
 tex.write(volume.tobytes());p['a']=a;p['b']=b;vao.render();return np.frombuffer(out.read(),dtype=np.float32)[:3]
results={}
def check(name,a,b,expected):
 actual=ray(a,b);assert np.allclose(actual,expected,atol=.005),(name,actual,expected);results[name]=actual.tolist()
check('clear',(2.5,4.5,4.5),(10.5,4.5,4.5),(1,1,1))
volume[4,4,6]=(255,26,13,0)
check('single_red_glass',(2.5,4.5,4.5),(10.5,4.5,4.5),(1,26/255,13/255))
check('reverse_ray',(10.5,4.5,4.5),(2.5,4.5,4.5),(1,26/255,13/255))
volume[4,4,7]=(26,26,255,0)
check('stacked_filters',(2.5,4.5,4.5),(10.5,4.5,4.5),(26/255,(26/255)**2,13/255))
volume[4,4,8]=(0,0,0,255)
check('solid_wall',(2.5,4.5,4.5),(10.5,4.5,4.5),(0,0,0))
volume[4,4,8]=(255,255,255,0);volume[4,4,10]=(0,0,0,255)
check('solid_lamp_endpoint',(8.5,4.5,4.5),(10.5,4.5,4.5),(1,1,1))
check('outside_volume',(-.5,4.5,4.5),(10.5,4.5,4.5),(0,0,0))
volume[:,:,:,:3]=255;volume[:,:,:,3]=0;volume[6,6,6]=(255,128,64,0)
check('corner_tie',(2.5,2.5,2.5),(10.5,10.5,10.5),(1,128/255,64/255))
print(json.dumps(results,indent=2))
