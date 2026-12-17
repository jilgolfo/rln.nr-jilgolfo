# rln.nr · RLN circuit formal verification

[Scope](#scope) · [Results](#results) · [Circuits](#circuits) · [Regeneration](#regeneration)

## Scope

RLN lets registered users send signals within an allowance. This agent review covers both Noir entry points. It derives requirements from the supplied [RLN book](https://rate-limiting-nullifier.github.io/rln-docs/rln.html) and its [formal circuit specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md). Soundness asks whether every accepted assignment satisfies the requirements. Completeness asks whether every valid assignment succeeds with those same inputs and outputs. No deployed verifier, registry, proving backend or cryptographic security claim was checked.

- **Source** — [rln.nr-jilgolfo on main at f48fc4455a643ec4772fa8e41ae99582e41110cb](Nargo.toml)
- **Verified configuration** — [v001 · BN254](build-parameters.json)
- **Dependencies** — [Lampe](https://github.com/PlanetMacro/lampe/tree/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4), [Lean 4.29.1](lean-toolchain), Rust 1.90.0 and [Poseidon](https://github.com/noir-lang/poseidon/tree/5be402ab30b42eca62634a60725cdb3ba55a2482). [Compatibility patches](external/poseidon/transpile_lampe/TRUSTBOUNDARY.md#case-analysis) move the legacy hash to a separate package, narrow its scope and project out discarded witness hints. The signal patch also widens Boolean-derived array indices.

## Results

**F1 · Signal admits additional message IDs at a fixed limit.** The [comparison](crates/signal/src/utils.nr#L19-L24) checks only the low 32 bits. The [slope](crates/signal/src/main.nr#L31-L39) uses the full ID. At limit one, IDs zero and $`2^{32}`$ produced different nullifiers with the same root, secret and context. This defeats the [intended bound](crates/signal/specification/SPECIFICATION.md#p-1) at the circuit boundary. [The counterexamples](crates/signal/proofs/property_1/TRUSTBOUNDARY.md#case-analysis) also cover a limit above 32 bits. Enforce the width on both original operands before comparing them.

**F2 · Signal accepts a nonbinary path.** [Direction two selects the same order as zero](crates/signal/proofs/property_2/TRUSTBOUNDARY.md#case-analysis). This violates witness encoding. The example has a binary witness for the same public values.

**F3 · Withdrawal accepts an oversized recipient.** [The circuit accepts the first value above the 160-bit range](crates/withdraw/proofs/property_1/TRUSTBOUNDARY.md#case-analysis). The reference uses an Ethereum address field. Canonical 20-byte encoding is an agent modeling assumption, as is the choice of 32 bits for the configurable signaling bound. This result alone establishes neither proof reuse nor a diverted payment.

**Clean build passed.** Lean checked both satisfiability examples and refuted both full assignment soundness claims without assuming the universal hash contract. Both completeness proofs depend on [total and correct Poseidon calls](shared_proof_support/Hashes.lean#L10-L22), with preservation of the live signal accumulator. This contract remains unproved. Native evaluation, [field certificates and environment decisions](ENVIRONMENT.md) and correspondence of the patched Lampe model to Noir and the backend remain trust assumptions. The examples also ran on unmodified sources using Noir beta.3, selected because the project supplied no compiler pin.

| Proposition status | Soundness rows | Completeness rows |
| --- | ---: | ---: |
| Verified | 0 | 3 |
| Verified under logical assumptions | 4 | 6 |
| Partially verified | 0 | 0 |
| Pending without a checked result | 0 | 0 |
| Disproven | 5 | 0 |
| **Total** | **9** | **9** |

## Circuits

### signal

#### signal::main

The [entry](crates/signal/src/main.nr#L15-L42) has a [successful assignment](crates/signal/proofs/satisfiability/TRUSTBOUNDARY.md#case-analysis). [Full soundness](crates/signal/proofs/property_6/TRUSTBOUNDARY.md#case-analysis) is refuted. Under `Hashes`, [completeness](crates/signal/proofs/property_12/TRUSTBOUNDARY.md#case-analysis) holds for every valid assignment. Under the same contract, every accepted assignment has an equivalent binary path for the same leaf and siblings, the specified share and the specified nullifier. The verifier still needs to recognize the root and bind the signal and epoch. The application must track nullifiers.

- [Specification](crates/signal/specification/SPECIFICATION.md)
- [Specification decisions](crates/signal/specification/SPEC_DECISIONS.md)
- [Patches](crates/signal/patches/)
- [Proposition list](crates/signal/specification/PROPOSITIONS.md)
- [Trust boundary](crates/signal/TRUSTBOUNDARY_INDEX.md)

### withdraw

#### withdraw::main

The [entry](crates/withdraw/src/main.nr#L3-L8) has a [successful assignment](crates/withdraw/proofs/satisfiability/TRUSTBOUNDARY.md#case-analysis). [Full soundness](crates/withdraw/proofs/property_3/TRUSTBOUNDARY.md#case-analysis) is refuted. Under `Unary`, [completeness](crates/withdraw/proofs/property_6/TRUSTBOUNDARY.md#case-analysis) holds for every valid assignment. Under the same contract, the digest depends only on the secret. The surrounding verifier must bind the proof to the payout recipient.

- [Specification](crates/withdraw/specification/SPECIFICATION.md)
- [Specification decisions](crates/withdraw/specification/SPEC_DECISIONS.md)
- [Patches](crates/withdraw/patches/)
- [Proposition list](crates/withdraw/specification/PROPOSITIONS.md)
- [Trust boundary](crates/withdraw/TRUSTBOUNDARY_INDEX.md)

## Regeneration

Follow the [replay instructions](AGENTS.md#replay) in a clean checkout. Check the [prerequisites](AGENTS.md#prerequisites) and [build parameters](build-parameters.json) first.

To check one result, run

```sh
bash helper/global/replay.sh
python3 helper/global/proofs.py crates/signal/proofs/property_1/theorem_1.lean
```

To regenerate the translations and check the release, run

```sh
bash helper/global/replay.sh
python3 helper/global/proofs.py
```

Expect `signal checked`, `withdraw checked` and `Checked 20 proof files` for a full replay. The 18 property files contain 19 result declarations, including two counterexamples in the first signal file. Two separate declarations establish satisfiability. Follow each row to its case analysis and checked evidence. A checked refutation counts as a successful build.
