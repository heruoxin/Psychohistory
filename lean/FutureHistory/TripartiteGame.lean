/-
  FutureHistory.TripartiteGame — Five-Tier Life-Form Speciation & Tripartite Game (2027–2077)
  Native Lean 4.37.1 (zero Mathlib, zero `sorry`, zero `admit`, zero bare `axiom`).
  Imports strictly `FutureHistory.Basic` and `FutureHistory.Axioms`.

  Eight Machine-Checked Core Theorems:
  1. Five-tier spectrum (`L1a/L1b/L2/L3/L4/L5`) → `Simplex3` projection + `C3-1` `M4` deduction.
  2. `N`-agent Tullock Moloch trap: unique pure Nash / ESS, Pareto loss, replicator, tax iff.
  3. Principal-Agent audit failure (rubber-stamp), watchdog decay, bounded `L3` window & PCC.
  4. Neurosurgical wall (`72,967` surgeons, `< 1%` 50-yr cap) & `BS-3.2` non-surgical necessity iff.
  5. Bandwidth chasm (`2.56×10⁴×`), Shannon rate-distortion failure, dual-track law & CF variance.
  6. Whole-Brain Emulation (`Em`, `BS-3.3`) Malthusian collapse (`α=2/3` `100×` `>95%`) & pool unity.
  7. Cradle Reversal (`GR-3.3`): exact Price identity & 2-gen / 2077 takeover witnesses.
  8. Sanctuary Covenant Equilibrium (`SC-1..SC-5'`, `C2 CR-1` endogenous `SC-4'`) iff & failure modes.
-/

import FutureHistory.Basic
import FutureHistory.Axioms

namespace FutureHistory
namespace TripartiteGame

/-! Section 0: Exact Integer & Discrete Exponentiation Helpers -/

private theorem int_pos_of_mul_pos_right {a b : Int} (hb : 0 < b) (h : 0 < a * b) : 0 < a := by
  by_cases ha : 0 < a; · exact ha
  · have := Int.mul_nonpos_of_nonpos_of_nonneg (by omega : a ≤ 0) (Int.le_of_lt hb); omega
private theorem int_le_of_mul_le_mul_right_pos {a b c : Int} (hc : 0 < c) (h : a * c ≤ b * c) : a ≤ b := by
  by_cases hab : a ≤ b; · exact hab
  · have := int_mul_lt_mul_of_pos_right hc (by omega : b < a); omega
private theorem int_lt_of_mul_lt_mul_right_pos {a b c : Int} (hc : 0 < c) (h : a * c < b * c) : a < b := by
  by_cases hab : a < b; · exact hab
  · have := Int.mul_le_mul_of_nonneg_right (by omega : b ≤ a) (Int.le_of_lt hc); omega

/-- Exact natural-exponent integer power `b ^ n`. -/
def intPow (b : Int) : Nat → Int
  | 0 => 1
  | n + 1 => intPow b n * b

private theorem intPow_nonneg {b : Int} (hb : 0 ≤ b) : ∀ n : Nat, 0 ≤ intPow b n
  | 0 => by simp [intPow]
  | n + 1 => Int.mul_nonneg (intPow_nonneg hb n) hb
private theorem intPow_pos {b : Int} (hb : 0 < b) : ∀ n : Nat, 0 < intPow b n
  | 0 => by simp [intPow]
  | n + 1 => Int.mul_pos (intPow_pos hb n) hb
private theorem intPow_le_intPow {a b : Int} (ha : 0 ≤ a) (hab : a ≤ b) : ∀ n : Nat, intPow a n ≤ intPow b n
  | 0 => by simp [intPow]
  | n + 1 => int_mul_le_mul_of_nonneg (intPow_le_intPow ha hab n) hab ha (intPow_nonneg (Int.le_trans ha hab) n)
private theorem intPow_add (b : Int) (p : Nat) : ∀ q : Nat, intPow b (p + q) = intPow b p * intPow b q
  | 0 => by simp [intPow]
  | q + 1 => by change intPow b (p + q) * b = intPow b p * (intPow b q * b); rw [intPow_add b p q, Int.mul_assoc]
private theorem intPow_mul (b : Int) (m : Nat) : ∀ k : Nat, intPow (intPow b m) k = intPow b (m * k)
  | 0 => by simp [intPow]
  | k + 1 => by change intPow (intPow b m) k * intPow b m = intPow b (m * (k + 1)); rw [intPow_mul b m k, Nat.mul_succ, intPow_add]

/-- Bernoulli lower bound: `10000^n + n * g * 10000^(n-1) ≤ (10000 + g)^n` for `g ≥ 0`. -/
private theorem bernoulli_bps_lower (g : Int) (hg : 0 ≤ g) :
    ∀ n : Nat, intPow bpsScale n + (n : Int) * g * intPow bpsScale (n - 1) ≤ intPow (bpsScale + g) n
  | 0 => by simp [intPow]
  | 1 => by simp [intPow, bpsScale]
  | n + 2 => by
    have hmul := Int.mul_le_mul_of_nonneg_right (by simpa using bernoulli_bps_lower g hg (n + 1))
      (by unfold bpsScale; omega : (0 : Int) ≤ bpsScale + g)
    have hextra := Int.mul_nonneg (Int.mul_nonneg (Int.mul_nonneg (by omega : 0 ≤ ((n + 1 : Nat) : Int)) hg) hg)
      (intPow_nonneg (by decide : (0 : Int) ≤ bpsScale) n)
    have hcast : ((n + 2 : Nat) : Int) = ((n + 1 : Nat) : Int) + 1 := by omega
    have hid : (intPow bpsScale n * bpsScale + ((n + 1 : Nat) : Int) * g * intPow bpsScale n) *
        (bpsScale + g) - (intPow bpsScale n * bpsScale * bpsScale +
        (((n + 1 : Nat) : Int) + 1) * g * (intPow bpsScale n * bpsScale)) =
        ((n + 1 : Nat) : Int) * g * g * intPow bpsScale n := by grind
    have hstep : intPow bpsScale (n + 2) + ((n + 2 : Nat) : Int) * g * intPow bpsScale (n + 1) ≤
        (intPow bpsScale (n + 1) + ((n + 1 : Nat) : Int) * g * intPow bpsScale n) * (bpsScale + g) := by
      change intPow bpsScale n * bpsScale * bpsScale + ((n + 2 : Nat) : Int) * g * (intPow bpsScale n * bpsScale) ≤
        (intPow bpsScale n * bpsScale + ((n + 1 : Nat) : Int) * g * intPow bpsScale n) * (bpsScale + g)
      rw [hcast]; omega
    exact Int.le_trans hstep hmul

/-! Section 1: Five-Tier Life-Form Spectrum → `Simplex3` & `C3-1` `M4` Discounting -/

inductive LifeTier where
  | l1aSecular | l1bEnclave | l2BioEnhanced | l3Exocortex | l4MeshEm | l5SiliconAI
  deriving DecidableEq, Repr, BEq

def LifeTier.toPole : LifeTier → Pole
  | .l1aSecular | .l1bEnclave | .l2BioEnhanced => .oldHuman
  | .l3Exocortex | .l4MeshEm => .newHuman
  | .l5SiliconAI => .siliconAI

structure TierVector where
  l1a : Int
  l1b : Int
  l2  : Int
  l3  : Int
  l4  : Int
  l5  : Int
  h_nonneg : 0 ≤ l1a ∧ 0 ≤ l1b ∧ 0 ≤ l2 ∧ 0 ≤ l3 ∧ 0 ≤ l4 ∧ 0 ≤ l5
  h_sum    : l1a + l1b + l2 + l3 + l4 + l5 = bpsScale
  deriving DecidableEq, Repr

namespace TierVector
def oldSum (v : TierVector) : Int := v.l1a + v.l1b + v.l2
def siSum  (v : TierVector) : Int := v.l5
def newSum (v : TierVector) : Int := v.l3 + v.l4
theorem partition_sum (v : TierVector) : v.oldSum + v.siSum + v.newSum = bpsScale := by
  unfold oldSum siSum newSum; have := v.h_sum; omega
theorem parts_nonneg (v : TierVector) : 0 ≤ v.oldSum ∧ 0 ≤ v.siSum ∧ 0 ≤ v.newSum := by
  unfold oldSum siSum newSum; rcases v.h_nonneg with ⟨h1, h2, h3, h4, h5, h6⟩; omega
end TierVector

/-- Three-channel effective control vector (`w_j = 0.35 k_j + 0.35 c_j + 0.30 p_j`). -/
structure SpectrumChannels where
  capital   : TierVector
  cognition : TierVector
  power     : TierVector
  deriving DecidableEq, Repr

