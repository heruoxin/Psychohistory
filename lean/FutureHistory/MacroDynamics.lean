/-
  FutureHistory.MacroDynamics
  Machine-Checked Macroeconomic, Fiscal-Cliff, Spatial-Rent, Market-Cascade,
  and Thermodynamic Monetary Standard Theorems (2027–2077).

  Native Lean 4.37.1 (zero Mathlib, zero `sorry`, zero `admit`, zero bare `axiom`).
  Imports strictly `FutureHistory.Basic` and `FutureHistory.Axioms`.

  Eight Core Theorems:
  1. Task Automation Labor-Share Collapse & Subsistence Breach (`A5`, `M09/M22/M24/M25`)
  2. Baumol Cost-Disease Structural Nominal Expansion under `σ_d < 1` (`A6`, `M21/M44`)
  3. Double-Wedge Sovereign Debt Cliff (`T_300`) Acceleration & US/Japan 2026 Witnesses (`A7`, `RC03`)
  4. Capital-Flight Laffer Cap, Orbital Paradox & Georgist Rent Rescue (`A6/A7`, `H2 Thm-E2`, `C2 CR-1`)
  5. Urban–Enclave Spatial Decoupling, Early Local Default & Equalization Threshold (`C2 CR-3`)
  6. Coasean Firm Boundary Dissolution & Exponential Solo-Human $10B Leverage (`A5`, `H2 Thm-E4`)
  7. A2A Monoculture Flash-Crash Bifurcation & Bagehot LOLR Latency Impossibility (`H2 BS-2.1`)
  8. Thermodynamic Monetary Standard: FLOP Hyperinflation vs `kWh_firm` & `W_diss` (`A1`, `C2 CR-4`)
-/

import FutureHistory.Basic
import FutureHistory.Axioms

namespace FutureHistory
namespace MacroDynamics

/-! ============================================================================
    Section 0: Exact Natural Power & Geometric Compounding Helpers
    ============================================================================ -/

theorem nat_pow_pos {a : Nat} (ha : 0 < a) : ∀ n : Nat, 0 < a ^ n
  | 0 => by simp
  | n + 1 => Nat.mul_pos (nat_pow_pos ha n) ha

theorem nat_pow_le_pow_left {a b : Nat} (hab : a ≤ b) : ∀ n : Nat, a ^ n ≤ b ^ n
  | 0 => Nat.le_refl 1
  | n + 1 => Nat.mul_le_mul (nat_pow_le_pow_left hab n) hab

theorem nat_pow_lt_pow_left {a b : Nat} (hab : a < b) : ∀ {n : Nat}, 1 ≤ n → a ^ n < b ^ n
  | 0, h => by omega
  | 1, _ => by simpa using hab
  | n + 2, _ => by
      have ih := nat_pow_lt_pow_left hab (Nat.succ_le_succ (Nat.zero_le n))
      have h1 := Nat.mul_le_mul_left (a ^ (n + 1)) (Nat.le_of_lt hab)
      have h2 := Nat.mul_lt_mul_of_pos_right ih (by omega : 0 < b)
      simpa [Nat.pow_succ] using Nat.lt_of_le_of_lt h1 h2

theorem nat_lt_mul_div_succ {a b : Nat} (hb : 0 < b) : a < b * (a / b + 1) := by
  have hdiv := Nat.div_add_mod a b; have hmod := Nat.mod_lt a hb
  have hmul : b * (a / b + 1) = b * (a / b) + b := by rw [Nat.mul_add, Nat.mul_one]
  omega

/-- Exact integer-cleared Bernoulli lower bound: for `0 < d < m`, `d^t (d + t(m - d)) ≤ d · m^t`. -/
theorem nat_geom_bernoulli {d m : Nat} (hd : 0 < d) (hdm : d < m) :
    ∀ t : Nat, d ^ t * (d + t * (m - d)) ≤ d * m ^ t
  | 0 => by simp
  | t + 1 => by
      have ih := nat_geom_bernoulli hd hdm t
      have h1 := Nat.mul_le_mul_left d ih
      have h2 := Nat.mul_le_mul_right (m - d) (Nat.mul_le_mul_left d (nat_pow_le_pow_left (Nat.le_of_lt hdm) t))
      have hL : d ^ (t + 1) * (d + (t + 1) * (m - d)) =
          d * (d ^ t * (d + t * (m - d))) + d * d ^ t * (m - d) := by rw [Nat.pow_succ]; grind
      have hR : d * m ^ (t + 1) = d * (d * m ^ t) + d * m ^ t * (m - d) := by
        rw [Nat.pow_succ]
        have hdist : d * m ^ t * d + d * m ^ t * (m - d) = d * m ^ t * (d + (m - d)) :=
          (Nat.mul_add (d * m ^ t) d (m - d)).symm
        rw [Nat.add_sub_of_le (Nat.le_of_lt hdm)] at hdist; grind
      omega

/-- Any compounding ratio `m / d > 1` overtakes every finite multiple `K` by step `t = K * d`. -/
theorem nat_geom_exceeds_target {d m : Nat} (hd : 0 < d) (hdm : d < m) (K : Nat) :
    K * d ^ (K * d) ≤ m ^ (K * d) := by
  have hb := nat_geom_bernoulli hd hdm (K * d)
  have hstep := Nat.le_trans (Nat.le_mul_of_pos_right (K * d) (by omega : 1 ≤ m - d)) (Nat.le_add_left _ d)
  have hmul := Nat.le_trans (Nat.mul_le_mul_left (d ^ (K * d)) hstep) hb
  have hre : d * (K * d ^ (K * d)) = d ^ (K * d) * (K * d) := by grind
  rw [← hre] at hmul; exact Nat.le_of_mul_le_mul_left hmul hd

/-- Strict single-step growth of geometric ratio `p * m^t / d^t` when `0 < p, 0 < d < m`. -/
theorem nat_geom_ratio_step_lt {p d m : Nat} (hp : 0 < p) (hd : 0 < d) (hdm : d < m) (t : Nat) :
    (p * m ^ t) * d ^ (t + 1) < (p * m ^ (t + 1)) * d ^ t := by
  have hpos := Nat.mul_pos (Nat.mul_pos hp (nat_pow_pos (Nat.lt_trans hd hdm) t)) (nat_pow_pos hd t)
  have hlt := Nat.mul_lt_mul_of_pos_left hdm hpos
  rw [Nat.pow_succ, Nat.pow_succ]
  have hL : (p * m ^ t) * (d ^ t * d) = (p * m ^ t * d ^ t) * d := by grind
  have hR : (p * (m ^ t * m)) * d ^ t = (p * m ^ t * d ^ t) * m := by grind
  omega


/-! ============================================================================
    Section 1: Theorem 1 — Task Automation Labor-Share Collapse & Subsistence Breach
    ============================================================================ -/

/-- Exact scaled competitive labor income (`10000 * w_avg`) across automated share `θ`
    (wage `wSubst`) and human-exclusive share `10000 - θ` (wage `wUnauto`). -/
def competitiveLaborIncomeScaled (thetaBps wUnauto wSubst : Int) : Int :=
  (bpsScale - thetaBps) * wUnauto + thetaBps * wSubst

/-- Exact `QPos` competitive average wage under task automation share `θ`. -/
def competitiveWageQ (thetaBps wUnauto wSubst : Int) : QPos :=
  ⟨competitiveLaborIncomeScaled thetaBps wUnauto wSubst, bpsScaleNat, by decide⟩

/-- Competitive task-automation equilibrium structure anchored to `A5` (`MacroFiscalAxioms`). -/
structure TaskAutomationEquilibrium where
  mf           : MacroFiscalAxioms
  wUnauto      : Int
  h_unauto_ge  : mf.wSubsistence ≤ wUnauto
  h_ai_cheaper : mf.cAITaskCost < wUnauto

/-- **Theorem 1a (Monotone Labor-Income Collapse in `θ`)**: Under `A5`, any `θ₁ < θ₂` strictly
    reduces baseline old-human competitive labor income. -/
theorem labor_income_strictly_decreasing_in_theta (E : TaskAutomationEquilibrium)
    {θ₁ θ₂ : Int} (hθ : θ₁ < θ₂) :
    competitiveLaborIncomeScaled θ₂ E.wUnauto E.mf.wHumanSubst <
      competitiveLaborIncomeScaled θ₁ E.wUnauto E.mf.wHumanSubst := by
  rcases E.mf.h_a5_wage_ceiling with ⟨_, _, hwle, _⟩
  have hgap : 0 < E.wUnauto - E.mf.wHumanSubst := by have := E.h_ai_cheaper; omega
  unfold competitiveLaborIncomeScaled
  have hdiff : ((bpsScale - θ₁) * E.wUnauto + θ₁ * E.mf.wHumanSubst) -
      ((bpsScale - θ₂) * E.wUnauto + θ₂ * E.mf.wHumanSubst) =
      (θ₂ - θ₁) * (E.wUnauto - E.mf.wHumanSubst) := by grind
  have hpos := Int.mul_pos (by omega : 0 < θ₂ - θ₁) hgap
  omega

