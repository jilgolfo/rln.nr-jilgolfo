# Noir circuits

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

Rate-Limiting Nullifier lets members send messages anonymously within a quota. It links repeated use of a slot to shares of the same secret and supports withdrawal of the registered stake.

This agent review checked the two generated Lampe calls in Lean, including their input checks, hash calls and assigned outputs. No human review is implied.

In this branch of rln.nr, we aim to prove soundness and completeness for the circuits in scope. Both claims derive from the [owner-selected RLN specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md) and the interpretations recorded per entry.

# Coverage

## Target Code and Revision

The checks concern complete assignments to the two Noir binaries on the pinned main revision, with the compatibility patches in each package.

The following components were in scope.

- [Signal and its helpers](https://github.com/jilgolfo/rln.nr-jilgolfo/tree/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal)
- [Withdraw](https://github.com/jilgolfo/rln.nr-jilgolfo/tree/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/withdraw)

The following components were outside the formal verification scope.

- [Registry and deployed verifier](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/smart_contract.md#L3-L13)
- Independent review of dependencies and production proving systems

The initial review used the following source revisions.

- rln.nr-jilgolfo — [`f48fc4455a643ec4772fa8e41ae99582e41110cb`](https://github.com/jilgolfo/rln.nr-jilgolfo/tree/f48fc4455a643ec4772fa8e41ae99582e41110cb)

The verification used the following revisions.

- Patched translations and proofs — `5c2c96df6487e99af46c66d8c15a1b39b241eff5` ([verification record](build-parameters.json))

The review used the following repository clone.

- [rln.nr-jilgolfo](https://github.com/jilgolfo/rln.nr-jilgolfo/tree/f48fc4455a643ec4772fa8e41ae99582e41110cb)

All file references in this document use Unix-style paths relative to the project’s root directory. Third-party code and dependencies are outside the review scope except where explicitly included.

## Supporting Documentation

The following project documentation was available to the review team.

- [Project description](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/README.md#L9-L13)

This repository also references the following sources.

- [RLN formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md)
- [RLN in detail](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/rln_in_details.md)
- [Build record](build-parameters.json)

## Circuit List

| Circuit | Pinned source entry |
| --- | --- |
| [signal (main)](#circuit-signal-main) | [`crates/signal/src/main.nr`](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/main.nr#L15-L42) |
| [withdraw (main)](#circuit-withdraw-main) | [`crates/withdraw/src/main.nr`](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/withdraw/src/main.nr#L3-L8) |

## Status

[Signal](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/main.nr#L15-L42) compares only the low 32 bits of the counter and limit. The [formal range](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L41-L57) applies to both original numbers. Lean checked acceptance of [counter 2³² with limit one](crates/signal/proofs/property_1/TRUSTBOUNDARY.md#case-analysis) and [limit 2³² + 1 with counter zero](crates/signal/proofs/property_2/TRUSTBOUNDARY.md#case-analysis). The [helper](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/utils.nr#L5-L24) also checks equality to one without enforcing [binary directions](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L29-L32). [All directions set to two](crates/signal/proofs/property_3/TRUSTBOUNDARY.md#case-analysis) select the zero order.

[Withdraw](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/withdraw/src/main.nr#L3-L8) accepts [recipient 2¹⁶⁰](crates/withdraw/proofs/property_1/TRUSTBOUNDARY.md#case-analysis). The [owner’s withdrawal clause](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L99-L110) describes a field denoting an Ethereum recipient. Requiring the circuit to enforce a canonical 160-bit address is an agent modeling assumption. The commitment uses only the secret. Payment authorization and public input binding require separate verifier checks.

All four examples are successful patched Lampe calls with the original supplied fields and a matching output. The examples require no hash correspondence hypothesis. They establish assignment-level discrepancies. They do not show acceptance by a deployed verifier or unauthorized payment.

The owner selected the RLN documentation. The agent derived the ABI specifications and made [four signal decisions](crates/signal/specification/SPEC_DECISIONS.md#2-gap-decisions) and [three withdrawal decisions](crates/withdraw/specification/SPEC_DECISIONS.md#2-gap-decisions). All seven await human review.

- [Signal W1](crates/signal/specification/SPEC_DECISIONS.md#3-left-out-of-the-ideal-specification) allows an ID above the limit when its low word passes.
- [Signal W2](crates/signal/specification/SPEC_DECISIONS.md#3-left-out-of-the-ideal-specification) allows a high limit whose comparison uses only its low word.
- [Signal W3](crates/signal/specification/SPEC_DECISIONS.md#3-left-out-of-the-ideal-specification) allows nonbinary paths.
- [Withdraw W1](crates/withdraw/specification/SPEC_DECISIONS.md#3-left-out-of-the-ideal-specification) permits any public field as a recipient.

The clean build passed. Both entries have independent existence proofs. Counts exclude those proofs and include the whole-entry rows.

| Proposition status | Soundness rows | Completeness rows |
| --- | ---: | ---: |
| Verified | 0 | 3 |
| Verified under logical assumptions | 4 | 6 |
| Partially verified | 0 | 0 |
| Pending without a checked result | 0 | 0 |
| Disproved in the current tables | 6 | 0 |
| **Total** | **10** | **9** |

**Signal.** [Assignment soundness](crates/signal/proofs/property_7/TRUSTBOUNDARY.md#case-analysis) is refuted. Under the Poseidon contracts, the assigned share, folded root and nullifier follow from acceptance, as do a positive limit and strict order for representable counters. [Assignment completeness](crates/signal/proofs/property_13/TRUSTBOUNDARY.md#case-analysis) holds for every ideal assignment under those contracts.

**Withdraw.** [Assignment soundness](crates/withdraw/proofs/property_3/TRUSTBOUNDARY.md#case-analysis) is refuted under the agent’s 160-bit address interpretation. Under the Poseidon contracts, the registered commitment follows for every address field. [Assignment completeness](crates/withdraw/proofs/property_6/TRUSTBOUNDARY.md#case-analysis) holds for every ideal assignment under those contracts.

The [Poseidon hypotheses](shared_proof_support/Contracts.lean#L16-L25) require the generated library to agree with the specified field permutation and preserve live caller values. The proof checks successful execution of the hash functions. Their mathematical correspondence remains an assumption. The proof roots also depend on [BN254 native decisions](shared_proof_support/BN254.md), [imported ECDSA decisions](shared_proof_support/ENVIRONMENT.md) and three standard Lean assumptions. Source and backend correspondence remain outside the Lean theorems.

## Dependencies

| Dependency | Pinned source |
| --- | --- |
| Lampe | [`f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4`](https://github.com/PlanetMacro/lampe/tree/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4) |
| Noir | [`74d6be658e1ad252f87943292ba09bdd4da80bd4`](https://github.com/noir-lang/noir/tree/74d6be658e1ad252f87943292ba09bdd4da80bd4) |
| Poseidon | [`5be402ab30b42eca62634a60725cdb3ba55a2482`](https://github.com/noir-lang/poseidon/tree/5be402ab30b42eca62634a60725cdb3ba55a2482) |
| Lean 4.29.1 and Lake dependencies | [Toolchain](lean-toolchain) · [Manifest](lake-manifest.json) |

# Formal Verification

## Regeneration

To rerun the build with an AI agent, open the checkout and ask the agent to follow the build instructions in [AGENTS.md](AGENTS.md).

To run the checks yourself, start at the root of a clean checkout of the revision of this agent review and check your tool versions and build parameters against the [prerequisites](AGENTS.md#prerequisites) and [build record](build-parameters.json).

To check a selected circuit proof, run

```sh
LEAN_PATH="$PWD/.agent/v001/build/proofs:$(lake env printenv LEAN_PATH)" lean --tstack=131072 crates/signal/proofs/property_1/theorem_1.lean
```

To regenerate the translations and check all published Lean proofs for the release, run

```sh
python3 shared_proof_support/helper/global/extract.py
python3 shared_proof_support/helper/global/check.py
```

Expect 13 matching files for Poseidon, seven for signal and six for withdraw. The release includes 45 proof modules with 156 named theorems, including two separate satisfiability theorems. The kernel check prints `151 kernel assumptions matched` for each of 27 credited roots. The translation inventory covers 24 declarations. Use each row ID to find the theorem and hypotheses in its trust report. The scoped command above checks the signal counter example after the dependencies have been built. See the [checkout replay instructions](AGENTS.md#replay).

## Circuits

<a name="circuit-signal"></a>

### signal

<a name="circuit-signal-main"></a>

#### main

- [Specification](crates/signal/specification/SPECIFICATION.md)
- [Specification Decisions](crates/signal/specification/SPEC_DECISIONS.md)
- [Patches](crates/signal/patches/)
- [Proposition List](crates/signal/specification/PROPOSITIONS.md)
- [Trust Boundary](crates/signal/TRUSTBOUNDARY_INDEX.md)

<a name="circuit-withdraw"></a>

### withdraw

<a name="circuit-withdraw-main"></a>

#### main

- [Specification](crates/withdraw/specification/SPECIFICATION.md)
- [Specification Decisions](crates/withdraw/specification/SPEC_DECISIONS.md)
- [Patches](crates/withdraw/patches/)
- [Proposition List](crates/withdraw/specification/PROPOSITIONS.md)
- [Trust Boundary](crates/withdraw/TRUSTBOUNDARY_INDEX.md)

# Our Methodology

We document each formalization step, from the circuit specification to the theorem checked in Lean. This gives the project team and human reviewers a clear view of the trust boundary. They can see what the proof establishes, which assumptions it uses, and which checks the surrounding system must enforce.
