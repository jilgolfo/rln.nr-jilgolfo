#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
a=$PWD/.agent/v001
t=$a/cache/lampe
rev=f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4
mkdir -p "$a"/{cache,work,scratch,tmp,artifacts,build,logs,state,runs}
export MATHLIB_CACHE_DIR=$a/cache/mathlib LAKE_CACHE_DIR=$a/cache/lake XDG_CACHE_HOME=$a/cache XDG_DATA_HOME=$a/cache/data
export LEAN_NUM_THREADS=${LEAN_NUM_THREADS:-6}
if [[ ! -d $t/.git ]]; then
    git init -q "$t"
    git -C "$t" remote add origin https://github.com/PlanetMacro/lampe.git
    git -C "$t" fetch --depth 1 origin "$rev"
    git -C "$t" checkout -q --detach FETCH_HEAD
fi
test "$(git -C "$t" rev-parse HEAD)" = "$rev"
git -C "$t" diff --exit-code HEAD
(cd "$t"; CARGO_PROFILE_DEV_DEBUG=0 cargo +1.90.0 build --locked -j 6 --bin lampe)
python3 helper/global/extract.py
if [[ ! -d .lake/packages/mathlib/.lake/build ]]; then
    lake exe cache get
fi
lake build '«signal-0.0.0»' '«withdraw-0.0.0»'
python3 - <<'PY'
import json,subprocess
def pins(f):
    return {p['name']:(p['url'],p['rev']) for p in json.load(open(f))['packages'] if p['type']=='git'}
lock=pins('lake-manifest.json')
assert lock==pins('.agent/v001/cache/lampe/Lampe/lake-manifest.json')
for k,(_,r) in lock.items():
    assert subprocess.check_output(['git','-C','.lake/packages/'+k,'rev-parse','HEAD'],text=True).strip()==r
PY