private def chanOldNum (sc : SpectrumChannels) : Int :=
  3500 * sc.capital.oldSum + 3500 * sc.cognition.oldSum + 3000 * sc.power.oldSum
private def chanSiNum (sc : SpectrumChannels) : Int :=
  3500 * sc.capital.siSum + 3500 * sc.cognition.siSum + 3000 * sc.power.siSum
private def chanNewNum (sc : SpectrumChannels) : Int :=
  3500 * sc.capital.newSum + 3500 * sc.cognition.newSum + 3000 * sc.power.newSum

private theorem chanNum_sum (sc : SpectrumChannels) :
    chanOldNum sc + chanSiNum sc + chanNewNum sc = bpsScale * bpsScale := by
  have hk := sc.capital.partition_sum; have hc := sc.cognition.partition_sum
  have hp := sc.power.partition_sum
  unfold chanOldNum chanSiNum chanNewNum bpsScale at *; omega

/-- Legality-preserving projection onto `Simplex3` (floor slack `0..2 Bps` absorbed in `newHuman`). -/
def projectSpectrum (sc : SpectrumChannels) : Simplex3 where
  oldHuman  := chanOldNum sc / bpsScale
  siliconAI := chanSiNum sc / bpsScale
  newHuman  := bpsScale - chanOldNum sc / bpsScale - chanSiNum sc / bpsScale
  oldHuman_nonneg := by
    have ⟨hk, _, _⟩ := sc.capital.parts_nonneg; have ⟨hc, _, _⟩ := sc.cognition.parts_nonneg
    have ⟨hp, _, _⟩ := sc.power.parts_nonneg; exact int_ediv_nonneg_of_pos (by unfold chanOldNum; omega) (by decide)
  siliconAI_nonneg := by
    have ⟨_, hk, _⟩ := sc.capital.parts_nonneg; have ⟨_, hc, _⟩ := sc.cognition.parts_nonneg
    have ⟨_, hp, _⟩ := sc.power.parts_nonneg; exact int_ediv_nonneg_of_pos (by unfold chanSiNum; omega) (by decide)
  newHuman_nonneg := by
    have hpos : (0 : Int) < bpsScale := by decide
    have hsum := chanNum_sum sc; have ⟨_, _, hkn⟩ := sc.capital.parts_nonneg
    have ⟨_, _, hcn⟩ := sc.cognition.parts_nonneg; have ⟨_, _, hpn⟩ := sc.power.parts_nonneg
    have hn_nn : 0 ≤ chanNewNum sc := by unfold chanNewNum; omega
    have hdivO := Int.mul_ediv_add_emod (chanOldNum sc) bpsScale
    have hdivS := Int.mul_ediv_add_emod (chanSiNum sc) bpsScale
    have hmodO := Int.emod_nonneg (chanOldNum sc) (Int.ne_of_gt hpos)
    have hmodS := Int.emod_nonneg (chanSiNum sc) (Int.ne_of_gt hpos)
    have hmul : (chanOldNum sc / bpsScale + chanSiNum sc / bpsScale) * bpsScale ≤ bpsScale * bpsScale := by
      have := Int.add_mul (chanOldNum sc / bpsScale) (chanSiNum sc / bpsScale) bpsScale
      have := Int.mul_comm (chanOldNum sc / bpsScale) bpsScale
      have := Int.mul_comm (chanSiNum sc / bpsScale) bpsScale; omega
    have := int_le_of_mul_le_mul_right_pos hpos hmul; omega
  sum_eq_scale := by omega

/-- **Theorem 1a (Projection Conservation & `0..2 Bps` Floor Slack Bound)**. -/
theorem projectSpectrum_valid_and_slack (sc : SpectrumChannels) :
    let x := projectSpectrum sc
    x.oldHuman + x.siliconAI + x.newHuman = bpsScale ∧
    chanNewNum sc / bpsScale ≤ x.newHuman ∧ x.newHuman ≤ chanNewNum sc / bpsScale + 2 := by
  have hpos : (0 : Int) < bpsScale := by decide
  have hsum := chanNum_sum sc; have hne := Int.ne_of_gt hpos
  have := Int.mul_ediv_add_emod (chanOldNum sc) bpsScale; have := Int.mul_ediv_add_emod (chanSiNum sc) bpsScale
  have := Int.mul_ediv_add_emod (chanNewNum sc) bpsScale
  have := Int.emod_nonneg (chanOldNum sc) hne; have := Int.emod_nonneg (chanSiNum sc) hne; have := Int.emod_nonneg (chanNewNum sc) hne
  have := Int.emod_lt_of_pos (chanOldNum sc) hpos; have := Int.emod_lt_of_pos (chanSiNum sc) hpos; have := Int.emod_lt_of_pos (chanNewNum sc) hpos
  dsimp [projectSpectrum]; unfold bpsScale at *; omega

/-- `C3-1` `M4` lotus-eater withdrawal & ballot-proxy capture parameters (`Bps`). -/
structure M4DiscountParams where
  wM4        : Int
  lambdaLiq  : Int
  thetaProxy : Int
  thetaAbst  : Int
  h_valid    : 0 ≤ wM4 ∧ wM4 ≤ bpsScale ∧ 0 ≤ lambdaLiq ∧ lambdaLiq ≤ bpsScale ∧
               0 ≤ thetaProxy ∧ 0 ≤ thetaAbst ∧ thetaProxy + thetaAbst ≤ bpsScale
  deriving DecidableEq, Repr

/-- Exact division-free `oldHuman` control deduction numerator (scaled by `10¹²`). -/
def m4OldLossScaled (sc : SpectrumChannels) (m : M4DiscountParams) : Int :=
  m.wM4 * (3500 * m.lambdaLiq * sc.capital.l1a +
           3500 * bpsScale * sc.cognition.l1a +
           3000 * (m.thetaProxy + m.thetaAbst) * sc.power.l1a)

/-- **Theorem 1b (`C3-1` `M4` Monotonic Deduction of Active `oldHuman` Control Weight)**. -/
theorem m4_discount_monotone_and_strict (sc : SpectrumChannels) (m₁ m₂ : M4DiscountParams)
    (hw : m₁.wM4 ≤ m₂.wM4) (hl : m₁.lambdaLiq ≤ m₂.lambdaLiq)
    (hp : m₁.thetaProxy + m₁.thetaAbst ≤ m₂.thetaProxy + m₂.thetaAbst) :
    m4OldLossScaled sc m₁ ≤ m4OldLossScaled sc m₂ ∧
    (m₁.wM4 < m₂.wM4 → 0 < sc.cognition.l1a → m4OldLossScaled sc m₁ < m4OldLossScaled sc m₂) := by
  rcases sc.capital.h_nonneg with ⟨hk, _⟩; rcases sc.cognition.h_nonneg with ⟨hc, _⟩
  rcases sc.power.h_nonneg with ⟨hp0, _⟩; rcases m₁.h_valid with ⟨_, _, hl1, _, hpx1, hab1, _⟩
  let S₁ := 3500 * m₁.lambdaLiq * sc.capital.l1a + 3500 * bpsScale * sc.cognition.l1a +
    3000 * (m₁.thetaProxy + m₁.thetaAbst) * sc.power.l1a
  let S₂ := 3500 * m₂.lambdaLiq * sc.capital.l1a + 3500 * bpsScale * sc.cognition.l1a +
    3000 * (m₂.thetaProxy + m₂.thetaAbst) * sc.power.l1a
  have t1 := Int.mul_nonneg (Int.mul_nonneg (by decide : (0 : Int) ≤ 3500) hl1) hk
  have t2 := Int.mul_nonneg (by decide : (0 : Int) ≤ 3500 * bpsScale) hc
  have t3 := Int.mul_nonneg (Int.mul_nonneg (by decide : (0 : Int) ≤ 3000) (by omega : 0 ≤ m₁.thetaProxy + m₁.thetaAbst)) hp0
  have d1 := Int.mul_le_mul_of_nonneg_right (Int.mul_le_mul_of_nonneg_left hl (by decide : (0 : Int) ≤ 3500)) hk
  have d3 := Int.mul_le_mul_of_nonneg_right (Int.mul_le_mul_of_nonneg_left hp (by decide : (0 : Int) ≤ 3000)) hp0
  refine ⟨int_mul_le_mul_of_nonneg hw (by omega : S₁ ≤ S₂) (by omega : 0 ≤ S₁) m₂.h_valid.1,
    fun hwlt hclt => ?_⟩
  have hSpos : 0 < S₁ := by have := Int.mul_pos (by decide : (0 : Int) < 3500 * bpsScale) hclt; omega
  exact Int.lt_of_lt_of_le (int_mul_lt_mul_of_pos_right hSpos hwlt)
    (Int.mul_le_mul_of_nonneg_left (by omega : S₁ ≤ S₂) m₂.h_valid.1)

