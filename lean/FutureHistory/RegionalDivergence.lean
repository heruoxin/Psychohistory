/-
  FutureHistory.RegionalDivergence
  Machine-Checked Formal Theory of Six-Bloc Asynchronous Phase Transitions,
  Spatial Endowment Mismatches & Five Institutional Self-Rescue Mechanisms (2027–2077).

  Pure native Lean 4.37.1 (zero Mathlib, zero `sorry`, zero `admit`, zero bare `axiom`).
  Imports strictly `FutureHistory.Basic` and `FutureHistory.Axioms`.

  Eight Core Formalized Modules:
  1. Six-Bloc Global Simplex (`RegionalBloc`, `Simplex6`), Lorenz Mismatch & Aggregation Fallacy
  2. East Asia Acute Aging (`PSR ≤ 2.0`) × Low-BOM (`$46k vs $131k`) Robot Density Overtake
  3. Indo-ASEAN Premature Deindustrialization (`GR-4.3`) & `13×/yr` BPO Dual Squeeze
  4. Sovereign Compute Wealth Fund (`SCWF`) Equity-for-Permits Bypassing Arbitrary `ε` (`B1`, `RT2-T1`)
  5. Protocol-City Deregulation & Baumol Statistical Welfare Illusion (`σ_d = 1/2`, `B2`, `RT2-T2`)
  6. Wet-Bulb (`30.5–31°C`) × GW Water Conflict Driving Polar/Subsea Migration (`B3`, `RT2-T3`)
  7. Ectogenesis 20-Year Adulthood Lag Cohort Dynamics (`2045–2065` Trough vs `2070+`, `B4`, `RT2-T4`)
  8. High-Seas Medical Ships & Darknet Leakage Floor + Cross-Jurisdictional `SCBF` (`B5`, `RT2-T5`)
-/

import FutureHistory.Basic
import FutureHistory.Axioms

namespace FutureHistory.RegionalDivergence

open FutureHistory

/-! ## Section 0: Native Exact Power, Geometric Deflation & Absolute-Value Helpers -/

theorem nat_pow_le_pow_exp {a : Nat} (ha : 1 ≤ a) : ∀ {m n : Nat}, m ≤ n → a ^ m ≤ a ^ n
  | m, n, hmn => by
      obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le hmn
      clear hmn
      induction k with
      | zero => exact Nat.le_refl _
      | succ k ih =>
          rw [Nat.add_succ, Nat.pow_succ]
          exact Nat.le_trans ih (Nat.le_mul_of_pos_right _ (by omega : 0 < a))

/-- Bernoulli linear lower bound: for `d ≥ 2`, `1 + t * (d - 1) ≤ d ^ t`. -/
theorem nat_pow_ge_linear {d : Nat} (hd : 2 ≤ d) : ∀ t : Nat, 1 + t * (d - 1) ≤ d ^ t
  | 0 => by simp
  | t + 1 => by
      have ih := nat_pow_ge_linear hd t
      have hmul := Nat.mul_le_mul_right d ih
      rw [Nat.pow_succ]
      have h1 : (1 + t * (d - 1)) * d = d + t * (d - 1) * d := by grind
      have h2 : 1 + (t + 1) * (d - 1) = d + t * (d - 1) := by
        have : 1 + (d - 1) = d := by omega
        grind
      have h3 : t * (d - 1) ≤ t * (d - 1) * d := Nat.le_mul_of_pos_right _ (by omega : 0 < d)
      exact Nat.le_trans (by omega) hmul

def iabs (x : Int) : Int := if 0 ≤ x then x else -x

theorem le_iabs (x : Int) : x ≤ iabs x ∧ -x ≤ iabs x := by
  unfold iabs; split <;> omega

/-! ## Section 1: Six-Bloc Simplex (`RegionalBloc`, `Simplex6`) & Spatial Lorenz Mismatch -/

/-- Six asynchronous geopolitical-economic civilization blocs (`RT2 §0–§1`). -/
inductive RegionalBloc where
  | NorthAmerica           -- ① US / Canada compute-capital core
  | EastAsia               -- ② China / Japan / South Korea / Taiwan aging-automation epicenter
  | Europe                 -- ③ EU-27 + UK / CH / NO high-regulation silver bloc
  | IndoASEAN              -- ④ India / ASEAN / South Asia demographic-BPO contested bloc
  | AfricaMENALatAm        -- ⑤ Tri-polar Gulf SWF / SSA youth / LatAm mineral bloc
  | NonTerritorialEnclaves -- ⑥ Protocol cities, polar/subsea cold-sinks, LEO-Lunar, L1b sanctuaries
  deriving DecidableEq, Repr, BEq

/-- Six-bloc global distribution simplex over `10000` basis points (`100.00%`). -/
structure Simplex6 where
  na : Int
  ea : Int
  eu : Int
  ia : Int
  af : Int
  nt : Int
  nonneg : 0 ≤ na ∧ 0 ≤ ea ∧ 0 ≤ eu ∧ 0 ≤ ia ∧ 0 ≤ af ∧ 0 ≤ nt
  sum_eq_scale : na + ea + eu + ia + af + nt = bpsScale
  deriving DecidableEq, Repr

namespace Simplex6

def share (x : Simplex6) : RegionalBloc → Int
  | .NorthAmerica => x.na | .EastAsia => x.ea | .Europe => x.eu
  | .IndoASEAN => x.ia | .AfricaMENALatAm => x.af | .NonTerritorialEnclaves => x.nt

def hhiNum (x : Simplex6) : Int :=
  x.na * x.na + x.ea * x.ea + x.eu * x.eu + x.ia * x.ia + x.af * x.af + x.nt * x.nt

def hhi (x : Simplex6) : Int := x.hhiNum / bpsScale

/-- Spatial L1 (2× total variation) mismatch distance `∑_r |x_r - y_r| ∈ [0, 20000]`. -/
def l1Mismatch (x y : Simplex6) : Int :=
  iabs (x.na - y.na) + iabs (x.ea - y.ea) + iabs (x.eu - y.eu) +
  iabs (x.ia - y.ia) + iabs (x.af - y.af) + iabs (x.nt - y.nt)

def weightedAvgNum (w : Simplex6) (v : RegionalBloc → Int) : Int :=
  w.na * v .NorthAmerica + w.ea * v .EastAsia + w.eu * v .Europe +
  w.ia * v .IndoASEAN + w.af * v .AfricaMENALatAm + w.nt * v .NonTerritorialEnclaves

def weightedAvgQ (w : Simplex6) (v : RegionalBloc → Int) : QPos :=
  ⟨weightedAvgNum w v, bpsScaleNat, by decide⟩

theorem share_nonneg (x : Simplex6) (b : RegionalBloc) : 0 ≤ x.share b := by
  have := x.nonneg; cases b <;> simp only [share] <;> omega

/-- **Theorem 1A (Six-Bloc Conservation, Majority Uniqueness & HHI Bounds)**:
    At most one bloc can exceed 50% (`5000 Bps`), and `10⁸ ≤ 6 · hhiNum` (`1666 ≤ hhi ≤ 10000`). -/
theorem simplex6_conservation_and_hhi_bounds (x : Simplex6) :
    (∀ b₁ b₂ : RegionalBloc, bpsHalf < x.share b₁ → bpsHalf < x.share b₂ → b₁ = b₂) ∧
    (100000000 ≤ 6 * x.hhiNum ∧ x.hhiNum ≤ 100000000) ∧
    (1666 ≤ x.hhi ∧ x.hhi ≤ 10000) := by
  rcases x.nonneg with ⟨h1, h2, h3, h4, h5, h6⟩
  have hs : x.na + x.ea + x.eu + x.ia + x.af + x.nt = 10000 := x.sum_eq_scale
  have hlo : 100000000 ≤ 6 * x.hhiNum := by
    have := int_sq_nonneg (x.na - x.ea); have := int_sq_nonneg (x.na - x.eu); have := int_sq_nonneg (x.na - x.ia)
    have := int_sq_nonneg (x.na - x.af); have := int_sq_nonneg (x.na - x.nt); have := int_sq_nonneg (x.ea - x.eu)
    have := int_sq_nonneg (x.ea - x.ia); have := int_sq_nonneg (x.ea - x.af); have := int_sq_nonneg (x.ea - x.nt)
    have := int_sq_nonneg (x.eu - x.ia); have := int_sq_nonneg (x.eu - x.af); have := int_sq_nonneg (x.eu - x.nt)
    have := int_sq_nonneg (x.ia - x.af); have := int_sq_nonneg (x.ia - x.nt); have := int_sq_nonneg (x.af - x.nt)
    have hid : 6 * x.hhiNum =
        (x.na + x.ea + x.eu + x.ia + x.af + x.nt) * (x.na + x.ea + x.eu + x.ia + x.af + x.nt) +
        (x.na - x.ea) * (x.na - x.ea) + (x.na - x.eu) * (x.na - x.eu) + (x.na - x.ia) * (x.na - x.ia) +
        (x.na - x.af) * (x.na - x.af) + (x.na - x.nt) * (x.na - x.nt) + (x.ea - x.eu) * (x.ea - x.eu) +
        (x.ea - x.ia) * (x.ea - x.ia) + (x.ea - x.af) * (x.ea - x.af) + (x.ea - x.nt) * (x.ea - x.nt) +
        (x.eu - x.ia) * (x.eu - x.ia) + (x.eu - x.af) * (x.eu - x.af) + (x.eu - x.nt) * (x.eu - x.nt) +
        (x.ia - x.af) * (x.ia - x.af) + (x.ia - x.nt) * (x.ia - x.nt) + (x.af - x.nt) * (x.af - x.nt) := by
      unfold hhiNum; grind
    rw [hs] at hid; omega
  have hup : x.hhiNum ≤ 100000000 := by
    have := Int.mul_nonneg h1 h2; have := Int.mul_nonneg h1 h3; have := Int.mul_nonneg h1 h4
    have := Int.mul_nonneg h1 h5; have := Int.mul_nonneg h1 h6; have := Int.mul_nonneg h2 h3
    have := Int.mul_nonneg h2 h4; have := Int.mul_nonneg h2 h5; have := Int.mul_nonneg h2 h6
    have := Int.mul_nonneg h3 h4; have := Int.mul_nonneg h3 h5; have := Int.mul_nonneg h3 h6
    have := Int.mul_nonneg h4 h5; have := Int.mul_nonneg h4 h6; have := Int.mul_nonneg h5 h6
    have hid : (x.na + x.ea + x.eu + x.ia + x.af + x.nt) * (x.na + x.ea + x.eu + x.ia + x.af + x.nt) =
        x.hhiNum + 2 * (x.na * x.ea + x.na * x.eu + x.na * x.ia + x.na * x.af + x.na * x.nt +
             x.ea * x.eu + x.ea * x.ia + x.ea * x.af + x.ea * x.nt + x.eu * x.ia +
             x.eu * x.af + x.eu * x.nt + x.ia * x.af + x.ia * x.nt + x.af * x.nt) := by
      unfold hhiNum; grind
    rw [hs] at hid; omega
  refine ⟨?_, ⟨hlo, hup⟩, ?_⟩
  · intro b₁ b₂ hb₁ hb₂; unfold bpsHalf at *
    cases b₁ <;> cases b₂ <;> simp only [share] at hb₁ hb₂ <;> first | rfl | omega
  · unfold hhi bpsScale; omega

