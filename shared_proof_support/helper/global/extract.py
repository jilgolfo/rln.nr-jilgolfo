"""Reproduce the two Lampe extractions and check the published files."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[3]
RECORD = json.loads((ROOT / "build-parameters.json").read_text())
RUN = ROOT / ".agent" / RECORD["selected"]
VERSION = RECORD["versions"][RECORD["selected"]]
PACKAGES = ["external/poseidon", "crates/signal", "crates/withdraw"]


def run(*args, **kwargs):
    subprocess.run(args, check=True, **kwargs)


def checkout(name, pin):
    path = RUN / "cache" / name
    if not path.exists():
        run("git", "init", "-q", path)
        run("git", "-C", path, "remote", "add", "origin", pin["repository"] + ".git")
    commit = pin["commit"]
    if subprocess.run(["git", "-C", path, "rev-parse", "--verify", "-q", "HEAD"],
                      stdout=subprocess.DEVNULL).returncode:
        run("git", "-C", path, "fetch", "--depth=1", "origin", commit)
        run("git", "-C", path, "checkout", "--detach", commit)
    head = subprocess.check_output(["git", "-C", path, "rev-parse", "HEAD"], text=True).strip()
    if head != commit:
        raise SystemExit(f"Unexpected {name} revision {head}")
    run("git", "-C", path, "diff", "--exit-code", "HEAD", "--")
    return path


def build_extractor(lampe):
    # A private Cargo tree keeps the Nargo cache-location edit local to this run.
    cargo = RUN / "cache/cargo"
    env = dict(os.environ, CARGO_HOME=str(cargo), CARGO_PROFILE_DEV_DEBUG="0")
    command = ["cargo", "+1.90.0"]
    manifest = ["--locked", "--manifest-path", lampe / "Cargo.toml"]
    revision = VERSION["transpiler"]["noir_commit"]
    source = list((cargo / "git/checkouts").glob(f"noir-*/{revision[:7]}"))
    if not source:
        run(*command, "fetch", *manifest, env=env)
        source = list((cargo / "git/checkouts").glob(f"noir-*/{revision[:7]}"))
    noir, = source
    patch = Path(__file__).with_name("nargo-cache.diff")
    if subprocess.check_output(["git", "-C", noir, "rev-parse", "HEAD"], text=True).strip() != revision:
        raise SystemExit("Incorrect Noir checkout")
    if not subprocess.check_output(["git", "-C", noir, "diff", "HEAD"]):
        run("git", "-C", noir, "apply", patch)
    changes = subprocess.check_output(["git", "-C", noir, "diff", "-U1", "HEAD"])
    # Git chooses different abbreviated blob ID lengths across checkouts.
    if changes.partition(b"--- a/")[2] != patch.read_bytes().partition(b"--- a/")[2]:
        raise SystemExit("Unexpected local Noir edits")
    target = RUN / "build/local-rust"
    run(*command, "build", *manifest, "--target-dir", target, "--bin", "lampe", "-j", "4", env=env)
    return target / "debug/lampe"


def stage(work, poseidon):
    shutil.copyfile(ROOT / "Nargo.toml", work / "Nargo.toml")
    for package in PACKAGES:
        source = poseidon if package == "external/poseidon" else ROOT / package
        dest = work / package
        shutil.copytree(source / "src", dest / "src")
        shutil.copyfile(source / "Nargo.toml", dest / "Nargo.toml")
        patches = ROOT / package / "patches"
        for diff in sorted(patches.rglob("*.diff")):
            name = diff.relative_to(patches).with_suffix("")
            if not name.suffix:
                name = name.with_suffix(".nr")
            expected = patches / name.with_name(name.stem + "_patch" + name.suffix)
            run("patch", "--batch", "--fuzz=0", "-s", "-p1", "-i", diff, cwd=dest)
            if (dest / name).read_bytes() != expected.read_bytes():
                raise SystemExit(f"Patch output mismatch for {package}/{name}")


def configure(project):
    config = project / "lakefile.toml"
    content = config.read_text()
    for folder in ("Lampe", "stdlib/lampe"):
        default = f'git = "https://github.com/reilabs/lampe"\nrev = "main"\nsubDir = "{folder}"'
        if content.count(default) != 1:
            raise SystemExit(f"Unexpected upstream configuration in {config}")
        content = content.replace(default, f'path = "../../../.agent/{RECORD["selected"]}/cache/lampe/{folder}"')
    content = content.replace("../../../external/poseidon/lampe", "../../../external/poseidon/transpile_lampe")
    if 'name = "poseidon-0.0.0"' in content.split("[[lean_lib]]")[0]:
        # Large round-constant arrays expand to nested Lampe let bindings.
        content = content.replace('[[lean_lib]]', 'moreLeanArgs = ["--tstack=262144"]\n\n[[lean_lib]]')
        content += "[leanOptions]\nmaxRecDepth = 65536\nmaxHeartbeats = 0\n"
    config.write_text(content.rstrip() + "\n")


def check_files(project, published):
    def files(path):
        return {p.relative_to(path): p.read_bytes() for p in path.rglob("*")
                if p.is_file() and ".lake" not in p.parts
                and (p.suffix == ".lean" or p.name in {"lakefile.toml", "lean-toolchain"})}
    actual = files(project)
    expected = files(published)
    if actual != expected:
        for path in sorted(actual.keys() | expected.keys()):
            if actual.get(path) != expected.get(path):
                print("Difference", published / path)
        raise SystemExit("Extraction mismatch")
    print(f"Matched {len(actual)} files under {published.relative_to(ROOT)}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--extract-only", action="store_true")
    args = parser.parse_args()
    base = RUN / "work/transpile"
    base.mkdir(exist_ok=True, parents=True)
    lampe = checkout("lampe", VERSION["transpiler"])
    poseidon = checkout("poseidon", VERSION["poseidon"])
    binary = build_extractor(lampe)
    work = Path(tempfile.mkdtemp(dir=base, prefix="replay-"))
    stage(work, poseidon)
    env = dict(os.environ, RLN_NARGO_CACHE=str(RUN / "cache/nargo"))
    # Lampe splits at the first directory named src, even above the checkout.
    with tempfile.TemporaryDirectory(dir="/tmp") as directory:
        alias = Path(directory) / "rln"
        alias.symlink_to(work, target_is_directory=True)
        for package in PACKAGES:
            run(binary, "--root", alias / package, env=env)
            project = work / package / "lampe"
            configure(project)
            check_files(project, ROOT / package / "transpile_lampe")
    if not args.extract_only:
        if not (ROOT / "lake-manifest.json").exists():
            run("lake", "update", cwd=ROOT)
        manifest = json.loads((ROOT / "lake-manifest.json").read_text())
        resolved = {p["name"]: {"repository": p["url"], "commit": p["rev"]}
                    for p in manifest["packages"] if p["type"] == "git"}
        if resolved != VERSION["transpiler"]["lake_pins"]:
            raise SystemExit("Lake dependency pins differ from the selected Lampe runtime")
        run("lake", "build", "@signal-0.0.0", "@withdraw-0.0.0", cwd=ROOT)


if __name__ == "__main__":
    main()
