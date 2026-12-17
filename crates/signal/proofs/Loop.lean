import shared_proof_support.Hashes
open Lampe
namespace RLN.Signal
set_option maxHeartbeats 1500000
set_option maxRecDepth 4096
variable {g : Env} {a : Address} {v u : F}
abbrev ptr (a : Address) : Ref .field := ⟨.field,a,.nil⟩
theorem readCell : Steps g (Expr.readRef (tp := .field) (ptr a)) (Cell a v) (Cell a v) v := by
  constructor
  · intro s Q h ho _
    have hb := builtinInv ho
    cases hb with
    | mk hl hq =>
      change s.vals.lookup a = some _ at hl
      unfold Cell at h
      rw [h] at hl
      cases hl
      exact ⟨trivial,s,h,hq⟩
  · intro s h _
    exact .callBuiltin (Builtin.readRefOmni.mk (base_val := v) h ⟨s,rfl,h⟩)

theorem writeCell : Steps g (Expr.writeRef (tp := .field) (ptr a) u) (Cell a v) (Cell a u) () := by
  constructor
  · intro s Q h ho _
    have hb := builtinInv ho
    cases hb with
    | mk hl hq =>
      change s.vals.lookup a = some _ at hl
      unfold Cell at h
      rw [h] at hl
      cases hl
      exact ⟨trivial,s.insertVal a ⟨.field,u⟩,Finmap.lookup_insert _,hq⟩
  · intro s h _
    exact .callBuiltin (Builtin.writeRefOmni.mk (P := P) (tp := .field) (ref := ptr a) (base_val := v) (v := u) h
      ⟨s.insertVal a ⟨.field,u⟩,rfl,Finmap.lookup_insert _⟩)

theorem localCell {b : D (.ref .field) → E .field}
    (inside : ∀ a, Steps g (b (ptr a)) (Cell a v) (Cell a u) u) :
    Steps g (.letIn (.callBuiltin [.field] (.ref .field) Builtin.ref h![v]) b) Any Any u := by
  constructor
  · intro s Q _ h hn
    cases h with
    | letIn first next bad =>
      have hb := builtinInv first
      haveI : Infinite Address := Infinite.of_injective Address.mk (fun _ _ h => by cases h; rfl)
      obtain ⟨a,ha⟩ := s.vals.keys.exists_notMem
      cases hb with
      | mk fresh =>
        have hx := fresh a (fun hm => ha (Finmap.mem_keys.mpr hm))
        obtain ⟨_,f,_,hq⟩ := (inside a).must (s := s.insertVal a ⟨.field,v⟩)
          (Finmap.lookup_insert _) (next _ _ hx) hn
        exact ⟨trivial,f,trivial,hq⟩
  · intro s _ _
    apply Omni.letIn (Q₁ := fun z => ∃ a : Address, z = some (s.insertVal a ⟨.field,v⟩,ptr a))
    · exact .callBuiltin (Builtin.refOmni.mk fun r _ => ⟨r,rfl⟩)
    · rintro w f ⟨r,e⟩; cases e
      apply ((inside r).can (s := s.insertVal r ⟨.field,v⟩) (Finmap.lookup_insert _) trivial).consequence
      rintro _ ⟨k,he,_⟩
      exact ⟨k,he,trivial⟩
    · rintro ⟨_,e⟩; cases e

abbrev Iter := U 32 → E .unit
abbrev Next := F → Fin 16 → F
def tailFold (f : Next) (lo : U 32) (z : F) :=
  ((List.finRange 16).drop lo.toNat).foldl f z

theorem loopSucc {i : U 32} {body : Iter} {A B : Inv}
    (lt : i < 16) (h : Steps g (.letIn (body i) fun _ => .loop (i+1) 16 body) A B ()) :
    Steps g (.loop i 16 body) A B () := by
  constructor
  · intro s Q ha ho hn
    cases ho with
    | loopDone e => exact (Nat.not_le_of_lt lt e).elim
    | loopNext _ next => exact h.must ha next hn
  · intro s ha _
    exact .loopNext lt (h.can ha trivial)

theorem loopEnd {i : U 32} {body : Iter} {A : Inv} (ge : i.toNat ≥ 16) :
    Steps g (.loop i 16 body) A A () := by
  constructor
  · intro s Q ha ho hn
    cases ho with
    | loopDone _ hq => exact ⟨trivial,s,ha,hq⟩
    | loopNext lt => exact (Nat.not_lt_of_ge ge lt).elim
  · intro s ha _
    exact .loopDone ge ⟨s,rfl,ha⟩

theorem loopFold {body : Iter} (f : Next) (i : U 32)
    (step : ∀ (j : U 32) (h : j.toNat < 16) (z : F),
      Steps g (body j) (Cell a z) (Cell a (f z ⟨j.toNat,h⟩)) ()) :
    Steps g (.loop i 16 body) (Cell a v) (Cell a (tailFold f i v)) () := by
  suffices ∀ fuel : Nat, 16 ≤ fuel+i.toNat →
    Steps g (.loop i 16 body) (Cell a v) (Cell a (tailFold f i v)) () from this 16 (by omega)
  intro fuel
  induction fuel generalizing i v with
  | zero =>
    intro h
    simp only [tailFold,List.drop_eq_nil_of_le (by simpa using h :
      (List.finRange 16).length ≤ i.toNat),List.foldl_nil]
    exact loopEnd (by omega)
  | succ k ih =>
    intro h
    by_cases hj : i.toNat < 16
    · have hnext : (i+1).toNat = i.toNat+1 := by rw [BitVec.toNat_add]; change (i.toNat+1) % 2^32 = _; omega
      have ex : tailFold f i v = tailFold f (i+1) (f v ⟨_,hj⟩) := by
        unfold tailFold
        rw [List.drop_eq_getElem_cons (by simpa using hj : i.toNat < (List.finRange 16).length),
          List.foldl_cons,List.getElem_finRange,hnext]
        rfl
      rw [ex]
      exact loopSucc hj (thenP (step i hj v) (ih (i := i+1) (by omega)))
    · have ge := Nat.le_of_not_lt hj
      simp only [tailFold,List.drop_eq_nil_of_le (by simpa using ge :
        (List.finRange 16).length ≤ i.toNat),List.foldl_nil]
      exact loopEnd ge
end RLN.Signal
