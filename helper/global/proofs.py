"""Compile one review proof and its support, or the union of all published proofs."""
from pathlib import Path
import os, re, subprocess, sys
root=Path.cwd()
a=root/'.agent/v001'
build=a/'build'
os.environ['LEAN_PATH']=subprocess.check_output(['lake','env','printenv','LEAN_PATH'],text=True).strip()+os.pathsep+str(build)
built=set()
def check(p):
    if p in built: return
    for name in re.findall(r'^import ((?:shared_proof_support|crates)\.[^\s]+)',p.read_text(),re.M):
        check(Path(name.replace('.','/')+'.lean'))
    out=build/p.with_suffix('.olean')
    out.parent.mkdir(exist_ok=True,parents=True)
    print('Checking',p,flush=True)
    subprocess.run(['lean','--tstack=65536','-o',out,p],check=True)
    built.add(p)
targets=[Path(s) for s in sys.argv[1:]] or sorted(Path('crates').glob('*/proofs/*/theorem*.lean'))
assert targets
for target in targets: check(target)
print('Checked',len(targets),'proof files')