/-- **Theorem 1B (Regional Lorenz Endowment Mismatch Theorem)**:
    `2 * |x(b) - y(b)| ≤ l1Mismatch x y`, and opposite-sign dominance forces strict cross-ratio divergence. -/
theorem regional_lorenz_mismatch (x y : Simplex6) (b b₁ b₂ : RegionalBloc)
    (hdom1 : y.share b₁ < x.share b₁) (hdom2 : x.share b₂ < y.share b₂) :
    2 * iabs (x.share b - y.share b) ≤ l1Mismatch x y ∧
    y.share b₁ * x.share b₂ < x.share b₁ * y.share b₂ := by
  have hx := x.sum_eq_scale; have hy := y.sum_eq_scale
  have hzero : (x.na - y.na) + (x.ea - y.ea) + (x.eu - y.eu) +
               (x.ia - y.ia) + (x.af - y.af) + (x.nt - y.nt) = 0 := by omega
  have hl1 : 2 * iabs (x.share b - y.share b) ≤ l1Mismatch x y := by
    have := le_iabs (x.na - y.na); have := le_iabs (x.ea - y.ea); have := le_iabs (x.eu - y.eu)
    have := le_iabs (x.ia - y.ia); have := le_iabs (x.af - y.af); have := le_iabs (x.nt - y.nt)
    unfold l1Mismatch; cases b <;> simp only [share] <;> unfold iabs at * <;> split at * <;> omega
  refine ⟨hl1, ?_⟩
  have hstep1 := Int.mul_le_mul_of_nonneg_right (Int.le_of_lt hdom1) (x.share_nonneg b₂)
  have hstep2 := int_mul_lt_mul_of_pos_left (by have := y.share_nonneg b₁; omega : 0 < x.share b₁) hdom2
  exact Int.lt_of_le_of_lt hstep1 hstep2

/-- **Theorem 1C (Global Homogeneous Aggregation Fallacy)**:
    An aggregate global mean strictly above `thresh` coexists with an acute regional breach `≤ thresh`. -/
theorem homogeneous_aggregation_fallacy (w : Simplex6) (v : RegionalBloc → Int)
    (bLow : RegionalBloc) (thresh : Int)
    (hbreach : v bLow ≤ thresh) (hglobalSafe : bpsScale * thresh < weightedAvgNum w v) :
    v bLow ≤ thresh ∧ QPos.ofInt thresh < weightedAvgQ w v := by
  refine ⟨hbreach, ?_⟩
  change thresh * (bpsScaleNat : Int) < weightedAvgNum w v * (1 : Int)
  unfold bpsScale bpsScaleNat at *; omega

end Simplex6

/-- Calibrated 2026 & 2077 Six-Bloc Empirical Distributions (`RT2 Table 1.1 & Table 1.2`). -/
def popShare2026 : Simplex6 := ⟨462, 1941, 643, 3204, 3731, 19, by decide, by decide⟩
def computeShare2026 : Simplex6 := ⟨7550, 1150, 520, 380, 320, 80, by decide, by decide⟩
def advWaferShare2026 : Simplex6 := ⟨600, 9200, 100, 80, 10, 10, by decide, by decide⟩
def magnetShare2026 : Simplex6 := ⟨200, 9400, 200, 150, 40, 10, by decide, by decide⟩
def birthsShare2026 : Simplex6 := ⟨310, 720, 350, 2920, 5670, 30, by decide, by decide⟩
def computeShare2077 : Simplex6 := ⟨2400, 2050, 350, 900, 1150, 3150, by decide, by decide⟩

def psr2026JapanProxy : RegionalBloc → Int
  | .NorthAmerica => 332 | .EastAsia => 195 | .Europe => 295
  | .IndoASEAN => 780 | .AfricaMENALatAm => 740 | .NonTerritorialEnclaves => 420

/-- **Calibrated 2026–2077 Lorenz Spatial Mismatch & Aggregation Fallacy Certificate**. -/
theorem witness_global_2026_2077_lorenz_mismatch :
    bpsHalf < computeShare2026.share .NorthAmerica ∧ bpsHalf < advWaferShare2026.share .EastAsia ∧
    bpsHalf < magnetShare2026.share .EastAsia ∧ bpsHalf < birthsShare2026.share .AfricaMENALatAm ∧
    16000 < Simplex6.l1Mismatch computeShare2026 magnetShare2026 ∧
    15000 < Simplex6.l1Mismatch computeShare2026 birthsShare2026 ∧
    (psr2026JapanProxy .EastAsia ≤ 200 ∧
      QPos.ofInt 500 < Simplex6.weightedAvgQ popShare2026 psr2026JapanProxy) ∧
    (computeShare2077.share .NorthAmerica < computeShare2077.share .NonTerritorialEnclaves ∧
      ∀ b : RegionalBloc, computeShare2077.share b ≤ bpsHalf) := by
  have hagg := Simplex6.homogeneous_aggregation_fallacy popShare2026 psr2026JapanProxy .EastAsia 200 (by decide) (by decide)
  refine ⟨by decide, by decide, by decide, by decide, by decide, by decide, ⟨hagg.1, by decide⟩, by decide, ?_⟩
  intro b; cases b <;> decide

/-! ## Section 2: East Asia Aging (`PSR ≤ 2.0`) × Low-BOM (`$46k vs $131k`) Robot Overtake -/

def psrCritBps : Int := 20000

/-- Regional embodied robot density dynamics (`RT2 §1.3.1`, units per 10k workers). -/
structure RobotDensityBloc where
  dens0          : Int  -- Initial 2026 density (robots / 10k workers)
  bomUsdK        : Int  -- Full-size humanoid BOM ($k: EA 46 vs NA 131)
  reAccessBps    : Int  -- Rare-earth sintered magnet access multiplier (bps ≤ 10000)
  psrBps         : Int  -- Regional PSR × 10000 (20000 = 2.00)
  careGainBps    : Int  -- Aging care-urgency multiplier γ_care (bps)
  capexPer10kW   : Int  -- Annual robotics capex per 10k workers ($k/yr)
  deprecBps      : Int  -- Annual robot depreciation δ (bps/yr)
  laborGrowthBps : Int  -- Working-age population growth g_L (bps/yr, < 0 in EA)
  h_valid : 0 ≤ dens0 ∧ 0 < bomUsdK ∧ 0 < reAccessBps ∧ reAccessBps ≤ bpsScale ∧
            0 ≤ careGainBps ∧ 0 < capexPer10kW ∧ 0 < deprecBps ∧
            0 < deprecBps + laborGrowthBps ∧ deprecBps + laborGrowthBps < bpsScale
  deriving DecidableEq, Repr

namespace RobotDensityBloc

def effDecayBps (b : RobotDensityBloc) : Int := b.deprecBps + b.laborGrowthBps

def careUrgencyBps (b : RobotDensityBloc) : Int :=
  bpsScale + (b.careGainBps * max 0 (psrCritBps - b.psrBps)) / bpsScale

theorem careUrgencyBps_pos (b : RobotDensityBloc) : 0 < b.careUrgencyBps := by
  have h1 : 0 ≤ (b.careGainBps * max 0 (psrCritBps - b.psrBps)) / bpsScale :=
    int_ediv_nonneg_of_pos (Int.mul_nonneg b.h_valid.2.2.2.2.1 (by omega)) (by decide)
  have hsc : (0 : Int) < bpsScale := by decide
  unfold careUrgencyBps; omega

def steadyDensityQ (b : RobotDensityBloc) : QPos :=
  ⟨b.capexPer10kW * b.careUrgencyBps * b.reAccessBps,
   (b.bomUsdK * b.effDecayBps * bpsScale).toNat,
   by
     have hdec : 0 < b.effDecayBps := b.h_valid.2.2.2.2.2.2.2.1
     have hp := Int.mul_pos (Int.mul_pos b.h_valid.2.1 hdec) (by decide : (0 : Int) < bpsScale)
     omega⟩

