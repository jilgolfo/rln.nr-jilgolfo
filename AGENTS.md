# Checking the Lean proofs

## Source and scope

The agent review covers both workspace binaries, [signal](crates/signal/src/main.nr) at depth 16 and [withdraw](crates/withdraw/src/main.nr), together with their internal modules. The sources come from main at commit f48fc4455a643ec4772fa8e41ae99582e41110cb. [Pinned Noir repository](https://github.com/jilgolfo/rln.nr-jilgolfo/tree/f48fc4455a643ec4772fa8e41ae99582e41110cb)

The owner selected the RLN documentation as the specification. The deployed book identifies its source revision as 60f94e5e068073fac8c7e9b803680f34f737012a. [Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md)

The [build record](build-parameters.json) identifies the source revision, package roots and version-specific build inputs.

## Prerequisites

The [build record](build-parameters.json) pins the tools and dependencies. The [Lean toolchain](lean-toolchain) selects Lean 4.29.1. The agent review used these versions.

| Tool | Version | Check |
| --- | --- | --- |
| Git | 2.54.0 | `git --version` |
| GNU patch | 2.8 | `patch --version` |
| Python | 3.12.16 | `python3 --version` |
| Rust and Cargo via Rustup | 1.90.0 | `rustc +1.90.0 --version` and `cargo +1.90.0 --version` |
| Lean via Elan | 4.29.1 | `lean --version` |
| Lake | 5.0.0-src+f72c35b | `lake --version` |

The [replay helper](shared_proof_support/helper/global/extract.py) checks the selected Lampe and Poseidon commits and builds the locked extractor. It applies the [Nargo cache patch](shared_proof_support/helper/global/nargo-cache.diff) in a private Cargo tree to keep the dependency lock under `.agent/v001/`. The only Rust change selects the directory for the cache. Fresh checkouts require access to GitHub and crates.io. The Lean build also uses the Mathlib cache.

## Replay

From the checkout root, regenerate both entries and the shared external dependency with

```sh
python3 shared_proof_support/helper/global/extract.py --extract-only
```

The helper stages the original sources, applies each package diff, checks the patched files, extracts the shared hash package first and compares the Lean files and portable configuration byte for byte. It uses a temporary path alias because Lampe derives module names from the first directory named `src`. Expect 13 matches for Poseidon, 7 for signal and 6 for withdraw.

To include Lean compilation, run

```sh
python3 shared_proof_support/helper/global/extract.py
```

This step requires the nine Lake dependencies listed in the build record. The agent review reproduced all 26 files, compiled both entries and checked 24 declarations. See the [environment inventory](shared_proof_support/ENVIRONMENT.md). The full constants module took about 25 minutes and the build can use over 20 GB of memory. Both generated entries have checked satisfiability proofs.

See the extraction inventories for [signal](crates/signal/transpile_lampe/TRUSTBOUNDARY.md), [withdraw](crates/withdraw/transpile_lampe/TRUSTBOUNDARY.md) and [Poseidon](external/poseidon/transpile_lampe/TRUSTBOUNDARY.md).

After extraction and compilation, check the proof inputs, compile the Lean modules in dependency order and compare the kernel inventories using

```sh
python3 shared_proof_support/helper/global/check.py
```

The helper stores compiled modules and replay receipts under `.agent/v001/`. It reuses matching artifacts after checking transitive input hashes. See the [signal proof](crates/signal/proofs/satisfiability/theorem.lean) and [withdraw proof](crates/withdraw/proofs/satisfiability/theorem.lean).

The [signal trust index](crates/signal/TRUSTBOUNDARY_INDEX.md) and [withdraw trust index](crates/withdraw/TRUSTBOUNDARY_INDEX.md) cover translation, execution and properties. The checked declarations and premises are recorded in [build parameters](build-parameters.json).
