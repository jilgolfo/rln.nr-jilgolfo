# Specification Decisions for withdraw

[Circuit specification](SPECIFICATION.md) · [Proposition list](PROPOSITIONS.md)

An agent wrote this record. No person confirmed a decision unless its row says so. It lists each place where the sources did not fix a requirement and the decision taken there, each part of the ideal specification that the circuit does not meet, and each clause that the agent itself had to correct.

**Human review pending:** 1 of 1 decisions.

## 1. Coverage of the specification

| Condition | Clause | Fixed by |
| --- | --- | --- |
| [ABI](SPECIFICATION.md#6-public-inputs) | Full field domain, original argument order, private secret and assigned public returns. | [Formal inputs and outputs](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L103-L110) |
| [Recipient encoding (P_1)](SPECIFICATION.md#p-1) | Use the original scalar as a canonical 20-byte Ethereum address | [Formal condition](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L99-L107) and D1 |
| [Identity commitment (P_2)](SPECIFICATION.md#p-2) | The single-input commitment depends only on the secret | [Formal condition](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L103-L110) |
| [Composition](SPECIFICATION.md#10-circuit-statement) | All clauses apply to one assignment and one compatible execution. | [Circuit](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L99-L110) |

## 2. Gap decisions

| ID | Gap | Readings considered | Decision | Attack that the decision excludes | Cost for completeness | Review |
| --- | --- | --- | --- | --- | --- | --- |
| D1 | The [field address](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L107) has no explicit encoding rule. | (a) Canonical unsigned 160-bit address. (b) Any scalar (implemented). | Use (a). Each 20-byte recipient must have one field encoding. All 20-byte patterns are addresses. | High bits could create multiple encodings if a recipient is truncated. | Exclude values at or above the 160-bit boundary. | decided by the agent, human review pending |

**Readings compared**

| D1 | Reading | Soundness | Completeness |
| --- | --- | --- | --- |
| P1.1 and Q1.1 | (a) Canonical, adopted | Fails on [the first out-of-range value](../proofs/Examples.lean#L3-L7). | [Local encoding](../proofs/property_4/theorem_4.lean#L8) and [full execution](../proofs/property_6/theorem_6.lean#L8) under Unary. |
| Recipient condition and composition | (b) Any scalar | [Only the commitment is required](../../../shared_proof_support/Hashes.lean#L45-L46) under Unary. | [Every address works](../../../shared_proof_support/Hashes.lean#L45-L46) under Unary. |

## 3. Left out of the ideal specification

The [honest assignment](../proofs/Honest.lean#L4) satisfies every ideal clause in Lean using the [independent permutation](../../../shared_proof_support/Ideal.lean). It exercises every guard. No transcription change was needed.

| ID | Row | Ideal clause | Clause that the circuit meets | What an attacker is free to do | Cause | Evidence |
| --- | --- | --- | --- | --- | --- | --- |
| W1 | [P1.1](PROPOSITIONS.md#soundness-propositions) | [Canonical 160-bit address](SPECIFICATION.md#p-1) | None. [Any scalar can replace the address](../proofs/Binding.lean#L7-L10) in R. | Supply a value that would alias a recipient after truncation. | refuted | [Counterexample](../proofs/property_1/theorem_1.lean#L8) · [Inputs](../proofs/Examples.lean) |
| W-all | [P-shared.1](PROPOSITIONS.md#soundness-propositions) | R implies S | [Exactly the secret commitment, no recipient bound](../../../shared_proof_support/Hashes.lean#L45-L46) under Unary | Choose an out-of-range address | refuted | [Inputs](../proofs/Examples.lean) · [Refutation](../proofs/property_3/theorem_3.lean#L8) |

## 4. Corrections of this specification

None.
