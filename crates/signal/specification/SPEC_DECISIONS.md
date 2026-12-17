# Specification decisions for signal

[Circuit specification](SPECIFICATION.md) · [Proposition list](PROPOSITIONS.md)

## 1. Coverage

The [RLN reference](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md) fixes the protocol. D1 records the additional interpretation used by this agent review.

| Requirement | Clause or restriction | Basis |
| --- | --- | --- |
| [ABI](SPECIFICATION.md#6-public-inputs) | Full field domain, original argument order, private secret and assigned public returns. | [Formal inputs and outputs](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L66-L83) |
| [Path arrays](SPECIFICATION.md#7-user-provided-private-inputs) | One sibling and one direction per level, instantiated at depth 16. | [Merkle parameters](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L23-L35) |
| [Counter range (P_1)](SPECIFICATION.md#p-1) | ID below limit | [Formal condition](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L46-L57) and D1 |
| [Counter range (P_1)](SPECIFICATION.md#p-1) | Both operands fit the configured width | [Formal condition](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L46-L57) and D1 |
| [Binary path (P_2)](SPECIFICATION.md#p-2) | The supplied direction itself is a bit. The selector in the fold must equal it. | [Formal condition](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L29-L32) |
| [Rate commitment and root (P_3)](SPECIFICATION.md#p-3) | Hash secret then limit | [Formal condition](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L85-L89) and [path order](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L29-L35) |
| [Rate commitment and root (P_3)](SPECIFICATION.md#p-3) | Fold in path order and return the final root | [Formal condition](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L85-L89) and [path order](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L29-L35) |
| [Share (P_4)](SPECIFICATION.md#p-4) | Slope binds secret, external nullifier and ID | [Formal condition](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L92-L95) |
| [Share (P_4)](SPECIFICATION.md#p-4) | Linear share at the public coordinate | [Formal condition](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L92-L95) |
| [Nullifier (P_5)](SPECIFICATION.md#p-5) | Hash the same slope used for the share. | [Formal condition](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L92-L95) |
| [Composition](SPECIFICATION.md#10-circuit-statement) | All clauses apply to one assignment and one compatible execution. | [Circuit](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L61-L95) |

## 2. Final interpretations

| ID | Requirement | Adopted interpretation and basis | Effect on scope |
| --- | --- | --- | --- |
| D1 | Counter range | Agent modeling assumption. Treat the original ID and limit as unsigned 32-bit values. The [reference](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L46-L57) requires a range check and [the helper](../src/utils.nr#L19-L24) selects the width. | The ID must be below the limit and both must fit. |

## 3. Results and limits

| Proposition | Requirement | Established result or limit | Case analysis |
| --- | --- | --- | --- |
| P1.1 | Counter range | F1 · Refuted. At limit one the prover can supply ID $`2^{32}`$ and obtain another nullifier for the same root. The limit can also exceed 32 bits. | [Trust boundary](../proofs/property_1/TRUSTBOUNDARY.md#case-analysis) |
| P2.1 | Binary path | F2 · Refuted. A direction of two gives the zero branch. A binary path exists for the same leaf, siblings and root under `Hashes`. | [Trust boundary](../proofs/property_2/TRUSTBOUNDARY.md#case-analysis) |
| P3.1 | Rate commitment and root | Established under `Hashes` for all assignments meeting the stated antecedent. | [Trust boundary](../proofs/property_3/TRUSTBOUNDARY.md#case-analysis) |
| P4.1 | Share | Established under `Hashes` for all assignments meeting the stated antecedent. | [Trust boundary](../proofs/property_4/TRUSTBOUNDARY.md#case-analysis) |
| P5.1 | Nullifier | Established under `Hashes` for all assignments meeting the stated antecedent. | [Trust boundary](../proofs/property_5/TRUSTBOUNDARY.md#case-analysis) |
| P-shared.1 | Full soundness | Refuted. The original ID, limit and direction encodings can violate the requirements. Under `Hashes` the ID residue is below the original limit, an equivalent binary path exists, binary inputs yield the specified root and both share and nullifier are exact. | [Trust boundary](../proofs/property_6/TRUSTBOUNDARY.md#case-analysis) |
| Q1.1 | Counter range | Local construction for every valid assignment. | [Trust boundary](../proofs/property_7/TRUSTBOUNDARY.md#case-analysis) |
| Q2.1 | Binary path | Local construction for every valid assignment. | [Trust boundary](../proofs/property_8/TRUSTBOUNDARY.md#case-analysis) |
| Q3.1 | Rate commitment and root | Established under `Hashes` for all assignments meeting the stated antecedent. | [Trust boundary](../proofs/property_9/TRUSTBOUNDARY.md#case-analysis) |
| Q4.1 | Share | Established under `Hashes` for all assignments meeting the stated antecedent. | [Trust boundary](../proofs/property_10/TRUSTBOUNDARY.md#case-analysis) |
| Q5.1 | Nullifier | Established under `Hashes` for all assignments meeting the stated antecedent. | [Trust boundary](../proofs/property_11/TRUSTBOUNDARY.md#case-analysis) |
| Q-shared.1 | Full completeness | All assignments with a strictly ordered 32-bit counter and limit, binary directions and the specified outputs at depth 16 have an accepting execution under `Hashes`. | [Trust boundary](../proofs/property_12/TRUSTBOUNDARY.md#case-analysis) |

**Soundness.** [P-shared.1](../proofs/property_6/TRUSTBOUNDARY.md#case-analysis) is refuted. The original ID, limit and direction encodings can violate the requirements. Under `Hashes` the ID residue is below the original limit, an equivalent binary path exists, binary inputs yield the specified root and both share and nullifier are exact.

**Completeness.** [Q-shared.1](../proofs/property_12/TRUSTBOUNDARY.md#case-analysis) holds conditionally. All assignments with a strictly ordered 32-bit counter and limit, binary directions and the specified outputs at depth 16 have an accepting execution under `Hashes`.
