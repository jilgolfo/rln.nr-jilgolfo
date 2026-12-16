# Specification decisions for signal

[Circuit specification](SPECIFICATION.md) · [Proposition list](PROPOSITIONS.md)

## 1. Coverage

The [formal RLN specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md) supplies the intended relation. The numbered decisions below are agent modeling assumptions for the [pinned entry](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/main.nr#L15-L42).

| Requirement | Clause or restriction | Basis |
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

## 2. Final interpretations

| ID | Requirement | Adopted interpretation and basis | Effect on scope |
| --- | --- | --- | --- |
| D1 | Poseidon parameters | Use the fixed functions of §3.2 and require compatibility with the owner’s hash. [Hash reference](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L38-L39) | Outputs using a different parameter set are excluded. |
| D2 | Deployment parameters | Specialize depth to 16. Require both original numbers below 2³². [Parameters](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L65-L67) | Different depths and larger values are excluded. |
| D3 | Counter convention | Use the explicit RLN range and private ABI. [Counter](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/rln_in_details.md#L41) [Sketch](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/protocol_spec_v2.md#L53-L54) | No valid zero-based slot is excluded. |
| D4 | Public context | Require contextual checks before protocol acceptance. Keep the arithmetic statement over every field input. [Public inputs](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L76-L82) | No extra restriction on circuit inputs. |

## 3. Results and limits

| Proposition | Requirement | Established result or limit | Case analysis |
| --- | --- | --- | --- |
| P1.1 | $`R(x,w)\Rightarrow [j]\lt[L]`$ | The ID can equal 2³² with limit one. Order follows for a representable ID under the hash contracts. | [Trust boundary](../proofs/property_1/TRUSTBOUNDARY.md#case-analysis) |
| P1.2 | $`R(x,w)\Rightarrow [L]\lt2^{32}`$ | The limit can equal 2³² + 1. Its positivity follows under the hash contracts. | [Trust boundary](../proofs/property_2/TRUSTBOUNDARY.md#case-analysis) |
| P2.1 | $`R(x,w)\Rightarrow \forall i\lt16,\ b_i\in\{0,1\}`$ | Every direction can equal two. The computed order depends only on equality to one. | [Trust boundary](../proofs/property_3/TRUSTBOUNDARY.md#case-analysis) |
| P3.1 | $`R(x,w)\Rightarrow R_o=r_{16}`$ | The rate commitment and all sixteen ordered hashes determine the returned root under the hash contracts. | [Trust boundary](../proofs/property_4/TRUSTBOUNDARY.md#case-analysis) |
| P4.1 | $`R(x,w)\Rightarrow Y=s+H_3(s,E,j)X`$ | The share uses the slope from the original counter under the hash contracts. | [Trust boundary](../proofs/property_5/TRUSTBOUNDARY.md#case-analysis) |
| P5.1 | $`R(x,w)\Rightarrow N=H_1(H_3(s,E,j))`$ | The nullifier hashes that slope under the hash contracts. | [Trust boundary](../proofs/property_6/TRUSTBOUNDARY.md#case-analysis) |
| P-shared.1 | $`R(x,w)\Rightarrow S(x,w)`$ | An accepted counter violates the range clause. The three output equations remain conditional on the hash contracts. | [Trust boundary](../proofs/property_7/TRUSTBOUNDARY.md#case-analysis) |
| Q1.1 | $`S(x,w)\Rightarrow \exists t,\ j_t=[j]\lt L_t=[L]`$ | Both integer casts preserve in-range values and the guard succeeds. | [Trust boundary](../proofs/property_8/TRUSTBOUNDARY.md#case-analysis) |
| Q2.1 | $`S(x,w)\Rightarrow \exists t,\ \forall i\lt16,\ d_{t,i}=[b_i]`$ | Equality to one realizes each supplied binary index. | [Trust boundary](../proofs/property_9/TRUSTBOUNDARY.md#case-analysis) |
| Q3.1 | $`S(x,w)\Rightarrow \exists t,\ c_t=c,\ \forall i\le16,\ r_{t,i}=r_i,\ R_o=r_{t,16}`$ | All leaf and path calls realize the assigned root under the hash contracts. | [Trust boundary](../proofs/property_10/TRUSTBOUNDARY.md#case-analysis) |
| Q4.1 | $`S(x,w)\Rightarrow \exists t,\ a_t=H_3(s,E,j),\ Y=s+a_tX`$ | The assigned share is realized under the hash contracts. | [Trust boundary](../proofs/property_11/TRUSTBOUNDARY.md#case-analysis) |
| Q5.1 | $`S(x,w)\Rightarrow \exists t,\ a_t=a,\ N=H_1(a_t)`$ | The final hash uses the same slope under the hash contracts. | [Trust boundary](../proofs/property_12/TRUSTBOUNDARY.md#case-analysis) |
| Q-shared.1 | $`S(x,w)\Rightarrow R(x,w)`$ | One execution realizes the original assignment under the hash contracts. | [Trust boundary](../proofs/property_13/TRUSTBOUNDARY.md#case-analysis) |

**Soundness.** [P-shared.1](../proofs/property_7/TRUSTBOUNDARY.md#case-analysis) · Refuted at assignment scope. Under the Poseidon contracts, the assigned share, folded root and nullifier follow from acceptance, as do a positive limit and strict order for representable counters.

**Completeness.** [Q-shared.1](../proofs/property_13/TRUSTBOUNDARY.md#case-analysis) · Proved for every ideal assignment with the original inputs and assigned return under the Poseidon contracts.
