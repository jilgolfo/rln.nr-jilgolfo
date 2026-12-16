# Trust boundary for poseidon extraction

## Claim

Build v001. The shared library supplies BN254 hashes of one, two and three field elements. Each wrapper prefixes a zero, permutes the resulting state and selects element zero. The agent review examines only the functions used by signal and withdraw.

## Case analysis

The byte comparison and compilation passed. The source-to-model transfer remains a compiler assumption.

| Part of the claim | State | Lean result | Circuit code | Enforced outside the circuit |
| --- | --- | --- | --- | --- |
| Fixed-arity input and output layout | proof open | none | [Wrappers](https://github.com/noir-lang/poseidon/blob/5be402ab30b42eca62634a60725cdb3ba55a2482/src/poseidon/bn254.nr#L13-L42) | not needed |
| Full and partial rounds, including matrix orientation | proof open | none | [Permutation](https://github.com/noir-lang/poseidon/blob/5be402ab30b42eca62634a60725cdb3ba55a2482/src/poseidon/mod.nr#L49-L125) | not needed |
| Preservation of the three discarded hint operands | proof open | none | [Hint sites](https://github.com/noir-lang/poseidon/blob/5be402ab30b42eca62634a60725cdb3ba55a2482/src/poseidon/mod.nr#L73-L96) | not needed |

[Execution proofs](../../../shared_proof_support/satisfiability/Hashes.lean) cover hash_1 in withdraw and hash_1, hash_2 and hash_3 in signal. They establish termination with a successful return for every argument vector in these environments. The mathematical value and heap contracts remain [explicit hypotheses](../../../shared_proof_support/Contracts.lean#L16-L25). The sponge, other widths and other callers have no execution claims.

### Checked evidence

The [wrappers](poseidon-0.0.0/Extracted/Poseidon/Bn254.lean#L14-L42) call [x5_2, x5_3 and x5_4](poseidon-0.0.0/Extracted/Poseidon/Bn254/Perm.lean#L10-L33). Their [configurations](poseidon-0.0.0/Extracted/Poseidon/Bn254/Consts.lean#L10-L24) pass exponent 5 and widths 2, 3 and 4 to [config and permute](poseidon-0.0.0/Extracted/Poseidon/Mod.lean#L10-L82). The permutation calls [apply_matrix](poseidon-0.0.0/Extracted/Poseidon/Mod.lean#L84-L94), [sigma](poseidon-0.0.0/Extracted/Poseidon/Mod.lean#L122-L133) and [the standard field power routine](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/stdlib/lampe/std-1.0.0-beta.14/Extracted/Field/Mod.lean#L122-L131).

The agent review reproduced the generated files byte for byte. Lean 4.29.1 compiled the definitions. The agent review checked the named declarations and their environment with `Lean.collectAxioms`. This inventory credits no validation theorem.

## Circuit trust boundary

The library has no separate protocol caller in scope. Cryptographic security and agreement with separately deployed parameter sets remain external. The implementation comparison used the [legacy Noir source](https://github.com/noir-lang/noir/tree/1fa0dd95a95b01652332e94952ade14019a51fd1/noir_stdlib/src/hash/poseidon) at the circuit implementation date. The circuit manifests omit a compiler pin. After import renaming, the three BN254 source files and permutation module agree through the end of the implementation. The legacy module also included tests.

<details>
<summary>Compiler assumptions</summary>

- **Generated environment** · [unresolved]

  The standard library contributes 102 compiler-generated decisions for the two ECDSA curves through the environment. The individual circuit and hash definitions use only standard Lean assumptions. [Full names, consuming lemmas and source lines](../../../shared_proof_support/ENVIRONMENT.md)

- **Source correspondence** · [unresolved]

  The first loop over the state reaches a witness hint at every selected width. Lampe maps it to [a constructorless relation](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Builtin/Stubs.lean#L9-L32). The [patch](../patches/src/poseidon/mod.diff) keeps the indexed reads in place at all three sites. Noir returns unit and either reuses a witness or enforces equality with a fresh one. Project out that witness in one direction and assign the value read in the other. The unused sponge also requires a u32 index to typecheck. None of the three fixed-arity wrappers enters that code. [Unit declaration](https://github.com/noir-lang/noir/blob/74d6be658e1ad252f87943292ba09bdd4da80bd4/noir_stdlib/src/lib.nr#L111-L112) · [Lowering](https://github.com/noir-lang/noir/blob/74d6be658e1ad252f87943292ba09bdd4da80bd4/compiler/noirc_evaluator/src/acir/call/intrinsics/mod.rs#L131-L137) · [Equality construction](https://github.com/noir-lang/noir/blob/74d6be658e1ad252f87943292ba09bdd4da80bd4/compiler/noirc_evaluator/src/acir/acir_context/generated_acir/mod.rs#L148-L172)

- **Extractor and runtime** · [unresolved]

  The agent review relies on Lampe to preserve bindings and control flow. The [local Nargo patch](../../../shared_proof_support/helper/global/nargo-cache.diff) redirects the cache lock for manifest resolution. The staged manifests contain only local dependencies. [Nargo cache location](https://github.com/noir-lang/noir/blob/74d6be658e1ad252f87943292ba09bdd4da80bd4/tooling/nargo_toml/src/git.rs#L15-L33) · [Lampe extraction](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/src/project.rs#L98-L145)

</details>

<details>
<summary>Lean standard assumptions</summary>

The standard assumptions for the inspected hash functions, configuration, permutation, standard field routines and environment follow. The following paths start at [permute](poseidon-0.0.0/Extracted/Poseidon/Mod.lean#L18-L82).

- `propext` · [resolved] The frame proof `Lampe.Builtin.ref._proof_2` uses proposition equality in the allocation rule. [Memory.lean](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Builtin/Memory.lean#L10-L36)
- `Quot.sound` · [resolved] The cast consequence proof `Lampe.Builtin.cast._proof_1` uses function extensionality. [Cast.lean](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Builtin/Cast.lean#L95-L103)
- `Classical.choice` · [resolved] The frame proof `Lampe.Builtin.readRef._proof_2` uses `Finmap.mem_of_lookup_eq_some`, reaching classical contradiction through `List.exists_of_mem_keys`. [Memory.lean](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Builtin/Memory.lean#L47-L66) · [Finmap.lean](https://github.com/leanprover-community/mathlib4/blob/5e932f97dd25535344f80f9dd8da3aab83df0fe6/Mathlib/Data/Finmap.lean#L281-L287) · [Sigma.lean](https://github.com/leanprover-community/mathlib4/blob/5e932f97dd25535344f80f9dd8da3aab83df0fe6/Mathlib/Data/List/Sigma.lean#L65-L73)

</details>
