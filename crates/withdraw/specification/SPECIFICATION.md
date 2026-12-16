# Circuit specification for withdraw

- [Proposition list](PROPOSITIONS.md)
- [Specification decisions](SPEC_DECISIONS.md)
- [Build parameters](#5-build-parameters)
- [Public inputs](#6-public-inputs)
- [User-provided private inputs](#7-user-provided-private-inputs)
- [Circuit statement](#10-circuit-statement)
- [External verification requirements](#12-external-verification-requirements)
- [Original specification](https://rate-limiting-nullifier.github.io/rln-docs/rln.html)

## 1. Scope and provenance

This agent review maps the [owner’s formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md) to [the pinned withdraw entry](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/withdraw/src/main.nr#L3-L8). The [modeling assumptions](SPEC_DECISIONS.md#2-final-interpretations) are agent interpretations. D1 fixes Poseidon, D2 requires a canonical 160-bit Ethereum address and D3 separates commitment computation from payment binding.

## 2. Abstract

A withdrawal reveals the commitment to a private identity secret and names a public Ethereum recipient. Every admissible recipient and secret should yield the same commitment for that secret. The verifier must authenticate the public recipient and the registry must pay that recipient under its withdrawal rules.

[Assignment soundness](../proofs/property_3/TRUSTBOUNDARY.md#case-analysis) is refuted under the agent’s 160-bit address interpretation. Under the Poseidon contracts, the registered commitment follows for every address field. [Assignment completeness](../proofs/property_6/TRUSTBOUNDARY.md#case-analysis) holds for every ideal assignment under those contracts.

## 3. Notation and definitions

### 3.1 Arithmetic and representation

Let $`F=\mathbb F_p`$ for the BN254 scalar modulus

```math
p=21888242871839275222246405745257275088548364400416034343698204186575808495617.
```

Write $`[z]\in[0,p)`$ for the unique integer representative. Hashes, sums and products use field arithmetic. Comparisons use unsigned integers. Positions and offsets start at zero. Arrays flatten in ascending order and records in declaration order.

### 3.2 Poseidon

Decision D1 fixes $`H_k:F^k\to F`$ for $`k=1`$. Initialize the state to a zero capacity lane followed by the arguments in order. Apply the BN254 quintic permutation once and read lane zero. There is no byte packing or extra tag. Use the [fixed tables](https://github.com/noir-lang/poseidon/blob/5be402ab30b42eca62634a60725cdb3ba55a2482/src/poseidon/bn254/consts.nr#L13-L286) for width 2 with 56 partial rounds. The [arity convention](https://github.com/noir-lang/poseidon/blob/5be402ab30b42eca62634a60725cdb3ba55a2482/src/poseidon/bn254.nr#L16-L45) and [round schedule](https://github.com/noir-lang/poseidon/blob/5be402ab30b42eca62634a60725cdb3ba55a2482/src/poseidon/mod.nr#L49-L125) specify the following field operation.

For width $`t=k+1`$ and $`h`$ partial rounds, consume round constants in order. Add one vector, then perform four rounds of coordinatewise fifth powers, vector addition and right matrix multiplication. Use the ordinary MDS matrix for the first three and the pre-sparse matrix for the fourth. In partial round $`i`$, replace lane zero by its fifth power plus the next scalar constant. With this updated vector $`v`$ and sparse table $`B`$, use

```math
u=(2t-1)i,\qquad
v'_0=\sum_{j=0}^{t-1}v_j B_{u+j},\qquad
v'_j=v_j+v_0B_{u+t+j-1}\quad(1\le j\lt t).
```

Finish with three ordinary full rounds and a fourth with no constant addition. The table choice is an interoperability obligation. Execution of a generated hash alone does not establish agreement with this field definition.

## 4. Circuit constants

| Constant | Value and meaning | Source |
| --- | --- | --- |
| S-box | Exponent 5 and eight full rounds | [Permutation](https://github.com/noir-lang/poseidon/blob/5be402ab30b42eca62634a60725cdb3ba55a2482/src/poseidon/mod.nr#L49-L111) |

## 5. Build parameters

There are no adjustable circuit parameters.

<a name="compatibility-patches"></a>

**Compatibility patches.** Local dependency routing and hash imports, and discarded hint reads are documented in the following diffs. [Manifest](../patches/Nargo.toml.diff) · [Import](../patches/src/main.diff) · [Poseidon](../../../external/poseidon/patches/src/poseidon/mod.diff)

## 6. Public inputs

[Noir ABI](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/withdraw/src/main.nr#L3-L7) · Two fields in public order, including the returned field.

| Argument position | Offsets in $x$ | Name and type | Meaning |
| --- | --- | --- | --- |
| 1 | 0 | `_address: Field` | Recipient A |
| Return | 1 | `Field` | Identity commitment C |

## 7. User-provided private inputs

The table's $y$ denotes the ABI witness $`w`$. Internal execution choices extend it.

| Argument position | Offsets in $y$ | Name and type | Meaning |
| --- | --- | --- | --- |
| 0 | 0 | `identity_secret: Field` | Secret s |

## 8. Auxiliary variables

| Quantity | Definition and domain | Used in |
| --- | --- | --- |
| $`c`$ | $`H_1(s)`$ in [the field](#32-poseidon) | Public return |

## 9. Formal relation

[Generated main](../transpile_lampe/withdraw-0.0.0/Extracted/Main.lean#L10-L12) · [Environment](../transpile_lampe/withdraw-0.0.0/Extracted.lean)

The ideal relation $`S`$ is the conjunction of the P predicates below on the original assignments. For the independent implementation relation, a trace $`t`$ is a derivation of the generated main call with empty generics under Lampe `Omni` on BN254, from the empty state with the ABI arguments in §6 and §7. Its postcondition requires a successful result equal to the assigned return, with an internal final state. A trace includes branches for all fresh addresses and the chosen hint evidence. Subscript $`t`$ denotes the corresponding intermediate value in each branch.

```math
R(x,w)\iff\exists t,\;\mathrm{Run}(x,w,t).
```

Soundness requires every successful assignment to meet the intended clauses. Completeness requires a successful execution on the very same inputs and assigned return.

## 10. Circuit statement

```math
x=(A,C)\in F^2,\qquad w=(s)\in F.
```

### 10.1 Recipient encoding

[Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L106-L107) · D2

[P1.1](../proofs/property_1/TRUSTBOUNDARY.md#case-analysis) The public field 2¹⁶⁰ is accepted despite the canonical-address interpretation.

<a name="p-1"></a>

**Soundness predicate $`P_1`$.**

```math
P_1(x,w)\iff 0\le [A]\lt 2^{160}.
```

<a name="q-1"></a>

**Completeness predicate $`Q_1`$.** Supply exactly the public field to the call. A valid recipient needs no conversion.

```math
Q_1(x,w,t)\iff A_t=A\land [A_t]\lt 2^{160}.
```

### 10.2 Identity commitment

[Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L103-L110) · D1 and D3

[P2.1](../proofs/property_2/TRUSTBOUNDARY.md#case-analysis) The returned digest is independent of the address under the one-input contract.

<a name="p-2"></a>

**Soundness predicate $`P_2`$.**

```math
P_2(x,w)\iff C=H_1(s).
```

<a name="q-2"></a>

**Completeness predicate $`Q_2`$.** The one-input hash returns the registered commitment for any admissible address.

```math
Q_2(x,w,t)\iff c_t=H_1(s)\land C=c_t.
```

### 10.3 Combined circuit predicate

| Predicate | Definition |
| --- | --- |
| $`P_1`$ | [Recipient encoding · soundness](#p-1) |
| $`Q_1`$ | [Recipient encoding · completeness](#q-1) |
| $`P_2`$ | [Identity commitment · soundness](#p-2) |
| $`Q_2`$ | [Identity commitment · completeness](#q-2) |

**Soundness.** For every assignment in §10 the goals are

```math
R(x,w)\Rightarrow\bigwedge_{i=1}^{2} P_i(x,w)\Rightarrow S(x,w).
```

**Completeness.** Let $`G`$ require common inputs, successful subcalls, correct heap threading and the exact ABI return in one candidate execution. Include all indexing, bit decomposition, arithmetic and assertion guards. Local existential outputs from separate calls cannot substitute for one compatible execution.

```math
\begin{aligned}
Q(x,w,t)&\iff G(x,w,t)\land\bigwedge_{i=1}^{2} Q_i(x,w,t),\\
S(x,w)&\Rightarrow\exists t,\;Q(x,w,t),\\
Q(x,w,t)&\Rightarrow\mathrm{Run}(x,w,t).
\end{aligned}
```

The two intended implications quantify over the same ABI assignment.

```math
\forall x,w,\quad R(x,w)\Rightarrow S(x,w),\qquad
\forall x,w,\quad S(x,w)\Rightarrow R(x,w).
```

| Direction | Requirement | Established result and limits |
| --- | --- | --- |
| Soundness | $`R\Rightarrow S`$ | [P-shared.1](../proofs/property_3/TRUSTBOUNDARY.md#case-analysis) · Refuted at assignment scope under D2. Under the Poseidon contracts, the registered commitment follows for every address field. |
| Completeness | $`S\Rightarrow R`$ | [Q-shared.1](../proofs/property_6/TRUSTBOUNDARY.md#case-analysis) · Proved for every ideal assignment with the original inputs and assigned return under the Poseidon contracts. |

The [limits](SPEC_DECISIONS.md#3-results-and-limits) distinguish the original inputs from their converted values. The [hash contract](../../../shared_proof_support/Contracts.lean#L16-L25) requires agreement with §3.2 and preservation of caller values on every heap.

## 11. Subcircuits and gadget contracts

| Callable | Inputs and caller hypotheses | Guarantee on success |
| --- | --- | --- |
| [Poseidon](https://github.com/noir-lang/poseidon/blob/5be402ab30b42eca62634a60725cdb3ba55a2482/src/poseidon/bn254.nr#L16-L45) | Exactly k field elements, with matching tables. Require a successful call for each vector. | [Specified lane](#32-poseidon) for every result. The bridge to the mathematical permutation requires proof. |

## 12. External verification requirements

| Responsible component | Check and point of enforcement | Source |
| --- | --- | --- |
| Proof verifier | Verify with the exact recipient and commitment as public data. | [Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L99-L110) · D3 |
| Registry | Check registration and withdrawal eligibility, enforce the lock and pay the authenticated recipient. | [Registry](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/smart_contract.md#L44-L56) · D3 |

The repository has no application verifier. These integration requirements are outside the checked entry.