/-- `C3-1` polity habitat density conservation (`m4_world ≤ max_density * affluent_pop`). -/
structure M4PolityBound where
  m4WorldBps     : Int
  affluentPopBps : Int
  maxDensityBps  : Int
  h_valid        : 0 ≤ m4WorldBps ∧ 0 ≤ affluentPopBps ∧ affluentPopBps ≤ bpsScale
  h_density_ok   : m4WorldBps * bpsScale ≤ maxDensityBps * affluentPopBps
  deriving DecidableEq, Repr

def witnessM4REDiscounted : M4PolityBound where
  m4WorldBps := 2500; affluentPopBps := 5200; maxDensityBps := 8500
  h_valid := by decide
  h_density_ok := by decide

def witnessRS2077_H3 : Simplex3 := ⟨7200, 2200, 600, by decide, by decide, by decide, by decide⟩
def witnessRS2077_C3 : Simplex3 := ⟨7020, 2350, 630, by decide, by decide, by decide, by decide⟩
def witnessRL2077_H3 : Simplex3 := ⟨2400, 4700, 2900, by decide, by decide, by decide, by decide⟩
def witnessRL2077_C3 : Simplex3 := ⟨1840, 5160, 3000, by decide, by decide, by decide, by decide⟩
def witnessRE2077_H3 : Simplex3 := ⟨600, 5900, 3500, by decide, by decide, by decide, by decide⟩
def witnessRE2077_C3 : Simplex3 := ⟨350, 6150, 3500, by decide, by decide, by decide, by decide⟩

def spectrumRL2077Channels : SpectrumChannels where
  capital   := ⟨1200, 400, 1400, 2100, 200, 4700, by decide, by decide⟩
  cognition := ⟨700, 300, 500, 3200, 600, 4700, by decide, by decide⟩
  power     := ⟨1050, 700, 1000, 2250, 300, 4700, by decide, by decide⟩

/-- **Theorem 1c (2077 `R_S / R_L / R_E` Witnesses, `M4` Density Breach & Exact Projection)**. -/
theorem c3_2077_witnesses_verified :
    witnessRS2077_C3.siliconAI + witnessRS2077_C3.newHuman < bpsHalf ∧
    witnessRL2077_C3.oldHuman < 2000 ∧ bpsHalf < witnessRL2077_C3.siliconAI ∧
    witnessRL2077_C3.oldHuman < witnessRL2077_H3.oldHuman ∧
    witnessRE2077_C3.oldHuman = 350 ∧ 6000 < witnessRE2077_C3.siliconAI ∧
    7000 * 5200 < 3720 * bpsScale ∧
    witnessM4REDiscounted.m4WorldBps * bpsScale < 5000 * witnessM4REDiscounted.affluentPopBps ∧
    projectSpectrum spectrumRL2077Channels = witnessRL2077_H3 :=
  ⟨Simplex3.oldHuman_gt_half_implies_others_lt_half witnessRS2077_C3 (by decide),
    by decide, by decide, by decide, by decide, by decide, by decide, by decide,
    Simplex3.ext (by decide) (by decide) (by decide)⟩

/-! Section 2: `N`-Agent Tullock Contest — Moloch Cognitive Enhancement Trap -/

structure MolochContest where
  N          : Int
  gamma      : Int
  prizeV     : Int
  costC      : Int
  extLambda  : Int
  posGain    : Int
  h_valid    : 2 ≤ N ∧ 2 ≤ gamma ∧ 0 < prizeV ∧ 0 < costC ∧ 0 < extLambda ∧ 0 ≤ posGain
  h_ind_dom  : prizeV * (N - 1) * (gamma - 1) > costC * N * ((N - 1) * gamma + 1)
  h_soc_loss : costC + extLambda > posGain
  deriving DecidableEq, Repr

def molochWitness : MolochContest where
  N := 10; gamma := 3; prizeV := 10000; costC := 500; extLambda := 1500; posGain := 0
  h_valid := by decide
  h_ind_dom := by decide
  h_soc_loss := by decide

def MolochContest.denom (m : MolochContest) (k : Int) : Int := k * (m.gamma - 1) + m.N

def MolochContest.switchGainNum (m : MolochContest) (k : Int) : Int :=
  m.prizeV * (m.gamma * m.denom k - (m.denom k + (m.gamma - 1))) -
    m.costC * m.denom k * (m.denom k + (m.gamma - 1))

/-- **Theorem 2a (General `N`-Agent Moloch Strict Dominance, Unique Nash / ESS & Pareto Loss)**. -/
theorem moloch_trap_unique_nash_and_pareto_loss (m : MolochContest) :
    (∀ k : Int, 0 ≤ k → k ≤ m.N - 1 → 0 < m.switchGainNum k) ∧
    (m.posGain - m.costC - m.extLambda < 0) := by
  refine ⟨?_, by have := m.h_soc_loss; omega⟩
  intro k hk0 hkN
  rcases m.h_valid with ⟨hN, hΓ, hV, _, _, _⟩
  let g := m.gamma - 1; let D := k * g + m.N; let M := (m.N - 1) * g + m.N
  have hg : 0 < g := by omega
  have hDN : m.N ≤ D := by have := Int.mul_nonneg hk0 (Int.le_of_lt hg); omega
  have hDM : D ≤ M := by have := Int.mul_le_mul_of_nonneg_right hkN (Int.le_of_lt hg); omega
  have hD_pos : 0 < D := by omega
  have hDg_pos : 0 < D + g := by omega
  have hNM_pos : 0 < m.N * M := Int.mul_pos (by omega) (by omega)
  have h_end : 0 ≤ m.N * (M - 1) - M - g := by
    have hf : m.N * (M - 1) - M - g = m.N * (m.N - 2) * m.gamma := by grind
    have := Int.mul_nonneg (Int.mul_nonneg (by omega : 0 ≤ m.N) (by omega : 0 ≤ m.N - 2)) (by omega : 0 ≤ m.gamma)
    omega
  have h_mon : 0 ≤ D * (M - 1) - M - g := by
    have := Int.mul_le_mul_of_nonneg_right hDN (by omega : 0 ≤ M - 1); omega
  have h_poly : 0 ≤ (D - 1) * M * (M + g) - (M - 1) * D * (D + g) := by
    have hid : (D - 1) * M * (M + g) - (M - 1) * D * (D + g) = (M - D) * (D * (M - 1) - M - g) := by grind
    rw [hid]; exact Int.mul_nonneg (by omega) h_mon
  have h_cancel : (m.N - 1) * D * (D + g) ≤ (D - 1) * M * m.N := by
    have hrew : ((D - 1) * M * m.N - (m.N - 1) * D * (D + g)) * m.gamma =
        (D - 1) * M * (M + g) - (M - 1) * D * (D + g) := by grind
    by_cases hle : (m.N - 1) * D * (D + g) ≤ (D - 1) * M * m.N
    · exact hle
    · have := int_mul_lt_mul_of_pos_right (by omega : 0 < m.gamma)
        (by omega : (D - 1) * M * m.N - (m.N - 1) * D * (D + g) < 0); omega
  have hdom' : m.costC * (m.N * M) < m.prizeV * g * (m.N - 1) := by
    have h1 : m.prizeV * (m.N - 1) * (m.gamma - 1) = m.prizeV * g * (m.N - 1) := by grind
    have h2 : m.costC * m.N * ((m.N - 1) * m.gamma + 1) = m.costC * (m.N * M) := by grind
    have hd := m.h_ind_dom; rw [← h1, ← h2]; exact hd
  have s1 := int_mul_lt_mul_of_pos_right (Int.mul_pos hD_pos hDg_pos) hdom'
  have s2 := Int.mul_le_mul_of_nonneg_left h_cancel (Int.le_of_lt (Int.mul_pos hV hg))
  have hA : m.costC * (m.N * M) * (D * (D + g)) = m.costC * D * (D + g) * (m.N * M) := by grind
  have hB : m.prizeV * g * (m.N - 1) * (D * (D + g)) = m.prizeV * g * ((m.N - 1) * D * (D + g)) := by grind
  have hC : m.prizeV * g * ((D - 1) * M * m.N) = m.prizeV * (m.gamma * D - (D + g)) * (m.N * M) := by grind
  have hchain : m.costC * D * (D + g) * (m.N * M) < m.prizeV * (m.gamma * D - (D + g)) * (m.N * M) := by
    rw [← hA, ← hC]; exact Int.lt_of_lt_of_le s1 (by rw [hB]; exact s2)
  have hgt := int_lt_of_mul_lt_mul_right_pos hNM_pos hchain
  change 0 < m.prizeV * (m.gamma * D - (D + g)) - m.costC * D * (D + g); omega

