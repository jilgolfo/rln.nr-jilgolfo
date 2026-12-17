import crates.signal.proofs.Honest
namespace RLN.Signal

def large : W := { witness with messageId := 4294967296 }
def high : W := { witness with limit := 4294967297 }
def nonbit : W := { witness with directions := zeros.set ⟨0,by decide⟩ 2 }
def largeX : X := { publicValues with
  y := 9222269469134027572704517329470298394784275105589860711962012380259098150346
  nullifier := 8792606759790838016047238261203305574119134271769903931198434720707909346848 }
def highX : X := { publicValues with
  root := 13514744262306517763559852775867742283991709113646690976171212596018849211050 }
def actual (x : X) (w : W) : Option ((F × F × F × Unit) × Unit) := execute x w
def wanted (x : X) : Option ((F × F × F × Unit) × Unit) := some (result x,())

theorem largeCheck : actual largeX large = wanted largeX ∧ ¬ bound large ∧ large.messageId.val ≥ large.limit.val ∧
    binary large ∧ largeX.root = root large ∧ largeX.y = share largeX large ∧
    largeX.nullifier = tag largeX large ∧ largeX.root = publicValues.root ∧
    largeX.nullifier ≠ publicValues.nullifier := by native_decide
theorem highCheck : actual highX high = wanted highX ∧ high.messageId.val < high.limit.val ∧
    high.limit.val ≥ 2^32 ∧ binary high ∧ highX.root = root high ∧ highX.y = share highX high ∧
    highX.nullifier = tag highX high := by native_decide
theorem nonbitCheck : actual publicValues nonbit = wanted publicValues ∧ bound nonbit ∧ ¬ binary nonbit ∧
    publicValues.y = share publicValues nonbit ∧ publicValues.nullifier = tag publicValues nonbit := by
  native_decide

theorem largeAccepted : R largeX large := accept largeX large largeCheck.1
theorem highAccepted : R highX high := accept highX high highCheck.1
theorem nonbitAccepted : R publicValues nonbit := accept publicValues nonbit nonbitCheck.1
end RLN.Signal