/-- Antitone `[P20, P80]` interval propagation from automation share `Iθ` to competitive labor income. -/
theorem labor_income_antitone_interval (E : TaskAutomationEquilibrium)
    (Iθ : Interval) {θ : Int} (hmem : Iθ.contains θ) :
    (Iθ.mapAntitone (fun t => competitiveLaborIncomeScaled t E.wUnauto E.mf.wHumanSubst)
      (by intro a b hab; by_cases h : a = b
          · subst h; exact Int.le_refl _
          · exact Int.le_of_lt (labor_income_strictly_decreasing_in_theta E (by omega)))).contains
      (competitiveLaborIncomeScaled θ E.wUnauto E.mf.wHumanSubst) :=
  Interval.antitone_interval_propagation _ _ Iθ hmem

/-- **Theorem 1b (Dual-Channel Subsistence-Line Breach)**: When `c_AI < w_sub`, substitutable wage
    breaches subsistence, and once `θ` crosses `10000 (w_unauto - w_sub) < θ (w_unauto - c_AI)`
    (including `θ = 10000`), total competitive human labor income strictly breaches `w_sub`. -/
theorem task_automation_subsistence_breach (E : TaskAutomationEquilibrium)
    (h_ai_sub : E.mf.cAITaskCost < E.mf.wSubsistence) {θ : Int} (hθ_nn : 0 ≤ θ)
    (h_crit : bpsScale * (E.wUnauto - E.mf.wSubsistence) < θ * (E.wUnauto - E.mf.cAITaskCost)) :
    E.mf.wHumanSubst < E.mf.wSubsistence ∧
    competitiveLaborIncomeScaled θ E.wUnauto E.mf.wHumanSubst < bpsScale * E.mf.wSubsistence ∧
    competitiveWageQ θ E.wUnauto E.mf.wHumanSubst < QPos.ofInt E.mf.wSubsistence := by
  rcases E.mf.h_a5_wage_ceiling with ⟨_, _, hwle, _⟩
  have hle_cost : competitiveLaborIncomeScaled θ E.wUnauto E.mf.wHumanSubst ≤
      competitiveLaborIncomeScaled θ E.wUnauto E.mf.cAITaskCost := by
    unfold competitiveLaborIncomeScaled; have := Int.mul_le_mul_of_nonneg_left hwle hθ_nn; omega
  have hcost_lt : competitiveLaborIncomeScaled θ E.wUnauto E.mf.cAITaskCost < bpsScale * E.mf.wSubsistence := by
    unfold competitiveLaborIncomeScaled
    have hid : bpsScale * E.mf.wSubsistence - ((bpsScale - θ) * E.wUnauto + θ * E.mf.cAITaskCost) =
        θ * (E.wUnauto - E.mf.cAITaskCost) - bpsScale * (E.wUnauto - E.mf.wSubsistence) := by grind
    omega
  have h2 := Int.lt_of_le_of_lt hle_cost hcost_lt
  refine ⟨Int.lt_of_le_of_lt hwle h_ai_sub, h2, ?_⟩
  change competitiveLaborIncomeScaled θ E.wUnauto E.mf.wHumanSubst * (1 : Int) <
         E.mf.wSubsistence * (bpsScaleNat : Int)
  unfold bpsScale bpsScaleNat at *; omega

/-- **Theorem 1c (Finite-Time AI Cost Deflation Breaches Subsistence)**: Under geometric deflation
    `0 < decayNum < 10000` (`M22`: `2600`), `c_AI(T) < w_sub` is reached in finite time `T`. -/
theorem ai_cost_deflation_finite_time_breach
    {c₀ wSub decayNum : Nat} (hw : 0 < wSub) (hd0 : 0 < decayNum) (hd1 : decayNum < bpsScaleNat) :
    ∃ T : Nat, c₀ * decayNum ^ T < wSub * bpsScaleNat ^ T := by
  let K : Nat := c₀ / wSub + 1
  refine ⟨K * decayNum, ?_⟩
  have h1 := Nat.mul_lt_mul_of_pos_right (nat_lt_mul_div_succ (a := c₀) hw) (nat_pow_pos hd0 (K * decayNum))
  have h2 : (wSub * K) * decayNum ^ (K * decayNum) ≤ wSub * bpsScaleNat ^ (K * decayNum) := by
    rw [Nat.mul_assoc]; exact Nat.mul_le_mul_left wSub (nat_geom_exceeds_target hd0 hd1 K)
  exact Nat.lt_of_lt_of_le h1 h2

/-- Calibrated US subsistence-breach witness (`M22`: `26%/yr` retention, `M25`: `w_sub = 2700`, `θ = 90%`). -/
theorem witness_us_subsistence_breach_calibrated :
    10000 * 2600 ^ 2 < 2700 * 10000 ^ 2 ∧
    competitiveLaborIncomeScaled 9000 10000 676 < bpsScale * 2700 :=
  ⟨by decide, by decide⟩


/-! ============================================================================
    Section 2: Theorem 2 — Baumol Cost-Disease Structural Nominal Expansion
    ============================================================================ -/

/-- Exact CES Baumol nominal GDP share of stagnant sector `B` vs progressive AI sector `A` under
    complementarity exponent `k ≥ 1` (`σ_d = 1 / (k + 1) < 1`; `k = 1` is `M21` `0.50`). -/
def baumolShareQ (αB αA k qA qB : Nat) (hαB : 0 < αB) (hqA : 0 < qA) : QPos :=
  ⟨((αB * qA ^ k : Nat) : Int), αB * qA ^ k + αA * qB ^ k,
   Nat.lt_of_lt_of_le (Nat.mul_pos hαB (nat_pow_pos hqA k)) (Nat.le_add_right _ _)⟩

/-- **Theorem 2a (Strict Monotone Expansion of Stagnant Sector Nominal Share)**: Under `σ_d < 1`
    (`1 ≤ k`), any AI real-output expansion `0 < qA₁ < qA₂` strictly raises stagnant GDP share `s_B`. -/
theorem baumol_share_strictly_increasing
    {αB αA k qA₁ qA₂ qB : Nat} (hαB : 0 < αB) (hαA : 0 < αA) (hk : 1 ≤ k)
    (hqA₁ : 0 < qA₁) (hqB : 0 < qB) (hgrow : qA₁ < qA₂) :
    baumolShareQ αB αA k qA₁ qB hαB hqA₁ <
      baumolShareQ αB αA k qA₂ qB hαB (Nat.lt_trans hqA₁ hgrow) := by
  have hltNat := Nat.mul_lt_mul_of_pos_left (nat_pow_lt_pow_left hgrow hk)
    (Nat.mul_pos (Nat.mul_pos hαB hαA) (nat_pow_pos hqB k))
  change ((αB * qA₁ ^ k : Nat) : Int) * ((αB * qA₂ ^ k + αA * qB ^ k : Nat) : Int) <
         ((αB * qA₂ ^ k : Nat) : Int) * ((αB * qA₁ ^ k + αA * qB ^ k : Nat) : Int)
  have hcross : (αB * qA₁ ^ k) * (αB * qA₂ ^ k + αA * qB ^ k) <
      (αB * qA₂ ^ k) * (αB * qA₁ ^ k + αA * qB ^ k) := by
    have hL : (αB * qA₁ ^ k) * (αB * qA₂ ^ k + αA * qB ^ k) =
        (αB * qA₁ ^ k) * (αB * qA₂ ^ k) + (αB * αA * qB ^ k) * qA₁ ^ k := by grind
    have hR : (αB * qA₂ ^ k) * (αB * qA₁ ^ k + αA * qB ^ k) =
        (αB * qA₁ ^ k) * (αB * qA₂ ^ k) + (αB * αA * qB ^ k) * qA₂ ^ k := by grind
    omega
  exact Int.ofNat_lt.mpr hcross

/-- **Theorem 2b (Asymptotic Structural Dominance of Stagnant Sector)**: For ANY `k ≥ 1` (`σ_d < 1`)
    and ANY target nominal share `p / q < 1`, there exists `M > 0` such that `M * qB ≤ qA → s_B > p / q`. -/
