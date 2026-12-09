import subprocess,pathlib
r=pathlib.Path(__file__).resolve().parents[1];base=r.parent
cp=str(r/'robobo-revival-bridge-1.12.2-P45.jar')+':'+':'.join(str(p) for p in ((r/'deps') if (r/'deps').exists() else (base/'deps')).glob('*.jar'))
src=[*r.glob('tests/java/**/*.java'),*r.glob('tests/*.java'),*(r/'tests/fixtures').rglob('*.java')]
subprocess.run(['java','-jar',str(((r/'deps') if (r/'deps').exists() else (base/'deps'))/'ecj.jar'),'-8','-nowarn','-cp',cp,'-d',str(r/'testclasses'),*[str(p) for p in src]],check=True)
for name in ['TestFlood','TestPalette','TestWorldScanner','TestNearest','TestCompat','TestPriority','TestUploadRegion','TestRealtime']:
 subprocess.run(['java','-cp',str(r/'testclasses')+':'+cp,'org.robobo.bridge.'+name],check=True)
ars=list((base/'inputs').rglob('*P14c*.jar'))
if not ars:
 print('External AR2/OptiFine jars absent: skipped real bytecode test');raise SystemExit(0)
ar=ars[0]
subprocess.run(['java','-cp',str(r/'testclasses')+':'+cp,'org.robobo.bridge.TestTransformer',str(ar),str(base/'deps/optifine-g5.jar')],check=True)
