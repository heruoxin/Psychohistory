/-
  FutureHistory: Formal Verification of 50-Year Earth Civilizational Trajectories (2027–2077)
  Root module hub importing all core mathematical kernels, civilizational axioms,
  regime dynamics, domain theorem libraries, and 60% credible interval certificate verifiers.
  All theorems compile cleanly under Lean 4.37.1 with zero `sorry` and zero bare `axiom`.
-/

import FutureHistory.Basic
import FutureHistory.Axioms
import FutureHistory.Regimes
import FutureHistory.StochasticCI
import FutureHistory.MacroDynamics
import FutureHistory.TripartiteGame
import FutureHistory.GovernanceSovereignty
import FutureHistory.PhysicalMorphology
import FutureHistory.EpistemicsLaw

namespace FutureHistory

/-- Study horizon constants: Base year 2026, 50-year prediction window 2027–2077. -/
def baseYear : Nat := 2026
def startYear : Nat := 2027
def endYear : Nat := 2077
def horizonYears : Nat := endYear - startYear

theorem horizon_is_fifty_years : horizonYears = 50 := rfl

end FutureHistory
