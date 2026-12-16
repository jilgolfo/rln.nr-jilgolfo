import crates.signal.proofs.property_4.Binding
open Lampe
namespace RLN.Signal

/-- Acceptance still implies a positive integer limit and strict order
for every counter representable without narrowing, under the hash contracts. -/
theorem residual {H : Digests} (hash : Contracts env H) {a : Inputs} {o}
    (run : R a o) :
    0 < a.limit.val ∧ (a.id.val < 2^32 → a.id.val < a.limit.val) := by
  have cmp : a.id.val % 2^32 < a.limit.val % 2^32 := (observed hash run).1
  have le := Nat.mod_le a.limit.val (2^32)
  exact ⟨lt_of_lt_of_le (Nat.zero_lt_of_lt cmp) le, fun hi =>
    by rw [Nat.mod_eq_of_lt hi] at cmp; exact cmp.trans_le le⟩

/-- The selected order is fixed even for nonbinary fields. At each level
only a one places the current node on the right. -/
theorem ordering {H : Digests} (hash : Contracts env H) {a : Inputs} {o}
    (run : R a o) :
    o.2.1 = root H a ∧ ∀ i : Fin 16,
      let r := path H a.dirs a.siblings (leaf H a)
      let y := a.siblings.get i
      r (i.val+1) = H.h₂ (if a.dirs.get i = 1 then two y (r i.val) else two (r i.val) y) := by
  refine ⟨congrArg (fun z : Output => z.2.1) (observed hash run).2, ?_⟩
  intro i
  dsimp only
  rw [path, dif_pos i.isLt]
end RLN.Signal
