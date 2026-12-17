# Rate-limiting nullifier circuits

## rln.nr · agent review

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

This agent review checked both Noir entry points in Lean. It derives soundness and completeness for full assignments from the supplied [RLN book](https://rate-limiting-nullifier.github.io/rln-docs/rln.html), including the linked formal specification.

# Coverage

## Target Code and Revision

The local checkout `../rln.nr-jilgolfo` has no remote. The [workspace](Nargo.toml) comes from `main` at `f48fc4455a643ec4772fa8e41ae99582e41110cb`. The checked proof sources are at `8aac209a7380ce7ca99aeae5ad9a667f00e673c8` in this working history. See [v001](build-parameters.json) for the inputs. The review covers both entries and the dependencies they call. No external verifier, registry, proving backend or cryptographic security proof was checked.

## Supporting Documentation

- [Formal circuit definitions](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md)
- [Registry behavior](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/smart_contract.md)

## Circuit List

| Circuit | Pinned source entry |
| --- | --- |
| [signal](#circuit-signal-main) | [main](crates/signal/src/main.nr#L15-L42) |
| [withdraw](#circuit-withdraw-main) | [main](crates/withdraw/src/main.nr#L3-L8) |

## Status

[Signal compares truncated values](crates/signal/src/utils.nr#L19-L24) while [hashing the full ID](crates/signal/src/main.nr#L24-L39). At limit one, IDs zero and $`2^{32}`$ yield [distinct nullifiers for the same root](crates/signal/proofs/Examples.lean#L15-L18). A limit above 32 bits also passes. [The fold](crates/signal/src/utils.nr#L9-L13) accepts direction two as zero, so it admits a nonbinary witness with an equivalent binary path. See [signal W1 and W2](crates/signal/specification/SPEC_DECISIONS.md#3-left-out-of-the-ideal-specification).

[Withdraw](crates/withdraw/src/main.nr#L3-L8) allows a public recipient of $`2^{160}`$. This violates the [chosen canonical address interpretation](crates/withdraw/specification/SPEC_DECISIONS.md#3-left-out-of-the-ideal-specification). This result concerns the circuit assignment. Proof substitution or incorrect payment has not been demonstrated.

Each circuit has one decision pending human review. Lean checked a successful assignment for each entry and refuted both full soundness implications. Both full completeness implications hold under the [Poseidon contracts](shared_proof_support/Hashes.lean#L10-L22). The table excludes the two satisfiability proofs.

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

Follow [AGENTS.md](AGENTS.md) for prerequisites. To check a single proof after translation, run

```sh
bash helper/global/replay.sh
python3 helper/global/proofs.py crates/signal/proofs/property_1/theorem_1.lean
```

For the full set in a fresh checkout, run

```sh
bash helper/global/replay.sh
python3 helper/global/proofs.py
```

Expect `Checked 20 proof files`, covering 18 property targets and two satisfiability targets. The first signal target also includes the separate limit refutation. Check the direction and hypotheses beside each theorem.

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

The agent review compares the reference predicates against the extracted call with all inputs and outputs fixed by the assignment. Each counterexample supplies a successful execution. Conditional proofs state exactly which primitive behavior they require.
