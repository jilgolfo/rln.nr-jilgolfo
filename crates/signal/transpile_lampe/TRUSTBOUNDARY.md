# Trust boundary for signal extraction

## Claim

For R(x,w), the public assignment x includes the signal hash, external nullifier and returned triple in the order y, root, nullifier. The private assignment w contains the secret, limit, message ID, 16 siblings and 16 direction fields, in that order. The extraction should preserve every argument, hash invocation, comparison and output field.

## Checked declaration

The inspected definitions are [`signal-0.0.0::main` and `DEPTH`](signal-0.0.0/Extracted/Main.lean#L10-L25), [`compute_merkle_root` and `less_than`](signal-0.0.0/Extracted/Utils.lean#L10-L28) and [the generated environment](signal-0.0.0/Extracted.lean). The entry calls the [shared Poseidon functions](../../../external/poseidon/transpile_lampe/TRUSTBOUNDARY.md) with one, two and three inputs.

The agent review reproduced the generated files byte for byte. Compilation and kernel inspection are pending. This inventory credits no validation theorem.

## Case analysis

| Part of the claim | State | Lean result | Circuit code | Enforced outside the circuit |
| --- | --- | --- | --- | --- |
| Secret and limit feed the leaf, followed by 16 ordered hash steps | proof open | none | [Leaf](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/main.nr#L24-L29) · [Path](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/utils.nr#L5-L17) | Registry must recognize the returned root |
| Each direction belongs to the binary domain | not in the circuit | none | [Equality to one selects the branch](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/utils.nr#L9-L13) | none found |
| Unsigned comparison of the two converted values | proof open | none | [Call](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/main.nr#L31-L32) · [Casts and assertion](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/utils.nr#L19-L24) | not needed |
| Original field operands are each representable in 32 bits | not in the circuit | none | [Inputs](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/main.nr#L15-L22) · [Casts](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/utils.nr#L19-L24) | none found |
| Share and nullifier use the same coefficient | proof open | none | [Return path](https://github.com/jilgolfo/rln.nr-jilgolfo/blob/f48fc4455a643ec4772fa8e41ae99582e41110cb/crates/signal/src/main.nr#L34-L41) | not needed |

The next step is to compile the generated definitions against the pinned dependencies and inspect their kernel dependencies. Extraction alone leaves successful execution open.

## Circuit trust boundary

- **Protocol inputs** · [unresolved]

  The verifier must check the registry root, signal hash and epoch/application binding. The package supplies no verifier. The [RLN specification](https://github.com/Rate-Limiting-Nullifier/rln-docs/blob/60f94e5e068073fac8c7e9b803680f34f737012a/src/formal_spec.md) describes binary directions and a bounded comparison. Here a direction unequal to one selects the same order as zero. The guard compares converted values, while the coefficient consumes the original message ID. These observations require separate property checks. [Generated guard](signal-0.0.0/Extracted/Utils.lean#L23-L28) · [Cast rule](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/Lampe/Lampe/Builtin/Cast.lean#L43-L60)

<details>
<summary>Compiler assumptions</summary>

- **Source correspondence** · [unresolved]

  The [index patch](../patches/src/utils.diff) changes only the width of the Boolean index and its complement. Both select the same two positions. The [main import](../patches/src/main.diff) and [manifest](../patches/Nargo.toml.diff) redirect the legacy hash calls to the shared package.

- **Extractor and runtime** · [unresolved]

  The agent review relies on Lampe to preserve bindings and control flow. The [local Nargo patch](../../../shared_proof_support/helper/global/nargo-cache.diff) redirects the cache lock for manifest resolution. The staged manifests contain only local dependencies. [Nargo cache location](https://github.com/noir-lang/noir/blob/74d6be658e1ad252f87943292ba09bdd4da80bd4/tooling/nargo_toml/src/git.rs#L15-L33) · [Lampe extraction](https://github.com/PlanetMacro/lampe/blob/f95ffc03fa5d01b148a14c1e3fa0e7897f8db9e4/src/project.rs#L98-L145)

</details>

<details>
<summary>Lean standard assumptions</summary>

The kernel dependency inventory awaits compilation and a `Lean.collectAxioms` check on the named declarations.

</details>
