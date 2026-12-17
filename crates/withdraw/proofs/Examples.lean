import crates.withdraw.proofs.Honest
namespace RLN.Withdraw
def wide : X := (2^160,publicValues.2)
def executed : Option (F × Unit) := (go_withdraw empty witness wide.1).run ()
theorem wideCheck : executed = expected ∧ ¬ wide.1.val < 2^160 ∧ wide.2 = H1 witness := by
  native_decide
theorem wideAccepted : R wide witness := accept _ _ wideCheck.1
end RLN.Withdraw
