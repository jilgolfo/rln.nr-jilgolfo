"""Check the Lean agent review in dependency order after extract.py."""
from hashlib import sha256
import json
import os
from pathlib import Path
import re
import subprocess

from extract import ROOT, RUN, VERSION

os.chdir(ROOT)
build = RUN / "build/proofs"
logs = RUN / "logs"
receipt = RUN / "state/proofs.json"
for d in [build, logs, receipt.parent]:
    d.mkdir(parents=True, exist_ok=True)
params = VERSION["proof_check"]
cache = json.loads(receipt.read_text()) if receipt.is_file() else {}
options = ["--tstack=131072"]


def digest(path):
    return sha256(Path(path).read_bytes()).hexdigest()


def check(module, key):
    source = Path(module + ".lean")
    out = build / (module + ".olean")
    out.parent.mkdir(parents=True, exist_ok=True)
    if out.exists() and cache.get(module) == [key, digest(out)]:
        print("Reused", source, flush=True)
        return
    print("Checking", source, flush=True)
    log = logs / (module.replace("/", ".") + ".log")
    with log.open("w") as f:
        proc = subprocess.run(["lean", *options, "-o", out, source],
                              stdout=f, stderr=subprocess.STDOUT)
    if proc.returncode or "declaration uses 'sorry'" in log.read_text():
        raise SystemExit(f"Lean failed or found an admitted proof. See {log}")
    cache[module] = [key, digest(out)]
    receipt.write_text(json.dumps(cache, indent=2) + "\n")


def main():
    trans = VERSION["translation"]
    for path, want in (trans["sha256"] | params["sha256"]).items():
        if digest(path) != want:
            raise SystemExit(f"Changed input {path}")
    subprocess.run(["lake", "--no-build", "build", "@signal-0.0.0", "@withdraw-0.0.0"], check=True)
    leanpath = subprocess.check_output(["lake", "env", "printenv", "LEAN_PATH"], text=True).strip()
    os.environ["LEAN_PATH"] = str(build) + os.pathsep + leanpath
    seed = json.dumps([trans["sha256"], VERSION["transpiler"], options], sort_keys=True)
    keys = {}
    for module in params["modules"]:
        path = Path(module + ".lean")
        imports = re.findall(r"^import (.+)$", path.read_text(), re.M)
        local = [s.replace(".", "/").replace("«", "").replace("»", "") for s in imports
                 if s.startswith(("crates.", "shared_proof_support."))]
        key = sha256((seed + digest(path) + "".join(keys[i] for i in local)).encode()).hexdigest()
        check(module, key)
        keys[module] = key
    query = RUN / "work/check.lean"
    query.parent.mkdir(exist_ok=True, parents=True)
    roots = params["roots"]
    imports = sorted({v["module"] for v in roots.values()})
    query.write_text("".join(f"import {m}\n" for m in imports) +
                     "open Lean\nset_option maxHeartbeats 0\nset_option maxRecDepth 65536\n" +
                     "run_cmd do\n  for n in [" + ", ".join("`"+n for n in roots) + "] do\n" +
                     '    unless (← getEnv).contains n do throwError "Missing {n}"\n' +
                     '    for a in ← collectAxioms n do logInfo m!"{n} {a}"\n')
    log = logs / "kernel.log"
    with log.open("w") as f:
        subprocess.run(["lean", *options, query], stdout=f, stderr=subprocess.STDOUT, check=True)
    seen = {n: set() for n in roots}
    for line in log.read_text().splitlines():
        n, a = line.split()
        seen[n].add(a)
    for n, data in roots.items():
        expected = set().union(*(params["assumptions"][k] for k in data["groups"]))
        if "sorryAx" in seen[n] or seen[n] != expected:
            raise SystemExit(f"Unexpected dependencies for {n} {seen[n] ^ expected}")
        print(n, len(expected), "kernel assumptions matched")


if __name__ == "__main__":
    main()
