# Specification Decisions for withdraw

[Circuit specification](SPECIFICATION.md) · [Proposition list](PROPOSITIONS.md)

An agent wrote this record. No person confirmed a decision unless its row says so. It lists each place where the sources did not fix a requirement and the decision taken there, each part of the ideal specification that the circuit does not meet, and each clause that the agent itself had to correct.

**Human review pending:** 3 of 3 decisions.

## 1. Coverage of the specification

| Condition | Clause | Fixed by |
| --- | --- | --- |
| Domains | All scalar slots use canonical BN254 representatives. Secret sampling is outside the relation. | [Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L103-L107) and D1 |
| Hash convention | Fixed arities, round constants, capacity and output lane. | D1 |
| Recipient domain | One public address field with an intended canonical Ethereum encoding. | [Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L106-L107) and D2 |
| [P1](SPECIFICATION.md#p-1) | The supplied field denotes a 160-bit address. | D2 |
| [P2](SPECIFICATION.md#p-2) | Return the one-input identity commitment regardless of the address. | [Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L103-L110) and D1, D3 |
| Integration | Verification must bind the public recipient and the payout. | D3 and [Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L99-L107) |
| Composition | Same assignments and output order in all clauses. Every Q realizes its matching P in one execution. | [Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L103-L110) |

## 2. Gap decisions

| ID | Gap | Readings considered | Decision | Attack that the decision excludes | Cost for completeness | Review |
| --- | --- | --- | --- | --- | --- | --- |
| D1 | The owner names Poseidon without pinning a Noir constant table. [Hash reference](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L38-L39) | Any implementation called Poseidon, or fixed BN254 parameters and input order (code uses the latter). | Use the fixed functions of §3.2 and require compatibility with the owner’s hash. | Substitution of an unrelated hash or domain tag. | Outputs using a different parameter set are excluded. | decided by the agent, human review pending |
| D2 | The field must denote an Ethereum recipient. [Recipient](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L106-L107) | Any field element (code), or the unique unsigned 160-bit address encoding. | Require a canonical 20-byte address. Zero is representable. Any payment policy is external. | Multiple field encodings of one recipient under low-byte conversion. | Field representatives at least 2¹⁶⁰ are excluded. | decided by the agent, human review pending |
| D3 | The specification states a front-running objective and a secret-only output. [Withdrawal](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L99-L110) | Change the commitment to include the address, or retain the specified commitment (code) and require proof and payment binding in the verifier. | Preserve the registered commitment. Require an authenticated public recipient and payment to that same recipient in §12. | Recipient substitution between proof verification and payment. | No address-dependent change to registered commitments. | decided by the agent, human review pending |

## 3. Left out of the ideal specification

[Honest assignment check](../proofs/property_1/Assignments.lean) · The zero recipient in the existence proof fits 160 bits. The [Ethereum address format](https://ethereum.org/en/developers/docs/accounts/) motivates D2. The owner specifies a field denoting an address and leaves the component responsible for canonical encoding open.

| ID | Row | Ideal clause | Clause that the circuit meets | What an attacker is free to do | Cause | Evidence |
| --- | --- | --- | --- | --- | --- | --- |
| W1 | [P1.1](PROPOSITIONS.md) | [[A] < 2¹⁶⁰](SPECIFICATION.md#p-1) | No recipient restriction follows. Every address field admits a successful return. [All addresses](../proofs/property_1/Assignments.lean#L9) | The field can fall outside the canonical Ethereum address space. | refuted | [Accepted violation](../proofs/property_1/theorem_1.lean#L9) · [Case analysis](../proofs/property_1/TRUSTBOUNDARY.md#case-analysis) |
| W-all | [P-shared.1](PROPOSITIONS.md) | [Full soundness](SPECIFICATION.md#10-circuit-statement) | Exact identity commitment for every address field under the [primitive contracts](../../../shared_proof_support/Contracts.lean) | Supply a noncanonical public recipient | refuted | [Refutation and retained composition](../proofs/property_3/theorem_3.lean) |

## 4. Corrections of this specification

None.
