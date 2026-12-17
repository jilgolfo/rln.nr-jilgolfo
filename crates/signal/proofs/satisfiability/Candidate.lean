import shared_proof_support.satisfiability.Returns
namespace RLN.Signal

def zeros : Path16 := List.Vector.replicate 16 0
def witness : W := ⟨1,1,0,zeros,zeros⟩
def publicValues : X := ⟨3,4,
  13857904561554502370775158339457661873667031737154010838274029418070241566075,
  13887941112818006649094641257180005188730849019865893331610321050850557000546,
  1391431962343797075693198221974435399432153352633366972919336711145907212665⟩

def computed : Option ((F × F × F × Unit) × Unit) := execute publicValues witness
def expected : Option ((F × F × F × Unit) × Unit) := some (result publicValues,())

theorem computation : computed = expected := by native_decide

theorem checked : R publicValues witness := accept _ _ computation
end RLN.Signal
