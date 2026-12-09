import os
os.environ['PYOPENGL_PLATFORM']='egl'
import pathlib,re,hashlib,json
import moderngl
ctx=moderngl.create_standalone_context(backend='egl',require=210)
from OpenGL import GL
root=pathlib.Path(__file__).resolve().parents[1]/'shaderpack/shaders'
def expand(p):
 s=p.read_text()
 def sub(m):
  q=m[1];candidate=root/q.lstrip('/') if q.startswith('/') else p.parent/q
  if not candidate.exists(): candidate=root/q
  return "\n"+expand(candidate)+"\n"
 return re.sub(r'^\s*#include\s+"([^"]+)"\s*$',sub,s,flags=re.M)
def compile_stage(src,kind,label):
 s=GL.glCreateShader(kind);GL.glShaderSource(s,src);GL.glCompileShader(s)
 ok=GL.glGetShaderiv(s,GL.GL_COMPILE_STATUS);log=GL.glGetShaderInfoLog(s)
 if not ok:
  pathlib.Path('/tmp/failed_shader.glsl').write_text(src)
  raise RuntimeError(label+'\n'+log.decode())
 return s
cache={};results=[];debug_locations={}
for variant in ['default','bridge_off','effects_max','debug_3']:
 for p in sorted(set(root.rglob('composite[12].fsh')) | set(root.rglob('gbuffers_terrain.fsh')) | set(root.rglob('gbuffers_water.fsh')) | set(root.rglob('gbuffers_beaconbeam.fsh')) | set(root.rglob('gbuffers_weather.fsh')) | set(root.rglob('shadow.fsh')) | set(root.rglob('gbuffers_skytextured.fsh')) | set(root.rglob('gbuffers_skybasic.fsh'))):
  v=p.with_suffix('.vsh');fs=expand(p);vs=expand(v)
  if variant=='debug_3':fs=fs.replace('#define REVIVAL_BRIDGE_DEBUG 0','#define REVIVAL_BRIDGE_DEBUG 3');vs=vs.replace('#define REVIVAL_BRIDGE_DEBUG 0','#define REVIVAL_BRIDGE_DEBUG 3')
  if variant=='bridge_off':fs=fs.replace('#define REVIVAL_FORGE_BRIDGE','//#define REVIVAL_FORGE_BRIDGE');vs=vs.replace('#define REVIVAL_FORGE_BRIDGE','//#define REVIVAL_FORGE_BRIDGE')
  if variant=='effects_max':fs=fs.replace('#define REVIVAL_EP_DARK_DESAT 0.0','#define REVIVAL_EP_DARK_DESAT 1.0').replace('#define REVIVAL_EP_AURORA_PALETTE 0','#define REVIVAL_EP_AURORA_PALETTE 3')
  # OptiFine enables the shader4 compatibility extension for its GLSL120 programs.
  fs=fs.replace('#version 120','#version 120\n#extension GL_EXT_gpu_shader4 : enable',1)
  vs=vs.replace('#version 120','#version 120\n#extension GL_EXT_gpu_shader4 : enable',1)
  key=hashlib.sha256((fs+vs).encode()).hexdigest()
  if key not in cache:
   f=compile_stage(fs,GL.GL_FRAGMENT_SHADER,str(p)+':'+variant);vsh=compile_stage(vs,GL.GL_VERTEX_SHADER,str(p))
   pr=GL.glCreateProgram();GL.glAttachShader(pr,f);GL.glAttachShader(pr,vsh);GL.glLinkProgram(pr)
   if not GL.glGetProgramiv(pr,GL.GL_LINK_STATUS):raise RuntimeError(str(p)+' LINK '+GL.glGetProgramInfoLog(pr).decode())
   if variant=='debug_3' and p.name=='composite1.fsh':
    locs={n:int(GL.glGetUniformLocation(pr,n)) for n in ['revivalBridgeProtocolVersion','revivalBridgeLightCount','revivalBridgeSkyReady']}
    assert locs['revivalBridgeLightCount']>=0,locs
    debug_locations[str(p.relative_to(root))]=locs
   GL.glDeleteProgram(pr);GL.glDeleteShader(f);GL.glDeleteShader(vsh);cache[key]=True
  results.append(str(p.relative_to(root))+':'+variant)
for name,kind in [('bridgeSky.vsh',GL.GL_VERTEX_SHADER),('bridgeSky.fsh',GL.GL_FRAGMENT_SHADER)]:
 s=compile_stage((root/'lib/revival'/name).read_text(),kind,name);GL.glDeleteShader(s)
print(json.dumps({'driver':ctx.info['GL_VERSION'],'program_variants':len(results),'unique_programs':len(cache),'standalone_sky_stages':2,'debug3_locations':debug_locations},indent=2))
