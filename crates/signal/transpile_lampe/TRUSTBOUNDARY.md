# Trust boundary for signal extraction

[Proposition index](../specification/PROPOSITIONS.md#proposition-index) · [Circuit specification](../specification/SPECIFICATION.md#10-circuit-statement)

## Claim

Build v001. For R(x,w), the public assignment x includes the signal hash, external nullifier and returned triple in the order y, root, nullifier. The private assignment w contains the secret, limit, message ID, 16 siblings and 16 direction fields, in that order. The extraction should preserve every argument, hash invocation, comparison and output field.

## Case analysis

The byte comparison and compilation passed. The source-to-model transfer remains a compiler assumption.

| Part of the claim | State | Lean result | Circuit code | Enforced outside the circuit |
| --- | --- | --- | --- | --- |
| Secret and limit feed the leaf, followed by 16 ordered hash steps | proved | [Under hash contracts](../proofs/property_4/theorem_4.lean) | [Leaf](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/main.nr#L24-L29) · [Path](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/utils.nr#L5-L17) | Registry must recognize the returned root |
| Each direction belongs to the binary domain | not in the circuit | [Direction example](../proofs/property_3/theorem_3.lean) | [Equality to one selects the branch](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/utils.nr#L9-L13) | none found |
| Unsigned comparison of the two converted values | proved | [Under hash contracts](../proofs/property_4/Binding.lean) | [Call](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/main.nr#L31-L32) · [Casts and assertion](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/utils.nr#L19-L24) | not needed |
| Original field operands are each representable in 32 bits | not in the circuit | [Counter](../proofs/property_1/theorem_1.lean) · [Limit](../proofs/property_2/theorem_2.lean) | [Inputs](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/main.nr#L15-L22) · [Casts](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/utils.nr#L19-L24) | none found |
| Share and nullifier use the same coefficient | proved | [Under hash contracts](../proofs/property_7/theorem_7.lean) | [Return path](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/main.nr#L34-L41) | not needed |

The [entry proof](../proofs/satisfiability/theorem.lean) establishes successful execution of the patched call. Separate [property reports](../TRUSTBOUNDARY_INDEX.md) identify conditional results, accepted violations and the limits of transfer to the original source.

### Checked evidence

[Original main](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/main.nr#L15-L42) · [Generated declaration](signal-0.0.0/Extracted/Main.lean#L12)

The inspected definitions are [`signal-0.0.0::main` and `DEPTH`](signal-0.0.0/Extracted/Main.lean#L10-L25), [`compute_merkle_root` and `less_than`](signal-0.0.0/Extracted/Utils.lean#L10-L28) and [the generated environment](signal-0.0.0/Extracted.lean). The entry calls the [shared Poseidon functions](../../../external/poseidon/transpile_lampe/TRUSTBOUNDARY.md) with one, two and three inputs.

The agent review reproduced the generated files byte for byte. Lean 4.29.1 compiled the definitions. The agent review checked the named declarations and their environment with `Lean.collectAxioms`. This inventory credits no validation theorem.

## Circuit trust boundary

- **Protocol inputs** · [unresolved]

  The verifier must check the registry root, signal hash and epoch/application binding. The package supplies no verifier. The [RLN specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md) describes binary directions and a bounded comparison. Here a direction unequal to one selects the same order as zero. The guard compares converted values, while the coefficient consumes the original message ID. These observations require separate property checks. [Generated guard](signal-0.0.0/Extracted/Utils.lean#L23-L28) · [Cast rule](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Builtin/Cast.lean#L43-L60)

<details>
<summary>Compiler assumptions</summary>

- **Generated environment** · [unresolved]

  The standard library contributes 102 compiler-generated decisions for the two ECDSA curves through the environment. The individual circuit and hash definitions use only standard Lean assumptions. [Full names, consuming lemmas and source lines](../../../shared_proof_support/ENVIRONMENT.md)

- **Source correspondence** · [unresolved]

  The [index patch](../patches/src/utils.diff) changes only the width of the Boolean index and its complement. Both select the same two positions. The [main import](../patches/src/main.diff) and [manifest](../patches/Nargo.toml.diff) redirect the legacy hash calls to the shared package.

- **Extractor and runtime** · [unresolved]

  The agent review relies on Lampe to preserve bindings and control flow. The [local Nargo patch](../../../shared_proof_support/helper/global/nargo-cache.diff) redirects the cache lock for manifest resolution. The staged manifests contain only local dependencies. [Nargo cache location](https://github.com/noir-lang/noir/blob/74d6be658e1ad252f87943292ba09bdd4da80bd4/tooling/nargo_toml/src/git.rs#L15-L33) · [Lampe extraction](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/src/project.rs#L98-L145)

</details>

<details>
<summary>Lean standard assumptions</summary>

The standard assumptions for the inspected declarations and environment follow. The following paths start at [the array construction in main](signal-0.0.0/Extracted/Main.lean#L13).

- `propext` · [resolved] The `mkArray` rule uses `Lampe.Builtin.newGenericPureBuiltin._proof_1`, whose simplification uses `eq_true`. [Array.lean](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Builtin/Array.lean#L83-L86) · [Basic.lean](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Builtin/Basic.lean#L144-L156)
- `Quot.sound` · [resolved] `Expr.callBuiltin` carries a frame rule using `Finmap.Disjoint`. Membership uses multiset keys and `Multiset.map._proof_1`. [Builtin frame](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Builtin/Basic.lean#L55-L71)
- `Classical.choice` · [resolved] `mkArray` calls `HList.toVec` and `HList.toList`. Their length argument uses `List.replicate_cons` and classical decidability through the order lemmas in its proof. [Array.lean](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Builtin/Array.lean#L83-L86) · [Basic.lean](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Builtin/Basic.lean#L7-L44)

</details>
