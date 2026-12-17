import shared_proof_support.satisfiability.Returns
namespace RLN.Withdraw

def witness : W := 1
def publicValues : X :=
  (2,18586133768512220936620570745912940619677854269274689475585506675881198879027)

def computed : Option (F × Unit) := (go_withdraw empty witness publicValues.1).run ()
def expected : Option (F × Unit) := some (publicValues.2,())

theorem computation : computed = expected := by native_decide

theorem checked : R publicValues witness := accept _ _ computation
end RLN.Withdraw
