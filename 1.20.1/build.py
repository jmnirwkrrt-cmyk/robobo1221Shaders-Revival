from pathlib import Path
import subprocess,zipfile,shutil,os
r=Path(__file__).resolve().parent;classes=r/'classes';shutil.rmtree(classes,ignore_errors=True);classes.mkdir()
e=r/'deps/ecj.jar'
if not e.exists():e=r.parent/'deps/ecj.jar'
cp=os.pathsep.join(str(p) for p in (r/'deps').glob('*.jar'))
subprocess.run(['java','-jar',str(e),'-17','-proc:none','-nowarn','-cp',cp,'-d',str(classes),*[str(p) for p in (r/'src').rglob('*.java')]],check=True)
out=r/'robobo-revival-iris-1.20.1-P2.jar'
with zipfile.ZipFile(out,'w',zipfile.ZIP_DEFLATED) as z:
 for root in [classes,r/'resources']:
  for p in root.rglob('*'):
   if p.is_file():z.write(p,p.relative_to(root))
print(out)
