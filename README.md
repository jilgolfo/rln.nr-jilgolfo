# Rate-limiting nullifier circuits

## rln.nr

## Table of Contents

- [Overview](#overview)
  - [Background](#background)
- [Coverage](#coverage)
  - [Target Code and Revision](#target-code-and-revision)
  - [Supporting Documentation](#supporting-documentation)
  - [Circuit List](#circuit-list)
  - [Status](#status)
  - [Dependencies](#dependencies)
- [Formal Verification](#formal-verification)
  - [Regeneration](#regeneration)
  - [Circuits](#circuits)
    - [signal](#signal)
    - [withdraw](#withdraw)
- [Our Methodology](#our-methodology)

# Overview

## Background

RLN lets a registered user signal anonymously within an allowance. A repeated counter can reveal misuse. A separate withdrawal circuit computes the identity commitment for a supplied secret.

This agent review checked both Noir entry points in Lean. In this branch of rln.nr, we aim to prove soundness and completeness for the circuits in scope. Both assignment-level claims derive from the supplied [RLN book](https://rate-limiting-nullifier.github.io/rln-docs/rln.html), including the linked formal specification.

# Coverage

## Target Code and Revision

This agent review checked both entry points and their called dependencies at their declared field widths.

The following components were in scope.

- [Signal](crates/signal/src/main.nr#L15-L42)
- [Withdraw](crates/withdraw/src/main.nr#L3-L8)

The following components were outside the formal verification scope.

- The [registry](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/smart_contract.md), application, proving backend and deployed verifier.

The initial review used the following source revisions.

- [rln.nr-jilgolfo](Nargo.toml) on `main` at `f48fc4455a643ec4772fa8e41ae99582e41110cb`.

The verification used the following revisions.

- Clean replay of `cf96b638299d9ba9051170bc2e26458370a43a78` ([verification record](build-parameters.json)).

The review used the following repository clone.

- Local `../rln.nr-jilgolfo` without a remote. The [workspace](Nargo.toml) pins the two packages by path.

All file references in this document use Unix-style paths relative to the project’s root directory. Third-party code and dependencies are outside the review scope except where explicitly included.

## Supporting Documentation

The following project documentation was available to the review team.

- [RLN book](https://rate-limiting-nullifier.github.io/rln-docs/rln.html)

This repository also references the following sources.

- [Formal circuit definitions](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md)
- [Registry behavior](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/smart_contract.md)

## Circuit List

| Circuit | Pinned source entry |
| --- | --- |
| [signal](#circuit-signal-main) | [main](crates/signal/src/main.nr#L15-L42) |
| [withdraw](#circuit-withdraw-main) | [main](crates/withdraw/src/main.nr#L3-L8) |

## Status

[Signal compares truncated values](crates/signal/src/utils.nr#L19-L24) while [hashing the full ID](crates/signal/src/main.nr#L24-L39). The [requirement](crates/signal/specification/SPECIFICATION.md#p-1) applies to both original fields. At limit one, IDs zero and $`2^{32}`$ yield [distinct nullifiers for the same root](crates/signal/proofs/Examples.lean#L15-L18). A limit above 32 bits also passes. [The fold](crates/signal/src/utils.nr#L9-L13) accepts direction two as zero, so it admits a nonbinary witness with an equivalent binary path. See [signal W1 and W2](crates/signal/specification/SPEC_DECISIONS.md#3-left-out-of-the-ideal-specification).

[Withdraw](crates/withdraw/src/main.nr#L3-L8) allows a public recipient of $`2^{160}`$. This violates the [chosen canonical address interpretation](crates/withdraw/specification/SPEC_DECISIONS.md#3-left-out-of-the-ideal-specification). This result concerns the circuit assignment. Proof substitution or incorrect payment has not been demonstrated.

The agent derived both circuit statements from the supplied RLN specification. Each circuit has one decision pending human review. The clean build passed. Lean checked a successful assignment for each entry and refuted both full soundness implications. Both full completeness implications hold under the [Poseidon contracts](shared_proof_support/Hashes.lean#L10-L22). The table excludes the two satisfiability proofs.

| Proposition status | Soundness rows | Completeness rows |
| --- | ---: | ---: |
| Verified | 0 | 3 |
| Verified under logical assumptions | 4 | 6 |
| Partially verified | 0 | 0 |
| Pending without a checked result | 0 | 0 |
| Disproved in the current tables | 5 | 0 |
| **Total** | **9** | **9** |

The universal hash contract is open. The [compiler inventory](ENVIRONMENT.md) and each trust report distinguish native computation and source correspondence from mathematical hypotheses.

## Dependencies

| Dependency | Pinned source |
| --- | --- |
| Lampe | [f95ffc0](https://github.com/PlanetMacro/lampe/tree/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4) |
| Poseidon | [5be402a](https://github.com/noir-lang/poseidon/tree/5be402ab30b42eca62634a60725cdb3ba55a2482) |
| Lean | [Toolchain](lean-toolchain) and [manifest](lake-manifest.json) |

# Formal Verification

## Regeneration

To rerun the build with an AI agent, open the checkout and ask the agent to follow the build instructions in [AGENTS.md](AGENTS.md).

To run the checks yourself, start at the root of a clean checkout of the revision of this agent review and check your tool versions and build parameters against the [prerequisites](AGENTS.md#prerequisites) and [build record](build-parameters.json).

To check a selected circuit proof, run

```sh
bash helper/global/replay.sh
python3 helper/global/proofs.py crates/signal/proofs/property_1/theorem_1.lean
```

To regenerate the translations and check all published Lean proofs for the release, run

```sh
bash helper/global/replay.sh
python3 helper/global/proofs.py
```

Expect `Checked 20 proof files`, covering 18 property targets and two satisfiability targets. The first signal target also includes the separate limit refutation. The 19 property and two satisfiability declarations are among 52 checked kernel inventories. Check each direction and its hypotheses in the linked trust report. See the [checkout replay instructions](AGENTS.md#replay).

## Circuits

<a name="circuit-signal"></a>

### signal

<a name="circuit-signal-main"></a>

#### signal::main

- [Specification](crates/signal/specification/SPECIFICATION.md)
- [Specification Decisions](crates/signal/specification/SPEC_DECISIONS.md)
- [Patches](crates/signal/patches/)
- [Proposition List](crates/signal/specification/PROPOSITIONS.md)
- [Trust Boundary](crates/signal/TRUSTBOUNDARY_INDEX.md)

<a name="circuit-withdraw"></a>

### withdraw

<a name="circuit-withdraw-main"></a>

#### withdraw::main

- [Specification](crates/withdraw/specification/SPECIFICATION.md)
- [Specification Decisions](crates/withdraw/specification/SPEC_DECISIONS.md)
- [Patches](crates/withdraw/patches/)
- [Proposition List](crates/withdraw/specification/PROPOSITIONS.md)
- [Trust Boundary](crates/withdraw/TRUSTBOUNDARY_INDEX.md)

# Our Methodology

We document each formalization step, from the circuit specification to the theorem checked in Lean. This gives the project team and human reviewers a clear view of the trust boundary. They can see what the proof establishes, which assumptions it uses, and which checks the surrounding system must enforce.
