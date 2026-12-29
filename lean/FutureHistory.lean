/-
  FutureHistory: Formal Verification of 50-Year Earth Civilizational Trajectories (2027–2077)
  Root module hub. All theorems in this library must compile with zero `sorry` and zero bare `axiom`.
-/

namespace FutureHistory

/-- Study horizon constants: Base year 2026, 50-year prediction window 2027–2077. -/
def baseYear : Nat := 2026
def startYear : Nat := 2027
def endYear : Nat := 2077
def horizonYears : Nat := endYear - startYear

theorem horizon_is_fifty_years : horizonYears = 50 := rfl

end FutureHistory
