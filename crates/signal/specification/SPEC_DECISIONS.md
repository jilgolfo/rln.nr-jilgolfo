# Specification Decisions for signal

[Circuit specification](SPECIFICATION.md) · [Proposition list](PROPOSITIONS.md)

An agent wrote this record. No person confirmed a decision unless its row says so. It lists each place where the sources did not fix a requirement and the decision taken there, each part of the ideal specification that the circuit does not meet, and each clause that the agent itself had to correct.

**Human review pending:** 1 of 1 decisions.

## 1. Coverage of the specification

| Condition | Clause | Fixed by |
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

## 2. Gap decisions

| ID | Gap | Readings considered | Decision | Attack that the decision excludes | Cost for completeness | Review |
| --- | --- | --- | --- | --- | --- | --- |
| D1 | The [range gadget](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L46-L57) leaves its width configurable. | (a) Both inputs are unsigned 32-bit representatives. (b) Compare only low words (implemented). | Use (a) at the width of the selected comparison. The reference restricts inputs before the comparison. | Different full IDs could consume the same counter slot while changing the slope. | Exclude high representatives even if their low words pass. | decided by the agent, human review pending |

**Readings compared**

| D1 | Reading | Soundness | Completeness |
| --- | --- | --- | --- |
| P1.1 and Q1.1 | (a) Original 32-bit operands, adopted | Fails for [both operands](../proofs/property_1/theorem_1.lean#L8-L13). | [Exact words and successful comparison](../proofs/property_7/theorem_7.lean#L8) for all valid assignments. |
| Counter condition | (b) Compare residues only | [Forward implication](../proofs/Characterization.lean#L37-L45) under Hashes. | [Reverse implication](../proofs/Characterization.lean#L37-L45) under Hashes with [binary fold agreement](../proofs/Fold.lean#L11). |

Reading (b) drops the requirement to recover the original words. The [comparison itself](../../../shared_proof_support/Hashes.lean#L62-L76) uses no hash premise. Changing D1 alone leaves the binary path refutation intact.

## 3. Left out of the ideal specification

The [honest assignment](../proofs/Honest.lean#L4) satisfies every ideal clause in Lean using the [independent permutation](../../../shared_proof_support/Ideal.lean). It exercises every guard. No transcription change was needed.

| ID | Row | Ideal clause | Clause that the circuit meets | What an attacker is free to do | Cause | Evidence |
| --- | --- | --- | --- | --- | --- | --- |
| W1 | [P1.1](PROPOSITIONS.md#soundness-propositions) | [Original ID below limit and both fit 32 bits](SPECIFICATION.md#p-1) | Under [Hashes](../../../shared_proof_support/Hashes.lean#L14-L22), [the low 32 bits of the ID are below the original limit](../proofs/Retained.lean#L5-L9). Dropping only the limit cap [fails](../proofs/Examples.lean#L15-L18). | Use an extra ID at a fixed root and limit. [The limit itself can also exceed 32 bits](../proofs/property_1/theorem_1.lean#L11) | refuted | [Counterexample](../proofs/property_1/theorem_1.lean#L8) · [Inputs](../proofs/Examples.lean) |
| W2 | [P2.1](PROPOSITIONS.md#soundness-propositions) | [Each direction is zero or one](SPECIFICATION.md#p-2) | Under [Hashes](../../../shared_proof_support/Hashes.lean#L14-L22), [some binary path gives this root with the same leaf and siblings](../proofs/Retained.lean#L12-L21). | Supply two in place of zero without changing the root. | refuted | [Counterexample](../proofs/property_2/theorem_2.lean#L8) · [Inputs](../proofs/Examples.lean) |
| W-all | [P-shared.1](PROPOSITIONS.md#soundness-propositions) | R implies S | [W1, W2 and P3 through P5 on the same assignment](../proofs/Retained.lean#L12-L21) under Hashes | Use additional IDs or a nonbinary path | refuted | [Inputs](../proofs/Examples.lean) · [Refutation](../proofs/property_6/theorem_6.lean#L8) |

## 4. Corrections of this specification

None.