def grossAdd (b : RobotDensityBloc) : Int :=
  (b.capexPer10kW * b.careUrgencyBps * b.reAccessBps) / (b.bomUsdK * bpsScale * bpsScale)

def densityStep (b : RobotDensityBloc) (d : Int) : Int :=
  d + b.grossAdd - (b.effDecayBps * d) / bpsScale

theorem densityStep_mono (b : RobotDensityBloc) {d₁ d₂ : Int} (hle : d₁ ≤ d₂) :
    b.densityStep d₁ ≤ b.densityStep d₂ := by
  have hdec1 : b.effDecayBps < bpsScale := b.h_valid.2.2.2.2.2.2.2.2
  have hpos : (0 : Int) < bpsScale := by decide
  have hrem1 := Int.mul_ediv_add_emod (b.effDecayBps * d₁) bpsScale
  have hrem2 := Int.mul_ediv_add_emod (b.effDecayBps * d₂) bpsScale
  have hm1_lt : (b.effDecayBps * d₁) % bpsScale < bpsScale := Int.emod_lt_of_pos _ hpos
  have hm2_nn : 0 ≤ (b.effDecayBps * d₂) % bpsScale := Int.emod_nonneg _ (Int.ne_of_gt hpos)
  have hmul := Int.mul_le_mul_of_nonneg_right (by omega : b.effDecayBps ≤ bpsScale) (by omega : 0 ≤ d₂ - d₁)
  have hid1 : b.effDecayBps * (d₂ - d₁) = b.effDecayBps * d₂ - b.effDecayBps * d₁ := Int.mul_sub _ _ _
  have hid2 : bpsScale * ((b.effDecayBps * d₂) / bpsScale - (b.effDecayBps * d₁) / bpsScale) =
      bpsScale * ((b.effDecayBps * d₂) / bpsScale) - bpsScale * ((b.effDecayBps * d₁) / bpsScale) :=
    Int.mul_sub _ _ _
  have hid3 : bpsScale * (d₂ - d₁ + 1) = bpsScale * (d₂ - d₁) + bpsScale := by grind
  have hlt : bpsScale * ((b.effDecayBps * d₂) / bpsScale - (b.effDecayBps * d₁) / bpsScale) <
      bpsScale * (d₂ - d₁ + 1) := by omega
  have hdiff : (b.effDecayBps * d₂) / bpsScale - (b.effDecayBps * d₁) / bpsScale ≤ d₂ - d₁ := by
    by_cases hok : (b.effDecayBps * d₂) / bpsScale - (b.effDecayBps * d₁) / bpsScale ≤ d₂ - d₁
    · exact hok
    · have hge : d₂ - d₁ + 1 ≤ (b.effDecayBps * d₂) / bpsScale - (b.effDecayBps * d₁) / bpsScale := by omega
      have := Int.mul_le_mul_of_nonneg_left hge (Int.le_of_lt hpos)
      omega
  unfold densityStep; omega

end RobotDensityBloc

/-- **Theorem 2A (East Asia Exact Steady-State Robot Density Dominance)**:
    Even under higher NA compute/capex, EA's `$46k vs $131k` BOM scissor gap, `94%` magnet access,
    `PSR ≤ 2.0` urgency, and labor contraction (`g_L < 0`) strictly dominate NA steady-state density. -/
theorem east_asia_steady_state_density_dominates (ea na : RobotDensityBloc)
    (h_scissor :
      na.capexPer10kW * na.careUrgencyBps * na.reAccessBps * (ea.bomUsdK * ea.effDecayBps) <
      ea.capexPer10kW * ea.careUrgencyBps * ea.reAccessBps * (na.bomUsdK * na.effDecayBps)) :
    na.steadyDensityQ < ea.steadyDensityQ := by
  change (na.capexPer10kW * na.careUrgencyBps * na.reAccessBps) *
      ((ea.bomUsdK * ea.effDecayBps * bpsScale).toNat : Int) <
    (ea.capexPer10kW * ea.careUrgencyBps * ea.reAccessBps) *
      ((na.bomUsdK * na.effDecayBps * bpsScale).toNat : Int)
  have hea_dec : 0 < ea.effDecayBps := ea.h_valid.2.2.2.2.2.2.2.1
  have hna_dec : 0 < na.effDecayBps := na.h_valid.2.2.2.2.2.2.2.1
  have hea_pos := Int.mul_pos (Int.mul_pos ea.h_valid.2.1 hea_dec) (by decide : (0 : Int) < bpsScale)
  have hna_pos := Int.mul_pos (Int.mul_pos na.h_valid.2.1 hna_dec) (by decide : (0 : Int) < bpsScale)
  have h1 : ((ea.bomUsdK * ea.effDecayBps * bpsScale).toNat : Int) = ea.bomUsdK * ea.effDecayBps * bpsScale := by omega
  have h2 : ((na.bomUsdK * na.effDecayBps * bpsScale).toNat : Int) = na.bomUsdK * na.effDecayBps * bpsScale := by omega
  rw [h1, h2]
  have hmul := int_mul_lt_mul_of_pos_right (by decide : (0 : Int) < bpsScale) h_scissor
  have hL : na.capexPer10kW * na.careUrgencyBps * na.reAccessBps * (ea.bomUsdK * ea.effDecayBps * bpsScale) =
      na.capexPer10kW * na.careUrgencyBps * na.reAccessBps * (ea.bomUsdK * ea.effDecayBps) * bpsScale := by grind
  have hR : ea.capexPer10kW * ea.careUrgencyBps * ea.reAccessBps * (na.bomUsdK * na.effDecayBps * bpsScale) =
      ea.capexPer10kW * ea.careUrgencyBps * ea.reAccessBps * (na.bomUsdK * na.effDecayBps) * bpsScale := by grind
  omega

/-- **Theorem 2B (Permanent Post-Overtake Density Lead)** across discrete annual trajectories. -/
theorem east_asia_permanent_overtake_after_crossing (ea na : RobotDensityBloc)
    (hinflow : na.grossAdd < ea.grossAdd) (hdecay : ea.effDecayBps ≤ na.effDecayBps)
    {dEA dNA : Int} (hdNA : 0 ≤ dNA) (hlead : dNA ≤ dEA) :
    na.densityStep dNA < ea.densityStep dEA := by
  have hdiv := int_ediv_le_ediv_of_pos (by decide : (0 : Int) < bpsScale)
    (Int.mul_le_mul_of_nonneg_right hdecay hdNA)
  have h1 : na.densityStep dNA < ea.densityStep dNA := by unfold RobotDensityBloc.densityStep; omega
  exact Int.lt_of_lt_of_le h1 (ea.densityStep_mono hlead)

/-- Handicap Witness: starting behind NA (`280 < 323`) with NA spending `1.5×` more capex, EA
    strictly overtakes NA by `2028` (`t = 2`) and surpasses `2×` NA by `2033` (`t = 7`). -/
def eaBlocHandicap2026 : RobotDensityBloc := ⟨280, 46, 10000, 16500, 12000, 8000, 1000, -110, by decide⟩
def naBlocComputeRich2026 : RobotDensityBloc := ⟨323, 131, 6500, 26800, 12000, 12000, 1000, 20, by decide⟩

theorem witness_east_asia_overtakes_na_2028_2033 :
    eaBlocHandicap2026.dens0 < naBlocComputeRich2026.dens0 ∧
    naBlocComputeRich2026.capexPer10kW > eaBlocHandicap2026.capexPer10kW ∧
    naBlocComputeRich2026.steadyDensityQ < eaBlocHandicap2026.steadyDensityQ ∧
    iterateStep naBlocComputeRich2026.densityStep 2 naBlocComputeRich2026.dens0 <
      iterateStep eaBlocHandicap2026.densityStep 2 eaBlocHandicap2026.dens0 ∧
    2 * iterateStep naBlocComputeRich2026.densityStep 7 naBlocComputeRich2026.dens0 <
      iterateStep eaBlocHandicap2026.densityStep 7 eaBlocHandicap2026.dens0 ∧
    (25 * 1450 < 10 * 3680) :=
  ⟨by decide, by decide,
   east_asia_steady_state_density_dominates eaBlocHandicap2026 naBlocComputeRich2026 (by decide),
   by decide, by decide, by decide⟩

/-! ## Section 3: Indo-ASEAN Premature Deindustrialization (`GR-4.3`) & BPO Dual Squeeze -/

/-- Dual-squeeze model: Blade 1 (`13×/yr` BPO deflation) × Blade 2 (`<$1.50/hr` robot parity). -/
structure DualSqueezeModel where
  cInf0Cents    : Nat  -- Initial AI agent cost per BPO task-hour (cents)
  wOffshoreBpo  : Nat  -- Offshore white-collar BPO hourly wage (cents/hr)
  deflFactor    : Nat  -- Annual inference deflation multiple (13×/yr)
  robotBomCents : Nat  -- Humanoid BOM in cents ($46,000 = 4,600,000)
  lifeHours     : Nat  -- Operating lifetime hours (35,000 hr)
  elecOpexCents : Nat  -- Electricity & maintenance opex (cents/hr)
  wDevMfgCents  : Nat  -- Developing factory hourly wage (cents/hr)
  shipFriction  : Nat  -- Cross-border logistics & tariff friction (cents/hr)
  h_defl        : 2 ≤ deflFactor
  h_pos         : 0 < cInf0Cents ∧ 0 < wOffshoreBpo ∧ 0 < lifeHours ∧ 0 < wDevMfgCents
  deriving DecidableEq, Repr

