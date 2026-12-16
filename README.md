# rln.nr · Noir circuits formal verification

[Scope](#scope) · [Results](#results) · [Circuits](#circuits) · [Regeneration](#regeneration)

## Scope

RLN uses anonymous membership proofs to enforce message quotas. This agent review checks the signal and withdrawal entries against the [owner-selected specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md) and the stated modeling assumptions. Soundness asks whether every accepted assignment satisfies the requirements. Completeness asks whether every assignment satisfying them can execute with the assigned public output. Both questions concern patched Lampe calls on BN254. Deployment, the registry and independent verification of the proof backend are outside scope.

- **Source** — [rln.nr-jilgolfo at f48fc4455a643ec4772fa8e41ae99582e41110cb](https://github.com/jilgolfo/rln.nr-jilgolfo/tree/f48fc4455a643ec4772fa8e41ae99582e41110cb)
- **Verified configuration** — [Release v001](build-parameters.json)
- **Dependencies** — [Lampe](https://github.com/PlanetMacro/lampe/tree/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4), [Noir](https://github.com/noir-lang/noir/tree/74d6be658e1ad252f87943292ba09bdd4da80bd4), [Poseidon](https://github.com/noir-lang/poseidon/tree/5be402ab30b42eca62634a60725cdb3ba55a2482) and [Lean 4.29.1](lean-toolchain). Patches adapt hash imports, index width, discarded unit hints and the Nargo cache location. [Dependency report](external/poseidon/transpile_lampe/TRUSTBOUNDARY.md)

## Results

[Signal](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/main.nr#L15-L42) compares only the low 32 bits of the counter and limit. The [formal range](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L41-L57) applies to both original numbers. Lean checked acceptance of [counter 2³² with limit one](crates/signal/proofs/property_1/TRUSTBOUNDARY.md#case-analysis) and [limit 2³² + 1 with counter zero](crates/signal/proofs/property_2/TRUSTBOUNDARY.md#case-analysis). The [helper](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/utils.nr#L5-L24) also checks equality to one without enforcing [binary directions](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L29-L32). [All directions set to two](crates/signal/proofs/property_3/TRUSTBOUNDARY.md#case-analysis) select the zero order.

[Withdraw](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/withdraw/src/main.nr#L3-L8) accepts [recipient 2¹⁶⁰](crates/withdraw/proofs/property_1/TRUSTBOUNDARY.md#case-analysis). The [owner’s withdrawal clause](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L99-L110) describes a field denoting an Ethereum recipient. Requiring the circuit to enforce a canonical 160-bit address is an agent modeling assumption. The commitment uses only the secret. Payment authorization and public input binding require separate verifier checks.

All four examples are successful patched Lampe calls with the original supplied fields and a matching output. The examples require no hash correspondence hypothesis. They establish assignment-level discrepancies. They do not show acceptance by a deployed verifier or unauthorized payment.

The clean replay passed. Both entries admit successful executions. Both full assignment soundness statements are refuted, and both completeness proofs are conditional. The six disproven rows count the four individual cases and the two composition results. The separate satisfiability proofs are excluded from these totals.

The [Poseidon hypotheses](shared_proof_support/Contracts.lean#L16-L25) require the generated library to agree with the specified field permutation and preserve live caller values. The proof checks successful execution of the hash functions. Their mathematical correspondence remains an assumption. The proof roots also depend on [BN254 native decisions](shared_proof_support/BN254.md), [imported ECDSA decisions](shared_proof_support/ENVIRONMENT.md) and three standard Lean assumptions. Source and backend correspondence remain outside the Lean theorems.

| Proposition status | Soundness rows | Completeness rows |
| --- | ---: | ---: |
| Verified | 0 | 3 |
| Verified under logical assumptions | 4 | 6 |
| Partially verified | 0 | 0 |
| Pending without a checked result | 0 | 0 |
| Disproven | 6 | 0 |
| **Total** | **10** | **9** |

## Circuits

### signal

#### main

[Pinned entry](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/main.nr#L15-L42) · The [existence proof](crates/signal/proofs/satisfiability/TRUSTBOUNDARY.md#case-analysis) establishes a successful return. [Assignment soundness](crates/signal/proofs/property_7/TRUSTBOUNDARY.md#case-analysis) is refuted. Under the Poseidon contracts, the assigned share, folded root and nullifier follow from acceptance, as do a positive limit and strict order for representable counters. [Assignment completeness](crates/signal/proofs/property_13/TRUSTBOUNDARY.md#case-analysis) holds for every ideal assignment under those contracts.

- [Specification](crates/signal/specification/SPECIFICATION.md)
- [Specification decisions](crates/signal/specification/SPEC_DECISIONS.md)
- [Patches](crates/signal/patches/)
- [Proposition list](crates/signal/specification/PROPOSITIONS.md)
- [Trust boundary](crates/signal/TRUSTBOUNDARY_INDEX.md)

### withdraw

#### main

[Pinned entry](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/withdraw/src/main.nr#L3-L8) · The [existence proof](crates/withdraw/proofs/satisfiability/TRUSTBOUNDARY.md#case-analysis) establishes a successful return. [Assignment soundness](crates/withdraw/proofs/property_3/TRUSTBOUNDARY.md#case-analysis) is refuted under the agent’s 160-bit address interpretation. Under the Poseidon contracts, the registered commitment follows for every address field. [Assignment completeness](crates/withdraw/proofs/property_6/TRUSTBOUNDARY.md#case-analysis) holds for every ideal assignment under those contracts.

- [Specification](crates/withdraw/specification/SPECIFICATION.md)
- [Specification decisions](crates/withdraw/specification/SPEC_DECISIONS.md)
- [Patches](crates/withdraw/patches/)
- [Proposition list](crates/withdraw/specification/PROPOSITIONS.md)
- [Trust boundary](crates/withdraw/TRUSTBOUNDARY_INDEX.md)

## Regeneration

Follow the [replay instructions](AGENTS.md#replay) in a clean checkout. Check the [prerequisites](AGENTS.md#prerequisites) and [build parameters](build-parameters.json) first.

To check one result, run

```sh
LEAN_PATH="$PWD/.agent/v001/build/proofs:$(lake env printenv LEAN_PATH)" lean --tstack=131072 crates/signal/proofs/property_1/theorem_1.lean
```

To regenerate the translations and check the release, run

```sh
python3 shared_proof_support/helper/global/extract.py
python3 shared_proof_support/helper/global/check.py
```

Expect 13 matching files for Poseidon, seven for signal and six for withdraw. The release includes 45 proof modules with 156 named theorems, including two separate satisfiability theorems. The kernel check prints `151 kernel assumptions matched` for each of 27 credited roots. The translation inventory covers 24 declarations. Use each row ID to find the theorem and hypotheses in its trust report. The scoped command above checks the signal counter example after the dependencies have been built.
