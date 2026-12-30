/-
  FutureHistory: Formal Verification of 50-Year Earth Civilizational Trajectories (2027–2077)
  and 10-Year US–China AI Industrial Competition Micro-Psychohistory (2027–2037).
  Root module hub importing all 13 core mathematical kernels, civilizational axioms,
  regime dynamics, domain theorem libraries, regional divergence proofs,
  52-year global Monte Carlo V2 certificates, and 23-snapshot semi-annual US–China
  competition theorems & certificates.
  All 14 modules compile cleanly under Lean 4.37.1 with zero `sorry`, zero `native_decide`,
  and zero bare `axiom`.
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
import FutureHistory.RegionalDivergence
import FutureHistory.ChronicleProofs
import FutureHistory.USChinaCompetition
import FutureHistory.USChinaChronicleProofs
import FutureHistory.MicroLivesProofs

namespace FutureHistory

/-- Study horizon constants: Base year 2026, 50-year prediction window 2027–2077. -/
def baseYear : Nat := 2026
def startYear : Nat := 2027
def endYear : Nat := 2077
def horizonYears : Nat := endYear - startYear

theorem horizon_is_fifty_years : horizonYears = 50 := rfl

end FutureHistory
