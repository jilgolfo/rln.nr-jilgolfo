# Trust boundary for poseidon extraction

## Claim

**v001** · The shared dependency computes the one-, two- and three-input BN254 hashes for the selected calls. No independent review of its cryptographic security is included. This agent review checks translation coverage and compilation.

## Case analysis

| Part of the claim | State | Lean result | Circuit code | Enforced outside the circuit |
| --- | --- | --- | --- | --- |
| Source correspondence | proof open | Definitions compile | [Original](../src/poseidon/bn254.nr#L15-L43) | Independent compiler validation needed |
| Fixed-arity hash correspondence | proof open | [Rounds](./poseidon-0.0.0/Extracted/Poseidon/Mod.lean#L18-L82) compile | [Dependency](../src/poseidon/mod.nr#L49-L112) | Review the implementation and parameter selection |

The [constants](./poseidon-0.0.0/Extracted/Poseidon/Bn254/Consts.lean#L10-L24) bind widths 2, 3 and 4 to 56, 57 and 56 partial rounds respectively. [Configuration, permutation, matrix and sigma](./poseidon-0.0.0/Extracted/Poseidon/Mod.lean#L10-L106) use the runtime rules for arrays, references, lens updates, casts, unsigned guards, field operations and loops. The partial exponent is five. [pow_32](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/stdlib/lampe/std-1.0.0-beta.14/Extracted/Field/Mod.lean#L122-L131) takes [32 little-endian bits](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/stdlib/lampe/std-1.0.0-beta.14/Extracted/Field/Mod.lean#L16-L34). The modulus has 254 bits, so the equal-length comparison branch is skipped. This inspection establishes rule availability only.

### Checked evidence

[Fixed arities](poseidon-0.0.0/Extracted/Poseidon/Bn254.lean#L10-L38) initialize a leading zero and return lane zero of [x5_2, x5_3 or x5_4](poseidon-0.0.0/Extracted/Poseidon/Bn254/Perm.lean#L10-L32). The [environment](poseidon-0.0.0/Extracted.lean) supplies named calls. No translation correctness theorem is credited.

[Signal](../../../crates/signal/src/main.nr#L24-L41) uses all three arities including repeated pairs in its [path](../../../crates/signal/src/utils.nr#L5-L17). [Withdrawal](../../../crates/withdraw/src/main.nr#L3-L8) uses the unary hash. Both extractions reproduced the same files and compiled. Other arities, callers and sponge mode are outside this result. [Original definition](../src/poseidon/bn254.nr#L15-L43).

## Circuit trust boundary

- **Poseidon migration** · [unresolved]

  The project did not pin Noir. Comparing [beta.3](https://github.com/noir-lang/noir/tree/ceaa1986628197bd1170147f6a07f0f98d21030a/noir_stdlib/src/hash/poseidon) with [the library](https://github.com/noir-lang/poseidon/tree/5be402ab30b42eca62634a60725cdb3ba55a2482/src/poseidon) found the same round logic and constants after namespace changes and test removal. [Patches](../patches/) preserve the selected calls. The staged library omits unreachable widths and sponge code. Boolean indices and their complements fit either width.

- **Internal witness projection** · [unresolved]

  Every entry starts with hash_1. The first hint loop therefore runs twice. The original discarded hints would require [a constructorless relation](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Builtin/Stubs.lean#L9-L32). The [patch](../patches/src/poseidon/mod.diff) keeps the reads at [42, 48 and 62](./poseidon-0.0.0/Extracted/Poseidon/Mod.lean#L42-L62). [Lowering](https://github.com/noir-lang/noir/blob/74d6be658e1ad252f87943292ba09bdd4da80bd4/compiler/noirc_evaluator/src/acir/call/intrinsics/mod.rs#L131-L137) may reuse a witness or [constrain a fresh one to equality](https://github.com/noir-lang/noir/blob/74d6be658e1ad252f87943292ba09bdd4da80bd4/compiler/noirc_evaluator/src/acir/acir_context/generated_acir/mod.rs#L148-L170). Project it out or extend by the read value. This source argument still needs formal validation.

<details>
<summary>Compiler assumptions</summary>

- **Noir, Lampe and backend correspondence** · [unresolved]

  [Lampe elaboration](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Syntax/Elab.lean#L14-L22) constructs definitions. Compilation does not prove equivalence to the original ACIR or deployed verifier. The full environment adds [102 native decisions](../../../ENVIRONMENT.md), all unresolved. None occur in the individual inspected functions.

</details>

<details>
<summary>Lean standard assumptions</summary>

The agent review accepts [`propext`](https://github.com/leanprover/lean4/blob/f72c35b3f637c8c6571d353742168ab66cc22c00/src/Init/Core.lean#L1582), [`Classical.choice`](https://github.com/leanprover/lean4/blob/f72c35b3f637c8c6571d353742168ab66cc22c00/src/Init/Prelude.lean#L773) and [`Quot.sound`](https://github.com/leanprover/lean4/blob/f72c35b3f637c8c6571d353742168ab66cc22c00/src/Init/Core.lean#L1770) as Lean foundations [resolved]. These are the exact kernel dependencies of each inspected function above, including the two field helpers. They enter through [typed expressions](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Ast.lean#L19-L30) and [builtin semantics](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Builtin/Basic.lean#L44-L75), which use logical extensionality, classical witnesses and quotient-based heaps.

</details>
