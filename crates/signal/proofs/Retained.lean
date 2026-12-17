import crates.signal.proofs.Characterization
namespace RLN.Signal

/-- An accepted counter still has a low word below the original limit. -/
theorem residue (h : Hashes (env false)) (x : X) (w : W) (r : R x w) :
    w.messageId.val % 2^32 < w.limit.val := by
  have lt : w.messageId.val % 2^32 < w.limit.val % 2^32 :=
    ((characterization h x w).mp r).1
  exact lt.trans_le (Nat.mod_le _ _)

/-- All retained clauses apply to the same assignment, with a binary path for the same leaf. -/
theorem retained (h : Hashes (env false)) (x : X) (w : W) (r : R x w) :
    w.messageId.val % 2^32 < w.limit.val ∧
    (∃ d : Path16, (∀ i : Fin 16, d.get i = 0 ∨ d.get i = 1) ∧
      x.root = (List.finRange 16).foldl
        (fun z i => parent z (w.siblings.get i) (d.get i)) (leaf w)) ∧
    (binary w → x.root = root w) ∧ x.y = share x w ∧ x.nullifier = tag x w := by
  obtain ⟨_,he,hy,hn⟩ := (characterization h x w).mp r
  obtain ⟨d,hb,hf⟩ := normalized w
  exact ⟨residue h x w r,⟨d,hb,he.trans hf⟩,fun b => he.trans (agree w b),hy,hn⟩
end RLN.Signal