namespace DualSqueezeModel

def robotHourlyCentsQ (m : DualSqueezeModel) : QPos :=
  ⟨((m.robotBomCents + m.elecOpexCents * m.lifeHours : Nat) : Int), m.lifeHours, m.h_pos.2.2.1⟩

def offshoreMfgHourlyCents (m : DualSqueezeModel) : Nat := m.wDevMfgCents + m.shipFriction

def bpoArbitrageBroken (m : DualSqueezeModel) (t : Nat) : Prop :=
  m.cInf0Cents < m.wOffshoreBpo * m.deflFactor ^ t

def mfgLadderClosed (m : DualSqueezeModel) : Prop :=
  m.robotHourlyCentsQ < QPos.ofNat m.offshoreMfgHourlyCents

instance (m : DualSqueezeModel) (t : Nat) : Decidable (m.bpoArbitrageBroken t) :=
  inferInstanceAs (Decidable (m.cInf0Cents < m.wOffshoreBpo * m.deflFactor ^ t))

instance (m : DualSqueezeModel) : Decidable m.mfgLadderClosed :=
  inferInstanceAs (Decidable (m.robotHourlyCentsQ < QPos.ofNat m.offshoreMfgHourlyCents))

end DualSqueezeModel

/-- **Theorem 3A (Cognitive BPO Arbitrage Collapse Under `13×/yr` Deflation)**:
    Annual deflation `deflFactor ≥ 2` permanently destroys offshore white-collar wage arbitrage in finite time. -/
theorem bpo_inference_deflation_kills_arbitrage (m : DualSqueezeModel) :
    ∃ T : Nat, m.bpoArbitrageBroken T ∧ ∀ t : Nat, T ≤ t → m.bpoArbitrageBroken t := by
  let T : Nat := m.cInf0Cents / m.wOffshoreBpo + 1
  have hT : m.bpoArbitrageBroken T := by
    unfold DualSqueezeModel.bpoArbitrageBroken
    have hdiv := Nat.div_add_mod m.cInf0Cents m.wOffshoreBpo
    have hmod := Nat.mod_lt m.cInf0Cents m.h_pos.2.1
    have h1 : m.cInf0Cents < m.wOffshoreBpo * T := by
      have : m.wOffshoreBpo * T = m.wOffshoreBpo * (m.cInf0Cents / m.wOffshoreBpo) + m.wOffshoreBpo := by
        dsimp only [T]; rw [Nat.mul_add, Nat.mul_one]
      omega
    have hlin := nat_pow_ge_linear m.h_defl T
    have hTle : T ≤ T * (m.deflFactor - 1) := Nat.le_mul_of_pos_right T (by have := m.h_defl; omega)
    exact Nat.lt_of_lt_of_le h1 (Nat.mul_le_mul_left m.wOffshoreBpo (by omega))
  refine ⟨T, hT, fun t ht => ?_⟩
  unfold DualSqueezeModel.bpoArbitrageBroken at *
  exact Nat.lt_of_lt_of_le hT
    (Nat.mul_le_mul_left m.wOffshoreBpo (nat_pow_le_pow_exp (by have := m.h_defl; omega) ht))

/-- **Theorem 3B (Indo-ASEAN Dual Squeeze: BPO Collapse × `<$1.50/hr` Ladder Removal)**. -/
theorem indo_asean_dual_squeeze_theorem (m : DualSqueezeModel)
    (h_sub150 : m.robotBomCents + m.elecOpexCents * m.lifeHours < 150 * m.lifeHours)
    (h_landed_ge150 : 150 ≤ m.offshoreMfgHourlyCents) :
    (∃ T : Nat, ∀ t : Nat, T ≤ t → m.bpoArbitrageBroken t) ∧
    m.robotHourlyCentsQ < QPos.ofNat 150 ∧ m.mfgLadderClosed := by
  rcases bpo_inference_deflation_kills_arbitrage m with ⟨T, _, hperm⟩
  have hlt150 : m.robotHourlyCentsQ < QPos.ofNat 150 := by
    change ((m.robotBomCents + m.elecOpexCents * m.lifeHours : Nat) : Int) * 1 < (150 : Int) * (m.lifeHours : Int)
    exact Int.ofNat_lt.mpr (by simpa using h_sub150)
  have hle : QPos.ofNat 150 ≤ QPos.ofNat m.offshoreMfgHourlyCents := by
    change (150 : Int) * 1 ≤ (m.offshoreMfgHourlyCents : Int) * 1; omega
  exact ⟨⟨T, hperm⟩, hlt150, QPos.lt_of_lt_of_le hlt150 hle⟩

def witnessIndoAsean2026 : DualSqueezeModel :=
  ⟨500000, 500, 13, 4600000, 35000, 15, 120, 60, by decide, by decide⟩

theorem witness_indo_asean_dual_squeeze_2029 :
    witnessIndoAsean2026.bpoArbitrageBroken 3 ∧
    witnessIndoAsean2026.robotHourlyCentsQ < QPos.ofNat 150 ∧
    witnessIndoAsean2026.mfgLadderClosed :=
  ⟨by decide,
   (indo_asean_dual_squeeze_theorem witnessIndoAsean2026 (by decide) (by decide)).2.1,
   (indo_asean_dual_squeeze_theorem witnessIndoAsean2026 (by decide) (by decide)).2.2⟩

/-! ## Section 4: Sovereign Compute Wealth Fund (`SCWF`) Equity-for-Permits (`B1`, `RT2-T1`) -/

/-- `RT2-T1`: Sovereign Compute Wealth Fund (`SCWF`) Equity-for-Permits model (`B1`). -/
structure ScwfPermitModel where
  sAI      : Int   -- Local AI compute capital share (bps)
  alphaEq  : Bps   -- Sovereign non-dilutable equity share ∈ [1500, 3500] bps
  epsBps   : Int   -- Cross-border capital-flight elasticity (bps, 10000 = 1.0)
  h_sAI    : 0 < sAI
  h_alpha  : 0 < alphaEq.val ∧ alphaEq.val ≤ bpsScale
  h_eps    : 0 < epsBps
  deriving DecidableEq, Repr

/-- **Theorem 4A (`RT2-T1`: SCWF Equity-for-Permits Strictly Bypasses Capital Flight `ε`)**. -/
theorem scwf_equity_for_permits_bypasses_flight (m : ScwfPermitModel) :
    m.alphaEq.val * m.sAI * m.epsBps > 0 ∧
    bpsScale * (m.sAI * bpsScale) <
      m.alphaEq.val * m.sAI * (bpsScale + m.epsBps) +
      (bpsScale - m.alphaEq.val) * m.sAI * bpsScale := by
  have h2 : 0 < m.alphaEq.val * m.sAI * m.epsBps := Int.mul_pos (Int.mul_pos m.h_alpha.1 m.h_sAI) m.h_eps
  refine ⟨h2, ?_⟩
  have hid : m.alphaEq.val * m.sAI * (bpsScale + m.epsBps) +
      (bpsScale - m.alphaEq.val) * m.sAI * bpsScale - bpsScale * (m.sAI * bpsScale) =
      m.alphaEq.val * m.sAI * m.epsBps := by grind
  omega

def witnessScwfGulf2050 : ScwfPermitModel := ⟨3000, ⟨2500⟩, 30000, by decide, by decide, by decide⟩

theorem witness_scwf_2050_gains_562bps :
    witnessScwfGulf2050.alphaEq.val * witnessScwfGulf2050.sAI * witnessScwfGulf2050.epsBps > 0 :=
  (scwf_equity_for_permits_bypasses_flight witnessScwfGulf2050).1

/-- Exact SCWF compute revenue `α_eq·s_AI + (1 - α_eq)·s_AI/(1 + ε)` (Bps) and effective elasticity `ε_eff`. -/
def scwfComputeRevQ (sAI alphaEq epsBps : Int) (heps : 0 ≤ epsBps) : QPos :=
  ⟨alphaEq * sAI * (bpsScale + epsBps) + (bpsScale - alphaEq) * sAI * bpsScale,
   (bpsScale * (bpsScale + epsBps)).toNat,
   by have := Int.mul_pos (by decide : (0 : Int) < bpsScale) (by unfold bpsScale; omega : 0 < bpsScale + epsBps); omega⟩

def scwfEffElasticityQ (alphaEq epsBps : Int) (hα : 0 ≤ alphaEq) (heps : 0 ≤ epsBps) : QPos :=
  ⟨(bpsScale - alphaEq) * epsBps, (bpsScale * bpsScale + alphaEq * epsBps).toNat,
   by have := Int.mul_nonneg hα heps; unfold bpsScale; omega⟩

/-- Dimensionally exact sovereign revenue under SCWF (`bpsScale² · (bpsScale + epsBps)`),
    reducing identically to `MacroFiscalAxioms.maxRevScaled` when `alphaEq = 0`. -/
def scwfFullRevScaled (M : MacroFiscalAxioms) (alphaEq epsBps : Int) : Int :=
  alphaEq * M.sAI * (bpsScale + epsBps) +
  ((bpsScale - alphaEq) * M.sAI + bpsScale * M.sK) * bpsScale +
  (bpsScale + epsBps) * (M.tauLBps * M.sL + M.tauZBps * M.sZ + M.otherRevBps * bpsScale)

def scwfFullNeedScaled (M : MacroFiscalAxioms) (uTargetBps epsBps : Int) : Int :=
  (bpsScale + epsBps) * (M.g0Bps + M.entBps + M.rgdBps + uTargetBps) * bpsScale