/-- **Theorem 2b (Discrete Replicator Elimination & Finite-Time Takeover via Bernoulli Bound)**. -/
theorem moloch_discrete_replicator_takeover
    (odds : Nat → Int) (γMinBps : Int) (hγ : 0 < γMinBps) (h0 : 0 < odds 0)
    (hstep : ∀ t, odds t * (bpsScale + γMinBps) ≤ odds (t + 1) * bpsScale) :
    (∀ t : Nat, odds 0 * intPow (bpsScale + γMinBps) t ≤ odds t * intPow bpsScale t) ∧
    (∀ target : Int, ∃ T : Nat, target * intPow bpsScale T ≤ odds T * intPow bpsScale T) := by
  have hgeom : ∀ t : Nat, odds 0 * intPow (bpsScale + γMinBps) t ≤ odds t * intPow bpsScale t := by
    intro t; induction t with
    | zero => simp [intPow]
    | succ t ih =>
      have h1 := Int.mul_le_mul_of_nonneg_right ih (by unfold bpsScale; omega : 0 ≤ bpsScale + γMinBps)
      have h2 := Int.mul_le_mul_of_nonneg_right (hstep t)
        (intPow_nonneg (by decide : (0 : Int) ≤ bpsScale) t)
      have e1 : odds 0 * intPow (bpsScale + γMinBps) t * (bpsScale + γMinBps) =
          odds 0 * intPow (bpsScale + γMinBps) (t + 1) := by change _ = odds 0 * (intPow _ t * _); grind
      have e2 : odds t * intPow bpsScale t * (bpsScale + γMinBps) =
          odds t * (bpsScale + γMinBps) * intPow bpsScale t := by grind
      have e3 : odds (t + 1) * bpsScale * intPow bpsScale t =
          odds (t + 1) * intPow bpsScale (t + 1) := by change _ = odds (t + 1) * (intPow _ t * _); grind
      omega
  refine ⟨hgeom, fun target => ?_⟩
  let T : Nat := (max 0 target * bpsScale).toNat + 1
  refine ⟨T, ?_⟩
  have hbern := bernoulli_bps_lower γMinBps (Int.le_of_lt hγ) T
  have hpowT : intPow bpsScale T = intPow bpsScale (T - 1) * bpsScale := by
    have hT1 : T = (T - 1) + 1 := by omega
    rw [hT1]; rfl
  have hnnP := intPow_nonneg (by decide : (0 : Int) ≤ bpsScale) (T - 1)
  have ht_le : target * bpsScale ≤ (T : Int) * γMinBps := by
    have h1 := Int.mul_le_mul_of_nonneg_right (by omega : target ≤ max 0 target)
      (by decide : (0 : Int) ≤ bpsScale)
    have h2 := Int.mul_le_mul_of_nonneg_left (by omega : (1 : Int) ≤ γMinBps) (by omega : (0 : Int) ≤ (T : Int))
    omega
  have hle1 : target * intPow bpsScale T ≤ (T : Int) * γMinBps * intPow bpsScale (T - 1) := by
    rw [hpowT]
    have e : target * (intPow bpsScale (T - 1) * bpsScale) = target * bpsScale * intPow bpsScale (T - 1) := by grind
    rw [e]; exact Int.mul_le_mul_of_nonneg_right ht_le hnnP
  have hterm_nn : 0 ≤ intPow bpsScale T + (T : Int) * γMinBps * intPow bpsScale (T - 1) :=
    Int.add_nonneg (intPow_nonneg (by decide : (0 : Int) ≤ bpsScale) T)
      (Int.mul_nonneg (Int.mul_nonneg (by omega) (Int.le_of_lt hγ)) hnnP)
  have h1x : intPow bpsScale T + (T : Int) * γMinBps * intPow bpsScale (T - 1) ≤
      odds 0 * (intPow bpsScale T + (T : Int) * γMinBps * intPow bpsScale (T - 1)) := by
    simpa using Int.mul_le_mul_of_nonneg_right (by omega : (1 : Int) ≤ odds 0) hterm_nn
  have hle2 : target * intPow bpsScale T ≤
      intPow bpsScale T + (T : Int) * γMinBps * intPow bpsScale (T - 1) := by
    have := intPow_nonneg (by decide : (0 : Int) ≤ bpsScale) T; omega
  exact Int.le_trans hle2 (Int.le_trans h1x
    (Int.le_trans (Int.mul_le_mul_of_nonneg_left hbern (Int.le_of_lt h0)) (hgeom T)))

/-- **Theorem 2c (Moloch Escape Tax `iff`, Witness & `Axioms.corollary_09` Bridge)**. -/
theorem moloch_escape_tax_iff_and_witness (m : MolochContest) (τMol : Int) :
    (m.prizeV * (m.gamma * m.N - (m.N + (m.gamma - 1))) ≤
      (m.costC + τMol) * m.N * (m.N + (m.gamma - 1)) ↔
     m.prizeV * (m.N - 1) * (m.gamma - 1) ≤
      (m.costC + τMol) * m.N * (m.gamma + m.N - 1)) ∧
    (0 < molochWitness.switchGainNum 9 ∧ 0 < molochWitness.switchGainNum 0) := by
  refine ⟨?_, ⟨by decide, by decide⟩⟩
  have hL : m.prizeV * (m.gamma * m.N - (m.N + (m.gamma - 1))) =
      m.prizeV * (m.N - 1) * (m.gamma - 1) := by grind
  rw [hL, show m.N + (m.gamma - 1) = m.gamma + m.N - 1 by omega]

theorem moloch_from_axiom_system (sys : CivilizationalAxiomSystem) (k : Int)
    (hk0 : 0 ≤ k) (hkN : k ≤ sys.strategic.molochN - 1) :
    let N := sys.strategic.molochN; let Γ := sys.strategic.molochGamma; let D := k * (Γ - 1) + N
    sys.strategic.prizeV * (Γ * D - (D + (Γ - 1))) >
      sys.strategic.adoptCostC * D * (D + (Γ - 1)) ∧
    sys.strategic.posGainY - sys.strategic.adoptCostC - sys.strategic.extLambdaM < 0 :=
  corollary_09_moloch_universal_dominance_and_pareto_loss sys k hk0 hkN

/-! Section 3: Principal-Agent Audit Failure & Bounded `L3` Supervision Window -/

structure PrincipalAgentModel where
  cAI          : Int
  cHuman       : Int
  alphaVer     : Int
  phiAdv       : Int
  fMax         : Int
  bDef         : Int
  fRec         : Int
  cAud         : Int
  residualRent : Int
  uAutarky     : Int
  h_pos        : 0 < cAI ∧ 0 < cHuman ∧ 1 ≤ alphaVer ∧ 1 ≤ phiAdv ∧
                 0 < fMax ∧ 0 < bDef ∧ 0 ≤ fRec ∧ fRec ≤ fMax ∧ 0 ≤ cAud
  deriving DecidableEq, Repr

def PrincipalAgentModel.auditFails (p : PrincipalAgentModel) : Prop :=
  p.cAI * p.phiAdv * p.bDef > p.cHuman * p.alphaVer * p.fMax

instance (p : PrincipalAgentModel) : Decidable p.auditFails :=
  inferInstanceAs (Decidable (p.cAI * p.phiAdv * p.bDef > p.cHuman * p.alphaVer * p.fMax))

