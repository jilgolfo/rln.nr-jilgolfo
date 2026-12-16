# Circuit specification for signal

- [Proposition list](PROPOSITIONS.md)
- [Specification decisions](SPEC_DECISIONS.md)
- [Build parameters](#5-build-parameters)
- [Public inputs](#6-public-inputs)
- [User-provided private inputs](#7-user-provided-private-inputs)
- [Circuit statement](#10-circuit-statement)
- [External verification requirements](#12-external-verification-requirements)
- [Original specification](https://rate-limiting-nullifier.github.io/rln-docs/rln.html)

## 1. Scope and provenance

This agent review maps the [owner’s formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md) to [the pinned signal entry](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/main.nr#L15-L42). The [modeling assumptions](SPEC_DECISIONS.md#2-final-interpretations) are agent interpretations. D1 fixes Poseidon, D2 fixes depth and width, D3 fixes the counter convention and D4 defines contextual checks.

## 2. Abstract

A valid signal opens a rate commitment on a binary membership path. Its message counter must fit below the committed limit. The secret and the slope derived from the epoch context and counter determine the returned share and nullifier. The same path determines the returned root. Every such assignment should run successfully. The application must authenticate the root, signal and epoch context and handle repeated nullifiers.

[Assignment soundness](../proofs/property_7/TRUSTBOUNDARY.md#case-analysis) is refuted. Under the Poseidon contracts, the assigned share, folded root and nullifier follow from acceptance, as do a positive limit and strict order for representable counters. [Assignment completeness](../proofs/property_13/TRUSTBOUNDARY.md#case-analysis) holds for every ideal assignment under those contracts.

## 3. Notation and definitions

### 3.1 Arithmetic and representation

Let $`F=\mathbb F_p`$ for the BN254 scalar modulus

```math
p=21888242871839275222246405745257275088548364400416034343698204186575808495617.
```

Write $`[z]\in[0,p)`$ for the unique integer representative. Hashes, sums and products use field arithmetic. Comparisons use unsigned integers. Positions and offsets start at zero. Arrays flatten in ascending order and records in declaration order.

### 3.2 Poseidon

Decision D1 fixes $`H_k:F^k\to F`$ for $`k=1,2,3`$. Initialize the state to a zero capacity lane followed by the arguments in order. Apply the BN254 quintic permutation once and read lane zero. There is no byte packing or extra tag. Use the [fixed tables](https://github.com/noir-lang/poseidon/blob/5be402ab30b42eca62634a60725cdb3ba55a2482/src/poseidon/bn254/consts.nr#L13-L701) for widths 2, 3 and 4 with 56, 57 and 56 partial rounds respectively. The [arity convention](https://github.com/noir-lang/poseidon/blob/5be402ab30b42eca62634a60725cdb3ba55a2482/src/poseidon/bn254.nr#L16-L45) and [round schedule](https://github.com/noir-lang/poseidon/blob/5be402ab30b42eca62634a60725cdb3ba55a2482/src/poseidon/mod.nr#L49-L125) specify the following field operation.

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
| `DEPTH` | 16 binary levels | [Declaration](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/main.nr#L7) |

## 5. Build parameters

The single admissible specialization is $`\theta=(D,B)\in\Theta=\{(16,32)\}`$. Suppress this fixed subscript in the formulas below.

| Source name and symbol | Type and values | Effect |
| --- | --- | --- |
| `DEPTH`, $`D`$ | `u32`, 16 | [Both arrays](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/main.nr#L15-L23) |
| `LIMIT_BIT_SIZE`, $`B`$ | 32 bits, fixed by D2 | [Comparison width](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/utils.nr#L19-L24) |

<a name="compatibility-patches"></a>

**Compatibility patches.** Local dependency routing and hash imports, Boolean index widening, and discarded hint reads are documented in the following diffs. [Manifest](../patches/Nargo.toml.diff) · [Import](../patches/src/main.diff) · [Index width](../patches/src/utils.diff) · [Poseidon](../../../external/poseidon/patches/src/poseidon/mod.diff)

## 6. Public inputs

[Noir ABI](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/main.nr#L7-L23) · Five fields in public order, including the returned record.

| Argument position | Offsets in $x$ | Name and type | Meaning |
| --- | --- | --- | --- |
| 5 | 0 | `x: Field` | Signal digest X |
| 6 | 1 | `external_nullifier: Field` | Epoch and application digest E |
| Return | 2–4 | `Output` | `y`, `root`, `nullifier` as fields Y, Rₒ, N |

## 7. User-provided private inputs

The table's $y$ denotes the ABI witness $`w`$. Internal execution choices extend it.

| Argument position | Offsets in $y$ | Name and type | Meaning |
| --- | --- | --- | --- |
| 0 | 0 | `identity_secret: Field` | Secret s |
| 1 | 1 | `user_message_limit: Field` | Limit L |
| 2 | 2 | `message_id: Field` | Counter j |
| 3 | 3–18 | `siblings: [Field; 16]` | Siblings z from leaf upward |
| 4 | 19–34 | `path_indices: [Field; 16]` | Directions b from leaf upward |

## 8. Auxiliary variables

| Quantity | Definition and domain | Used in |
| --- | --- | --- |
| $`c`$ | $`H_1(s)`$ in [the field](#32-poseidon) | Rate commitment |
| $`r_0`$ | $`H_2(c,L)`$ | Leaf |
| $`r_{i+1}`$ | $`H_2(r_i,z_i)`$ for zero, $`H_2(z_i,r_i)`$ for one | Root after D levels |
| $`a`$ | $`H_3(s,E,j)`$ | Share and nullifier |

For a nonbinary direction define the auxiliary fold to select the zero order. P2 separately excludes all such directions.

## 9. Formal relation

[Generated main](../transpile_lampe/signal-0.0.0/Extracted/Main.lean#L12-L21) · [Environment](../transpile_lampe/signal-0.0.0/Extracted.lean)

The ideal relation $`S`$ is the conjunction of the P predicates below on the original assignments. For the independent implementation relation, a trace $`t`$ is a derivation of the generated main call with empty generics under Lampe `Omni` on BN254, from the empty state with the ABI arguments in §6 and §7. Its postcondition requires a successful result equal to the assigned return, with an internal final state. A trace includes branches for all fresh addresses and the chosen hint evidence. Subscript $`t`$ denotes the corresponding intermediate value in each branch.

```math
R(x,w)\iff\exists t,\;\mathrm{Run}(x,w,t).
```

Soundness requires every successful assignment to meet the intended clauses. Completeness requires a successful execution on the very same inputs and assigned return.

## 10. Circuit statement

```math
x=(X,E,Y,R_o,N)\in F^5,\qquad w=(s,L,j,z,b)\in F^3\times F^{16}\times F^{16}.
```

### 10.1 Counter range

[Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L43-L57) · D2 and D3

[P1.1](../proofs/property_1/TRUSTBOUNDARY.md#case-analysis) The ID can equal 2³² with limit one. Order follows for a representable ID under the hash contracts. [P1.2](../proofs/property_2/TRUSTBOUNDARY.md#case-analysis) The limit can equal 2³² + 1. Its positivity follows under the hash contracts.

<a name="p-1"></a>

**Soundness predicate $`P_1`$.**

```math
P_1(x,w)\iff 0\le [j]\lt [L]\lt 2^{32}.
```

<a name="q-1"></a>

**Completeness predicate $`Q_1`$.** The unsigned casts preserve both integers and the assertion succeeds.

```math
Q_1(x,w,t)\iff j_t=[j]\ \land\ L_t=[L]\ \land\ j_t\lt L_t.
```

### 10.2 Binary path

[Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L29-L32)

[P2.1](../proofs/property_3/TRUSTBOUNDARY.md#case-analysis) Every direction can equal two. The computed order depends only on equality to one.

<a name="p-2"></a>

**Soundness predicate $`P_2`$.**

```math
P_2(x,w)\iff \forall i\lt D,\quad b_i\in\{0,1\}.
```

<a name="q-2"></a>

**Completeness predicate $`Q_2`$.** The selected integer index equals the supplied direction at every level.

```math
Q_2(x,w,t)\iff \forall i\lt D,\quad d_{t,i}=[b_i]\in\{0,1\}.
```

### 10.3 Membership root

[Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L86-L89) · D1

[P3.1](../proofs/property_4/TRUSTBOUNDARY.md#case-analysis) The rate commitment and all sixteen ordered hashes determine the returned root under the hash contracts.

<a name="p-3"></a>

**Soundness predicate $`P_3`$.**

```math
P_3(x,w)\iff R_o=r_D.
```

<a name="q-3"></a>

**Completeness predicate $`Q_3`$.** The commitment calls and all ordered node calls produce the specified values.

```math
Q_3(x,w,t)\iff c_t=c\land r_{t,0}=r_0\land (\forall i\lt D,\ r_{t,i+1}=r_{i+1})\land R_o=r_{t,D}.
```

### 10.4 Polynomial share

[Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L92-L95) · D1

[P4.1](../proofs/property_5/TRUSTBOUNDARY.md#case-analysis) The share uses the slope from the original counter under the hash contracts.

<a name="p-4"></a>

**Soundness predicate $`P_4`$.**

```math
P_4(x,w)\iff Y=s+aX.
```

<a name="q-4"></a>

**Completeness predicate $`Q_4`$.** The three-input hash returns the slope and the field operations return the assigned share.

```math
Q_4(x,w,t)\iff a_t=a\land Y=s+a_t X.
```

### 10.5 Internal nullifier

[Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L93-L95) · D1

[P5.1](../proofs/property_6/TRUSTBOUNDARY.md#case-analysis) The nullifier hashes that slope under the hash contracts.

<a name="p-5"></a>

**Soundness predicate $`P_5`$.**

```math
P_5(x,w)\iff N=H_1(a).
```

<a name="q-5"></a>

**Completeness predicate $`Q_5`$.** The last hash uses the very same slope and returns the assigned nullifier.

```math
Q_5(x,w,t)\iff N=H_1(a_t)\land a_t=a.
```

### 10.6 Combined circuit predicate

| Predicate | Definition |
| --- | --- |
| $`P_1`$ | [Counter range · soundness](#p-1) |
| $`Q_1`$ | [Counter range · completeness](#q-1) |
| $`P_2`$ | [Binary path · soundness](#p-2) |
| $`Q_2`$ | [Binary path · completeness](#q-2) |
| $`P_3`$ | [Membership root · soundness](#p-3) |
| $`Q_3`$ | [Membership root · completeness](#q-3) |
| $`P_4`$ | [Polynomial share · soundness](#p-4) |
| $`Q_4`$ | [Polynomial share · completeness](#q-4) |
| $`P_5`$ | [Internal nullifier · soundness](#p-5) |
| $`Q_5`$ | [Internal nullifier · completeness](#q-5) |

**Soundness.** For every assignment in §10 the goals are

```math
R(x,w)\Rightarrow\bigwedge_{i=1}^{5} P_i(x,w)\Rightarrow S(x,w).
```

**Completeness.** Let $`G`$ require common inputs, successful subcalls, correct heap threading and the exact ABI return in one candidate execution. Include all indexing, bit decomposition, arithmetic and assertion guards. Local existential outputs from separate calls cannot substitute for one compatible execution.

```math
\begin{aligned}
Q(x,w,t)&\iff G(x,w,t)\land\bigwedge_{i=1}^{5} Q_i(x,w,t),\\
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
| Soundness | $`R\Rightarrow S`$ | [P-shared.1](../proofs/property_7/TRUSTBOUNDARY.md#case-analysis) · Refuted at assignment scope. Under the Poseidon contracts, the assigned share, folded root and nullifier follow from acceptance, as do a positive limit and strict order for representable counters. |
| Completeness | $`S\Rightarrow R`$ | [Q-shared.1](../proofs/property_13/TRUSTBOUNDARY.md#case-analysis) · Proved for every ideal assignment with the original inputs and assigned return under the Poseidon contracts. |

The [limits](SPEC_DECISIONS.md#3-results-and-limits) distinguish the original inputs from their converted values. The [hash contract](../../../shared_proof_support/Contracts.lean#L16-L25) requires agreement with §3.2 and preservation of caller values on every heap.

## 11. Subcircuits and gadget contracts

| Callable | Inputs and caller hypotheses | Guarantee on success |
| --- | --- | --- |
| [Poseidon](https://github.com/noir-lang/poseidon/blob/5be402ab30b42eca62634a60725cdb3ba55a2482/src/poseidon/bn254.nr#L16-L45) | Exactly k field elements, with matching tables. Require a successful call for each vector. | [Specified lane](#32-poseidon) for every result. The bridge to the mathematical permutation requires proof. |
| [Root](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/utils.nr#L5-L17) | Leaf, directions and siblings. For completeness use [binary indices](#q-2) and 16 successful two-input calls. | [Folded root](#p-3). Direction validity remains a separate obligation. |
| [Comparison](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/utils.nr#L19-L24) | Two original fields. [In-range operands](#q-1) must pass. | Strict order after conversion. [Original bounds](#p-1) require separate evidence. |

## 12. External verification requirements

| Responsible component | Check and point of enforcement | Source |
| --- | --- | --- |
| Signal verifier | At acceptance compare X and E against the actual signal and current epoch and application digests. | [Formal specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md#L76-L78) · [Context](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/rln_in_details.md#L70-L72) |
| Membership client | Compare the root to an authorized registry tree with removals applied. | [Registry](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/smart_contract.md#L54-L56) |
| Protocol client | Track repeated nullifiers and distinct shares in context before slashing. | [Signaling](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/rln_in_details.md#L72-L76) |

The repository has no application verifier. These integration requirements are outside the checked entry.
