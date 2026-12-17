"""Stage from tracked inputs, regenerate and compare (or initially install) Lampe files."""
import os, shutil, subprocess, sys, tempfile, re
from pathlib import Path
root=Path.cwd()
a=root/'.agent/v001'
t=a/'cache/lampe'
(a/'work/transpile').mkdir(exist_ok=True,parents=True)
w=Path(tempfile.mkdtemp(dir=a/'work/transpile'))
home=w/'home'
home.mkdir()
def install(src,dst):
    if '--install' in sys.argv:
        shutil.copytree(src,dst,dirs_exist_ok=True)
    for f in src.rglob('*'):
        if f.is_file() and (dst/f.relative_to(src)).read_bytes()!=f.read_bytes():
            raise ValueError(f'generated content differs: {f}')
def lakeconfig(p):
    cfg=p/'lakefile.toml'
    s=cfg.read_text()
    for sub in ['Lampe','stdlib/lampe']:
        s=s.replace('git = "https://github.com/reilabs/lampe"\nrev = "main"\nsubDir = "'+sub+'"','path = "../../../.agent/v001/cache/lampe/'+sub+'"')
    s=s.replace('deps/poseidon-0.0.0/lampe','../../../external/poseidon/transpile_lampe')
    assert 'rev = "main"' not in s
    if "poseidon-0.0.0" in p.parts:
        s=s.replace('version = "0.0.0"', 'version = "0.0.0"\nmoreLeanArgs = ["--tstack=65536", "-DmaxRecDepth=8192", "-DmaxHeartbeats=8000000"]')
    cfg.write_text(s)
for package in ['external/poseidon','crates/signal','crates/withdraw']:
    src=Path(package)
    dst=w/src
    shutil.copytree(src/'src',dst/'src')
    shutil.copy(src/'Nargo.toml',dst)
    for diff in (src/'patches').rglob('*.diff'):
        subprocess.run(['git','apply','--no-index',str(diff.resolve())],cwd=dst,check=True)
        orig=diff.relative_to(src/'patches').with_suffix('')
        if orig.suffix!='.toml': orig=orig.with_suffix('.nr')
        assert (dst/orig).read_bytes()==(diff.parent/(orig.stem+'_patch'+orig.suffix)).read_bytes()
for k in ['signal','withdraw']:
    dst=w/('out-'+k)
    dst.mkdir()
    subprocess.run([t/'target/debug/lampe','--root',w/'crates'/k,'--target',dst],env=dict(os.environ,HOME=str(home)),check=True)
    p=dst/'lampe'
    dep=p/'deps/poseidon-0.0.0/lampe'
    lakeconfig(dep)
    install(dep,Path('external/poseidon/transpile_lampe'))
    shutil.rmtree(p/'deps')
    lakeconfig(p)
    install(p,Path('crates')/k/'transpile_lampe')
    print(k,'checked',flush=True)
