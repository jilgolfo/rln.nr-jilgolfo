# Checking the Lean proofs

## Source and scope

The local rln.nr-jilgolfo source on `main` at `f48fc4455a643ec4772fa8e41ae99582e41110cb` is included by path. This agent review covers [signal](crates/signal/src/main.nr#L15-L42) and [withdraw](crates/withdraw/src/main.nr#L3-L8).

The [build record](build-parameters.json) identifies the source revision, package roots and version-specific build inputs.

## Prerequisites

Use Git, Bash, Python 3.12, Rust 1.90.0 and Lean 4.29.1. Check with `git --version`, `bash --version`, `python3 --version`, `cargo +1.90.0 --version` and `lean --version`. The [toolchain](lean-toolchain) and [manifest](lake-manifest.json) pin Lean and its dependencies. The release used x86-64 Linux, Git 2.54.0, Bash 5.3.9 and Python 3.12.16. Use a standard C linker and enable access to GitHub and the Rust and Mathlib dependency caches. The replay builds Lampe at `f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4`. Nargo is unnecessary for Lean replay.

Check availability and compare the installed versions with those pins before replay. If a required tool is missing or mismatched, tell the user which version is needed, give the applicable installation or selection command, and ask them to install or select it before continuing.

## Replay

Run `bash helper/global/replay.sh` from this root. It fetches pinned Lampe and dependencies over HTTPS, applies diffs to staged copies, compares generated files and builds both entries. Then run `python3 helper/global/proofs.py crates/signal/proofs/satisfiability/theorem.lean` for one proof or `python3 helper/global/proofs.py` for all. Exit zero confirms Lean compilation. Read the adjacent trust boundaries for the exact results. The full replay prints `Checked 20 proof files`. To check a property, substitute its theorem path from the build record. The scripts use the files in the release independently of report table formatting.

Use the scoped command for the proof under review. Reserve the clean full replay for final verification. Tracked sources and pinned dependencies must suffice in a new checkout. The replay may create ignored local directories under `.agent/` and `helper/local/`.