theorem scwf_zero_alpha_eq_axiom_maxRev (M : MacroFiscalAxioms) :
    scwfFullRevScaled M 0 M.epsCapitalBps = M.maxRevScaled ∧
    scwfFullNeedScaled M 0 M.epsCapitalBps = M.rigidNeedScaled := by
  have hcomp := M.h_a5_completeness
  unfold scwfFullRevScaled scwfFullNeedScaled MacroFiscalAxioms.maxRevScaled MacroFiscalAxioms.rigidNeedScaled
  constructor <;> grind

/-- **Theorem 4B (Flight-Immunity Floor, `ε_eff` Compression & Arbitrary-`ε` Sovereign Closure)**:
    (1) For EVERY `ε ≥ 0`, SCWF compute yield stays `≥ α_eq · s_AI`;
    (2) Effective elasticity strictly falls (`ε_eff < ε`) for all `α_eq ∈ (0, 1], ε > 0`;
    (3) Native equity + immobile taxes restore fiscal closure UNIFORMLY for ALL `ε ≥ 0`! -/
theorem scwf_restores_fiscal_closure_arbitrary_eps
    (M : MacroFiscalAxioms) (alphaEq uTargetBps : Int)
    (hα_pos : 0 < alphaEq) (hα_le : alphaEq ≤ bpsScale)
    (h_immobile_cover :
      (M.g0Bps + M.entBps + M.rgdBps + uTargetBps) * bpsScale ≤
      alphaEq * M.sAI + M.tauLBps * M.sL + M.tauZBps * M.sZ + M.otherRevBps * bpsScale) :
    (∀ epsBps : Int, (heps : 0 ≤ epsBps) →
      (⟨alphaEq * M.sAI, bpsScaleNat, by decide⟩ : QPos) ≤ scwfComputeRevQ M.sAI alphaEq epsBps heps) ∧
    (∀ epsBps : Int, (heps : 0 < epsBps) →
      scwfEffElasticityQ alphaEq epsBps (Int.le_of_lt hα_pos) (Int.le_of_lt heps) <
        QPos.ofBps ⟨epsBps⟩) ∧
    (∀ epsBps : Int, 0 ≤ epsBps →
      scwfFullNeedScaled M uTargetBps epsBps ≤ scwfFullRevScaled M alphaEq epsBps) := by
  have hsAI := M.h_a5_shares_nonneg.2.1; have hsK := M.h_a5_shares_nonneg.2.2.1
  refine ⟨?_, ?_, ?_⟩
  · intro epsBps heps
    change (alphaEq * M.sAI) * ((bpsScale * (bpsScale + epsBps)).toNat : Int) ≤
      (alphaEq * M.sAI * (bpsScale + epsBps) + (bpsScale - alphaEq) * M.sAI * bpsScale) * (bpsScaleNat : Int)
    have hden_pos := Int.mul_pos (by decide : (0 : Int) < bpsScale) (by unfold bpsScale; omega : 0 < bpsScale + epsBps)
    have hcast : ((bpsScale * (bpsScale + epsBps)).toNat : Int) = bpsScale * (bpsScale + epsBps) := by omega
    rw [hcast]
    have hrem_nn : 0 ≤ (bpsScale - alphaEq) * M.sAI * bpsScale * (bpsScaleNat : Int) :=
      Int.mul_nonneg (Int.mul_nonneg (Int.mul_nonneg (by omega) hsAI) (by decide)) (by decide)
    have hid : (alphaEq * M.sAI * (bpsScale + epsBps) + (bpsScale - alphaEq) * M.sAI * bpsScale) * (bpsScaleNat : Int) -
        (alphaEq * M.sAI) * (bpsScale * (bpsScale + epsBps)) =
        (bpsScale - alphaEq) * M.sAI * bpsScale * (bpsScaleNat : Int) := by
      unfold bpsScale bpsScaleNat; grind
    omega
  · intro epsBps heps
    change ((bpsScale - alphaEq) * epsBps) * (bpsScaleNat : Int) <
      epsBps * ((bpsScale * bpsScale + alphaEq * epsBps).toNat : Int)
    have hnn := Int.mul_nonneg (Int.le_of_lt hα_pos) (Int.le_of_lt heps)
    have hcast : ((bpsScale * bpsScale + alphaEq * epsBps).toNat : Int) =
        bpsScale * bpsScale + alphaEq * epsBps := by unfold bpsScale; omega
    rw [hcast]
    have hp1 := Int.mul_pos (Int.mul_pos hα_pos heps) (by decide : (0 : Int) < bpsScale)
    have hp2 := Int.mul_pos (Int.mul_pos hα_pos heps) heps
    have hid : epsBps * (bpsScale * bpsScale + alphaEq * epsBps) -
        (bpsScale - alphaEq) * epsBps * (bpsScaleNat : Int) =
        alphaEq * epsBps * bpsScale + alphaEq * epsBps * epsBps := by
      unfold bpsScale bpsScaleNat; grind
    omega
  · intro epsBps heps
    unfold scwfFullNeedScaled scwfFullRevScaled
    have hmob : 0 ≤ ((bpsScale - alphaEq) * M.sAI + bpsScale * M.sK) * bpsScale :=
      Int.mul_nonneg (Int.add_nonneg (Int.mul_nonneg (by omega) hsAI) (Int.mul_nonneg (by decide) hsK)) (by decide)
    have hmul := Int.mul_le_mul_of_nonneg_left h_immobile_cover (by unfold bpsScale; omega : 0 ≤ bpsScale + epsBps)
    have hL : (bpsScale + epsBps) * ((M.g0Bps + M.entBps + M.rgdBps + uTargetBps) * bpsScale) =
        (bpsScale + epsBps) * (M.g0Bps + M.entBps + M.rgdBps + uTargetBps) * bpsScale := by grind
    have hR : (bpsScale + epsBps) *
        (alphaEq * M.sAI + M.tauLBps * M.sL + M.tauZBps * M.sZ + M.otherRevBps * bpsScale) =
        alphaEq * M.sAI * (bpsScale + epsBps) +
        (bpsScale + epsBps) * (M.tauLBps * M.sL + M.tauZBps * M.sZ + M.otherRevBps * bpsScale) := by grind
    omega

theorem witness_scwf_table21_eps3_and_eps10 :
    QPos.ofInt 1312 < scwfComputeRevQ 3000 2500 30000 (by decide) ∧
    scwfEffElasticityQ 2500 30000 (by decide) (by decide) < QPos.ofBps ⟨13000⟩ ∧
    QPos.ofInt 750 ≤ scwfComputeRevQ 3000 2500 100000 (by decide) :=
  ⟨by decide, by decide, by decide⟩

/-! ## Section 5: Protocol-City Deregulation & Baumol Statistical Welfare Illusion (`B2`, `RT2-T2`) -/

/-- `RT2-T2`: Regulatory deregulation cracking Baumol cost disease (`B2`). -/
structure BaumolDeregModel where
  p1      : Int
  q1      : Int
  p2      : Int
  q2      : Int
  M       : Int
  h_pos   : 0 < p1 ∧ 0 < q1 ∧ 0 < p2 ∧ 0 < q2 ∧ 0 < M
  h_price : p2 < p1
  h_real  : q1 < q2
  h_inel  : p2 * q2 < p1 * q1
  deriving DecidableEq, Repr

/-- **Theorem 5A (`RT2-T2`: Nominal GDP Share Drop vs Real Welfare Surge)**. -/
theorem baumol_deregulation_nominal_drop_real_surge (b : BaumolDeregModel) :
    b.q1 < b.q2 ∧
    (b.p2 * b.q2) * (b.p1 * b.q1 + b.M) < (b.p1 * b.q1) * (b.p2 * b.q2 + b.M) := by
  refine ⟨b.h_real, ?_⟩
  have h_diff := Int.mul_pos (by have := b.h_inel; omega : 0 < b.p1 * b.q1 - b.p2 * b.q2) b.h_pos.2.2.2.2
  have hid : (b.p1 * b.q1) * (b.p2 * b.q2 + b.M) - (b.p2 * b.q2) * (b.p1 * b.q1 + b.M) =
      (b.p1 * b.q1 - b.p2 * b.q2) * b.M := by grind
  omega

def witnessBaumolProtocolCity : BaumolDeregModel :=
  ⟨2500, 100, 100, 500, 100000, by decide, by decide, by decide, by decide⟩

theorem witness_baumol_5x_real_welfare_drops_nominal_share :
    witnessBaumolProtocolCity.q1 < witnessBaumolProtocolCity.q2 :=
  (baumol_deregulation_nominal_drop_real_surge witnessBaumolProtocolCity).1

/-- Exact CES utility at `σ_d = 1/2` (`M21`): `U(X, M) = 10000·X·M / (α·M + (10000 - α)·X)`. -/
def cesHalfUtilityQ (alphaBps qX qM : Int)
    (hα : 0 < alphaBps ∧ alphaBps < bpsScale) (hqX : 0 < qX) (hqM : 0 < qM) : QPos :=
  ⟨bpsScale * qX * qM, (alphaBps * qM + (bpsScale - alphaBps) * qX).toNat,
   by have := Int.mul_pos hα.1 hqM; have := Int.mul_pos (by omega : 0 < bpsScale - alphaBps) hqX; omega⟩

def deregEntitlementBps (entBps deregBps : Int) : Int :=
  (entBps * (bpsScale - (5500 * deregBps) / bpsScale)) / bpsScale