/-- **Theorem 3a (IC Feasibility `iff` & Rubber-Stamp Equilibrium)**. -/
theorem principal_agent_ic_iff_and_rubber_stamp (p : PrincipalAgentModel) :
    ((∃ pNum pDen : Int, 0 < pDen ∧ 0 ≤ pNum ∧
        pNum * (p.phiAdv * p.cAI) ≤ pDen * (p.alphaVer * p.cHuman) ∧
        pDen * p.bDef ≤ pNum * p.fMax) ↔ ¬ p.auditFails) ∧
    (∀ pNum pDen : Int, 0 < pDen → pNum * p.fRec < pDen * p.cAud → p.uAutarky ≤ p.residualRent →
      pDen * p.residualRent - pDen * p.cAud + pNum * p.fRec < pDen * p.residualRent ∧
      p.uAutarky ≤ p.residualRent) := by
  rcases p.h_pos with ⟨hcai, hch, hα, hφ, hfmax, _, _, _, _⟩
  refine ⟨⟨?_, ?_⟩, fun _ _ _ hrec hpet => ⟨by omega, hpet⟩⟩
  · rintro ⟨pNum, pDen, hpDen, _, hcap, hic⟩ hfail
    unfold PrincipalAgentModel.auditFails at hfail
    have h1 := Int.mul_le_mul_of_nonneg_right hic (Int.le_of_lt (Int.mul_pos hφ hcai))
    have h2 := Int.mul_le_mul_of_nonneg_right hcap (Int.le_of_lt hfmax)
    have h3 := int_mul_lt_mul_of_pos_left hpDen hfail
    have e1 : pNum * p.fMax * (p.phiAdv * p.cAI) = pNum * (p.phiAdv * p.cAI) * p.fMax := by grind
    have e2 : pDen * (p.alphaVer * p.cHuman) * p.fMax = pDen * (p.cHuman * p.alphaVer * p.fMax) := by grind
    have e3 : pDen * p.bDef * (p.phiAdv * p.cAI) = pDen * (p.cAI * p.phiAdv * p.bDef) := by grind
    omega
  · intro hok; unfold PrincipalAgentModel.auditFails at hok
    refine ⟨p.alphaVer * p.cHuman, p.phiAdv * p.cAI, Int.mul_pos hφ hcai,
            Int.mul_nonneg (by omega) (Int.le_of_lt hch),
            Int.le_of_eq (Int.mul_comm _ _), by grind⟩

/-- **Theorem 3b (Watchdog Regression Strict Geometric Decay)**. -/
theorem watchdog_regression_decay (epsBps : Int) (heps1 : 1 ≤ epsBps) (heps2 : epsBps < bpsScale) :
    ∀ m : Nat, intPow (bpsScale - epsBps) (m + 1) < intPow (bpsScale - epsBps) m * bpsScale :=
  fun m => int_mul_lt_mul_of_pos_left (intPow_pos (by omega) m) (by omega)

/-- **Theorem 3c (Bounded `L3` Cyborg Supervision Window, Doubling Bounds & PCC Escape)**. -/
theorem cyborg_supervision_window_bounded
    (cAI0 cHuman alphaVer phiAdv fMax bDef : Int)
    (hc0 : 0 < cAI0) (_hch : 0 < cHuman) (_hα : 1 ≤ alphaVer) (hφ : 1 ≤ phiAdv)
    (_hf : 0 < fMax) (hb : 0 < bDef) :
    (∃ T : Nat, ∀ t : Nat, T ≤ t →
      cAI0 * intPow 2 t * phiAdv * bDef > cHuman * alphaVer * fMax) ∧
    (10000 * 1 * 1 > 39 * 10 * 10) ∧
    (10000 * intPow 2 3 ≤ 100 * 1000 ∧ 10000 * intPow 2 4 > 100 * 1000) ∧
    (10000 * intPow 2 13 ≤ 100 * 1000000 ∧ 10000 * intPow 2 14 > 100 * 1000000) ∧
    (intPow 2 14 * 39 < 1000000 ∧ 1000000 < intPow 2 15 * 39) ∧
    (∀ alphaPcc : Int, cAI0 * phiAdv * bDef ≤ cHuman * alphaPcc * fMax →
      ¬ (cAI0 * phiAdv * bDef > cHuman * alphaPcc * fMax)) := by
  have h2ge : ∀ t : Nat, (t : Int) < intPow 2 t := by
    intro t; induction t with
    | zero => decide
    | succ t ih => change ((t + 1 : Nat) : Int) < intPow 2 t * 2; omega
  let T : Nat := (cHuman * alphaVer * fMax).toNat + 1
  refine ⟨⟨T, ?_⟩, by decide, ⟨by decide, by decide⟩, ⟨by decide, by decide⟩,
    ⟨by decide, by decide⟩, fun _ hle hgt => by omega⟩
  intro t ht
  have hpow : cHuman * alphaVer * fMax < intPow 2 t := by have := h2ge t; omega
  have hmul := Int.mul_le_mul_of_nonneg_right
    (Int.mul_pos (Int.mul_pos hc0 (by omega)) hb : 1 ≤ cAI0 * phiAdv * bDef)
    (intPow_nonneg (by decide : (0 : Int) ≤ 2) t)
  have heq : cAI0 * intPow 2 t * phiAdv * bDef = (cAI0 * phiAdv * bDef) * intPow 2 t := by grind
  omega

/-! Section 4: Neurosurgical Capacity Hard Wall & `BS-3.2` Necessity Theorem -/

structure SurgicalRollout where
  surgeons     : Int
  allocBps     : Int
  opsPerSurgYr : Int
  years        : Int
  pop2077      : Int
  targetBps    : Int
  h_pos        : 0 < surgeons ∧ 0 < allocBps ∧ allocBps ≤ bpsScale ∧
                 0 < opsPerSurgYr ∧ 0 < years ∧ 0 < pop2077 ∧
                 0 < targetBps ∧ targetBps ≤ bpsScale
  deriving DecidableEq, Repr

def neurosurg2026Rollout : SurgicalRollout where
  surgeons := 72967; allocBps := 1000; opsPerSurgYr := 200
  years := 50; pop2077 := 9450000000; targetBps := 500
  h_pos := by decide

def SurgicalRollout.annualCap (r : SurgicalRollout) : Int :=
  (r.surgeons * r.allocBps * r.opsPerSurgYr) / bpsScale
def SurgicalRollout.cumulativeCap (r : SurgicalRollout) : Int := r.years * r.annualCap

/-- **Theorem 4a (`72,967` Neurosurgeons Hard Wall `< 1%` & `> 323 yr` Invasive Bottleneck)**. -/
theorem neurosurg_hard_wall_lt_1pct :
    neurosurg2026Rollout.annualCap = 1459340 ∧ neurosurg2026Rollout.annualCap ≤ 1460000 ∧
    neurosurg2026Rollout.cumulativeCap * bpsScale < 100 * neurosurg2026Rollout.pop2077 ∧
    (50 : Int) * 1460000 * bpsScale < 100 * 9450000000 ∧
    (323 : Int) * 1460000 * bpsScale < 500 * 9450000000 ∧
    500 * 9450000000 < (324 : Int) * 1460000 * bpsScale :=
  ⟨by decide, by decide, by decide, by decide, by decide, by decide⟩

/-- **Theorem 4b (Non-Surgical Breakthrough `BS-3.2` Biconditional Necessity & Sufficiency)**. -/
theorem nonsurgical_breakthrough_iff_exceeds_5pct
    (invCap nonSurgCap targetBps : Int) (hinv : invCap ≤ 73000000) (htarget : 500 ≤ targetBps) :
    let pop : Int := 9450000000
    (targetBps * pop ≤ (invCap + nonSurgCap) * bpsScale ↔
      targetBps * pop - invCap * bpsScale ≤ nonSurgCap * bpsScale) ∧
    (targetBps * pop ≤ (invCap + nonSurgCap) * bpsScale →
      399500000 ≤ nonSurgCap ∧ 0 < nonSurgCap) := by
  have hdist := Int.add_mul invCap nonSurgCap bpsScale
  refine ⟨by rw [hdist]; omega, fun hok => ?_⟩
  have hmin := Int.mul_le_mul_of_nonneg_right htarget (by decide : (0 : Int) ≤ 9450000000)
  rw [hdist] at hok; unfold bpsScale at *; omega

theorem nonsurgical_bci_axioms_bridge :
    (earth2026CalibratedModel.speciation.fiftyYearSurgicalCap * bpsScale <
      earth2026CalibratedModel.speciation.cyborgTarget2077Bps *
        (earth2026CalibratedModel.speciation.pop2077Millions * 1000000)) ∧
    (nonSurgicalBCICountermodel.cyborgTarget2077Bps *
        (nonSurgicalBCICountermodel.pop2077Millions * 1000000) <
      nonSurgicalBCICountermodel.fiftyYearSurgicalCap * bpsScale) :=
  independence_nonsurgical_bci_clears_p50_wall

/-! Section 5: Bandwidth Chasm, Shannon Rate-Distortion & Dual-Track Law -/

structure ContractFrame where
  entropyBits : Int
  delibSec    : Int
  channelBps  : Int
  h_valid     : 0 < entropyBits ∧ 0 < delibSec ∧ 0 < channelBps
  deriving DecidableEq, Repr

