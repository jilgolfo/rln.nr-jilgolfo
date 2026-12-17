import crates.signal.proofs.Fold
open Lampe
namespace RLN.Signal
set_option maxHeartbeats 3000000
set_option maxRecDepth 8192

theorem uniqueMain : Unique (env false) «signal-0.0.0::main» :=
  memUnique mem_signal (by native_decide)

def answer (x : X) (w : W) : D Output := (share x w,folded w,tag x w,())

theorem mainSteps (h : Hashes (env false)) (x : X) (w : W) :
    Steps (env false) («signal-0.0.0::main».call (lp := P) h![]
      h![w.secret,w.limit,w.messageId,w.siblings,w.directions,x.coord,x.externalNullifier])
      Any Any (answer x w) (allowed w.messageId w.limit) := by
  refine declStep _ mem_signal uniqueMain ?_
  refine thenP fnStep ?_
  refine thenP (arrStep (t := .field) (n := 1)) ?_
  refine thenP (h.unary w.secret) ?_
  refine thenP fnStep ?_
  refine thenP (arrStep (t := .field) (n := 2)) ?_
  refine thenP (h.pair (H1 w.secret) w.limit) ?_
  refine thenP fnStep ?_
  refine thenP (foldSteps h (leaf w) w.directions w.siblings) ?_
  refine thenP fnStep ?_
  refine guardP (lesser w.messageId w.limit) ?_
  refine thenP fnStep ?_
  refine thenP (arrStep (t := .field) (n := 3)) ?_
  refine thenP (h.triple w.secret x.externalNullifier w.messageId) ?_
  refine thenP fMulStep ?_
  refine thenP fAddStep ?_
  refine thenP fnStep ?_
  refine thenP (arrStep (t := .field) (n := 1)) ?_
  refine thenP (h.unary (slope x w)) ?_
  exact dataStep

def Actual (x : X) (w : W) := allowed w.messageId w.limit ∧
  x.root = folded w ∧ x.y = share x w ∧ x.nullifier = tag x w

theorem characterization (h : Hashes (env false)) (x : X) (w : W) :
    R x w ↔ Actual x w := by
  apply (iffReturn (mainSteps h x w) (result x)).trans
  change (_ ∧ (x.y,x.root,x.nullifier,()) = (share x w,folded w,tag x w,())) ↔ _
  simp only [Actual,Prod.mk.injEq,and_true]
  tauto

theorem exactWords (w : W) (h : bound w) :
    (low w.messageId).toNat = w.messageId.val ∧ (low w.limit).toNat = w.limit.val ∧
    allowed w.messageId w.limit := by
  obtain ⟨hl,hu⟩ := h
  have a : (low w.messageId).toNat = w.messageId.val := Nat.mod_eq_of_lt (hl.trans hu)
  have b : (low w.limit).toNat = w.limit.val := Nat.mod_eq_of_lt hu
  refine ⟨a,b,?_⟩
  change (low w.messageId).toNat < (low w.limit).toNat
  rwa [a,b]

theorem complete (h : Hashes (env false)) (x : X) (w : W) (s : S x w) : R x w := by
  obtain ⟨b,d,r,y,n⟩ := s
  exact (characterization h x w).mpr
    ⟨(exactWords w b).2.2,(r d).trans (agree w d).symm,y,n⟩

def select (d : F) : Nat := if d = 1 then 1 else 0
theorem selectors (w : W) (h : binary w) (i : Fin 16) :
    select (w.directions.get i) = (w.directions.get i).val ∧
    select (w.directions.get i) ∈ ({0,1} : Set Nat) := by
  have bit : ∀ z : F, z = 0 ∨ z = 1 → select z = z.val ∧ select z ∈ ({0,1} : Set Nat) := by
    rintro z (rfl|rfl) <;> simp [select]
    rfl
  exact bit _ (h i)

theorem normalized (w : W) : ∃ d : Path16, (∀ i : Fin 16, d.get i = 0 ∨ d.get i = 1) ∧
    folded w = (List.finRange 16).foldl
      (fun z i => parent z (w.siblings.get i) (d.get i)) (leaf w) := by
  let norm : F → F := fun d => if d = 1 then 1 else 0
  refine ⟨w.directions.map norm,?_,?_⟩
  · intro i
    rw [List.Vector.get_map]
    unfold norm
    split <;> simp
  · unfold folded
    congr 1
    funext z i
    rw [List.Vector.get_map]
    unfold update choose parent norm
    split <;> simp
end RLN.Signal