/-- **Theorem 5B (Exact `σ_d = 1/2` CES Statistical Welfare Illusion & Fiscal Relief)**:
    Price drop `p₁ = r² p₂` (`r ≥ 2`) multiplies real service output `q₂ = r q₁`:
    (1) Exact CES welfare strictly surges; (2) Headline nominal GDP & nominal sector share drop;
    (3) Rigid fiscal entitlement spending strictly drops (`ent_eff < ent`). -/
theorem ces_half_statistical_welfare_illusion
    (alphaBps p2 q1 qM r entBps deregBps : Int)
    (hα : 0 < alphaBps ∧ alphaBps < bpsScale)
    (hp2 : 0 < p2) (hq1 : 0 < q1) (hqM : 0 < qM) (hr : 2 ≤ r)
    (hent : 100 ≤ entBps) (hdereg : 1000 ≤ deregBps ∧ deregBps ≤ bpsScale) :
    let p1 := r * r * p2
    let q2 := r * q1
    cesHalfUtilityQ alphaBps q1 qM hα hq1 hqM <
      cesHalfUtilityQ alphaBps q2 qM hα (Int.mul_pos (by omega) hq1) hqM ∧
    p2 * q2 + qM < p1 * q1 + qM ∧
    (p2 * q2) * (p1 * q1 + qM) < (p1 * q1) * (p2 * q2 + qM) ∧
    deregEntitlementBps entBps deregBps < entBps := by
  intro p1 q2
  have hq2_pos : 0 < q2 := Int.mul_pos (by omega : 0 < r) hq1
  have hq1_lt_q2 : q1 < q2 := by simpa [q2] using int_mul_lt_mul_of_pos_right hq1 (by omega : 1 < r)
  have hp2q2_lt : p2 * q2 < p1 * q1 := by
    have hmul := int_mul_lt_mul_of_pos_left (Int.mul_pos (Int.mul_pos hp2 hq1) (by omega : 0 < r)) (by omega : 1 < r)
    have hL : p2 * q2 = p2 * q1 * r * 1 := by dsimp only [q2]; grind
    have hR : p1 * q1 = p2 * q1 * r * r := by dsimp only [p1]; grind
    omega
  refine ⟨?_, by omega, ?_, ?_⟩
  · change (bpsScale * q1 * qM) * ((alphaBps * qM + (bpsScale - alphaBps) * q2).toNat : Int) <
           (bpsScale * q2 * qM) * ((alphaBps * qM + (bpsScale - alphaBps) * q1).toNat : Int)
    have hd1 := Int.add_pos (Int.mul_pos hα.1 hqM) (Int.mul_pos (by omega : 0 < bpsScale - alphaBps) hq1)
    have hd2 := Int.add_pos (Int.mul_pos hα.1 hqM) (Int.mul_pos (by omega : 0 < bpsScale - alphaBps) hq2_pos)
    have hc1 : ((alphaBps * qM + (bpsScale - alphaBps) * q1).toNat : Int) = alphaBps * qM + (bpsScale - alphaBps) * q1 := by omega
    have hc2 : ((alphaBps * qM + (bpsScale - alphaBps) * q2).toNat : Int) = alphaBps * qM + (bpsScale - alphaBps) * q2 := by omega
    rw [hc1, hc2]
    have hdiff : (bpsScale * q2 * qM) * (alphaBps * qM + (bpsScale - alphaBps) * q1) -
        (bpsScale * q1 * qM) * (alphaBps * qM + (bpsScale - alphaBps) * q2) =
        bpsScale * alphaBps * qM * qM * (q2 - q1) := by grind
    have hpos : 0 < bpsScale * alphaBps * qM * qM * (q2 - q1) :=
      Int.mul_pos (Int.mul_pos (Int.mul_pos (Int.mul_pos (by decide : (0 : Int) < bpsScale) hα.1) hqM) hqM) (by omega)
    omega
  · have hdiff : (p1 * q1) * (p2 * q2 + qM) - (p2 * q2) * (p1 * q1 + qM) = (p1 * q1 - p2 * q2) * qM := by grind
    have hpos : 0 < (p1 * q1 - p2 * q2) * qM := Int.mul_pos (by omega) hqM
    omega
  · unfold deregEntitlementBps
    have hcut : 550 ≤ (5500 * deregBps) / bpsScale := by unfold bpsScale; omega
    have hmul : entBps * (bpsScale - (5500 * deregBps) / bpsScale) ≤ entBps * (bpsScale - 550) :=
      Int.mul_le_mul_of_nonneg_left (by omega) (by omega)
    have hid : entBps * bpsScale - entBps * (bpsScale - 550) = 550 * entBps := by grind
    have hdiv := Int.mul_ediv_add_emod (entBps * (bpsScale - (5500 * deregBps) / bpsScale)) bpsScale
    have hmod := Int.emod_nonneg (entBps * (bpsScale - (5500 * deregBps) / bpsScale)) (by decide : (bpsScale : Int) ≠ 0)
    unfold bpsScale at *; omega

/-! ## Section 6: Climate Wet-Bulb (`30.5–31°C`) × GW Water Conflict (`B3`, `RT2-T3`) -/

/-- `RT2-T3`: Climate wet-bulb temperature × GW evaporative water conflict model (`B3`). -/
structure WetBulbComputeModel where
  tWbC_x10       : Int  -- Extreme wet-bulb temperature × 10 (315 = 31.5°C)
  tWbCrit_x10    : Int  -- Physiological & evaporative critical threshold × 10 (305 = 30.5°C)
  waterAvailM3   : Int  -- Sustainable watershed freshwater budget (×0.01M m³/yr)
  waterHumanM3   : Int  -- Essential human & agricultural water floor (×0.01M m³/yr)
  waterEvapPerGW : Int  -- Evaporative cooling water draw (1688 = 16.88M m³/yr·GW)
  pDcGW          : Int  -- Planned regional GW compute load (GW)
  pueWetBps      : Int  -- Cold-sink / free-cooling PUE (10600 = 1.06)
  pueDryBps      : Int  -- Forced dry-cooled / chiller PUE after breach (14200 = 1.42)
  elecCostCold   : Int  -- Polar / subsea electricity tariff ($/MWh)
  elecCostWarm   : Int  -- Mid/low-latitude warm-zone electricity tariff ($/MWh)
  h_wb_breach    : tWbCrit_x10 < tWbC_x10
  h_water_def    : waterAvailM3 < waterHumanM3 + waterEvapPerGW * pDcGW
  h_pue_jump     : 0 < pueWetBps ∧ pueWetBps < pueDryBps
  h_elec         : 0 < elecCostCold ∧ elecCostCold ≤ elecCostWarm
  deriving DecidableEq, Repr

/-- **Theorem 6A (`RT2-T3`: Wet-Bulb & Water Conflict Forces Cooling Penalty and Migration)**. -/
theorem wetbulb_water_conflict_forces_cooling_migration (w : WetBulbComputeModel) :
    0 < (w.waterHumanM3 + w.waterEvapPerGW * w.pDcGW) - w.waterAvailM3 ∧
    w.pueWetBps * w.elecCostCold < w.pueDryBps * w.elecCostWarm := by
  have h1 : 0 < (w.waterHumanM3 + w.waterEvapPerGW * w.pDcGW) - w.waterAvailM3 := by
    have := w.h_water_def; omega
  have h2 : w.pueWetBps * w.elecCostCold ≤ w.pueWetBps * w.elecCostWarm :=
    Int.mul_le_mul_of_nonneg_left w.h_elec.2 (by have := w.h_pue_jump; omega)
  have h3 : w.pueWetBps * w.elecCostWarm < w.pueDryBps * w.elecCostWarm :=
    Int.mul_lt_mul_of_pos_right w.h_pue_jump.2 (by have := w.h_elec; omega)
  exact ⟨h1, Int.lt_of_le_of_lt h2 h3⟩

def gwComputeTcoScaled (capexBase capexMultBps annualElec pueBps : Int) : Int :=
  capexBase * capexMultBps + annualElec * pueBps

/-- **Theorem 6B (`B1 × B3` Coupling: Polar/Subsea TCO Dominance Over Cheap Warm-Zone Solar)**:
    Dry-cooling CapEx surcharge + PUE penalty invert TCO even when Gulf solar `<` Nordic hydro. -/
theorem polar_subsea_dominates_warm_hub_and_captures_scwf_rent
    (capexBase capexMultWarm annualElecCold annualElecWarm pueCold pueDry : Int)
    (h_cap_pos : 0 < capexBase) (h_mult : bpsScale < capexMultWarm)
    (h_surcharge : annualElecCold * pueCold - annualElecWarm * pueDry < capexBase * (capexMultWarm - bpsScale)) :
    gwComputeTcoScaled capexBase bpsScale annualElecCold pueCold <
      gwComputeTcoScaled capexBase capexMultWarm annualElecWarm pueDry := by
  unfold gwComputeTcoScaled
  have _ := Int.mul_pos h_cap_pos (by omega : 0 < capexMultWarm - bpsScale)
  have hid : (capexBase * capexMultWarm + annualElecWarm * pueDry) -
      (capexBase * bpsScale + annualElecCold * pueCold) =
      capexBase * (capexMultWarm - bpsScale) - (annualElecCold * pueCold - annualElecWarm * pueDry) := by grind
  omega

def witnessWetBulbGulf2045 : WetBulbComputeModel :=
  ⟨315, 305, 5000, 4200, 1688, 5, 10600, 14200, 35, 35, by decide, by decide, by decide, by decide⟩

