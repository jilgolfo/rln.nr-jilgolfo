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

This agent review derives requirements for [the pinned entry](../src/main.nr#L3-L8) from the supplied [RLN specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md). [D1](SPEC_DECISIONS.md#2-final-interpretations) is an agent modeling assumption. Interpret the [Ethereum address](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L99-L110) as a canonical unsigned 20-byte value, including zero. The reference gives a field type without an explicit bound.

## 2. Abstract

Withdrawal should return the commitment of the private secret for a canonically encoded recipient. Every such recipient and secret must admit the same commitment for that secret. The registry must bind the proof to the payout recipient and verify registration before transferring funds.

**Soundness.** [P-shared.1](../proofs/property_3/TRUSTBOUNDARY.md#case-analysis) is refuted. The recipient can be any field element. Under `Unary` the returned commitment is exactly the secret digest. Address substitution in the relation holds without the hash premise.

**Completeness.** [Q-shared.1](../proofs/property_6/TRUSTBOUNDARY.md#case-analysis) holds conditionally. All assignments with a canonical 160-bit address and the specified secret commitment have an accepting execution under `Unary`.

## 3. Notation and definitions

### 3.1 Arithmetic and representation

Use the BN254 scalar field $`F`$ of order 21888242871839275222246405745257275088548364400416034343698204186575808495617. Write $`[v]`$ for the least nonnegative representative and $`[v]_{32}`$ for its residue modulo $`2^{32}`$. Arithmetic is in the field except for bounds and indices. Number arguments and flattened coordinates from zero, in declaration order. The original source is pinned in the [build record](../../../build-parameters.json).

### 3.2 Poseidon

For $`k\in\{1,2,3\}`$, $`H_k:F^k\to F`$ initializes the state with a zero followed by the ordered field elements, applies the [BN254 x⁵ permutation](../../../external/poseidon/src/poseidon/mod.nr#L49-L112) with [width-specific constants](../../../external/poseidon/src/poseidon/bn254/consts.nr#L8-L1244), and takes lane zero. There is no byte encoding or extra tag. This fixes the [reference Poseidon](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L39) convention. Agreement with the reference implementation is a separate obligation.

## 4. Circuit constants

| Constant | Value and meaning | Source |
| --- | --- | --- |
| Poseidon | Eight full rounds. Widths 2, 3 and 4 use 56, 57 and 56 partial rounds respectively. | [Parameters](../../../external/poseidon/src/poseidon/bn254/consts.nr#L13-L1244) |

## 5. Build parameters

There are no build parameters.

<a name="compatibility-patches"></a>

**Compatibility patches.** The entry imports the isolated Poseidon dependency. The library keeps the reachable BN254 widths, replacing discarded witness hints by their operand reads. See [translation limits](../transpile_lampe/TRUSTBOUNDARY.md).

 [Manifest](../patches/Nargo.toml.diff) · [Entry](../patches/src/main.diff) · [Shared library](../../../external/poseidon/patches/src/lib.diff) · [Permutation](../../../external/poseidon/patches/src/poseidon/mod.diff) · [Hashes](../../../external/poseidon/patches/src/poseidon/bn254.diff) · [Widths](../../../external/poseidon/patches/src/poseidon/bn254/perm.diff) · [Constants](../../../external/poseidon/patches/src/poseidon/bn254/consts.diff)

## 6. Public inputs

[ABI](../src/main.nr#L3-L6) with two public field coordinates including the return.

| Argument position | Offsets in $`x`$ | Name and type | Meaning |
| --- | --- | --- | --- |
| 1 | 0 | `_address: Field` | Recipient A |
| Return | 1 | `Field` | Commitment C |

## 7. User-provided private inputs

The offsets refer to the private ABI vector w. Internal choices extend these inputs, which consist of one field.

| Argument position | Offsets in $`w`$ | Name and type | Meaning |
| --- | --- | --- | --- |
| 0 | 0 | `identity_secret: Field` | Secret s |

## 8. Auxiliary variables

| Quantity | Definition and domain | Used in |
| --- | --- | --- |
| t | Internal execution, including fresh references and checked bit decompositions | [Success](../../../shared_proof_support/satisfiability/Returns.lean#L8-L15) |
| C(t) | Field returned in the trace | [Commitment](../src/main.nr#L7) |

## 9. Formal relation

The intended relation S is the conjunction of the original-input predicates below. Define R independently by the [generated entry](../transpile_lampe/withdraw-0.0.0/Extracted/Main.lean#L10) and [successful return](../../../shared_proof_support/satisfiability/Returns.lean#L8-L54). A trace t includes the execution derivation, with a matching final state for each fresh allocation choice. Run requires the stated ABI arguments, empty starting heap, empty generics, all checks successful and exactly the assigned return.

```math
R(x,w)\iff\exists t,\;\mathrm{Run}(x,w,t).
```

## 10. Circuit statement

```math
x=(A,C)\in X=F^2,\qquad w=s\in W=F.
```

### 10.1 Recipient encoding

[Reference](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L99-L107). Use the original scalar as a canonical 20-byte Ethereum address. This is [D1](SPEC_DECISIONS.md#2-final-interpretations).

[F3 · P1.1 refuted](../proofs/property_1/TRUSTBOUNDARY.md#case-analysis). The first scalar above the 160-bit range succeeds. A verifier that truncates the field could give multiple encodings to one recipient.

<a name="p-1"></a>

**Soundness predicate $`P_1`$.**

```math
P_1(x,w)\iff [A]\lt2^{160}.
```

<a name="q-1"></a>

**Completeness predicate $`Q_1`$.**

```math
Q_1(x,w,t)\iff A(t)=A\land [A]\lt2^{160}.
```

### 10.2 Identity commitment

[Reference](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L103-L110). The single-input commitment depends only on the secret. Every admissible address must work with that same commitment.

<a name="p-2"></a>

**Soundness predicate $`P_2`$.**

```math
P_2(x,w)\iff C=H_1(s).
```

<a name="q-2"></a>

**Completeness predicate $`Q_2`$.**

```math
Q_2(x,w,t)\iff C(t)=H_1(s)=C.
```

### 10.3 Combined circuit predicate

| Predicate | Definition |
| --- | --- |
| $`P_1(x,w)`$ | [Recipient encoding · soundness](#p-1) |
| $`Q_1(x,w,t)`$ | [Recipient encoding · completeness](#q-1) |
| $`P_2(x,w)`$ | [Identity commitment · soundness](#p-2) |
| $`Q_2(x,w,t)`$ | [Identity commitment · completeness](#q-2) |

**Soundness.** Every successful execution should imply the full conjunction. No encoding premise restricts the ABI.

```math
R(x,w)\Rightarrow\bigwedge_{i=1}^{2}P_i(x,w)\iff S(x,w).
```

```math
\forall x\in X,\;\forall w\in W,\quad R(x,w)\Rightarrow S(x,w).
```

**Completeness.** G requires shared operands, consistent state transitions, all index and arithmetic guards, successful hash calls and the exact return in ABI order. Local steps must compose in one execution. The [propositions](PROPOSITIONS.md) distinguish local constructions from the complete execution.

```math
Q(x,w,t)\iff G(x,w,t)\land\bigwedge_{i=1}^{2}Q_i(x,w,t).
```

```math
S(x,w)\Rightarrow\exists t,\;Q(x,w,t),\qquad \forall t,\;Q(x,w,t)\Rightarrow\mathrm{Run}(x,w,t).
```

```math
\forall x\in X,\;\forall w\in W,\quad S(x,w)\Rightarrow R(x,w).
```

| Direction | Requirement | Established result and limits |
| --- | --- | --- |
| Soundness | $`R\Rightarrow S`$ | [P-shared.1](../proofs/property_3/TRUSTBOUNDARY.md#case-analysis) refuted. The recipient can be any field element. Under `Unary` the returned commitment is exactly the secret digest. Address substitution in the relation holds without the hash premise. |
| Completeness | $`S\Rightarrow R`$ | [Q-shared.1](../proofs/property_6/TRUSTBOUNDARY.md#case-analysis) conditional. All assignments with a canonical 160-bit address and the specified secret commitment have an accepting execution under `Unary`. |

[Limits](SPEC_DECISIONS.md#3-results-and-limits) · [Primitive premise](../../../shared_proof_support/Hashes.lean#L10-L22). The premise requires total, correct calls at the used arities.

## 11. Subcircuits and gadget contracts

| Callable | Inputs and caller hypotheses | Guarantee on success |
| --- | --- | --- |
| [Poseidon](../../../external/poseidon/src/poseidon/bn254.nr#L15-L43) | Ordered fields, fixed arity. Require a terminating computation for each input. | [Exact digest](#32-poseidon) |

## 12. External verification requirements

No implementing caller is present. These integration requirements are outside the entry proof.

| Responsible component | Check and point of enforcement | Source |
| --- | --- | --- |
| Registry and verifier | Bind the entire public address to the verified proof and payout. Match the commitment to a registered stake and apply withdrawal or slashing rules. | [Withdrawal](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L99-L110) · [Registry](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/smart_contract.md#L44-L56) |
| User | Generate the secret randomly before use. Randomness is a sampling requirement. | [Secret](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/debd483ae1ccffb07996672360ff28013359f958/src/formal_spec.md#L104) |