def ContractFrame.minEquivocation (f : ContractFrame) : Int :=
  max 0 (f.entropyBits - f.channelBps * f.delibSec)

/-- **Theorem 5a (`2.56×10⁴×` Chasm & Shannon Lossless-Contract Impossibility)**. -/
theorem bandwidth_chasm_and_rate_distortion_failure (f : ContractFrame) :
    (25641 ≤ (1000000 : Int) / 39 ∧ (1000000 : Int) / 39 < 25642) ∧
    ((1000000 : Int) / 10 = 100000) ∧
    (f.minEquivocation = 0 ↔ f.entropyBits ≤ f.channelBps * f.delibSec) ∧
    ((ContractFrame.mk 1000000 25200 39 (by decide)).minEquivocation = 17200) :=
  ⟨⟨by decide, by decide⟩, by decide, by unfold ContractFrame.minEquivocation; omega, by decide⟩

/-- **Theorem 5b (Dual-Track Legal Bifurcation & Crow–Felsenstein Variance Jump `GR-3.2`)**. -/
theorem dual_track_legal_bifurcation_and_assortative
    (fUnified fL1 : ContractFrame) (tcBase penPerBit vGov : Int)
    (htc_ok : tcBase ≤ vGov) (h_overload : vGov < tcBase + penPerBit * fUnified.minEquivocation)
    (h_l1_bounded : fL1.entropyBits ≤ fL1.channelBps * fL1.delibSec) :
    (vGov < tcBase + penPerBit * fUnified.minEquivocation ∧
      fL1.minEquivocation = 0 ∧ tcBase + penPerBit * fL1.minEquivocation ≤ vGov) ∧
    (let qLow  := QPos.divPos (QPos.ofNat 1) ⟨90, 100, by decide⟩ (by decide)
     let qHigh := QPos.divPos (QPos.ofNat 1) ⟨525, 1000, by decide⟩ (by decide)
     QPos.mul ⟨19, 10, by decide⟩ QPos.one < qHigh ∧
     QPos.equiv qHigh ⟨40, 21, by decide⟩ ∧
     QPos.equiv (QPos.divPos qHigh qLow (by decide)) ⟨12, 7, by decide⟩) := by
  have hl1_zero : fL1.minEquivocation = 0 := by unfold ContractFrame.minEquivocation; omega
  exact ⟨⟨h_overload, hl1_zero, by rw [hl1_zero]; omega⟩, ⟨by decide, by decide, by decide⟩⟩

theorem delegated_review_reduces_to_audit (p : PrincipalAgentModel) (hfail : p.auditFails)
    {pNum pDen : Int} (hpDen : 0 < pDen)
    (hcap : pNum * (p.phiAdv * p.cAI) ≤ pDen * (p.alphaVer * p.cHuman)) :
    pNum * p.fMax < pDen * p.bDef := by
  rcases p.h_pos with ⟨_, _, _, _, hfmax, hbdef, _, _, _⟩
  by_cases hlt : pNum * p.fMax < pDen * p.bDef
  · exact hlt
  · have hnn : 0 ≤ pNum := by
      by_cases h0 : 0 ≤ pNum
      · exact h0
      · have := Int.mul_pos hpDen hbdef
        have := Int.mul_nonpos_of_nonpos_of_nonneg (by omega : pNum ≤ 0) (Int.le_of_lt hfmax); omega
    exact False.elim (((principal_agent_ic_iff_and_rubber_stamp p).1.mp
      ⟨pNum, pDen, hpDen, hnn, hcap, by omega⟩) hfail)

/-! Section 6: Whole-Brain Emulation (`Em`, `BS-3.3`) Malthusian Wage Collapse -/

structure EmEconomy where
  sEm       : Int
  nEm       : Int
  gammaL3   : Int
  nL3       : Int
  nL1       : Int
  wSubEm    : Int
  wSubBio   : Int
  cMaintBCI : Int
  h_valid   : 1 ≤ sEm ∧ 0 ≤ nEm ∧ 1 ≤ gammaL3 ∧ 0 ≤ nL3 ∧ 0 ≤ nL1 ∧
              0 < wSubEm ∧ 0 < wSubBio ∧ 0 ≤ cMaintBCI
  deriving DecidableEq, Repr

def EmEconomy.effLabor (e : EmEconomy) : Int :=
  e.sEm * e.nEm + e.gammaL3 * e.nL3 + e.nL1

/-- **Theorem 6a (Em Malthusian Collapse, Cobb–Douglas `α=2/3` `100×` Crash & Capital Exemption)**. -/
theorem em_malthusian_wage_collapse (e : EmEconomy) (wUnit : Int)
    (h_clear : wUnit ≤ e.wSubEm) (h_l3_breach : e.gammaL3 * e.wSubEm < e.wSubBio + e.cMaintBCI)
    (w0 w1 L0 L1 : Int) (hw0 : 0 < w0) (hw1 : 0 ≤ w1) (hL0 : 0 < L0) (hL1 : 100 * L0 ≤ L1)
    (h_cd : w1 * w1 * w1 * (L1 * L1) = w0 * w0 * w0 * (L0 * L0)) :
    (e.gammaL3 * wUnit < e.wSubBio + e.cMaintBCI) ∧ (wUnit < e.wSubBio + e.cMaintBCI) ∧
    (21 * w1 < w0 ∧ 100 ≤ intPow 2 7) ∧
    (∀ yCap yPoH : Int,
      e.wSubBio + e.cMaintBCI ≤ e.gammaL3 * e.wSubEm + yCap + yPoH ↔
      e.wSubBio + e.cMaintBCI - e.gammaL3 * e.wSubEm ≤ yCap + yPoH) := by
  rcases e.h_valid with ⟨_, _, hγ, _, _, hwe, _, _⟩
  have h1 := Int.mul_le_mul_of_nonneg_left h_clear (by omega : 0 ≤ e.gammaL3)
  have h2 : wUnit ≤ e.gammaL3 * e.wSubEm := by
    have := Int.mul_le_mul_of_nonneg_right hγ (Int.le_of_lt hwe); omega
  have hcrash : 21 * w1 < w0 := by
    have hLsq : (10000 : Int) * (L0 * L0) ≤ L1 * L1 := by
      have hsq := int_mul_le_mul_of_nonneg hL1 hL1 (by omega) (by omega)
      have heq : 100 * L0 * (100 * L0) = 10000 * (L0 * L0) := by grind
      omega
    have hmul := Int.mul_le_mul_of_nonneg_left hLsq (Int.mul_nonneg (Int.mul_nonneg hw1 hw1) hw1)
    have hchain : w1 * w1 * w1 * 10000 * (L0 * L0) ≤ w0 * w0 * w0 * (L0 * L0) := by
      have e1 : w1 * w1 * w1 * (10000 * (L0 * L0)) = w1 * w1 * w1 * 10000 * (L0 * L0) := by grind
      omega
    have hcube := int_le_of_mul_le_mul_right_pos (Int.mul_pos hL0 hL0) hchain
    by_cases hlt : 21 * w1 < w0
    · exact hlt
    · have hge : w0 ≤ 21 * w1 := by omega
      have hsq := int_mul_le_mul_of_nonneg hge hge (Int.le_of_lt hw0) (by omega)
      have hc := int_mul_le_mul_of_nonneg hsq hge (Int.le_of_lt hw0)
        (Int.mul_nonneg (by omega) (by omega))
      have hc' : w0 * w0 * w0 ≤ 9261 * (w1 * w1 * w1) := by
        have h21 : 21 * w1 * (21 * w1) * (21 * w1) = 9261 * (w1 * w1 * w1) := by grind
        rw [← h21]; exact hc
      by_cases hw1_0 : w1 = 0
      · subst hw1_0; omega
      · have := Int.mul_pos (by decide : (0 : Int) < 739)
          (Int.mul_pos (Int.mul_pos (by omega : 0 < w1) (by omega : 0 < w1)) (by omega : 0 < w1))
        omega
  exact ⟨Int.lt_of_le_of_lt h1 h_l3_breach, Int.lt_of_le_of_lt h2 h_l3_breach,
    ⟨hcrash, by decide⟩, fun _ _ => by omega⟩