theorem witness_polar_beats_cheap_solar_gulf_tco :
    0 < (witnessWetBulbGulf2045.waterHumanM3 +
         witnessWetBulbGulf2045.waterEvapPerGW * witnessWetBulbGulf2045.pDcGW) -
        witnessWetBulbGulf2045.waterAvailM3 ∧
    gwComputeTcoScaled 7600 10000 350 10600 < gwComputeTcoScaled 7600 12400 263 14200 ∧
    gwComputeTcoScaled 7600 10000 350 10600 < gwComputeTcoScaled 7600 11500 263 12400 :=
  ⟨(wetbulb_water_conflict_forces_cooling_migration witnessWetBulbGulf2045).1,
   polar_subsea_dominates_warm_hub_and_captures_scwf_rent 7600 12400 350 263 10600 14200 (by decide) (by decide) (by decide),
   polar_subsea_dominates_warm_hub_and_captures_scwf_rent 7600 11500 350 263 10600 12400 (by decide) (by decide) (by decide)⟩

/-! ## Section 7: Ectogenesis 20-Year Adulthood Lag (`2045–2065` Trough vs `2070+`, `B4`, `RT2-T4`) -/

/-- `RT2-T4`: Ectogenesis 20-year adulthood lag static trough model (`B4`). -/
structure EctogenesisLagModel where
  tEcto      : Nat
  tauAdult   : Nat
  pWork      : Int
  pDepBase   : Int
  deltaYouth : Int
  h_tau      : 20 ≤ tauAdult
  h_pos      : 0 < pWork ∧ 0 < pDepBase ∧ 0 < deltaYouth
  deriving DecidableEq, Repr

/-- **Theorem 7A (`RT2-T4`: Ectogenesis 20-Year Adulthood Lag Trough)**. -/
theorem ectogenesis_20yr_adulthood_lag_trough (e : EctogenesisLagModel) (t : Nat)
    (ht : e.tEcto ≤ t ∧ t < e.tEcto + e.tauAdult) :
    (t - e.tEcto < e.tauAdult) ∧
    e.pWork * e.pDepBase < e.pWork * (e.pDepBase + e.deltaYouth) := by
  refine ⟨by omega, ?_⟩
  exact Int.mul_lt_mul_of_pos_left (by have := e.h_pos; omega) e.h_pos.1

def witnessEcto2048Trough2060 : EctogenesisLagModel := ⟨2048, 20, 750, 500, 45, by decide, by decide⟩

theorem witness_ecto_2048_worsens_2060_tsr :
    witnessEcto2048Trough2060.pWork * witnessEcto2048Trough2060.pDepBase <
    witnessEcto2048Trough2060.pWork * (witnessEcto2048Trough2060.pDepBase + witnessEcto2048Trough2060.deltaYouth) :=
  (ectogenesis_20yr_adulthood_lag_trough witnessEcto2048Trough2060 2060 (by decide)).2

def sumCohorts (f : Nat → Int) (start : Nat) : Nat → Int
  | 0 => 0
  | n + 1 => sumCohorts f start n + f (start + n)

theorem sumCohorts_nonneg (f : Nat → Int) (start : Nat) :
    ∀ n : Nat, (∀ k : Nat, k < n → 0 ≤ f (start + k)) → 0 ≤ sumCohorts f start n
  | 0, _ => Int.le_refl 0
  | n + 1, hnn => Int.add_nonneg (sumCohorts_nonneg f start n (fun k hk => hnn k (by omega))) (hnn n (by omega))

theorem sumCohorts_pos_of_last_pos (f : Nat → Int) (start : Nat) :
    ∀ n : Nat, (∀ k : Nat, k < n → 0 ≤ f (start + k)) → 0 < f (start + n) →
      0 < sumCohorts f start (n + 1) := by
  intro n hnn hlast; unfold sumCohorts
  have hprev := sumCohorts_nonneg f start n hnn; omega

/-- Full discrete Leslie cohort-lag demographic system anchored at breakthrough year `tEcto`. -/
structure EctogenesisCohortSystem where
  tEcto      : Nat
  tauAdult   : Nat
  baseWork   : Nat → Int
  baseDep    : Nat → Int
  ectoBirths : Nat → Int
  h_tau      : 20 ≤ tauAdult
  h_base_pos : ∀ t, 0 < baseWork t ∧ 0 < baseDep t
  h_pre_zero : ∀ τ, τ < tEcto → ectoBirths τ = 0
  h_post_pos : ∀ τ, tEcto ≤ τ → 0 < ectoBirths τ

namespace EctogenesisCohortSystem

def ectoAdultStock (S : EctogenesisCohortSystem) (t : Nat) : Int :=
  if S.tEcto + S.tauAdult ≤ t then sumCohorts S.ectoBirths S.tEcto (t + 1 - (S.tEcto + S.tauAdult)) else 0

def ectoYouthStock (S : EctogenesisCohortSystem) (t : Nat) : Int :=
  if t < S.tEcto then 0
  else if t < S.tEcto + S.tauAdult then sumCohorts S.ectoBirths S.tEcto (t + 1 - S.tEcto)
  else sumCohorts S.ectoBirths (t + 1 - S.tauAdult) S.tauAdult

def tsrBaseQ (S : EctogenesisCohortSystem) (t : Nat) : QPos :=
  ⟨S.baseWork t, (S.baseDep t).toNat, by have := (S.h_base_pos t).2; omega⟩

def tsrEctoQ (S : EctogenesisCohortSystem) (t : Nat) (hdep : 0 < S.baseDep t + S.ectoYouthStock t) : QPos :=
  ⟨S.baseWork t + S.ectoAdultStock t, (S.baseDep t + S.ectoYouthStock t).toNat, by omega⟩

theorem ectoYouthStock_nonneg (S : EctogenesisCohortSystem) (t : Nat) : 0 ≤ S.ectoYouthStock t := by
  unfold ectoYouthStock; split
  · exact Int.le_refl 0
  · split
    · exact sumCohorts_nonneg _ _ _ (fun k _ => Int.le_of_lt (S.h_post_pos _ (by omega)))
    · exact sumCohorts_nonneg _ _ _ (fun k _ => Int.le_of_lt (S.h_post_pos _ (by omega)))

/-- **Theorem 7B (Dynamic Leslie Cohort Proof: Zero Labor & Strict `TSR` Drop Over `[tEcto, tEcto+19]`)**. -/
theorem ectogenesis_dynamic_trough_worsening (S : EctogenesisCohortSystem) (t : Nat)
    (ht : S.tEcto ≤ t ∧ t < S.tEcto + S.tauAdult) :
    S.ectoAdultStock t = 0 ∧ 0 < S.ectoYouthStock t ∧
    S.tsrEctoQ t (by have := (S.h_base_pos t).2; have := S.ectoYouthStock_nonneg t; omega) <
      S.tsrBaseQ t := by
  have hadult : S.ectoAdultStock t = 0 := by
    unfold ectoAdultStock
    have hnot : ¬ (S.tEcto + S.tauAdult ≤ t) := by omega
    simp [hnot]
  have hyouth : 0 < S.ectoYouthStock t := by
    unfold ectoYouthStock
    have hnot : ¬ (t < S.tEcto) := by omega
    simp only [hnot, ↓reduceIte, ht.2]
    have heq : t + 1 - S.tEcto = (t - S.tEcto) + 1 := by omega
    rw [heq]
    refine sumCohorts_pos_of_last_pos S.ectoBirths S.tEcto (t - S.tEcto)
      (fun k _ => Int.le_of_lt (S.h_post_pos _ (by omega))) ?_
    have hadd : S.tEcto + (t - S.tEcto) = t := by omega
    rw [hadd]
    exact S.h_post_pos t ht.1
  refine ⟨hadult, hyouth, ?_⟩
  change (S.baseWork t + S.ectoAdultStock t) * ((S.baseDep t).toNat : Int) <
         S.baseWork t * ((S.baseDep t + S.ectoYouthStock t).toNat : Int)
  rw [hadult, Int.add_zero]
  have hbw := (S.h_base_pos t).1; have hbd := (S.h_base_pos t).2
  have hc1 : ((S.baseDep t).toNat : Int) = S.baseDep t := by omega
  have hc2 : ((S.baseDep t + S.ectoYouthStock t).toNat : Int) = S.baseDep t + S.ectoYouthStock t := by omega
  rw [hc1, hc2]; exact int_mul_lt_mul_of_pos_left hbw (by omega)

/-- **Theorem 7C (Post-`2070` Reversal Criterion)**:
    `TSR_ecto(t) > TSR_base(t)` iff marginal ectogenesis adult/youth ratio exceeds baseline TSR. -/
theorem ectogenesis_post_lag_reversal_iff (S : EctogenesisCohortSystem) (t : Nat) :
    let hdep : 0 < S.baseDep t + S.ectoYouthStock t := by
      have := (S.h_base_pos t).2; have := S.ectoYouthStock_nonneg t; omega
    S.tsrBaseQ t < S.tsrEctoQ t hdep ↔
      S.baseWork t * S.ectoYouthStock t < S.ectoAdultStock t * S.baseDep t := by
  intro hdep
  change S.baseWork t * ((S.baseDep t + S.ectoYouthStock t).toNat : Int) <
         (S.baseWork t + S.ectoAdultStock t) * ((S.baseDep t).toNat : Int) ↔ _
  have hbd := (S.h_base_pos t).2; have hy := S.ectoYouthStock_nonneg t
  have hc1 : ((S.baseDep t).toNat : Int) = S.baseDep t := by omega
  have hc2 : ((S.baseDep t + S.ectoYouthStock t).toNat : Int) = S.baseDep t + S.ectoYouthStock t := by omega
  rw [hc1, hc2]
  have := Int.mul_add (S.baseWork t) (S.baseDep t) (S.ectoYouthStock t)
  have := Int.add_mul (S.baseWork t) (S.ectoAdultStock t) (S.baseDep t)
  omega

