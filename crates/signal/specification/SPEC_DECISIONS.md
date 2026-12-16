# Specification Decisions for signal

[Circuit specification](SPECIFICATION.md) · [Proposition list](PROPOSITIONS.md)

An agent wrote this record. No person confirmed a decision unless its row says so. It lists each place where the sources did not fix a requirement and the decision taken there, each part of the ideal specification that the circuit does not meet, and each clause that the agent itself had to correct.

**Human review pending:** 4 of 4 decisions.

## 1. Coverage of the specification

| Condition | Clause | Fixed by |
| --- | --- | --- |
| Domains | All scalar slots use canonical BN254 representatives. Secret sampling is outside the relation. | [Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L69-L78) and D1 |
| Hash convention | Fixed arities, round constants, capacity and output lane. | D1 |
| Depth and widths | Sixteen fields per path array and a 32-bit bound on both integers. | D2 |
| ABI and context | Private limit and public context fields in ABI order. | D3 and D4, [Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L69-L83) |
| [P1](SPECIFICATION.md#p-1) | Message ID and limit fit the stated width. ID is below limit. | [Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L43-L57) and D2, D3 |
| [P2](SPECIFICATION.md#p-2) | Every direction is zero or one. | [Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L29-L32) |
| [P3](SPECIFICATION.md#p-3) | Hash the secret and then the full limit into the leaf. | [Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L86-L89) and D1 |
| [P3](SPECIFICATION.md#p-3) | Fold all siblings in path order and return the resulting root. | [Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L29-L35) |
| [P4](SPECIFICATION.md#p-4) | Slope uses secret, external nullifier and original ID. Bind the share. | [Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L92-L95) and D1 |
| [P5](SPECIFICATION.md#p-5) | Hash the same slope for the returned nullifier. | [Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L93-L95) and D1 |
| Composition | Same assignments and output order in all clauses. Every Q realizes its matching P in one execution. | [Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L69-L95) |

## 2. Gap decisions

| ID | Gap | Readings considered | Decision | Attack that the decision excludes | Cost for completeness | Review |
| --- | --- | --- | --- | --- | --- | --- |
| D1 | The owner names Poseidon without pinning a Noir constant table. [Hash reference](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L38-L39) | Any implementation called Poseidon, or fixed BN254 parameters and input order (code uses the latter). | Use the fixed functions of §3.2 and require compatibility with the owner’s hash. | Substitution of an unrelated hash or domain tag. | Outputs using a different parameter set are excluded. | decided by the agent, human review pending |
| D2 | The width parameter and tree depth have no specified deployment values. [Parameters](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L65-L67) | Configurable widths, or this 16-level ABI with a 32-bit comparison (code truncates to 32 bits). | Specialize depth to 16. Require both original numbers below 2³². | Upper bits that the comparison would discard. | Different depths and larger values are excluded. | decided by the agent, human review pending |
| D3 | The research sketch describes a different lower bound and a public limit. [Sketch](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/protocol_spec_v2.md#L53-L54) | Use the sketch, or the formal circuit’s zero-based counters and private limit (code uses these after narrowing). | Use the explicit RLN range and private ABI. [Counter](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/rln_in_details.md#L41) | A counter outside the user’s assigned slots. | No valid zero-based slot is excluded. | decided by the agent, human review pending |
| D4 | The verifier context is absent from the ABI. [Public inputs](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L76-L82) | Treat the fields as authenticated by the circuit, or require the application to supply and validate the instance (code only uses fields). | Require contextual checks before protocol acceptance. Keep the arithmetic statement over every field input. | Use of a self-selected root, signal or epoch in the protocol. | No extra restriction on circuit inputs. | decided by the agent, human review pending |

## 3. Left out of the ideal specification

[Honest assignment check](../proofs/property_1/Assignments.lean) · The zero counter is below the limit of one, both values fit 32 bits and all sixteen supplied directions are zero. The formal range permits zero. D2 applies the width to the supplied values before any cast.

| ID | Row | Ideal clause | Clause that the circuit meets | What an attacker is free to do | Cause | Evidence |
| --- | --- | --- | --- | --- | --- | --- |
| W1 | [P1.1](PROPOSITIONS.md) | [[j] < [L]](SPECIFICATION.md#p-1) | The original ID is below the limit if the ID fits 32 bits. [Conditional result](../proofs/property_4/Residual.lean#L7) | The same low word can accompany a different field input to the slope hash. | refuted | [Accepted violation](../proofs/property_1/theorem_1.lean#L9) · [Case analysis](../proofs/property_1/TRUSTBOUNDARY.md#case-analysis) |
| W2 | [P1.2](PROPOSITIONS.md) | [[L] < 2³²](SPECIFICATION.md#p-1) | The original limit is positive. [Conditional result](../proofs/property_4/Residual.lean#L7) | The leaf can commit to a larger limit than the comparison uses. | refuted | [Accepted violation](../proofs/property_2/theorem_2.lean#L9) · [Case analysis](../proofs/property_2/TRUSTBOUNDARY.md#case-analysis) |
| W3 | [P2.1](PROPOSITIONS.md) | [Each direction is zero or one](SPECIFICATION.md#p-2) | Exactly one selects the right branch. Every other field selects the left branch. [Conditional result](../proofs/property_4/Residual.lean#L17) | A nonbinary path can select the same ordering as a zero path. | refuted | [Accepted violation](../proofs/property_3/theorem_3.lean#L9) · [Case analysis](../proofs/property_3/TRUSTBOUNDARY.md#case-analysis) |
| W-all | [P-shared.1](PROPOSITIONS.md) | [Full soundness](SPECIFICATION.md#10-circuit-statement) | Positive limit, order for representable IDs, and exact share, folded root and nullifier under the [primitive contracts](../../../shared_proof_support/Contracts.lean) | Supply a nonbinary path or change upper counter or limit bits | refuted | [Refutation and retained composition](../proofs/property_7/theorem_7.lean) |

## 4. Corrections of this specification

None.