theorem baumol_structural_dominance
    {αB αA k qB p q : Nat} (hαB : 0 < αB) (hk : 1 ≤ k) (hqB : 0 < qB) (hpq : p < q) :
    ∃ M : Nat, 0 < M ∧
      ∀ qA : Nat, M * qB ≤ qA → (hA : 0 < qA) →
        (⟨(p : Int), q, by omega⟩ : QPos) < baumolShareQ αB αA k qA qB hαB hA := by
  let M : Nat := (αA * p) / (αB * (q - p)) + 1
  have hMpos : 0 < M := Nat.succ_pos _
  refine ⟨M, hMpos, ?_⟩
  intro qA hqA hApos
  have hMgt : αA * p < (αB * (q - p)) * M := nat_lt_mul_div_succ (Nat.mul_pos hαB (by omega))
  have hMlePow : M ≤ M ^ k := by
    cases k with
    | zero => omega
    | succ m =>
        have h2 := Nat.mul_le_mul_left M (nat_pow_pos hMpos m)
        rw [Nat.mul_one, Nat.mul_comm] at h2; simpa [Nat.pow_succ] using h2
  have hpowGe : M * qB ^ k ≤ qA ^ k := by
    have h1 := nat_pow_le_pow_left hqA k; rw [Nat.mul_pow] at h1
    exact Nat.le_trans (Nat.mul_le_mul_right (qB ^ k) hMlePow) h1
  have hstrict : αA * p * qB ^ k < αB * (q - p) * qA ^ k := by
    have s1 := Nat.mul_lt_mul_of_pos_right hMgt (nat_pow_pos hqB k)
    have s2 := Nat.mul_le_mul_left (αB * (q - p)) hpowGe
    have heq : ((αB * (q - p)) * M) * qB ^ k = (αB * (q - p)) * (M * qB ^ k) := by grind
    omega
  change (p : Int) * ((αB * qA ^ k + αA * qB ^ k : Nat) : Int) < ((αB * qA ^ k : Nat) : Int) * (q : Int)
  have hnat : p * (αB * qA ^ k + αA * qB ^ k) < (αB * qA ^ k) * q := by
    have hL : p * (αB * qA ^ k + αA * qB ^ k) = p * (αB * qA ^ k) + αA * p * qB ^ k := by grind
    have hR : (αB * qA ^ k) * q = p * (αB * qA ^ k) + αB * (q - p) * qA ^ k := by
      calc (αB * qA ^ k) * q = (αB * qA ^ k) * (p + (q - p)) := by rw [Nat.add_sub_of_le (Nat.le_of_lt hpq)]
        _ = p * (αB * qA ^ k) + αB * (q - p) * qA ^ k := by grind
    omega
  exact Int.ofNat_lt.mpr hnat

/-- Under `A6` (`0 < σ_Z < 10000`), complementarity exponent numerator `10000 - σ_Z` is strictly positive. -/
theorem a6_complementarity_exponent_pos (M : MacroFiscalAxioms) :
    0 < bpsScale - M.sigmaPositionalBps := by have := M.h_a6_positional; omega

/-- Calibrated 2026–2077 Baumol Witness (`M21`: `σ_d = 0.5`; `M44`: `40% → 57.1% (R_L) → 82.4% (R_E)`). -/
theorem witness_baumol_2026_to_2077 :
    (baumolShareQ 2 3 1 1 1 (by decide) (by decide)).equiv (QPos.ofBps ⟨4000⟩) ∧
    QPos.ofBps ⟨5700⟩ < baumolShareQ 2 3 1 2 1 (by decide) (by decide) ∧
    QPos.ofBps ⟨8200⟩ < baumolShareQ 2 3 1 7 1 (by decide) (by decide) :=
  ⟨by decide, by decide, by decide⟩


/-! ============================================================================
    Section 3: Theorem 3 — Double-Wedge Sovereign Debt Cliff (`T_300`) & Witnesses
    ============================================================================ -/

/-- Sovereign market-access debt-to-tax-base cliff: `300%` (`30000 Bps`). -/
def debtAccessCliffBps : Int := 30000

/-- Parameters for discrete annual Euler–Riccati sovereign debt-to-tax-base dynamics (`A7`). -/
structure DoubleWedgeDebtParams where
  rhoBps   : Int   -- Pure time preference ρ (bps/yr)
  gammaBps : Int   -- Intertemporal CRRA curvature γ (10000 = 1.0)
  gBps     : Int   -- Real GDP growth rate g (bps/yr)
  gBaseBps : Int   -- Taxable base growth rate g_B (bps/yr)
  psiBps   : Int   -- Endogenous risk-premium slope ψ (400 = 0.04)
  dBarBps  : Int   -- Risk-premium activation debt threshold d̄ (US 10000, JPN 15000)
  pdBps    : Int   -- Primary deficit / tax base (bps/yr)
  h_valid  : 0 < rhoBps ∧ bpsScale ≤ gammaBps ∧ 0 ≤ gBps ∧ gBaseBps ≤ gBps ∧
             0 ≤ psiBps ∧ 0 < dBarBps ∧ 0 < pdBps
  deriving DecidableEq, Repr

namespace DoubleWedgeDebtParams

/-- Double-wedge effective interest–base spread `(r_0 - g_B) * 10000`, reusing `Axioms.lean`. -/
def effSpreadScaled (p : DoubleWedgeDebtParams) : Int :=
  MacroFiscalAxioms.doubleWedgeDebtRate p.rhoBps p.gammaBps p.gBps p.gBaseBps

theorem effSpreadScaled_pos (p : DoubleWedgeDebtParams) : 0 < p.effSpreadScaled := by
  rcases p.h_valid with ⟨hrho, hgam, hg, hgb, _, _, _⟩
  unfold effSpreadScaled MacroFiscalAxioms.doubleWedgeDebtRate
  have h1 := Int.mul_pos (by decide : (0 : Int) < bpsScale) hrho
  have h2 := Int.mul_nonneg (by omega : 0 ≤ p.gammaBps - bpsScale) hg
  have h3 := Int.mul_nonneg (by decide : (0 : Int) ≤ bpsScale) (by omega : 0 ≤ p.gBps - p.gBaseBps)
  omega

def excessDebt (p : DoubleWedgeDebtParams) (d : Int) : Int := max 0 (d - p.dBarBps)

/-- Discrete 1-year Euler–Riccati debt step: `d_{t+1} = d_t + ⌊((r_0 - g_B) d_t + ψ (d_t - d̄)^+ d_t) / 10⁸⌋ + pd`. -/
def debtStep (p : DoubleWedgeDebtParams) (d : Int) : Int :=
  d + (p.effSpreadScaled * d) / (bpsScale * bpsScale) +
    (p.psiBps * p.excessDebt d * d) / (bpsScale * bpsScale) + p.pdBps

theorem debtStep_drift_ge_pd (p : DoubleWedgeDebtParams) {d : Int} (hd : 0 ≤ d) :
    d + p.pdBps ≤ p.debtStep d := by
  have hsc : (0 : Int) < bpsScale * bpsScale := by decide
  have hex : 0 ≤ p.excessDebt d := by unfold excessDebt; omega
  have t1 := int_ediv_nonneg_of_pos (Int.mul_nonneg (Int.le_of_lt p.effSpreadScaled_pos) hd) hsc
  have t2 := int_ediv_nonneg_of_pos (Int.mul_nonneg (Int.mul_nonneg p.h_valid.2.2.2.2.1 hex) hd) hsc
  unfold debtStep; omega

theorem debtStep_nonneg (p : DoubleWedgeDebtParams) {d : Int} (hd : 0 ≤ d) : 0 ≤ p.debtStep d := by
  have := p.debtStep_drift_ge_pd hd; have := p.h_valid.2.2.2.2.2.2; omega

theorem debtStep_mono_state (p : DoubleWedgeDebtParams) {d₁ d₂ : Int}
    (hd₁ : 0 ≤ d₁) (hle : d₁ ≤ d₂) : p.debtStep d₁ ≤ p.debtStep d₂ := by
  have hsc : (0 : Int) < bpsScale * bpsScale := by decide
  have hpsi := p.h_valid.2.2.2.2.1
  have hex1 : 0 ≤ p.excessDebt d₁ := by unfold excessDebt; omega
  have hexle : p.excessDebt d₁ ≤ p.excessDebt d₂ := by unfold excessDebt; omega
  have h1 := int_ediv_le_ediv_of_pos hsc (Int.mul_le_mul_of_nonneg_left hle (Int.le_of_lt p.effSpreadScaled_pos))
  have h2 := int_ediv_le_ediv_of_pos hsc (int_mul_le_mul_of_nonneg
    (Int.mul_le_mul_of_nonneg_left hexle hpsi) hle hd₁ (Int.mul_nonneg hpsi (Int.le_trans hex1 hexle)))
  unfold debtStep; omega

/-- Computable hitting-time bound `T_300` (earliest year `≤ horizon` with `d ≥ 30000`). -/
def hitTime300 (p : DoubleWedgeDebtParams) (d₀ : Int) : Nat → Nat
  | 0 => 0
  | n + 1 => if debtAccessCliffBps ≤ d₀ then 0 else 1 + p.hitTime300 (p.debtStep d₀) n

theorem hitTime300_mono_init (p : DoubleWedgeDebtParams) :
    ∀ n : Nat, ∀ d₁ d₂ : Int, 0 ≤ d₁ → d₁ ≤ d₂ → p.hitTime300 d₂ n ≤ p.hitTime300 d₁ n
  | 0, _, _, _, _ => Nat.le_refl 0
  | n + 1, d₁, d₂, hd₁, hle => by
      unfold hitTime300; split
      · exact Nat.zero_le _
      · split
        · omega
        · have ih := p.hitTime300_mono_init n (p.debtStep d₁) (p.debtStep d₂)
            (p.debtStep_nonneg hd₁) (p.debtStep_mono_state hd₁ hle)
          omega

end DoubleWedgeDebtParams

/-- **Theorem 3a (Double-Wedge Finite-Time Access-Cliff Crossing)**: Any double-wedge sovereign
    debt regime with `d₀ ≥ 0, pd > 0` crosses the `300%` access cliff in finite time. -/
