import crates.signal.proofs.property_8.theorem_8
import crates.signal.proofs.property_9.theorem_9
import crates.signal.proofs.property_10.theorem_10
import crates.signal.proofs.property_11.theorem_11
import crates.signal.proofs.property_12.theorem_12
open Lampe
namespace RLN.Signal

/-- Q-shared.1 completeness. Use one generated call for all the local
constructions. Uniform heap preservation lets each invocation continue
from the actual preceding heap. The final ABI record is the assigned one. -/
theorem complete {H : Digests} (hash : Contracts env H)
    {a : Inputs} {o} (ok : Ideal H a o) : R a o := by
  obtain ⟨_,_,_,guard⟩ := comparison ok
  obtain ⟨idCall,rateCall,_,treeCall,rootEq⟩ := buildPath hash ok
  obtain ⟨slopeCall,shareEq⟩ := buildShare hash ok
  obtain ⟨nullCall,nullEq⟩ := buildNullifier hash ok
  have main : Total env («signal-0.0.0::main».call h![]
      h![a.secret,a.limit,a.id,a.siblings,a.dirs,a.x,a.ext]) (fun x => x = o) := by
    apply enter _ (List.mem_append_left _ (List.mem_append_left _
      (List.mem_append_left _ (.tail _ (.head _)))))
    repeat first | execStep | refine arrayStep rfl ?_
    apply invoke idCall
    rintro _ rfl
    repeat first | execStep | refine arrayStep rfl ?_
    apply invoke rateCall
    rintro _ rfl
    repeat execStep
    apply invoke treeCall
    rintro _ rfl
    repeat execStep
    apply invoke guard
    intro _ _
    repeat first | execStep | refine arrayStep rfl ?_
    apply invoke slopeCall
    rintro _ rfl
    repeat first | execStep | refine arrayStep rfl ?_
    apply invoke nullCall
    rintro _ rfl
    repeat execStep
    exact ok.2.2.2.symm
  obtain ⟨_,rfl,run⟩ := result main
  exact run ∅
end RLN.Signal