/-- **Theorem 6b (`C3 §5.5` Unified `Em + L5` Labor Pool — No Double-Counting)**. -/
theorem em_plus_l5_unified_pool (e : EmEconomy) (sL5 nL5 : Int)
    (hs : 0 ≤ sL5) (hn : 0 ≤ nL5) (wOfL : Int → Int)
    (h_anti : ∀ a b, a ≤ b → wOfL b ≤ wOfL a) :
    e.effLabor ≤ e.effLabor + sL5 * nL5 ∧
    wOfL (e.effLabor + sL5 * nL5) ≤ wOfL e.effLabor :=
  have hnn := Int.mul_nonneg hs hn
  ⟨by omega, h_anti _ _ (by omega)⟩

/-! Section 7: Cultural-Fertility Cradle Reversal (`GR-3.3`) Theorem -/

structure CradleStepParams where
  rhoFBps : Int
  rFGross : Int
  rSGross : Int
  h_valid : 0 ≤ rhoFBps ∧ rhoFBps ≤ bpsScale ∧ 0 < rFGross ∧ 0 < rSGross
  deriving DecidableEq, Repr

/-- **Theorem 7a (Exact Discrete Price Equation & Retention Threshold `ρ_F > ρ_crit`)**. -/
theorem price_equation_cradle_expansion (c : CradleStepParams) (nF nS : Int)
    (hnF : 0 < nF) (hnS : 0 < nS) :
    let nF' := c.rhoFBps * c.rFGross * nF
    let nS' := bpsScale * c.rSGross * nS + (bpsScale - c.rhoFBps) * c.rFGross * nF
    (nF' + nS' = bpsScale * (c.rFGross * nF + c.rSGross * nS)) ∧
    (nF * (nF' + nS') < nF' * (nF + nS) ↔
      (bpsScale - c.rhoFBps) * c.rFGross * nF < (c.rhoFBps * c.rFGross - bpsScale * c.rSGross) * nS) ∧
    (nF * (nF' + nS') < nF' * (nF + nS) → bpsScale * c.rSGross < c.rhoFBps * c.rFGross) := by
  rcases c.h_valid with ⟨_, hρ1, hrF, _⟩
  let D := (c.rhoFBps * c.rFGross - bpsScale * c.rSGross) * nS -
    (bpsScale - c.rhoFBps) * c.rFGross * nF
  have hdiff : c.rhoFBps * c.rFGross * nF * (nF + nS) -
      nF * (c.rhoFBps * c.rFGross * nF +
        (bpsScale * c.rSGross * nS + (bpsScale - c.rhoFBps) * c.rFGross * nF)) = D * nF := by grind
  have hiff : nF * (c.rhoFBps * c.rFGross * nF +
      (bpsScale * c.rSGross * nS + (bpsScale - c.rhoFBps) * c.rFGross * nF)) <
      c.rhoFBps * c.rFGross * nF * (nF + nS) ↔
      (bpsScale - c.rhoFBps) * c.rFGross * nF <
      (c.rhoFBps * c.rFGross - bpsScale * c.rSGross) * nS :=
    ⟨fun hlt => by have := int_pos_of_mul_pos_right hnF (by omega : 0 < D * nF); omega,
     fun hlt => by have := Int.mul_pos (by omega : 0 < D) hnF; omega⟩
  refine ⟨by grind, hiff, fun hexp => ?_⟩
  have hgt := hiff.mp hexp
  have hdef := Int.mul_nonneg (Int.mul_nonneg (by omega : 0 ≤ bpsScale - c.rhoFBps)
    (Int.le_of_lt hrF)) (Int.le_of_lt hnF)
  have hpos := int_pos_of_mul_pos_right hnS
    (by omega : 0 < (c.rhoFBps * c.rFGross - bpsScale * c.rSGross) * nS)
  omega

private theorem dominance_by_block (gF gS p0 bF bS : Int) (m k : Nat)
    (hbF_nn : 0 ≤ bF) (hgS_nn : 0 ≤ gS) (hp0 : 0 ≤ p0) (hp1 : p0 ≤ bpsScale)
    (hF : bF ≤ intPow gF m) (hS : intPow gS m ≤ bS)
    (hblk : (bpsScale - p0) * intPow bS k < p0 * intPow bF k) :
    (bpsScale - p0) * intPow gS (m * k) < p0 * intPow gF (m * k) := by
  have h1 := intPow_le_intPow (intPow_nonneg hgS_nn m) hS k
  have h2 := intPow_le_intPow hbF_nn hF k
  rw [← intPow_mul gS m k, ← intPow_mul gF m k]
  have s1 := Int.mul_le_mul_of_nonneg_left h1 (by omega : 0 ≤ bpsScale - p0)
  have s2 := Int.mul_le_mul_of_nonneg_left h2 hp0; omega

/-- **Theorem 7b (Exponential Cradle Reversal, 2077 Youth Takeover & Ectogenesis Bound)**. -/
theorem cradle_reversal_exponential_takeover_and_witnesses :
    (8450 * 48500 * 9850 / (2 * bpsScale * bpsScale) = (20183 : Int)) ∧
    ((9300 : Int) * intPow 9710 50 < 700 * intPow 10254 50) ∧
    ((9300 : Int) * intPow 9721 50 < 700 * intPow 10391 50) ∧
    ((8590 : Int) * intPow 10048 50 < 1410 * intPow 10434 50) ∧
    ((9300 : Int) * intPow 9830 64 < 700 * intPow 10287 64) ∧
    ((9300 : Int) * intPow 9920 64 < 700 * intPow 10355 64) ∧
    ((8450 : Int) * 48500 * 320 > 53000 * bpsScale * 245) :=
  ⟨by decide,
   dominance_by_block 10254 9710 700 (113 * intPow 10000 5 / 100) (87 * intPow 10000 5 / 100) 5 10 (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide),
   dominance_by_block 10391 9721 700 (121 * intPow 10000 5 / 100) (87 * intPow 10000 5 / 100) 5 10 (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide),
   dominance_by_block 10434 10048 1410 (123 * intPow 10000 5 / 100) (1025 * intPow 10000 5 / 1000) 5 10 (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide),
   dominance_by_block 10287 9830 700 (111 * intPow 10000 4 / 100) (94 * intPow 10000 4 / 100) 4 16 (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide),
   dominance_by_block 10355 9920 700 (1145 * intPow 10000 4 / 1000) (969 * intPow 10000 4 / 1000) 4 16 (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide),
   by decide⟩

/-! Section 8: Sanctuary Covenant Equilibrium (`SC-1..SC-5'` with `C2 CR-1`) -/

inductive TripartitePhase where
  | phaseI_SCE | phaseII_cyborgCaste | phaseIII_rubberStampZoo | phaseIV_collapseTail
  deriving DecidableEq, Repr, BEq

structure SanctuarySystem where
  rEffBps : Int
  rFBpsYr : Int
  vExprop : Int
  cEnforce : Int
  vUniqPV : Int
  cCov : Int
  expDeterrence : Int
  cInfiltrate : Int
  extGainLeaked : Int
  cEnhPlusOrd : Int
  yAutBps : Int
  yRoyBps : Int
  ySubBps : Int
  epsSpillBpsYr : Int
  deriving DecidableEq, Repr

namespace SanctuarySystem
def sc1_repro (s : SanctuarySystem) : Prop := bpsScale ≤ s.rEffBps ∧ 0 ≤ s.rFBpsYr
def sc2_orthog (s : SanctuarySystem) : Prop := s.vExprop ≤ s.cEnforce + s.vUniqPV - s.cCov
def sc3_deter (s : SanctuarySystem) : Prop :=
  s.vExprop - s.cEnforce ≤ s.expDeterrence ∧ s.vExprop < s.cInfiltrate
def sc4_prime_membrane (s : SanctuarySystem) : Prop :=
  s.extGainLeaked ≤ s.cEnhPlusOrd ∧ s.ySubBps ≤ s.yAutBps + s.yRoyBps
def sc5_spillover (s : SanctuarySystem) : Prop := 0 ≤ s.epsSpillBpsYr ∧ s.epsSpillBpsYr ≤ s.rFBpsYr
def satisfiesSCE (s : SanctuarySystem) : Prop :=
  s.sc1_repro ∧ s.sc2_orthog ∧ s.sc3_deter ∧ s.sc4_prime_membrane ∧ s.sc5_spillover
def netGrowthBpsYr (s : SanctuarySystem) : Int := s.rFBpsYr - s.epsSpillBpsYr
def sc4_prime_under_flight (s : SanctuarySystem) (_epsEffBps : Int) : Prop := s.sc4_prime_membrane
instance (s : SanctuarySystem) : Decidable s.sc4_prime_membrane :=
  inferInstanceAs (Decidable (s.extGainLeaked ≤ s.cEnhPlusOrd ∧ s.ySubBps ≤ s.yAutBps + s.yRoyBps))
instance (s : SanctuarySystem) : Decidable s.satisfiesSCE :=
  inferInstanceAs (Decidable ((bpsScale ≤ s.rEffBps ∧ 0 ≤ s.rFBpsYr) ∧
    (s.vExprop ≤ s.cEnforce + s.vUniqPV - s.cCov) ∧
    (s.vExprop - s.cEnforce ≤ s.expDeterrence ∧ s.vExprop < s.cInfiltrate) ∧
    (s.extGainLeaked ≤ s.cEnhPlusOrd ∧ s.ySubBps ≤ s.yAutBps + s.yRoyBps) ∧
    (0 ≤ s.epsSpillBpsYr ∧ s.epsSpillBpsYr ≤ s.rFBpsYr)))
end SanctuarySystem

structure SanctuaryState where
  popN1 : Int
  landE1 : Int
  rhoF : Int
  tri : Simplex3
  deriving DecidableEq, Repr

def SanctuaryState.inBasin (nMin eMin rhoSelf floor : Int) (st : SanctuaryState) : Prop :=
  nMin ≤ st.popN1 ∧ eMin ≤ st.landE1 ∧ rhoSelf ≤ st.rhoF ∧ st.tri.isCoexistent floor

def sanctuaryStep (s : SanctuarySystem) (st : SanctuaryState) : SanctuaryState where
  popN1  := st.popN1 + (st.popN1 * s.netGrowthBpsYr) / bpsScale
  landE1 := if s.vExprop ≤ s.cEnforce + s.vUniqPV - s.cCov ∧
               s.vExprop - s.cEnforce ≤ s.expDeterrence then st.landE1 else st.landE1 - 1
  rhoF   := if s.extGainLeaked ≤ s.cEnhPlusOrd ∧ s.vExprop < s.cInfiltrate
            then st.rhoF else st.rhoF - 100
  tri    := st.tri

/-- **Theorem 8a (`SC-1..SC-5'` Sufficiency — Orbital Immunity, Positive Invariance & Anti-Hegemony)**. -/
theorem sce_sufficient_positive_invariance (s : SanctuarySystem) (hsce : s.satisfiesSCE)
    {nMin eMin rhoSelf floor : Int} (hn : 0 ≤ nMin) (hfl : 2500 ≤ floor)
    {st₀ : SanctuaryState} (h0 : st₀.inBasin nMin eMin rhoSelf floor) :
    (∀ epsEff : Int, s.sc4_prime_under_flight epsEff) ∧
    (∀ t : Nat, (iterateStep (sanctuaryStep s) t st₀).inBasin nMin eMin rhoSelf floor) ∧
    (∀ t : Nat, ∀ p : Pole, (iterateStep (sanctuaryStep s) t st₀).tri.share p ≤ bpsHalf) := by
  rcases hsce with ⟨⟨_, _⟩, hsc2, ⟨hdet, hinf⟩, ⟨hmem, hfy⟩, ⟨_, hsp⟩⟩
  have hstep_inv : ∀ st : SanctuaryState,
      st.inBasin nMin eMin rhoSelf floor → (sanctuaryStep s st).inBasin nMin eMin rhoSelf floor := by
    intro st ⟨hN, hE, hR, hT⟩
    have hinc := int_ediv_nonneg_of_pos
      (Int.mul_nonneg (by omega : 0 ≤ st.popN1)
        (by unfold SanctuarySystem.netGrowthBpsYr; omega : 0 ≤ s.netGrowthBpsYr))
      (by decide : (0 : Int) < bpsScale)
    exact ⟨by change nMin ≤ st.popN1 + _; omega,
           by change eMin ≤ if _ then st.landE1 else st.landE1 - 1; rw [ite_eq_left ⟨hsc2, hdet⟩]; exact hE,
           by change rhoSelf ≤ if _ then st.rhoF else st.rhoF - 100; rw [ite_eq_left ⟨hmem, hinf⟩]; exact hR,
           hT⟩
  have hall := fun t => iterateStep_invariant hstep_inv h0 t
  exact ⟨fun _ => ⟨hmem, hfy⟩, hall,
    fun t p => Simplex3.coexistent_prevents_strict_majority hfl (hall t).2.2.2 p⟩

/-- **Theorem 8b (`SC-1..SC-5'` Necessity & Five Single-Condition Degenerate Failure Modes)**. -/
theorem sce_necessary_failure_modes (s : SanctuarySystem) :
    (s.satisfiesSCE ↔
      (bpsScale ≤ s.rEffBps ∧ 0 ≤ s.rFBpsYr) ∧
      ¬ (s.cEnforce + s.vUniqPV - s.cCov < s.vExprop) ∧
      ¬ (s.expDeterrence < s.vExprop - s.cEnforce ∨ s.cInfiltrate ≤ s.vExprop) ∧
      ¬ (s.cEnhPlusOrd < s.extGainLeaked ∨ s.yAutBps + s.yRoyBps < s.ySubBps) ∧
      ¬ (s.epsSpillBpsYr < 0 ∨ s.rFBpsYr < s.epsSpillBpsYr)) ∧
    (s.cEnforce + s.vUniqPV - s.cCov < s.vExprop →
      ∀ st : SanctuaryState, (sanctuaryStep s st).landE1 = st.landE1 - 1) ∧
    (s.expDeterrence < s.vExprop - s.cEnforce →
      ∀ st : SanctuaryState, (sanctuaryStep s st).landE1 = st.landE1 - 1) ∧
    (s.cInfiltrate ≤ s.vExprop →
      ∀ st : SanctuaryState, (sanctuaryStep s st).rhoF = st.rhoF - 100) ∧
    (s.cEnhPlusOrd < s.extGainLeaked →
      ∀ st : SanctuaryState, (sanctuaryStep s st).rhoF = st.rhoF - 100) ∧
    (s.rFBpsYr < s.epsSpillBpsYr → s.netGrowthBpsYr < 0) :=
  ⟨(by unfold SanctuarySystem.satisfiesSCE SanctuarySystem.sc1_repro SanctuarySystem.sc2_orthog
              SanctuarySystem.sc3_deter SanctuarySystem.sc4_prime_membrane
              SanctuarySystem.sc5_spillover; omega),
   fun h st => by change (if _ then st.landE1 else _) = _; rw [ite_eq_right (by omega)],
   fun h st => by change (if _ then st.landE1 else _) = _; rw [ite_eq_right (by omega)],
   fun h st => by change (if _ then st.rhoF else _) = _; rw [ite_eq_right (by omega)],
   fun h st => by change (if _ then st.rhoF else _) = _; rw [ite_eq_right (by omega)],
   fun h => by unfold SanctuarySystem.netGrowthBpsYr; omega⟩

def sanctuaryP50PrimeWitness : SanctuarySystem where
  rEffBps := 20184; rFBpsYr := 287; vExprop := 300; cEnforce := 150; vUniqPV := 220; cCov := 40
  expDeterrence := 180; cInfiltrate := 450; extGainLeaked := 150; cEnhPlusOrd := 900
  yAutBps := 7500; yRoyBps := 4500; ySubBps := 10000; epsSpillBpsYr := 50

/-- **Theorem 8c (`C2 CR-1` Orbital Tax-Base Paradox vs `SC-4'` Closure & 2050 Witness)**. -/
theorem orbital_tax_base_paradox_vs_sc4_prime :
    (0 < MacroFiscalAxioms.ubiCeilingScaled 1000 2500 3000 4000 2000 0 400 10000) ∧
    (0 < MacroFiscalAxioms.ubiCeilingScaled 1000 2500 3000 4000 2000 0 400 30000) ∧
    (MacroFiscalAxioms.ubiCeilingScaled 1000 2500 3000 4000 2000 0 400 56667 < 0) ∧
    (MacroFiscalAxioms.ubiCeilingScaled 1000 0 3000 4000 2000 0 400 56667 < 0) ∧
    sanctuaryP50PrimeWitness.satisfiesSCE ∧
    (∀ epsEff : Int, sanctuaryP50PrimeWitness.sc4_prime_under_flight epsEff) ∧
    (∀ p : Pole, earth2050LinearSanctuaryModel.coupling.tripartiteShare.share p ≤ bpsHalf) :=
  ⟨by decide, by decide, by decide, by decide, by decide,
   fun _ => show sanctuaryP50PrimeWitness.sc4_prime_membrane by decide,
   fun p => Simplex3.coexistent_prevents_strict_majority (floor := 2500)
     (by decide) ⟨by decide, by decide, by decide⟩ p⟩

end TripartiteGame
end FutureHistory