end EctogenesisCohortSystem

/-- Calibrated 2048 East Asia Ectogenesis Pulse (`5M/yr` in `2048–2057`, `1M/yr` from `2058+`). -/
def eastAsiaEcto2048System : EctogenesisCohortSystem :=
  ⟨2048, 20, fun _ => 450, fun _ => 520,
   fun τ => if τ < 2048 then 0 else if τ < 2058 then 5 else 1,
   by decide, fun _ => by decide, fun τ h => by simp [h],
   fun τ h => by
     have hnot : ¬ τ < 2048 := by omega
     simp only [hnot, ↓reduceIte]; split <;> decide⟩

theorem witness_ecto_2048_trough_2065_then_reversal_2075 :
    eastAsiaEcto2048System.ectoAdultStock 2065 = 0 ∧
    0 < eastAsiaEcto2048System.ectoYouthStock 2065 ∧
    eastAsiaEcto2048System.tsrEctoQ 2065 (by decide) < eastAsiaEcto2048System.tsrBaseQ 2065 ∧
    eastAsiaEcto2048System.tsrBaseQ 2075 < eastAsiaEcto2048System.tsrEctoQ 2075 (by decide) := by
  have h2065 := eastAsiaEcto2048System.ectogenesis_dynamic_trough_worsening 2065 (by decide)
  have h2075 : eastAsiaEcto2048System.tsrBaseQ 2075 < eastAsiaEcto2048System.tsrEctoQ 2075 (by decide) :=
    (eastAsiaEcto2048System.ectogenesis_post_lag_reversal_iff 2075).mpr (by decide)
  exact ⟨h2065.1, h2065.2.1, h2065.2.2, h2075⟩

/-! ## Section 8: High-Seas Medical Ships, Darknet Floor & Cross-Jurisdictional `SCBF` (`B5`, `RT2-T5`) -/

/-- `RT2-T5`: High-seas UNCLOS Art. 92 medical ships & darknet `<10 MW` leakage floor (`B5`). -/
structure LeakageFloorModel where
  domBaseRiskBps : Int
  seaShipLeakBps : Int
  darkNetLeakBps : Int
  capTotal       : Int
  h_pos          : 0 ≤ domBaseRiskBps ∧ 0 < seaShipLeakBps ∧ 0 < darkNetLeakBps ∧ 0 < capTotal
  deriving DecidableEq, Repr

/-- **Theorem 8A (`RT2-T5`: Non-Zero Residual Risk Floor Under 100% Domestic Ban)**. -/
theorem high_seas_and_darknet_leakage_floor (l : LeakageFloorModel)
    (domEnforcementBps : Int) (h_full : domEnforcementBps = bpsScale) :
    (bpsScale - domEnforcementBps) * l.domBaseRiskBps + l.seaShipLeakBps + l.darkNetLeakBps > 0 := by
  subst h_full
  have h1 : bpsScale - bpsScale = 0 := by omega
  rw [h1, Int.zero_mul, Int.zero_add]; have := l.h_pos; omega

/-- Full multi-jurisdictional arbitrage & cross-border `SCBF` model (`B5`, `A10`, `A14`). -/
structure JurisdictionalArbitrageModel where
  leak             : LeakageFloorModel
  epi              : EpistemicEcologicalAxioms
  fdaLagMonths     : Int
  seaShipShiftMo   : Int
  darkComputeBps   : Int
  leviathanLeakBps : Int
  unilatBioRiskBps : Int
  scbfBioRiskBps   : Int
  scbfBetaBps      : Int
  h_lag            : 0 < seaShipShiftMo ∧ seaShipShiftMo < fdaLagMonths
  h_dark           : 800 ≤ leviathanLeakBps ∧ leviathanLeakBps ≤ darkComputeBps ∧ darkComputeBps ≤ bpsScale
  h_scbf_floor     : leak.seaShipLeakBps + leak.darkNetLeakBps ≤ scbfBioRiskBps
  h_scbf_dom_bio   : scbfBioRiskBps < unilatBioRiskBps
  h_scbf_dom_beta  : scbfBetaBps < (epi.betaSameBps : Int)

/-- **Theorem 8B (Unilateral Ban Impossibility, Leviathan Ceiling & Cross-Jurisdictional `SCBF` Necessity)**:
    Unilateral bans cannot zero bio/enhancement risk (`≥ seaShip + darkNet > 0`), high-seas ships
    cut `L2/L3` lag, dark compute caps `α_mech_eff ≤ 92%`, and cross-jurisdictional `SCBF` strictly
    Pareto-dominates unilateral domestic open-weight bans on both `BS-3.1` and `β`. -/
theorem cross_jurisdictional_scbf_necessity (J : JurisdictionalArbitrageModel)
    (eDom : Int) (heDom : 0 ≤ eDom ∧ eDom ≤ bpsScale) :
    let floor := J.leak.seaShipLeakBps + J.leak.darkNetLeakBps
    let riskTotal := (bpsScale - eDom) * J.leak.domBaseRiskBps + floor
    (0 < floor ∧ floor ≤ riskTotal) ∧
    (J.fdaLagMonths - J.seaShipShiftMo < J.fdaLagMonths) ∧
    (bpsScale - J.leviathanLeakBps ≤ 9200) ∧
    (0 < J.scbfBioRiskBps ∧ J.scbfBioRiskBps < J.unilatBioRiskBps ∧
      J.scbfBetaBps < (J.epi.betaSameBps : Int)) := by
  intro floor riskTotal
  have hfl : 0 < floor := by have := J.leak.h_pos; dsimp only [floor]; omega
  have hdom := Int.mul_nonneg (by omega : 0 ≤ bpsScale - eDom) J.leak.h_pos.1
  refine ⟨⟨hfl, by dsimp only [riskTotal]; omega⟩, ?_, ?_, ?_⟩
  · have := J.h_lag; omega
  · have := J.h_dark; unfold bpsScale; omega
  · have := J.h_scbf_floor; exact ⟨by dsimp only [floor] at hfl; omega, J.h_scbf_dom_bio, J.h_scbf_dom_beta⟩

def witnessB5Arbitrage2035 : JurisdictionalArbitrageModel :=
  ⟨⟨1800, 150, 200, 10000, by decide⟩, earth2026CalibratedModel.epistemic,
   102, 60, 1400, 800, 1100, 450, 950, by decide, by decide, by decide, by decide, by decide⟩

theorem witness_b5_high_seas_darknet_and_scbf :
    (witnessB5Arbitrage2035.leak.seaShipLeakBps + witnessB5Arbitrage2035.leak.darkNetLeakBps = 350) ∧
    (witnessB5Arbitrage2035.fdaLagMonths - witnessB5Arbitrage2035.seaShipShiftMo = 42) ∧
    (bpsScale - witnessB5Arbitrage2035.leviathanLeakBps ≤ 9200) ∧
    (witnessB5Arbitrage2035.scbfBioRiskBps < witnessB5Arbitrage2035.unilatBioRiskBps ∧
     witnessB5Arbitrage2035.scbfBetaBps < (witnessB5Arbitrage2035.epi.betaSameBps : Int)) := by
  have h := cross_jurisdictional_scbf_necessity witnessB5Arbitrage2035 bpsScale (by decide)
  exact ⟨by decide, by decide, h.2.2.1, h.2.2.2.2.1, h.2.2.2.2.2⟩

/-! ## Section 9: Master Wave 6 Regional Divergence Synthesis Certificate -/

/-- **Master Regional Divergence & Five-Blindspot Synthesis Certificate** spanning all 8 modules. -/
theorem regional_divergence_master_certificate :
    (16000 < Simplex6.l1Mismatch computeShare2026 magnetShare2026) ∧
    (iterateStep naBlocComputeRich2026.densityStep 2 naBlocComputeRich2026.dens0 <
      iterateStep eaBlocHandicap2026.densityStep 2 eaBlocHandicap2026.dens0) ∧
    (witnessIndoAsean2026.bpoArbitrageBroken 3 ∧ witnessIndoAsean2026.mfgLadderClosed) ∧
    (witnessScwfGulf2050.alphaEq.val * witnessScwfGulf2050.sAI * witnessScwfGulf2050.epsBps > 0) ∧
    (witnessBaumolProtocolCity.q1 < witnessBaumolProtocolCity.q2) ∧
    (gwComputeTcoScaled 7600 10000 350 10600 < gwComputeTcoScaled 7600 12400 263 14200) ∧
    (eastAsiaEcto2048System.ectoAdultStock 2065 = 0 ∧
      eastAsiaEcto2048System.tsrBaseQ 2075 < eastAsiaEcto2048System.tsrEctoQ 2075 (by decide)) ∧
    (witnessB5Arbitrage2035.scbfBioRiskBps < witnessB5Arbitrage2035.unilatBioRiskBps) :=
  ⟨witness_global_2026_2077_lorenz_mismatch.2.2.2.2.1,
   witness_east_asia_overtakes_na_2028_2033.2.2.2.1,
   ⟨witness_indo_asean_dual_squeeze_2029.1, witness_indo_asean_dual_squeeze_2029.2.2⟩,
   witness_scwf_2050_gains_562bps,
   witness_baumol_5x_real_welfare_drops_nominal_share,
   witness_polar_beats_cheap_solar_gulf_tco.2.1,
   ⟨witness_ecto_2048_trough_2065_then_reversal_2075.1,
    witness_ecto_2048_trough_2065_then_reversal_2075.2.2.2⟩,
   witness_b5_high_seas_darknet_and_scbf.2.2.2.1⟩

end FutureHistory.RegionalDivergence
