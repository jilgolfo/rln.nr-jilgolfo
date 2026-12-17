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

This agent review derives requirements for [the pinned entry](../src/main.nr#L15-L42) from the supplied [RLN specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md). [D1](SPEC_DECISIONS.md#2-final-interpretations) is an agent modeling assumption. Treat the original ID and limit as unsigned 32-bit values. The [reference](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L46-L57) requires a range check and [the helper](../src/utils.nr#L19-L24) selects the width.

## 2. Abstract

Signaling should demonstrate a binary membership path for a secret and message limit, and an unsigned counter strictly below that limit. The returned share and nullifier must use the same secret, epoch context and counter. Every valid assignment should yield the specified share, root and nullifier together. The verifier must check the signal coordinate, epoch context and accepted root.

**Soundness.** [P-shared.1](../proofs/property_6/TRUSTBOUNDARY.md#case-analysis) is refuted. The original ID, limit and direction encodings can violate the requirements. Under `Hashes` the ID residue is below the original limit, an equivalent binary path exists, binary inputs yield the specified root and both share and nullifier are exact.

**Completeness.** [Q-shared.1](../proofs/property_12/TRUSTBOUNDARY.md#case-analysis) holds conditionally. All assignments with a strictly ordered 32-bit counter and limit, binary directions and the specified outputs at depth 16 have an accepting execution under `Hashes`.

## 3. Notation and definitions

### 3.1 Arithmetic and representation

Use the BN254 scalar field $`F`$ of order 21888242871839275222246405745257275088548364400416034343698204186575808495617. Write $`[v]`$ for the least nonnegative representative and $`[v]_{32}`$ for its residue modulo $`2^{32}`$. Arithmetic is in the field except for bounds and indices. Number arguments and flattened coordinates from zero, in declaration order. The original source is pinned in the [build record](../../../build-parameters.json).

### 3.2 Poseidon

For $`k\in\{1,2,3\}`$, $`H_k:F^k\to F`$ initializes the state with a zero followed by the ordered field elements, applies the [BN254 x⁵ permutation](../../../external/poseidon/src/poseidon/mod.nr#L49-L112) with [width-specific constants](../../../external/poseidon/src/poseidon/bn254/consts.nr#L8-L1244), and takes lane zero. There is no byte encoding or extra tag. This fixes the [reference Poseidon](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L39) convention. Agreement with the reference implementation is a separate obligation.

### 3.3 Membership

Let B mean every direction is binary. Index zero is adjacent to the leaf. The first hash operand is the current node for direction zero and its sibling for direction one. Define the root only on binary paths.

```math
z_0=H_2(H_1(s),L),\quad M(v,b,0)=H_2(v,b),\quad M(v,b,1)=H_2(b,v),\quad z_{i+1}=M(z_i,b_i,[d_i]).
```

## 4. Circuit constants

| Constant | Value and meaning | Source |
| --- | --- | --- |
| Poseidon | Eight full rounds. Widths 2, 3 and 4 use 56, 57 and 56 partial rounds respectively. | [Parameters](../../../external/poseidon/src/poseidon/bn254/consts.nr#L13-L1244) |
| Integer width | 32 bits for the counter and limit | [Comparison](../src/utils.nr#L19-L24) |

## 5. Build parameters

The sole specialization is $`\theta=16,\ \Theta=\{16\}`$. All formulas below use it.

| Source name and symbol | Type and values | Effect |
| --- | --- | --- |
| `DEPTH` | `u32`, 16 | [Path lengths](../src/main.nr#L7-L22) and fold iterations |

<a name="compatibility-patches"></a>

**Compatibility patches.** The entry imports the isolated Poseidon dependency. Both Boolean-derived array indices use u32. The library keeps the reachable BN254 widths, replacing discarded witness hints by their operand reads. See [translation limits](../transpile_lampe/TRUSTBOUNDARY.md).

 [Manifest](../patches/Nargo.toml.diff) · [Entry](../patches/src/main.diff) · [Indices](../patches/src/utils.diff) · [Shared library](../../../external/poseidon/patches/src/lib.diff) · [Permutation](../../../external/poseidon/patches/src/poseidon/mod.diff) · [Hashes](../../../external/poseidon/patches/src/poseidon/bn254.diff) · [Widths](../../../external/poseidon/patches/src/poseidon/bn254/perm.diff) · [Constants](../../../external/poseidon/patches/src/poseidon/bn254/consts.diff)

## 6. Public inputs

[ABI](../src/main.nr#L15-L23) with five public field coordinates including the return.

| Argument position | Offsets in $`x`$ | Name and type | Meaning |
| --- | --- | --- | --- |
| 5 | 0 | `x: Field` | Signal coordinate u |
| 6 | 1 | `external_nullifier: Field` | Epoch context e |
| Return | 2–4 | `Output` | `y`, `root`, `nullifier` in order, all fields |

## 7. User-provided private inputs

The offsets refer to the private ABI vector w. Internal choices extend these 35 fields, with each array read from index zero through 15.

| Argument position | Offsets in $`w`$ | Name and type | Meaning |
| --- | --- | --- | --- |
| 0 | 0 | `identity_secret: Field` | Secret s |
| 1 | 1 | `user_message_limit: Field` | Limit L |
| 2 | 2 | `message_id: Field` | Counter m |
| 3 | 3–18 | `siblings: [Field; 16]` | Sibling vector b |
| 4 | 19–34 | `path_indices: [Field; 16]` | Directions d |

## 8. Auxiliary variables

| Quantity | Definition and domain | Used in |
| --- | --- | --- |
| t | Internal execution, including fresh references and checked bit decompositions | [Success](../../../shared_proof_support/satisfiability/Returns.lean#L8-L15) |
| a | $`H_3(s,e,m)`$ in F | [Share and nullifier](../src/main.nr#L34-L39) |
| j, z | Integer selector and field accumulator at each level | [Fold](../src/utils.nr#L5-L17) |

## 9. Formal relation

The intended relation S is the conjunction of the original-input predicates below. Define R independently by the [generated entry](../transpile_lampe/signal-0.0.0/Extracted/Main.lean#L12-L21) and [successful return](../../../shared_proof_support/satisfiability/Returns.lean#L8-L54). A trace t includes the execution derivation, with a matching final state for each fresh allocation choice. Run requires the stated ABI arguments, empty starting heap, empty generics, all checks successful and exactly the assigned return.

```math
R(x,w)\iff\exists t,\;\mathrm{Run}(x,w,t).
```

## 10. Circuit statement

```math
x=(u,e,y,r,n)\in X=F^5,\qquad w=(s,L,m,b,d)\in W=F^3\times F^{16}\times F^{16}.
```

### 10.1 Counter range

[Reference](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L46-L57). Both original representatives must fit. Use their exact unsigned encodings for the comparison.

[F1 · P1.1 refuted](../proofs/property_1/TRUSTBOUNDARY.md#case-analysis). At limit one the prover can supply ID $`2^{32}`$ and obtain another nullifier for the same root. The limit can also exceed 32 bits.

<a name="p-1"></a>

**Soundness predicate $`P_1`$.**

```math
P_1(x,w)\iff 0\le [m]\lt [L]\lt 2^{32}.
```

<a name="q-1"></a>

**Completeness predicate $`Q_1`$.**

```math
Q_1(x,w,t)\iff [m]_{32}=[m]\land [L]_{32}=[L]\land [m]_{32}\lt [L]_{32}.
```

### 10.2 Binary path

[Reference](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L29-L32). The supplied direction itself is a bit. The selector in the fold must equal it.

[F2 · P2.1 refuted](../proofs/property_2/TRUSTBOUNDARY.md#case-analysis). A direction of two gives the zero branch. A binary path exists for the same leaf, siblings and root under `Hashes`.

<a name="p-2"></a>

**Soundness predicate $`P_2`$.**

```math
P_2(x,w)\iff \forall i\lt16,\ d_i\in\{0,1\}.
```

<a name="q-2"></a>

**Completeness predicate $`Q_2`$.**

```math
Q_2(x,w,t)\iff \forall i\lt16,\ j_i(t)=[d_i]\land j_i(t)\in\{0,1\}.
```

### 10.3 Rate commitment and root

[Reference](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L85-L89). For a binary path, the registered leaf and all ordered parent hashes must yield the returned root.

<a name="p-3"></a>

**Soundness predicate $`P_3`$.**

```math
P_3(x,w)\iff B(d)\Rightarrow r=z_{16}.
```

<a name="q-3"></a>

**Completeness predicate $`Q_3`$.**

```math
Q_3(x,w,t)\iff z_0(t)=H_2(H_1(s),L)\land (\forall i\lt16,\ z_{i+1}(t)=M(z_i(t),b_i,j_i(t)))\land z_{16}(t)=r.
```

### 10.4 Share

[Reference](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L92-L95). Use the full ID in the slope, even though the comparison has an integer width.

<a name="p-4"></a>

**Soundness predicate $`P_4`$.**

```math
P_4(x,w)\iff y=s+H_3(s,e,m)u.
```

<a name="q-4"></a>

**Completeness predicate $`Q_4`$.**

```math
Q_4(x,w,t)\iff a(t)=H_3(s,e,m)\land y=s+a(t)u.
```

### 10.5 Nullifier

[Reference](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L92-L95). Hash the same slope used for the share.

<a name="p-5"></a>

**Soundness predicate $`P_5`$.**

```math
P_5(x,w)\iff n=H_1(H_3(s,e,m)).
```

<a name="q-5"></a>

**Completeness predicate $`Q_5`$.**

```math
Q_5(x,w,t)\iff n=H_1(a(t)).
```

### 10.6 Combined circuit predicate

| Predicate | Definition |
| --- | --- |
| $`P_1(x,w)`$ | [Counter range · soundness](#p-1) |
| $`Q_1(x,w,t)`$ | [Counter range · completeness](#q-1) |
| $`P_2(x,w)`$ | [Binary path · soundness](#p-2) |
| $`Q_2(x,w,t)`$ | [Binary path · completeness](#q-2) |
| $`P_3(x,w)`$ | [Rate commitment and root · soundness](#p-3) |
| $`Q_3(x,w,t)`$ | [Rate commitment and root · completeness](#q-3) |
| $`P_4(x,w)`$ | [Share · soundness](#p-4) |
| $`Q_4(x,w,t)`$ | [Share · completeness](#q-4) |
| $`P_5(x,w)`$ | [Nullifier · soundness](#p-5) |
| $`Q_5(x,w,t)`$ | [Nullifier · completeness](#q-5) |

**Soundness.** Every successful execution should imply the full conjunction. No encoding premise restricts the ABI.

```math
R(x,w)\Rightarrow\bigwedge_{i=1}^{5}P_i(x,w)\iff S(x,w).
```

```math
\forall x\in X,\;\forall w\in W,\quad R(x,w)\Rightarrow S(x,w).
```

**Completeness.** G requires shared operands, consistent state transitions, all index and arithmetic guards, successful hash calls and the exact return in ABI order. Local steps must compose in one execution. The [propositions](PROPOSITIONS.md) distinguish local constructions from the complete execution.

```math
Q(x,w,t)\iff G(x,w,t)\land\bigwedge_{i=1}^{5}Q_i(x,w,t).
```

```math
S(x,w)\Rightarrow\exists t,\;Q(x,w,t),\qquad \forall t,\;Q(x,w,t)\Rightarrow\mathrm{Run}(x,w,t).
```

```math
\forall x\in X,\;\forall w\in W,\quad S(x,w)\Rightarrow R(x,w).
```

| Direction | Requirement | Established result and limits |
| --- | --- | --- |
| Soundness | $`R\Rightarrow S`$ | [P-shared.1](../proofs/property_6/TRUSTBOUNDARY.md#case-analysis) refuted. The original ID, limit and direction encodings can violate the requirements. Under `Hashes` the ID residue is below the original limit, an equivalent binary path exists, binary inputs yield the specified root and both share and nullifier are exact. |
| Completeness | $`S\Rightarrow R`$ | [Q-shared.1](../proofs/property_12/TRUSTBOUNDARY.md#case-analysis) conditional. All assignments with a strictly ordered 32-bit counter and limit, binary directions and the specified outputs at depth 16 have an accepting execution under `Hashes`. |

[Limits](SPEC_DECISIONS.md#3-results-and-limits) · [Primitive premise](../../../shared_proof_support/Hashes.lean#L10-L22). The premise requires total, correct calls at the used arities, preserving the live accumulator at the pair hash.

## 11. Subcircuits and gadget contracts

| Callable | Inputs and caller hypotheses | Guarantee on success |
| --- | --- | --- |
| [Poseidon](../../../external/poseidon/src/poseidon/bn254.nr#L15-L43) | Ordered fields, fixed arity. Require a terminating computation for each input. | [Exact digest](#32-poseidon) |
| [less_than](../src/utils.nr#L19-L24) | Valid representatives with strict order must pass. | [Unsigned comparison](#p-1) requires a separate original-width argument. |
| [compute_merkle_root](../src/utils.nr#L5-L17) | Binary path with 16 siblings. Each ordered hash must return. | [Final root](#p-3) |

## 12. External verification requirements

No implementing caller is present. These integration requirements are outside the entry proof.

| Responsible component | Check and point of enforcement | Source |
| --- | --- | --- |
| Verifier | At acceptance bind coordinate to the signal and context to epoch and application, in that order. | [Public inputs](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L76-L78) |
| Client nodes | Build the rate tree from registrations, remove departed users and check the returned root against recognized roots. | [Registry events](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/smart_contract.md#L35-L56) |
| Application | Track repeated nullifiers in context and require distinct signal coordinates for interpolation. | [Signaling](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/rln_in_details.md#L39-L49) |
| User | Generate the secret randomly before use. Randomness is a sampling requirement. | [Secret](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L70) |
