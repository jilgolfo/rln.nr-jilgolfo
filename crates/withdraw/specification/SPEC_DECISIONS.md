# Specification decisions for withdraw

[Circuit specification](SPECIFICATION.md) · [Proposition list](PROPOSITIONS.md)

## 1. Coverage

The [formal RLN specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md) supplies the intended relation. The numbered decisions below are agent modeling assumptions for the [pinned entry](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/withdraw/src/main.nr#L3-L8).

| Requirement | Clause or restriction | Basis |
| --- | --- | --- |
| Domains | All scalar slots use canonical BN254 representatives. Secret sampling is outside the relation. | [Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L103-L107) and D1 |
| Hash convention | Fixed arities, round constants, capacity and output lane. | D1 |
| Recipient domain | One public address field with an intended canonical Ethereum encoding. | [Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L106-L107) and D2 |
| [P1](SPECIFICATION.md#p-1) | The supplied field denotes a 160-bit address. | D2 |
| [P2](SPECIFICATION.md#p-2) | Return the one-input identity commitment regardless of the address. | [Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L103-L110) and D1, D3 |
| Integration | Verification must bind the public recipient and the payout. | D3 and [Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L99-L107) |
| Composition | Same assignments and output order in all clauses. Every Q realizes its matching P in one execution. | [Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L103-L110) |

## 2. Final interpretations

| ID | Requirement | Adopted interpretation and basis | Effect on scope |
| --- | --- | --- | --- |
| D1 | Poseidon parameters | Use the fixed functions of §3.2 and require compatibility with the owner’s hash. [Hash reference](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L38-L39) | Outputs using a different parameter set are excluded. |
| D2 | Recipient representation | Require a canonical 20-byte address. Zero is representable. Any payment policy is external. [Recipient](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L106-L107) · [Address format](https://ethereum.org/en/developers/docs/accounts/) | Field representatives at least 2¹⁶⁰ are excluded. |
| D3 | Payment binding | Preserve the registered commitment. Require an authenticated public recipient and payment to that same recipient in §12. [Withdrawal](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L99-L110) | No address-dependent change to registered commitments. |

## 3. Results and limits

| Proposition | Requirement | Established result or limit | Case analysis |
| --- | --- | --- | --- |
| P1.1 | $`R(x,w)\Rightarrow [A]\lt2^{160}`$ | The public field 2¹⁶⁰ is accepted despite the canonical-address interpretation. | [Trust boundary](../proofs/property_1/TRUSTBOUNDARY.md#case-analysis) |
| P2.1 | $`R(x,w)\Rightarrow C=H_1(s)`$ | The returned digest is independent of the address under the one-input contract. | [Trust boundary](../proofs/property_2/TRUSTBOUNDARY.md#case-analysis) |
| P-shared.1 | $`R(x,w)\Rightarrow S(x,w)`$ | The recipient bound fails. The secret-only commitment remains conditional on the hash contract. | [Trust boundary](../proofs/property_3/TRUSTBOUNDARY.md#case-analysis) |
| Q1.1 | $`S(x,w)\Rightarrow \exists t,\ A_t=A,\ [A_t]\lt2^{160}`$ | The unchanged recipient is a valid argument. | [Trust boundary](../proofs/property_4/TRUSTBOUNDARY.md#case-analysis) |
| Q2.1 | $`S(x,w)\Rightarrow \exists t,\ c_t=H_1(s)=C`$ | The exact digest is realizable under the one-input contract. | [Trust boundary](../proofs/property_5/TRUSTBOUNDARY.md#case-analysis) |
| Q-shared.1 | $`S(x,w)\Rightarrow R(x,w)`$ | One execution realizes the original assignment under the one-input contract. | [Trust boundary](../proofs/property_6/TRUSTBOUNDARY.md#case-analysis) |

**Soundness.** [P-shared.1](../proofs/property_3/TRUSTBOUNDARY.md#case-analysis) · Refuted at assignment scope under D2. Under the Poseidon contracts, the registered commitment follows for every address field.

**Completeness.** [Q-shared.1](../proofs/property_6/TRUSTBOUNDARY.md#case-analysis) · Proved for every ideal assignment with the original inputs and assigned return under the Poseidon contracts.
