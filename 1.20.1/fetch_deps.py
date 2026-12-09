from pathlib import Path
import json,urllib.request,hashlib
r=Path(__file__).resolve().parent;d=r/'deps';d.mkdir(exist_ok=True)
for item in json.loads((r/'deps.lock.json').read_text()):
 p=d/item['file']
 if p.exists() and hashlib.sha256(p.read_bytes()).hexdigest()==item['sha256']:continue
 data=urllib.request.urlopen(item['url'],timeout=90).read()
 if hashlib.sha256(data).hexdigest()!=item['sha256']:raise RuntimeError('Checksum mismatch: '+item['file'])
 p.write_bytes(data);print(item['file'])
