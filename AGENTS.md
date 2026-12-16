# Checking the Lean proofs

## Source and scope

The agent review covers both workspace binaries, [signal](crates/signal/src/main.nr) at depth 16 and [withdraw](crates/withdraw/src/main.nr), together with their internal modules. The sources come from main at commit f48fc4455a643ec4772fa8e41ae99582e41110cb. [Pinned Noir repository](https://github.com/jilgolfo/rln.nr-jilgolfo/tree/f48fc4455a643ec4772fa8e41ae99582e41110cb)

The owner selected the RLN documentation as the specification. The deployed book identifies its source revision as 60f94e5e068073fac8c7e9b803680f34f737012a. [Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md)

The [build record](build-parameters.json) identifies the source revision, package roots and version-specific build inputs.

## Prerequisites

Source initialization used Git 2.54.0. Run `git --version` to print the local version. Git can inspect the restored sources and the corresponding upstream blobs.

## Replay

This revision contains the selected Noir source. Translation and Lean proof replay are pending.
