# Specification decisions for withdraw

[Circuit specification](SPECIFICATION.md) · [Proposition list](PROPOSITIONS.md)

## 1. Coverage

The [RLN reference](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md) fixes the protocol. D1 records the additional interpretation used by this agent review.

| Requirement | Clause or restriction | Basis |
| --- | --- | --- |
| [ABI](SPECIFICATION.md#6-public-inputs) | Full field domain, original argument order, private secret and assigned public returns. | [Formal inputs and outputs](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L103-L110) |
| [Recipient encoding (P_1)](SPECIFICATION.md#p-1) | Use the original scalar as a canonical 20-byte Ethereum address | [Formal condition](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L99-L107) and D1 |
| [Identity commitment (P_2)](SPECIFICATION.md#p-2) | The single-input commitment depends only on the secret | [Formal condition](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L103-L110) |
| [Composition](SPECIFICATION.md#10-circuit-statement) | All clauses apply to one assignment and one compatible execution. | [Circuit](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L99-L110) |

## 2. Final interpretations

| ID | Requirement | Adopted interpretation and basis | Effect on scope |
| --- | --- | --- | --- |
| D1 | Canonical recipient | Agent modeling assumption. Interpret the [Ethereum address](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L99-L110) as a canonical unsigned 20-byte value, including zero. The reference gives a field type without an explicit bound. | Exclude values at or above $`2^{160}`$. No ownership of the address is implied. |

## 3. Results and limits

| Proposition | Requirement | Established result or limit | Case analysis |
| --- | --- | --- | --- |
| P1.1 | Canonical recipient | F3 · Refuted. The first scalar above the 160-bit range succeeds. A verifier that truncates the field could give multiple encodings to one recipient. | [Trust boundary](../proofs/property_1/TRUSTBOUNDARY.md#case-analysis) |
| P2.1 | Identity commitment | Established under `Unary` for all assignments meeting the stated antecedent. | [Trust boundary](../proofs/property_2/TRUSTBOUNDARY.md#case-analysis) |
| P-shared.1 | Full soundness | Refuted. The recipient can be any field element. Under `Unary` the returned commitment is exactly the secret digest. Address substitution in the relation holds without the hash premise. | [Trust boundary](../proofs/property_3/TRUSTBOUNDARY.md#case-analysis) |
| Q1.1 | Recipient encoding | Local construction for every valid assignment. | [Trust boundary](../proofs/property_4/TRUSTBOUNDARY.md#case-analysis) |
| Q2.1 | Identity commitment | Established under `Unary` for all assignments meeting the stated antecedent. | [Trust boundary](../proofs/property_5/TRUSTBOUNDARY.md#case-analysis) |
| Q-shared.1 | Full completeness | All assignments with a canonical 160-bit address and the specified secret commitment have an accepting execution under `Unary`. | [Trust boundary](../proofs/property_6/TRUSTBOUNDARY.md#case-analysis) |

**Soundness.** [P-shared.1](../proofs/property_3/TRUSTBOUNDARY.md#case-analysis) is refuted. The recipient can be any field element. Under `Unary` the returned commitment is exactly the secret digest. Address substitution in the relation holds without the hash premise.

**Completeness.** [Q-shared.1](../proofs/property_6/TRUSTBOUNDARY.md#case-analysis) holds conditionally. All assignments with a canonical 160-bit address and the specified secret commitment have an accepting execution under `Unary`.
