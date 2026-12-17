import shared_proof_support.satisfiability.Entries
open Lampe
namespace RLN

abbrev F := Fp P
abbrev Path16 := D (.array .field 16)

/-- A successful return must carry the specified output. Lampe chooses fresh
addresses universally, so the final heap is existential inside the postcondition. -/
def Returns {t : Tp} (g : Env) (e : E t) (v : D t) :=
  Omni P g (∅ : St) e fun z => ∃ f : St, z = some (f,v)

theorem returned {g t} (p : Plan g empty t) (v : D t)
    (h : p.run () = some (v,())) : Returns g (p.src ()) v :=
  p.use (st := ∅) (r := ()) (by trivial) h fun f _ _ => ⟨f,rfl⟩

namespace Withdraw
abbrev X := F × F
abbrev W := F
def R (x : X) (w : W) :=
  Returns «withdraw-0.0.0».env («withdraw-0.0.0::main».call (lp := P) h![] h![w,x.1]) x.2

theorem accept (x : X) (w : W)
    (ok : (go_withdraw empty w x.1).run () = some (x.2,())) : R x w :=
  returned (go_withdraw empty w x.1) x.2 ok
end Withdraw

namespace Signal
structure X where
  coord : F
  externalNullifier : F
  y : F
  root : F
  nullifier : F
structure W where
  secret : F
  limit : F
  messageId : F
  siblings : Path16
  directions : Path16

abbrev Output := «signal-0.0.0::Output».tp h![]
def result (x : X) : D Output := (x.y,x.root,x.nullifier,())
def R (x : X) (w : W) :=
  Returns «signal-0.0.0».env («signal-0.0.0::main».call (lp := P) h![]
    h![w.secret,w.limit,w.messageId,w.siblings,w.directions,x.coord,x.externalNullifier]) (result x)

def execute (x : X) (w : W) :=
  (go_signal empty w.secret w.limit w.messageId w.siblings w.directions x.coord x.externalNullifier).run ()

theorem accept (x : X) (w : W) (ok : execute x w = some (result x,())) : R x w :=
  returned (go_signal empty w.secret w.limit w.messageId w.siblings w.directions x.coord
    x.externalNullifier) (result x) ok
end Signal
end RLN