theorem double_wedge_finite_cliff_crossing (p : DoubleWedgeDebtParams) {d₀ : Int} (hd₀ : 0 ≤ d₀) :
    ∃ k : Nat, k ≤ ((debtAccessCliffBps - d₀ + p.pdBps - 1) / p.pdBps).toNat ∧
      debtAccessCliffBps ≤ iterateStep (fun s => if 0 ≤ s then p.debtStep s else 0) k d₀ := by
  let stepNN : { s : Int // 0 ≤ s } → { s : Int // 0 ≤ s } := fun s => ⟨p.debtStep s.1, p.debtStep_nonneg s.2⟩
  rcases threshold_crossing_upper_explicit stepNN (fun s => s.1)
    debtAccessCliffBps p.pdBps p.h_valid.2.2.2.2.2.2 (fun s _ => p.debtStep_drift_ge_pd s.2) ⟨d₀, hd₀⟩
    with ⟨k, hk, hcross⟩
  refine ⟨k, hk, ?_⟩
  have heq : ∀ m : Nat, ∀ s : { x : Int // 0 ≤ x },
      (iterateStep stepNN m s).1 = iterateStep (fun x => if 0 ≤ x then p.debtStep x else 0) m s.1 := by
    intro m; induction m with
    | zero => intro _; rfl
    | succ m ih => intro s; rw [iterateStep_succ, iterateStep_succ, ← ih s]; simp [stepNN, (iterateStep stepNN m s).2]
  rw [← heq k ⟨d₀, hd₀⟩]; exact hcross

/-- **Theorem 3b (Growth Acceleration Paradox Shortens `T_300` Crash Time)**: Under `γ > 1` and
    non-shrinking base erosion (`g₁ - gB₁ ≤ g₂ - gB₂`), faster growth `g₁ < g₂` strictly raises
    `effSpreadScaled`, dominates every annual debt iterate, and shortens `T_300`. -/
theorem double_wedge_growth_shortens_T300
    (pSlow pFast : DoubleWedgeDebtParams)
    (h_rho : pSlow.rhoBps ≤ pFast.rhoBps) (h_gam_eq : pSlow.gammaBps = pFast.gammaBps)
    (h_gam_gt : bpsScale < pSlow.gammaBps) (h_accel : pSlow.gBps < pFast.gBps)
    (h_erosion : pSlow.gBps - pSlow.gBaseBps ≤ pFast.gBps - pFast.gBaseBps)
    (h_psi : pSlow.psiBps ≤ pFast.psiBps) (h_dbar : pFast.dBarBps ≤ pSlow.dBarBps)
    (h_pd : pSlow.pdBps ≤ pFast.pdBps) :
    pSlow.effSpreadScaled < pFast.effSpreadScaled ∧
    (∀ d : Int, 0 ≤ d → pSlow.debtStep d ≤ pFast.debtStep d) ∧
    (∀ n : Nat, ∀ d₀ : Int, 0 ≤ d₀ →
      iterateStep pSlow.debtStep n d₀ ≤ iterateStep pFast.debtStep n d₀ ∧
      pFast.hitTime300 d₀ n ≤ pSlow.hitTime300 d₀ n) := by
  have hspread : pSlow.effSpreadScaled < pFast.effSpreadScaled := by
    unfold DoubleWedgeDebtParams.effSpreadScaled MacroFiscalAxioms.doubleWedgeDebtRate; rw [← h_gam_eq]
    have h1 := Int.mul_le_mul_of_nonneg_left h_rho (by decide : (0 : Int) ≤ bpsScale)
    have h2 := int_mul_lt_mul_of_pos_left (by omega : 0 < pSlow.gammaBps - bpsScale) h_accel
    have h3 := Int.mul_le_mul_of_nonneg_left h_erosion (by decide : (0 : Int) ≤ bpsScale)
    omega
  have hstep : ∀ d : Int, 0 ≤ d → pSlow.debtStep d ≤ pFast.debtStep d := by
    intro d hd; have hsc : (0 : Int) < bpsScale * bpsScale := by decide
    have h1 := int_ediv_le_ediv_of_pos hsc (Int.mul_le_mul_of_nonneg_right (Int.le_of_lt hspread) hd)
    have hex1 : 0 ≤ pSlow.excessDebt d := by unfold DoubleWedgeDebtParams.excessDebt; omega
    have hexle : pSlow.excessDebt d ≤ pFast.excessDebt d := by unfold DoubleWedgeDebtParams.excessDebt; omega
    have h2 := int_ediv_le_ediv_of_pos hsc (Int.mul_le_mul_of_nonneg_right
      (int_mul_le_mul_of_nonneg h_psi hexle hex1 pFast.h_valid.2.2.2.2.1) hd)
    unfold DoubleWedgeDebtParams.debtStep; omega
  refine ⟨hspread, hstep, ?_⟩
  intro n; induction n with
  | zero => intro d₀ _; exact ⟨Int.le_refl d₀, Nat.le_refl 0⟩
  | succ n ih =>
      intro d₀ hd₀
      have hds_nn := pSlow.debtStep_nonneg hd₀; have hds_le := hstep d₀ hd₀
      have hih := ih (pSlow.debtStep d₀) hds_nn
      have hmono_iter : ∀ m : Nat, ∀ a b : Int, 0 ≤ a → a ≤ b →
          iterateStep pFast.debtStep m a ≤ iterateStep pFast.debtStep m b := by
        intro m; induction m with
        | zero => intro _ _ _ hab; exact hab
        | succ m ihm =>
            intro a b ha hab; rw [iterateStep_succ', iterateStep_succ']
            exact ihm _ _ (pFast.debtStep_nonneg ha) (pFast.debtStep_mono_state ha hab)
      constructor
      · rw [iterateStep_succ', iterateStep_succ']
        exact Int.le_trans hih.1 (hmono_iter n _ _ hds_nn hds_le)
      · unfold DoubleWedgeDebtParams.hitTime300; split
        · exact Nat.le_refl 0
        · have hbound := Nat.le_trans (pFast.hitTime300_mono_init n _ _ hds_nn hds_le) hih.2; omega

/-- Calibrated US 2026 Ceteris-Paribus Pair (`pd = 6%, ψ = 0.04`), US `R_S/R_E`, and Japan `R_E`. -/
def us2026SamePdSlow : DoubleWedgeDebtParams := ⟨100, 15000, 200, 200, 400, 10000, 600, by decide⟩
def us2026SamePdFast : DoubleWedgeDebtParams := ⟨100, 15000, 600, 400, 400, 10000, 600, by decide⟩
def us2026DebtSlow   : DoubleWedgeDebtParams := ⟨100, 15000, 200, 180, 400, 10000, 350, by decide⟩
def us2026DebtFastRE : DoubleWedgeDebtParams := ⟨100, 15000, 600, 400, 600, 10000, 1300, by decide⟩
def japan2026DebtRE  : DoubleWedgeDebtParams := ⟨100, 15000, 400, 300, 300, 15000, 800, by decide⟩

/-- **US & Japan 2026 Calibrated Double-Wedge Cliff Witnesses** (`RC03` US `100.6%`, `M37` JPN `199.4%`):
    Pure growth acceleration (`2% → 6%`, same `pd = 6%`) cuts US `T_300` from `14y → 10y`;
    full `R_E` spiral hits `300%` in `5y` (Japan) < `7y` (US `R_E`) < `16y` (US `R_S`). -/
theorem witness_us_japan_2026_double_wedge_cliff :
    us2026SamePdFast.hitTime300 10060 30 = 10 ∧ us2026SamePdSlow.hitTime300 10060 30 = 14 ∧
    japan2026DebtRE.hitTime300 19940 30 = 5 ∧ us2026DebtFastRE.hitTime300 10060 30 = 7 ∧
    us2026DebtSlow.hitTime300 10060 30 = 16 :=
  ⟨by decide, by decide, by decide, by decide, by decide⟩


/-! ============================================================================
    Section 4: Theorem 4 — Cross-Border Capital-Flight Laffer Cap, Orbital Paradox
               & Georgist Rent Rescue (`A6/A7`, `H2 Thm-E2`, `C2 CR-1`)
    ============================================================================ -/

def pureCapitalUbiScaled (sL tauL g0 ent rgd epsBps : Int) : Int :=
  MacroFiscalAxioms.ubiCeilingScaled sL 0 tauL 0 g0 ent rgd epsBps

def ubiTargetScaled (uTargetBps epsBps : Int) : Int :=
  (bpsScale + epsBps) * uTargetBps * bpsScale

/-- **Theorem 4a (Cross-Border Capital Flight Infeasibility of Pure Capital-Tax UBI)**:
    Once `ε` crosses `(10000 - s_L) * 10⁸ < (10000 + ε) * gap`, pure capital-tax UBI fails. -/
theorem capital_flight_laffer_ubi_infeasible
    {sL tauL g0 ent rgd uTarget epsBps : Int}
    (h_flight : (bpsScale - sL) * bpsScale * bpsScale <
                (bpsScale + epsBps) * ((g0 + ent + rgd + uTarget) * bpsScale - tauL * sL)) :
    pureCapitalUbiScaled sL tauL g0 ent rgd epsBps < ubiTargetScaled uTarget epsBps := by
  unfold pureCapitalUbiScaled MacroFiscalAxioms.ubiCeilingScaled ubiTargetScaled
  have hid : (bpsScale + epsBps) * uTarget * bpsScale -
      ((bpsScale - sL - 0) * bpsScale * bpsScale +
        (bpsScale + epsBps) * (tauL * sL + 0 * 0 - (g0 + ent + rgd) * bpsScale)) =
      (bpsScale + epsBps) * ((g0 + ent + rgd + uTarget) * bpsScale - tauL * sL) -
      (bpsScale - sL) * bpsScale * bpsScale := by grind
  omega

/-- **Theorem 4b (High-Mobility Sign Reversal & Georgist Immobile Rent Rescue)**: Above `ε* = 1/τ_L - 1`,
    declining `s_L` strictly shrinks UBI space; taxing immobile `s_Z` (`ε_Z = 0`) at `τ_Z ≥ 1/(1+ε)`
    expands UBI space and restores fiscal closure once Georgist revenue covers the Laffer shortfall. -/
theorem georgist_rescue_restores_fiscal_closure
    {sL₁ sL₂ sZ₁ sZ₂ tauL tauZ g0 ent rgd uTarget epsBps : Int}
    (h_rev : bpsScale * bpsScale < (bpsScale + epsBps) * tauL) (h_sL_drop : sL₂ < sL₁)
    (h_geo_rate : bpsScale * bpsScale ≤ (bpsScale + epsBps) * tauZ) (h_sZ_grow : sZ₁ ≤ sZ₂)
    (h_cover : ubiTargetScaled uTarget epsBps - pureCapitalUbiScaled sL₂ tauL g0 ent rgd epsBps ≤
               sZ₂ * ((bpsScale + epsBps) * tauZ - bpsScale * bpsScale)) :
    MacroFiscalAxioms.ubiCeilingScaled sL₂ sZ₁ tauL tauZ g0 ent rgd epsBps <
      MacroFiscalAxioms.ubiCeilingScaled sL₁ sZ₁ tauL tauZ g0 ent rgd epsBps ∧
    MacroFiscalAxioms.ubiCeilingScaled sL₂ sZ₁ tauL tauZ g0 ent rgd epsBps ≤
      MacroFiscalAxioms.ubiCeilingScaled sL₂ sZ₂ tauL tauZ g0 ent rgd epsBps ∧
    ubiTargetScaled uTarget epsBps ≤
      MacroFiscalAxioms.ubiCeilingScaled sL₂ sZ₂ tauL tauZ g0 ent rgd epsBps := by
  refine ⟨?_, ?_, ?_⟩
  · unfold MacroFiscalAxioms.ubiCeilingScaled
    have hid : ((bpsScale - sL₁ - sZ₁) * bpsScale * bpsScale +
          (bpsScale + epsBps) * (tauL * sL₁ + tauZ * sZ₁ - (g0 + ent + rgd) * bpsScale)) -
        ((bpsScale - sL₂ - sZ₁) * bpsScale * bpsScale +
          (bpsScale + epsBps) * (tauL * sL₂ + tauZ * sZ₁ - (g0 + ent + rgd) * bpsScale)) =
        (sL₁ - sL₂) * ((bpsScale + epsBps) * tauL - bpsScale * bpsScale) := by grind
    have hpos := Int.mul_pos (by omega : 0 < sL₁ - sL₂) (by omega : 0 < (bpsScale + epsBps) * tauL - bpsScale * bpsScale)
    omega
  · unfold MacroFiscalAxioms.ubiCeilingScaled
    have hid : ((bpsScale - sL₂ - sZ₂) * bpsScale * bpsScale +
          (bpsScale + epsBps) * (tauL * sL₂ + tauZ * sZ₂ - (g0 + ent + rgd) * bpsScale)) -
        ((bpsScale - sL₂ - sZ₁) * bpsScale * bpsScale +
          (bpsScale + epsBps) * (tauL * sL₂ + tauZ * sZ₁ - (g0 + ent + rgd) * bpsScale)) =
        (sZ₂ - sZ₁) * ((bpsScale + epsBps) * tauZ - bpsScale * bpsScale) := by grind
    have hnn := Int.mul_nonneg (by omega : 0 ≤ sZ₂ - sZ₁) (by omega : 0 ≤ (bpsScale + epsBps) * tauZ - bpsScale * bpsScale)
    omega
  · unfold pureCapitalUbiScaled MacroFiscalAxioms.ubiCeilingScaled at *
    have hid : ((bpsScale - sL₂ - sZ₂) * bpsScale * bpsScale +
          (bpsScale + epsBps) * (tauL * sL₂ + tauZ * sZ₂ - (g0 + ent + rgd) * bpsScale)) -
        ((bpsScale - sL₂ - 0) * bpsScale * bpsScale +
          (bpsScale + epsBps) * (tauL * sL₂ + 0 * 0 - (g0 + ent + rgd) * bpsScale)) =
        sZ₂ * ((bpsScale + epsBps) * tauZ - bpsScale * bpsScale) := by grind
    omega

/-- **Theorem 4c (`C2 CR-1` Orbital Tax-Base Paradox)**: Effective mobile elasticity
    `ε_eff(θ_orb) = ε₀ + η_orb · θ_orb / (1 - θ_orb)` strictly increases with orbital compute share. -/
def orbitalEffElasticityQ (eps0Bps etaOrbBps thetaOrbBps : Nat) (hθ : thetaOrbBps < bpsScaleNat) : QPos :=
  ⟨((eps0Bps * (bpsScaleNat - thetaOrbBps) + etaOrbBps * thetaOrbBps : Nat) : Int),
   bpsScaleNat * (bpsScaleNat - thetaOrbBps), Nat.mul_pos (by decide) (by omega)⟩

theorem orbital_migration_raises_flight_elasticity
    {eps0 eta θ₁ θ₂ : Nat} (hη : 0 < eta) (hθ : θ₁ < θ₂) (hθ₂ : θ₂ < bpsScaleNat) :
    orbitalEffElasticityQ eps0 eta θ₁ (Nat.lt_trans hθ hθ₂) <
      orbitalEffElasticityQ eps0 eta θ₂ hθ₂ := by
  change ((eps0 * (bpsScaleNat - θ₁) + eta * θ₁ : Nat) : Int) * ((bpsScaleNat * (bpsScaleNat - θ₂) : Nat) : Int) <
         ((eps0 * (bpsScaleNat - θ₂) + eta * θ₂ : Nat) : Int) * ((bpsScaleNat * (bpsScaleNat - θ₁) : Nat) : Int)
  have h1 : θ₁ * (bpsScaleNat - θ₂) < θ₂ * (bpsScaleNat - θ₁) := by
    have hsum1 : θ₁ * (bpsScaleNat - θ₂) + θ₁ * θ₂ = θ₁ * bpsScaleNat := by
      rw [← Nat.mul_add, Nat.sub_add_cancel (Nat.le_of_lt hθ₂)]
    have hsum2 : θ₂ * (bpsScaleNat - θ₁) + θ₁ * θ₂ = θ₂ * bpsScaleNat := by
      have : θ₂ * (bpsScaleNat - θ₁) + θ₂ * θ₁ = θ₂ * bpsScaleNat := by
        rw [← Nat.mul_add, Nat.sub_add_cancel (Nat.le_of_lt (Nat.lt_trans hθ hθ₂))]
      grind
    have hlt := Nat.mul_lt_mul_of_pos_right hθ (by decide : 0 < bpsScaleNat); omega
  have hnat : (eps0 * (bpsScaleNat - θ₁) + eta * θ₁) * (bpsScaleNat * (bpsScaleNat - θ₂)) <
      (eps0 * (bpsScaleNat - θ₂) + eta * θ₂) * (bpsScaleNat * (bpsScaleNat - θ₁)) := by
    have hL : (eps0 * (bpsScaleNat - θ₁) + eta * θ₁) * (bpsScaleNat * (bpsScaleNat - θ₂)) =
        eps0 * bpsScaleNat * (bpsScaleNat - θ₁) * (bpsScaleNat - θ₂) +
          (eta * bpsScaleNat) * (θ₁ * (bpsScaleNat - θ₂)) := by grind
    have hR : (eps0 * (bpsScaleNat - θ₂) + eta * θ₂) * (bpsScaleNat * (bpsScaleNat - θ₁)) =
        eps0 * bpsScaleNat * (bpsScaleNat - θ₁) * (bpsScaleNat - θ₂) +
          (eta * bpsScaleNat) * (θ₂ * (bpsScaleNat - θ₁)) := by grind
    have hm := Nat.mul_lt_mul_of_pos_left h1 (Nat.mul_pos hη (by decide : 0 < bpsScaleNat)); omega
  exact Int.ofNat_lt.mpr hnat

/-- Calibrated `H2` Table 3.3 Witness (`ε = 3.0`, `s_L = 25%`): pure capital UBI (`6.25%`) fails
    `15%` target while Georgist rent tax (`s_Z = 20%`, `τ_Z = 80%`) restores `17.25% ≥ 15%`. -/
theorem witness_capital_flight_vs_georgist_rescue :
    pureCapitalUbiScaled 2500 3000 2000 0 0 30000 < ubiTargetScaled 1500 30000 ∧
    ubiTargetScaled 1500 30000 ≤ MacroFiscalAxioms.ubiCeilingScaled 2500 2000 3000 8000 2000 0 0 30000 :=
  ⟨by decide, by decide⟩


/-! ============================================================================
    Section 5: Theorem 5 — Urban–Enclave Spatial Decoupling, Early Local Default
               & Federal Equalization Threshold (`C2 CR-3`, `H1 T-PHYS-4`)
    ============================================================================ -/

/-- Tri-layer spatial rent decomposition (`C2 CR-3`): urban CBD + off-city enclave + orbital. -/
structure SpatialRentTopology where
  sZUrb      : Int   -- Urban CBD / commuting rent share (bps)
  sZEnc      : Int   -- Off-city thermodynamic enclave rent share (bps)
  sZOrb      : Int   -- Orbital / launch-corridor rent share (bps)
  popUrbBps  : Nat   -- Metropolitan population share (bps)
  popEncBps  : Nat   -- Enclave population share (bps)
  sZUrbFloor : Int   -- Minimum urban rent base needed for local solvency (bps)
  h_valid    : 0 ≤ sZUrb ∧ 0 ≤ sZEnc ∧ 0 ≤ sZOrb ∧
               0 < popEncBps ∧ popEncBps < popUrbBps ∧ 0 < sZUrbFloor
  deriving DecidableEq, Repr

namespace SpatialRentTopology

def terrestrialRent (S : SpatialRentTopology) : Int := S.sZUrb + S.sZEnc
def metroRentGap (S : SpatialRentTopology) : Int := S.sZUrbFloor - S.sZUrb
def metroSolvent (S : SpatialRentTopology) (omegaEqBps : Int) : Prop :=
  bpsScale * S.sZUrbFloor ≤ bpsScale * S.sZUrb + omegaEqBps * S.sZEnc

instance (S : SpatialRentTopology) (ω : Int) : Decidable (S.metroSolvent ω) :=
  inferInstanceAs (Decidable (bpsScale * S.sZUrbFloor ≤ bpsScale * S.sZUrb + ω * S.sZEnc))

def enclavePerCapitaRentQ (S : SpatialRentTopology) : QPos := ⟨S.sZEnc, S.popEncBps, S.h_valid.2.2.2.1⟩
def urbanPerCapitaRentQ (S : SpatialRentTopology) : QPos :=
  ⟨S.sZUrb, S.popUrbBps, Nat.lt_trans S.h_valid.2.2.2.1 S.h_valid.2.2.2.2.1⟩

end SpatialRentTopology

def enclaveThermodynamicDominates (opexAdvPerGW commuteCostPerHead nStaff : Int) : Prop :=
  nStaff * commuteCostPerHead < opexAdvPerGW

instance (a b c : Int) : Decidable (enclaveThermodynamicDominates a b c) :=
  inferInstanceAs (Decidable (c * b < a))

/-- **Theorem 5 (Early Local Default Preceding Federal Insolvency & Equalization Threshold)**:
    (1) `metroSolvent ω_eq ↔ 10000 * Δs_{Z,urb} ≤ ω_eq * s_{Z,enc}`;
    (2) Under low `ω_eq`, metropolises default even while aggregate terrestrial rent stays solvent;
    (3) If orbital leakage pushes terrestrial rent below floor, no `ω_eq ≤ 10000` rescues cities. -/
theorem urban_decoupling_bankruptcy_and_equalization_threshold
    (S : SpatialRentTopology) (omegaEqBps : Int) :
    (S.metroSolvent omegaEqBps ↔ bpsScale * S.metroRentGap ≤ omegaEqBps * S.sZEnc) ∧
    (S.sZUrb < S.sZUrbFloor → S.sZUrbFloor ≤ S.terrestrialRent →
      omegaEqBps * S.sZEnc < bpsScale * S.metroRentGap →
      ¬ S.metroSolvent omegaEqBps ∧ S.sZUrbFloor ≤ S.terrestrialRent) ∧
    (S.terrestrialRent < S.sZUrbFloor → omegaEqBps ≤ bpsScale → ¬ S.metroSolvent omegaEqBps) := by
  refine ⟨?_, ?_, ?_⟩
  · unfold SpatialRentTopology.metroSolvent SpatialRentTopology.metroRentGap
    have := Int.mul_sub bpsScale S.sZUrbFloor S.sZUrb; omega
  · intro _ hfed hlow; refine ⟨?_, hfed⟩
    unfold SpatialRentTopology.metroSolvent SpatialRentTopology.metroRentGap at *
    have := Int.mul_sub bpsScale S.sZUrbFloor S.sZUrb; omega
  · intro horb hcap hsolv
    unfold SpatialRentTopology.metroSolvent SpatialRentTopology.terrestrialRent at *
    have hmul := Int.mul_le_mul_of_nonneg_right hcap S.h_valid.2.1
    have htot := int_mul_lt_mul_of_pos_left (by decide : (0 : Int) < bpsScale) horb
    have hdist := Int.mul_add bpsScale S.sZUrb S.sZEnc; omega

/-- Migrating `Δ > 0` rent from metro CBD to off-city enclave widens the per-capita rent disparity. -/
theorem spatial_migration_widens_per_capita_rent_gap (S : SpatialRentTopology)
    {Δ : Int} (hΔ : 0 < Δ) (hcap : Δ ≤ S.sZUrb) :
    let S' : SpatialRentTopology :=
      { S with sZUrb := S.sZUrb - Δ, sZEnc := S.sZEnc + Δ
               h_valid := by rcases S.h_valid with ⟨_, h2, h3, h4, h5, h6⟩; exact ⟨by omega, by omega, h3, h4, h5, h6⟩ }
    S'.urbanPerCapitaRentQ < S.urbanPerCapitaRentQ ∧ S.enclavePerCapitaRentQ < S'.enclavePerCapitaRentQ := by
  have hpEnc : (0 : Int) < (S.popEncBps : Int) := by have := S.h_valid.2.2.2.1; omega
  have hpUrb : (0 : Int) < (S.popUrbBps : Int) := by
    have := S.h_valid.2.2.2.1; have := S.h_valid.2.2.2.2.1; omega
  constructor
  · change (S.sZUrb - Δ) * (S.popUrbBps : Int) < S.sZUrb * (S.popUrbBps : Int)
    exact int_mul_lt_mul_of_pos_right hpUrb (by omega)
  · change S.sZEnc * (S.popEncBps : Int) < (S.sZEnc + Δ) * (S.popEncBps : Int)
    exact int_mul_lt_mul_of_pos_right hpEnc (by omega)

/-- Calibrated `C2` Table 3.1 (2050 `R_E`) Witness (`ω = 10%` fails, `ω = 20%` rescues, `> 8×` gap). -/
def metro2050RE : SpatialRentTopology := ⟨810, 2170, 520, 7500, 2500, 1160, by decide⟩

theorem witness_c2_cr3_metro_2050 :
    ¬ metro2050RE.metroSolvent 1000 ∧ metro2050RE.metroSolvent 2000 ∧
    QPos.ofInt 8 * metro2050RE.urbanPerCapitaRentQ < metro2050RE.enclavePerCapitaRentQ ∧
    enclaveThermodynamicDominates 1349000 80 400 :=
  ⟨by decide, by decide, by decide, by decide⟩


/-! ============================================================================
    Section 6: Theorem 6 — Coasean Firm Dissolution & One-Person $10B Agent-Firm
    ============================================================================ -/

def firmTotalCost (a2aTxCost internalStepCost : Int) (humanHeadcount : Nat) : Int :=
  a2aTxCost + (humanHeadcount : Int) * internalStepCost

/-- Exact solo-human revenue/agent leverage ratio `q₀ · (multNum / multDen)^t / nH`. -/
def agentLeveragePerHumanQ (q0 multNum multDen nH : Nat) (hn : 0 < nH)
    (hden : 0 < multDen) (t : Nat) : QPos :=
  ⟨((q0 * multNum ^ t : Nat) : Int), nH * multDen ^ t, Nat.mul_pos hn (nat_pow_pos hden t)⟩

/-- **Theorem 6a (Coasean Boundary Dissolution to Legal Fiduciary Floor `n_legal ≥ 1`)**:
    When A2A drives residual human need `≤ nLegalMin`, firm headcount collapses to `nLegalMin ≥ 1`,
    extra humans raise governance cost, and firm labor share falls below `1 Bps` at `Q > 10000 w₁`. -/
theorem coase_firm_boundary_dissolution (M : MacroFiscalAxioms)
    {residualNeed extraStaff : Nat} (h_low : residualNeed ≤ M.nLegalMin) (h_extra : 0 < extraStaff)
    {a2aCost adminCost wFiduciary firmRev : Int}
    (h_admin : 0 < adminCost) (h_rev : bpsScale * wFiduciary < firmRev) (hw : 0 ≤ wFiduciary) :
    M.coaseHeadcount residualNeed = M.nLegalMin ∧ 1 ≤ M.coaseHeadcount residualNeed ∧
    firmTotalCost a2aCost adminCost (M.coaseHeadcount residualNeed) <
      firmTotalCost a2aCost adminCost (M.coaseHeadcount residualNeed + extraStaff) ∧
    (⟨wFiduciary, firmRev.toNat, by unfold bpsScale at h_rev; omega⟩ : QPos) < QPos.ofBps ⟨1⟩ := by
  have hfloor := M.h_a5_legal_floor
  have hcoase : M.coaseHeadcount residualNeed = M.nLegalMin := by unfold MacroFiscalAxioms.coaseHeadcount; omega
  refine ⟨hcoase, by omega, ?_, ?_⟩
  · unfold firmTotalCost
    have hm := int_mul_lt_mul_of_pos_right h_admin
      (by omega : ((M.coaseHeadcount residualNeed : Nat) : Int) <
                  ((M.coaseHeadcount residualNeed + extraStaff : Nat) : Int))
    omega
  · change wFiduciary * (bpsScaleNat : Int) < 1 * ((firmRev.toNat : Nat) : Int)
    unfold bpsScale bpsScaleNat at *; omega

/-- **Theorem 6b (Exponential Solo-Human Leverage & Finite-Time `$10B` One-Person Firm)**:
    At `n_H = 1`, geometric orchestration compounding (`multDen < multNum`) strictly expands
    leverage every year and overtakes ANY target revenue in finite time `T`. -/
theorem solo_firm_exponential_leverage_and_target
    {q0 multNum multDen targetRev : Nat} (hq0 : 0 < q0) (hden : 0 < multDen) (hgrow : multDen < multNum) :
    (∀ t : Nat, agentLeveragePerHumanQ q0 multNum multDen 1 (by decide) hden t <
                agentLeveragePerHumanQ q0 multNum multDen 1 (by decide) hden (t + 1)) ∧
    (∃ T : Nat, QPos.ofNat targetRev ≤
                agentLeveragePerHumanQ q0 multNum multDen 1 (by decide) hden T) := by
  constructor
  · intro t
    change ((q0 * multNum ^ t : Nat) : Int) * ((1 * multDen ^ (t + 1) : Nat) : Int) <
           ((q0 * multNum ^ (t + 1) : Nat) : Int) * ((1 * multDen ^ t : Nat) : Int)
    exact Int.ofNat_lt.mpr (by simpa [Nat.one_mul] using nat_geom_ratio_step_lt hq0 hden hgrow t)
  · let K : Nat := targetRev / q0 + 1
    refine ⟨K * multDen, ?_⟩
    have h1 := Nat.mul_le_mul_right (multDen ^ (K * multDen)) (Nat.le_of_lt (nat_lt_mul_div_succ (a := targetRev) hq0))
    have h2 : (q0 * K) * multDen ^ (K * multDen) ≤ q0 * multNum ^ (K * multDen) := by
      rw [Nat.mul_assoc]; exact Nat.mul_le_mul_left q0 (nat_geom_exceeds_target hden hgrow K)
    exact Int.ofNat_le.mpr (by simpa [agentLeveragePerHumanQ, QPos.ofNat, Nat.one_mul, Nat.mul_one] using Nat.le_trans h1 h2)

/-- Calibrated `H2 Thm-E4` Witnesses: `$0.5M/head → $10B` solo firm in `8y` (`R_E`) / `17y` (`R_L`). -/
theorem witness_one_person_ten_billion_firm :
    QPos.ofNat 10000000 ≤ agentLeveragePerHumanQ 500 385 100 1 (by decide) (by decide) 8 ∧
    QPos.ofNat 10000000 ≤ agentLeveragePerHumanQ 500 182 100 1 (by decide) (by decide) 17 :=
  ⟨by decide, by decide⟩


/-! ============================================================================
    Section 7: Theorem 7 — A2A Monoculture Flash-Crash & Bagehot LOLR Impossibility
    ============================================================================ -/

def twoPiUpperBps : Int := 62832

/-- Granovetter–Watts fold-bifurcation instability (`ρ > ρ* = 1 - κ² / (2π σ²)`), cleared of roots. -/
def isMonocultureUnstable (kappaBps sigmaBps rhoBps : Int) : Prop :=
  twoPiUpperBps * (sigmaBps * sigmaBps) * (bpsScale - rhoBps) <
    (kappaBps * kappaBps) * (bpsScale * bpsScale)

instance (κ σ ρ : Int) : Decidable (isMonocultureUnstable κ σ ρ) :=
  inferInstanceAs (Decidable (twoPiUpperBps * (σ * σ) * (bpsScale - ρ) < (κ * κ) * (bpsScale * bpsScale)))

def gwCascadeStep (thresholds : List Nat) (z κ N f : Nat) : Nat :=
  (thresholds.filter (fun θ => decide (θ * N ≤ z * N + κ * f))).length

private theorem list_filter_length_mono {α : Type} (p q : α → Bool)
    (hpq : ∀ x, p x = true → q x = true) :
    ∀ xs : List α, (xs.filter p).length ≤ (xs.filter q).length
  | [] => Nat.le_refl 0
  | x :: xs => by
      have ih := list_filter_length_mono p q hpq xs
      simp only [List.filter]
      cases hp : p x with
      | false => cases q x <;> simp <;> omega
      | true => simp [hpq x hp]; omega

/-- **Theorem 7a (Monoculture Bifurcation Monotonicity & One-Round Total Run)**: Instability is
    upward-closed in `ρ`, unconditional at `ρ = 10000`, `gwCascadeStep` is monotone, and identical
    thresholds trigger 100% liquidity evaporation (`f = N`) on round 1 and stay absorbed at `N`. -/
theorem a2a_monoculture_flash_crash
    {κ σ ρ₁ ρ₂ : Int} (hκ : 0 < κ) (hρ : ρ₁ ≤ ρ₂)
    (thresholds : List Nat) (z κNat N θ : Nat) (hshock : θ ≤ z) :
    (isMonocultureUnstable κ σ ρ₁ → isMonocultureUnstable κ σ ρ₂) ∧
    isMonocultureUnstable κ σ bpsScale ∧
    (∀ f₁ f₂ : Nat, f₁ ≤ f₂ →
      gwCascadeStep thresholds z κNat N f₁ ≤ gwCascadeStep thresholds z κNat N f₂) ∧
    (∀ k : Nat, 1 ≤ k → iterateStep (gwCascadeStep (List.replicate N θ) z κNat N) k 0 = N) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro hunst; unfold isMonocultureUnstable at *
    have hcoef := Int.mul_nonneg (by decide : (0 : Int) ≤ twoPiUpperBps) (int_sq_nonneg σ)
    exact Int.lt_of_le_of_lt (Int.mul_le_mul_of_nonneg_left (by omega) hcoef) hunst
  · unfold isMonocultureUnstable
    have h1 : bpsScale - bpsScale = 0 := by omega
    rw [h1, Int.mul_zero]; exact Int.mul_pos (Int.mul_pos hκ hκ) (by decide)
  · intro f₁ f₂ hf; unfold gwCascadeStep; apply list_filter_length_mono
    intro t ht; simp only [decide_eq_true_eq] at ht ⊢; have := Nat.mul_le_mul_left κNat hf; omega
  · have hone : ∀ f : Nat, gwCascadeStep (List.replicate N θ) z κNat N f = N := by
      intro f; unfold gwCascadeStep
      have hcond := Nat.le_trans (Nat.mul_le_mul_right N hshock) (Nat.le_add_right _ (κNat * f))
      have hrep : ∀ m : Nat,
          ((List.replicate m θ).filter (fun t => decide (t * N ≤ z * N + κNat * f))).length = m := by
        intro m; induction m with
        | zero => simp
        | succ m _ => simp [List.replicate_succ, hcond]
      exact hrep N
    intro k hk; cases k with
    | zero => omega
    | succ m => rw [iterateStep_succ]; exact hone _

/-- **Theorem 7b (Bagehot LOLR Latency Impossibility)**: When `nRounds * tauA2A_ms < tauCB_ms`,
    human LOLR cannot preempt the crash; by arrival tick `tauCB_ms / tauA2A_ms`, the run is 100% done. -/
theorem bagehot_lolr_latency_impossibility
    {nRounds tauA2A_ms tauCB_ms N θ z κNat : Nat}
    (hn : 1 ≤ nRounds) (hτ : 0 < tauA2A_ms) (hshock : θ ≤ z) (h_lag : nRounds * tauA2A_ms < tauCB_ms) :
    ¬ (tauCB_ms ≤ nRounds * tauA2A_ms) ∧ nRounds ≤ tauCB_ms / tauA2A_ms ∧
    iterateStep (gwCascadeStep (List.replicate N θ) z κNat N) (tauCB_ms / tauA2A_ms) 0 = N := by
  have hge : nRounds ≤ tauCB_ms / tauA2A_ms := by
    have hdiv := Nat.div_add_mod tauCB_ms tauA2A_ms; have hmod := Nat.mod_lt tauCB_ms hτ
    by_cases hlt : tauCB_ms / tauA2A_ms < nRounds
    · have hle : tauCB_ms / tauA2A_ms + 1 ≤ nRounds := by omega
      have hmul := Nat.mul_le_mul_right tauA2A_ms hle
      have hdist : (tauCB_ms / tauA2A_ms + 1) * tauA2A_ms =
          tauA2A_ms * (tauCB_ms / tauA2A_ms) + tauA2A_ms := by grind
      omega
    · omega
  have hrun := (a2a_monoculture_flash_crash (κ := 1) (σ := 1) (ρ₁ := 0) (ρ₂ := 0)
    (by decide) (Int.le_refl 0) [] z κNat N θ hshock).2.2.2 (tauCB_ms / tauA2A_ms) (Nat.le_trans hn hge)
  exact ⟨by omega, hge, hrun⟩

/-- Calibrated A2A Flash-Crash Witness (`ρ = 0.50` stable, `ρ = 0.97 > ρ* ≈ 0.841` unstable, `1s << 300s`). -/
theorem witness_a2a_flash_crash_and_lolr_gap :
    ¬ isMonocultureUnstable 5000 5000 5000 ∧ isMonocultureUnstable 5000 5000 9700 ∧ 1000 * 1 < 300000 :=
  ⟨by decide, by decide, by decide⟩


/-! ============================================================================
    Section 8: Theorem 8 — Thermodynamic Monetary Standard Theorem
               (FLOP Hyperinflation vs `kWh_firm` & Biosphere Heat Quota `W_diss`)
    ============================================================================ -/

/-- Exact general price level `P(t) = P₀ · (10000 / costRet)^t` under numéraire cost retention `costRet`. -/
def numerairePriceLevelQ (p0 costRet : Nat) (hret : 0 < costRet) (t : Nat) : QPos :=
  ⟨((p0 * bpsScaleNat ^ t : Nat) : Int), costRet ^ t, nat_pow_pos hret t⟩

def isSoundMonetaryAnchor (costRet maxInflBps : Nat) : Prop :=
  (bpsScaleNat - costRet) * bpsScaleNat ≤ maxInflBps * costRet

instance (c m : Nat) : Decidable (isSoundMonetaryAnchor c m) :=
  inferInstanceAs (Decidable ((bpsScaleNat - c) * bpsScaleNat ≤ m * c))

/-- **Theorem 8a (Koomey-Law FLOP Standard Endogenous Hyperinflation)**: Any FLOP numéraire with
    `0 < costRet < 10000` breaching `maxInflBps` fails soundness, inflates strictly every year,
    and overtakes EVERY hyperinflation multiple `K` in finite time. -/
theorem flop_standard_endogenous_hyperinflation
    {p0 costRet maxInflBps : Nat} (hp0 : 0 < p0) (hret0 : 0 < costRet) (hkoomey : costRet < bpsScaleNat)
    (h_breach : maxInflBps * costRet < (bpsScaleNat - costRet) * bpsScaleNat) :
    ¬ isSoundMonetaryAnchor costRet maxInflBps ∧
    (∀ t : Nat, numerairePriceLevelQ p0 costRet hret0 t < numerairePriceLevelQ p0 costRet hret0 (t + 1)) ∧
    (∀ K : Nat, ∃ T : Nat, QPos.ofNat (K * p0) ≤ numerairePriceLevelQ p0 costRet hret0 T) := by
  refine ⟨by unfold isSoundMonetaryAnchor; omega, ?_, ?_⟩
  · intro t
    change ((p0 * bpsScaleNat ^ t : Nat) : Int) * ((costRet ^ (t + 1) : Nat) : Int) <
           ((p0 * bpsScaleNat ^ (t + 1) : Nat) : Int) * ((costRet ^ t : Nat) : Int)
    exact Int.ofNat_lt.mpr (nat_geom_ratio_step_lt hp0 hret0 hkoomey t)
  · intro K; refine ⟨K * costRet, ?_⟩
    have h1 := Nat.mul_le_mul_left p0 (nat_geom_exceeds_target hret0 hkoomey K)
    have hmul : (K * p0) * costRet ^ (K * costRet) ≤ (p0 * bpsScaleNat ^ (K * costRet)) * 1 := by grind
    exact Int.ofNat_le.mpr hmul

/-- **Theorem 8b (Thermodynamic Anchor Invariance of `kWh_firm` & Biosphere Heat Quota `W_diss`)**:
    `W_diss` (`costRet = 10000`, backed by `A1` `bioHeatCritTW_x100`) is strictly inflation-invariant
    (`P(t) ≡ P₀` for all `t`, immune to Koomey & fusion shocks), and `kWh_firm` preserves soundness. -/
theorem thermodynamic_anchor_invariance
    (sys : CivilizationalAxiomSystem) (p0 maxInflBps costRetFirm : Nat)
    (h_firm_sound : (bpsScaleNat - costRetFirm) * bpsScaleNat ≤ maxInflBps * costRetFirm)
    {mintedWdissTW_x100 : Int} (h_backed : mintedWdissTW_x100 ≤ sys.thermo.bioHeatCritTW_x100) :
    isSoundMonetaryAnchor bpsScaleNat maxInflBps ∧
    (∀ t : Nat, (numerairePriceLevelQ p0 bpsScaleNat (by decide) t).equiv (QPos.ofNat p0)) ∧
    isSoundMonetaryAnchor costRetFirm maxInflBps ∧
    0 < sys.thermo.bioHeatCritTW_x100 ∧
    mintedWdissTW_x100 ≤ sys.thermo.bioHeatCritTW_x100 ∧
    sys.thermo.primaryPowerTW_x100 < sys.thermo.bioHeatCritTW_x100 := by
  rcases sys.thermo.h_a1_heat_budget with ⟨hp0, hpbio⟩
  refine ⟨by unfold isSoundMonetaryAnchor; simp, ?_, h_firm_sound, by omega, h_backed, hpbio⟩
  intro t; unfold QPos.equiv numerairePriceLevelQ QPos.ofNat QPos.denInt; simp [Int.natCast_mul]

/-- Calibrated Monetary Comparison Witness (`5%` band): Koomey FLOP (`7463`), AI-cost FLOP (`2600`),
    and raw fusion Joule (`9200`) fail; `kWh_firm` (`9850`) and `W_diss` (`10000`) hold. -/
theorem witness_thermodynamic_monetary_standards :
    ¬ isSoundMonetaryAnchor 7463 500 ∧ QPos.ofNat 10 < numerairePriceLevelQ 1 7463 (by decide) 8 ∧
    ¬ isSoundMonetaryAnchor 2600 500 ∧ QPos.ofNat 100 < numerairePriceLevelQ 1 2600 (by decide) 4 ∧
    ¬ isSoundMonetaryAnchor 9200 500 ∧ isSoundMonetaryAnchor 9850 200 ∧
    isSoundMonetaryAnchor bpsScaleNat 0 :=
  ⟨by decide, by decide, by decide, by decide, by decide, by decide, by decide⟩


/-! ============================================================================
    Section 9: Master Macroeconomic Phase-Transition Certificate
    ============================================================================ -/

/-- **Capstone Certificate (`macro_order_2026_2077_certificate`)**:
    Simultaneously verifies all eight calibrated macroeconomic theorems on `earth2026CalibratedModel`. -/
theorem macro_order_2026_2077_certificate :
    let m := earth2026CalibratedModel
    (competitiveLaborIncomeScaled 9000 10000 676 < bpsScale * m.macroFiscal.wSubsistence) ∧
    (QPos.ofBps ⟨8200⟩ < baumolShareQ 2 3 1 7 1 (by decide) (by decide)) ∧
    (japan2026DebtRE.hitTime300 19940 30 < us2026DebtFastRE.hitTime300 m.macroFiscal.debtPublicBps 30 ∧
     us2026DebtFastRE.hitTime300 m.macroFiscal.debtPublicBps 30 <
       us2026DebtSlow.hitTime300 m.macroFiscal.debtPublicBps 30) ∧
    (pureCapitalUbiScaled 2500 3000 2000 0 0 30000 < ubiTargetScaled 1500 30000 ∧
     ubiTargetScaled 1500 30000 ≤
       MacroFiscalAxioms.ubiCeilingScaled 2500 2000 3000 8000 2000 0 0 30000) ∧
    (¬ metro2050RE.metroSolvent 1000 ∧ metro2050RE.metroSolvent 2000) ∧
    (QPos.ofNat 10000000 ≤ agentLeveragePerHumanQ 500 385 100 m.macroFiscal.nLegalMin (by decide) (by decide) 8) ∧
    (isMonocultureUnstable 5000 5000 9700 ∧ 1000 * 1 < 300000) ∧
    (¬ isSoundMonetaryAnchor 7463 500 ∧ isSoundMonetaryAnchor 9850 200 ∧
     isSoundMonetaryAnchor bpsScaleNat 0 ∧ 0 < m.thermo.bioHeatCritTW_x100) :=
  ⟨by decide, by decide, ⟨by decide, by decide⟩, ⟨by decide, by decide⟩,
   ⟨by decide, by decide⟩, by decide, ⟨by decide, by decide⟩,
   ⟨by decide, by decide, by decide, by decide⟩⟩

end MacroDynamics
end FutureHistory
