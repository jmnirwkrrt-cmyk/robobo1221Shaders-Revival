from pathlib import Path
import subprocess,zipfile,shutil,json,os
r=Path(__file__).resolve().parent
deps=r/'deps'
if not deps.exists():deps=r.parent/'deps'
classes=r/'classes';classes.mkdir(exist_ok=True)
subprocess.run(['java','-jar',str(deps/'ecj.jar'),'-8','-nowarn','-cp',str(r/'baseline-P38.jar')+os.pathsep+os.pathsep.join(str(deps/n) for n in ['lwjgl.jar','forge.jar','asm.jar','launchwrapper.jar']),'-d',str(classes),*[str(p) for p in (r/'src').rglob('*.java')]],check=True)
output=r/'robobo-revival-bridge-1.12.2-P45.jar'
replacements={p.relative_to(classes).as_posix():p.read_bytes() for p in classes.rglob('*.class')}
with zipfile.ZipFile(r/'baseline-P38.jar') as src,zipfile.ZipFile(output,'w',zipfile.ZIP_DEFLATED) as dst:
 for info in src.infolist():
  if info.filename=='mcmod.info':
   meta=json.loads(src.read(info.filename));meta[0]['version']='0.3.1-P45';meta[0]['description']='Revival P45: RGB lighting, AR2, Galacticraft and WarpDrive sky adapters.';dst.writestr(info,json.dumps(meta))
  elif info.filename not in replacements:dst.writestr(info,src.read(info.filename))
 for name,data in replacements.items():dst.writestr(name,data)
print(output)
