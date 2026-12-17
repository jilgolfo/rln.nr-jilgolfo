# Checking the Lean proofs

## Source and scope

This agent review covers local `../rln.nr-jilgolfo` on `main` at `f48fc4455a643ec4772fa8e41ae99582e41110cb`. See [signal](crates/signal/src/main.nr) and [withdraw](crates/withdraw/src/main.nr).

The [build record](build-parameters.json) identifies the source revision, package roots and version-specific build inputs.

## Prerequisites

Use Git, Bash, Python 3.12, Rust 1.90.0 and Lean 4.29.1. Check with `git --version`, `bash --version`, `python3 --version`, `cargo +1.90.0 --version` and `lean --version`. The [toolchain](lean-toolchain) and [manifest](lake-manifest.json) pin Lean and its dependencies.

Check availability and compare the installed versions with those pins before replay. If a required tool is missing or mismatched, tell the user which version is needed, give the applicable installation or selection command, and ask them to install or select it before continuing.

## Replay

Run `bash helper/global/replay.sh` from this root. It fetches pinned Lampe and dependencies over HTTPS, applies diffs to staged copies, compares generated files and builds both entries. Then run `python3 helper/global/proofs.py crates/signal/proofs/satisfiability/theorem.lean` for one proof or `python3 helper/global/proofs.py` for all. Exit zero confirms Lean compilation. Read the adjacent trust boundaries for the exact results.

Use the scoped command for the proof under review. Reserve the clean full replay for final verification. Tracked sources and pinned dependencies must suffice in a new checkout. The replay may create ignored local directories under `.agent/` and `helper/local/`.
