import struct,zipfile,json,pathlib,argparse
parser=argparse.ArgumentParser();parser.add_argument("--iris",default="modern-p2/deps/iris.jar");parser.add_argument("--oculus",default="research/oculus.jar");args=parser.parse_args()
class Reader:
 def __init__(self,b):self.b=b;self.p=0
 def u(self,n):v=int.from_bytes(self.b[self.p:self.p+n],'big');self.p+=n;return v
 def skip(self,n):self.p+=n
 def methods(self):
  assert self.u(4)==0xcafebabe;self.skip(4);n=self.u(2);cp=[None]*n;i=1
  while i<n:
   t=self.u(1)
   if t==1:l=self.u(2);cp[i]=self.b[self.p:self.p+l].decode('utf-8','replace');self.skip(l)
   elif t in [3,4,9,10,11,12,17,18]:self.skip(4)
   elif t in [5,6]:self.skip(8);i+=1
   elif t in [7,8,16,19,20]:self.skip(2)
   elif t==15:self.skip(3)
   else:raise ValueError(t)
   i+=1
  self.skip(6);self.skip(self.u(2)*2)
  for _ in range(self.u(2)):
   self.skip(6)
   for _ in range(self.u(2)):self.skip(2);self.skip(self.u(4))
  result=[]
  for _ in range(self.u(2)):
   self.skip(2);name=cp[self.u(2)];desc=cp[self.u(2)];result.append([name,desc])
   for _ in range(self.u(2)):self.skip(2);self.skip(self.u(4))
  return result
paths=['net/irisshaders/iris/gl/sampler/SamplerHolder','net/irisshaders/iris/gl/uniform/UniformHolder','net/irisshaders/iris/uniforms/CommonUniforms','net/irisshaders/iris/gl/program/ProgramSamplers$Builder','net/irisshaders/iris/uniforms/CameraUniforms$CameraPositionTracker','net/irisshaders/iris/pipeline/programs/ExtendedShader','net/irisshaders/iris/uniforms/FrameUpdateNotifier']
audit={}
for label,path in [('Iris 1.7.6',args.iris),('Oculus 1.8.0',args.oculus)]:
 with zipfile.ZipFile(path) as z:
  audit[label]={p:Reader(z.read(p+'.class')).methods() for p in paths}
for p in paths:
 print(p)
 for label in audit:print(label,[m for m in audit[label][p] if m[0] in ['addNonDynamicUniforms','build','getCurrentCameraPosition','method_34586','apply','m_173350_','onNewFrame']])
pathlib.Path('oculus-api-audit.json').write_text(json.dumps(audit,indent=2))
