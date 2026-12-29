/-
  FutureHistory.PhysicalMorphology
  Machine-Checked Formal Theory of Civilizational Physical Morphology,
  Thermodynamic Limits & Spatial Topology (2027–2077).

  Pure native Lean 4.37.1 (zero Mathlib, zero `sorry`, zero `admit`, zero bare `axiom`).
  Imports strictly `FutureHistory.Basic` and `FutureHistory.Axioms`.
-/

import FutureHistory.Basic
import FutureHistory.Axioms

namespace FutureHistory.PhysicalMorphology

open FutureHistory

/-! ## Section 0: Native Exact Power & Order Helpers -/

theorem int_pow_pos {a : Int} (ha : 0 < a) : ∀ n : Nat, 0 < a ^ n
  | 0 => by simp
  | n + 1 => by rw [Int.pow_succ]; exact Int.mul_pos (int_pow_pos ha n) ha

theorem int_pow_nonneg {a : Int} (ha : 0 ≤ a) : ∀ n : Nat, 0 ≤ a ^ n
  | 0 => by simp
  | n + 1 => by rw [Int.pow_succ]; exact Int.mul_nonneg (int_pow_nonneg ha n) ha

theorem int_pow_le_pow_of_le {a b : Int} (ha : 0 ≤ a) (hab : a ≤ b) :
    ∀ n : Nat, a ^ n ≤ b ^ n
  | 0 => by simp
  | n + 1 => by
      rw [Int.pow_succ, Int.pow_succ]
      exact int_mul_le_mul_of_nonneg (int_pow_le_pow_of_le ha hab n) hab ha
        (int_pow_nonneg (Int.le_trans ha hab) n)

theorem int_pow_lt_pow_of_lt {a b : Int} (ha : 0 ≤ a) (hab : a < b) :
    ∀ {n : Nat}, 0 < n → a ^ n < b ^ n
  | 0, hn => by omega
  | 1, _ => by
      rw [Int.pow_succ, Int.pow_zero, Int.one_mul, Int.pow_succ, Int.pow_zero, Int.one_mul]
      exact hab
  | n + 2, _ => by
      rw [Int.pow_succ a (n + 1), Int.pow_succ b (n + 1)]
      have ih : a ^ (n + 1) < b ^ (n + 1) := int_pow_lt_pow_of_lt ha hab (Nat.succ_pos n)
      have h1 : a ^ (n + 1) * a ≤ a ^ (n + 1) * b :=
        Int.mul_le_mul_of_nonneg_left (Int.le_of_lt hab) (int_pow_nonneg ha (n + 1))
      have h2 : a ^ (n + 1) * b < b ^ (n + 1) * b :=
        int_mul_lt_mul_of_pos_right (Int.lt_of_le_of_lt ha hab) ih
      exact Int.lt_of_le_of_lt h1 h2

theorem int_pow_lt_pow_exp {b : Int} (hb : 2 ≤ b) {m n : Nat} (hmn : m < n) :
    b ^ m < b ^ n := by
  have hstep : ∀ k : Nat, b ^ k < b ^ (k + 1) := fun k => by
    rw [Int.pow_succ]
    have h1 := int_mul_lt_mul_of_pos_left (int_pow_pos (by omega : 0 < b) k) (by omega : 1 < b)
    simpa using h1
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_lt hmn
  clear hmn
  induction d with
  | zero => exact hstep m
  | succ d ih =>
      have heq : m + (d + 1) + 1 = (m + d + 1) + 1 := by omega
      rw [heq]
      exact Int.lt_trans ih (hstep (m + d + 1))

theorem int_lt_of_pow_lt_pow {a b : Int} {q : Nat} (hb : 0 ≤ b) (hpow : a ^ q < b ^ q) :
    a < b := by
  by_cases hlt : a < b
  · exact hlt
  · have hge := int_pow_le_pow_of_le hb (by omega : b ≤ a) q
    omega

theorem int_lt_of_mul_lt_mul_right_pos {a b c : Int} (hc : 0 < c) (h : a * c < b * c) :
    a < b := by
  by_cases hlt : a < b
  · exact hlt
  · have hge := Int.mul_le_mul_of_nonneg_right (by omega : b ≤ a) (Int.le_of_lt hc)
    omega


/-! ## Section 1: Theorem 1 — Jevons Intelligence Paradox (`T-PHYS-1`) -/

/-- Exact rational-elasticity Jevons compute model (`ε_D = epsNum / epsDen > 1`).
    Clearing `I = D₀ · (w / (A · η))^(-p/q)` with `I = A · η · P` yields
    `P^q · w^p = D₀^q · (A · η)^(p - q)`. -/
structure JevonsComputeModel where
  d0      : Int
  wCost   : Int
  epsNum  : Nat
  epsDen  : Nat
  h_d0    : 0 < d0
  h_w     : 0 < wCost
  h_q_pos : 0 < epsDen
  h_elast : epsDen < epsNum
  deriving DecidableEq, Repr

/-- Cleared-denominator equilibrium power equation `P^q · w^p = D₀^q · (A · η)^(p - q)`. -/
def JevonsComputeModel.isEquilibriumPower (m : JevonsComputeModel) (A eta P : Int) : Prop :=
  0 < P ∧ P ^ m.epsDen * m.wCost ^ m.epsNum =
    m.d0 ^ m.epsDen * (A * eta) ^ (m.epsNum - m.epsDen)

/-- **Theorem 1A (Jevons Intelligence Paradox — Exact Rational Elasticity)**:
    When `ε_D = p / q > 1`, any strict hardware (`η₂ > η₁`) or algorithmic (`A₂ > A₁`,
    including `BS-1.1`) efficiency gain strictly raises total compute power (`P₁ < P₂`). -/
theorem jevons_intelligence_paradox_exact
    (m : JevonsComputeModel) {A₁ η₁ A₂ η₂ P₁ P₂ : Int}
    (h1_pos : 0 < A₁ * η₁) (h_imp : A₁ * η₁ < A₂ * η₂)
    (heq₁ : m.isEquilibriumPower A₁ η₁ P₁) (heq₂ : m.isEquilibriumPower A₂ η₂ P₂) :
    P₁ < P₂ := by
  have hexp : 0 < m.epsNum - m.epsDen := by have := m.h_elast; omega
  have hpow := int_pow_lt_pow_of_lt (Int.le_of_lt h1_pos) h_imp hexp
  have hrhs := int_mul_lt_mul_of_pos_left (int_pow_pos m.h_d0 m.epsDen) hpow
  have hlhs : P₁ ^ m.epsDen * m.wCost ^ m.epsNum < P₂ ^ m.epsDen * m.wCost ^ m.epsNum := by
    rw [heq₁.2, heq₂.2]; exact hrhs
  exact int_lt_of_pow_lt_pow (Int.le_of_lt heq₂.1)
    (int_lt_of_mul_lt_mul_right_pos (int_pow_pos m.h_w m.epsNum) hlhs)

/-- **Theorem 1B (Axiom A1 Capital–Electricity Split Rebound Criterion)**:
    Algorithmic efficiency always rebounds (`ε_D > 1`); hardware efficiency rebounds iff
    `ε_D · θ_E > 1`, which holds automatically at the electricity floor (`θ_E = 100%`). -/
theorem jevons_capital_electricity_split_rebound
    (sys : CivilizationalAxiomSystem) (thetaEBps : Int) :
    0 < sys.thermo.jevonsElasticityBps - bpsScale ∧
    (bpsScale * bpsScale < sys.thermo.jevonsElasticityBps * thetaEBps ↔
      0 < sys.thermo.jevonsElasticityBps * thetaEBps - bpsScale * bpsScale) ∧
    bpsScale * bpsScale < sys.thermo.jevonsElasticityBps * bpsScale := by
  have hel := sys.thermo.h_a1_jevons_elastic
  exact ⟨by omega, by omega, int_mul_lt_mul_of_pos_right (by decide : (0 : Int) < bpsScale) hel⟩

def jevonsWitness2026 : JevonsComputeModel :=
  ⟨1, 1, 3, 2, by decide, by decide, by decide, by decide⟩

theorem jevons_2026_empirical_witness :
    jevonsWitness2026.isEquilibriumPower 1 1 1 ∧
    jevonsWitness2026.isEquilibriumPower 2 2 2 ∧
    bpsScale * bpsScale < earth2026CalibratedModel.thermo.jevonsElasticityBps * 8000 :=
  ⟨⟨by decide, by decide⟩, ⟨by decide, by decide⟩, by decide⟩


/-! ## Section 2: Theorem 2 — Triple Time-Constant Impedance Dead-Zone &
    Two-Stage EUV / Grid Hard Wall (`A2`, `GR-1.1`, `C24a` / `C24b`) -/

/-- Integer structural backlog multiplier `2 ^ ⌊τ_ind / τ_cog⌋` per industrial build cycle. -/
def deadZoneBacklogMultiplier (T : ThermodynamicAxioms) : Int :=
  (2 : Int) ^ T.deadZoneDoublingsFloor.toNat

/-- **Theorem 2A (Triple Time-Constant Impedance Dead-Zone Backlog Theorem)**:
    Under Axiom A2 (`0 < τ_cog < τ_ind < τ_geo`), every industrial cycle suffers at least a
    `2×` backlog, backlog grows exponentially in dead-zone doublings, and 2026 Earth
    (`10.0 mo` vs `60.8 mo`) locks in `6` doublings (`≥ 64×`, continuous `2^6.08 ≈ 67.6×`). -/
theorem triple_impedance_backlog_multiplier (sys : CivilizationalAxiomSystem) :
    2 ≤ deadZoneBacklogMultiplier sys.thermo ∧
    (∀ n₁ n₂ : Nat, n₁ < n₂ → (2 : Int) ^ n₁ < (2 : Int) ^ n₂) ∧
    (earth2026CalibratedModel.thermo.deadZoneDoublingsFloor = 6 ∧
      deadZoneBacklogMultiplier earth2026CalibratedModel.thermo = 64) := by
  have hc3 := corollary_03_impedance_mismatch_deadzone sys
  refine ⟨?_, fun _ _ h => int_pow_lt_pow_exp (by decide : (2 : Int) ≤ 2) h, by decide, by decide⟩
  unfold deadZoneBacklogMultiplier
  have hge1 : 1 ≤ sys.thermo.deadZoneDoublingsFloor.toNat := by omega
  have hpow : (2 : Int) ^ 1 ≤ (2 : Int) ^ sys.thermo.deadZoneDoublingsFloor.toNat := by
    by_cases heq : 1 = sys.thermo.deadZoneDoublingsFloor.toNat
    · rw [← heq]; exact Int.le_refl _
    · exact Int.le_of_lt (int_pow_lt_pow_exp (by decide : (2 : Int) ≤ 2) (by omega))
  simpa using hpow

/-- Two-stage damped EUV shared-pool squeeze model (`C1 §1.2`: `C24a` / `C24b`). -/
structure TwoStageEUVModel where
  sNV0Bps  : Int
  sAI0Bps  : Int
  sWarnBps : Int
  sLockBps : Int
  r1Num    : Int
  r2Num    : Int
  rDen     : Int
  h_shares : 0 < sNV0Bps ∧ sNV0Bps < sAI0Bps ∧ sAI0Bps < sWarnBps ∧ sWarnBps < sLockBps
  h_ratios : 0 < rDen ∧ rDen < r2Num ∧ r2Num < r1Num
  deriving DecidableEq, Repr

/-- **Theorem 2B (Two-Stage EUV Shared-Pool Dominance & Damping Separation)**:
    Industry-wide AI+HBM EUV share strictly exceeds single-vendor share every year; post-25%
    price/HBF damping (`r2 < r1`) strictly slows expansion while remaining strictly expanding. -/
theorem two_stage_euv_squeeze_theorem (e : TwoStageEUVModel) :
    (∀ k : Nat, e.sNV0Bps * e.r1Num ^ k < e.sAI0Bps * e.r1Num ^ k) ∧
    (∀ m : Nat, 0 < m → e.r2Num ^ m < e.r1Num ^ m) ∧
    (∀ m : Nat, 0 < m → e.rDen ^ m < e.r2Num ^ m) := by
  rcases e.h_shares with ⟨_, hnv, _, _⟩
  rcases e.h_ratios with ⟨hrd, hr2, hr1⟩
  exact ⟨fun k => int_mul_lt_mul_of_pos_right (int_pow_pos (by omega) k) hnv,
         fun _ hm => int_pow_lt_pow_of_lt (by omega) hr1 hm,
         fun _ hm => int_pow_lt_pow_of_lt (Int.le_of_lt hrd) hr2 hm⟩

def euvModel2026 : TwoStageEUVModel :=
  ⟨750, 1200, 2500, 3500, 136, 124, 100, by decide, by decide⟩

/-- **Exact 2028.4 (`C24a`) / 2030.0 (`C24b`) Two-Stage EUV Inequality Certificate**:
    Stage 1 (`12% · 1.36^t = 25%`) crosses strictly in `(2028.3, 2028.4)`;
    Stage 2 (`25% · 1.24^Δt = 35%`) crosses in `Δt ∈ (1.5, 1.6)` (`2029.8`–`2030.0`);
    meanwhile single-vendor NVIDIA (`7.5% · 1.36^4 < 30%`) still has not crossed 30% in 2030.0. -/
theorem euv_two_stage_2028_2030_witness :
    ((12 : Int) ^ 10 * 34 ^ 23 < 25 ^ 33) ∧
    ((25 : Int) ^ 17 < 12 ^ 5 * 34 ^ 12) ∧
    ((5 : Int) ^ 2 * 31 ^ 3 < 7 ^ 2 * 25 ^ 3) ∧
    ((7 : Int) ^ 5 * 25 ^ 8 < 5 ^ 5 * 31 ^ 8) ∧
    ((75 : Int) * 34 ^ 4 < 300 * 25 ^ 4) := by
  decide


/-! ## Section 3: Theorem 3 — Biosphere 510 TW Waste-Heat Redline &
    Exogenous Compact Fusion Acceleration Paradox -/

/-- Net planetary thermal injection from terrestrial solar PV (albedo perturbation only). -/
def solarPvNetHeatInjection (alphaNatBps alphaPvBps pInc : Int) : Int :=
  (alphaNatBps - alphaPvBps) * pInc

/-- Net planetary thermal injection from exogenous compact nuclear fusion (`100%` new heat). -/
def fusionNetHeatInjection (pFus : Int) : Int := bpsScale * pFus

/-- **Theorem 3A (Solar Albedo-Neutral Redistribution vs Exogenous Fusion Net Injection)**:
    Albedo-matched solar PV adds identically ZERO net heat to Earth's energy balance, whereas
    any exogenous fusion power (`pFus > 0`) strictly injects net heat and shrinks `P_crit` headroom. -/
theorem solar_albedo_neutral_vs_fusion_net_injection
    (sys : CivilizationalAxiomSystem) {alphaNatBps pInc pFus : Int} (hFus : 0 < pFus) :
    solarPvNetHeatInjection alphaNatBps alphaNatBps pInc = 0 ∧
    0 < fusionNetHeatInjection pFus ∧
    sys.thermo.bioHeatCritTW_x100 - (sys.thermo.primaryPowerTW_x100 + pFus) <
      sys.thermo.bioHeatCritTW_x100 - sys.thermo.primaryPowerTW_x100 :=
  ⟨by unfold solarPvNetHeatInjection; simp,
   Int.mul_pos (by decide : (0 : Int) < bpsScale) hFus, by omega⟩

/-- Annual planetary heat compounding step `⌊H · (10000 + g_bps) / 10000⌋`. -/
def thermalGrowthStep (gBps : Int) (h : Int) : Int :=
  (h * (bpsScale + gBps)) / bpsScale

/-- **Theorem 3B (Finite-Time Biosphere Thermal Breach & Fusion Acceleration Paradox)**:
    Any strictly compounding heat trajectory breaches `P_crit` in finite time; exogenous
    fusion (`gFus > gBase`) dominates baseline heat at every step `n` and strictly accelerates
    exponential compounding (`(10000 + gBase)^n < (10000 + gFus)^n` for `n ≥ 1`). -/
theorem biosphere_finite_time_breach_and_fusion_acceleration
    {h0 pCrit gBaseBps gFusBps : Int}
    (hh0 : 0 < h0) (hgBase : 0 < gBaseBps) (haccel : gBaseBps < gFusBps)
    (hstepMin : bpsScale ≤ h0 * gBaseBps) :
    (∃ k : Nat, k ≤ (pCrit - h0).toNat ∧
      pCrit ≤ iterateStep (thermalGrowthStep gBaseBps) k h0) ∧
    (∀ n : Nat,
      iterateStep (thermalGrowthStep gBaseBps) n h0 ≤
      iterateStep (thermalGrowthStep gFusBps) n h0) ∧
    (∀ n : Nat, 0 < n →
      (bpsScale + gBaseBps) ^ n < (bpsScale + gFusBps) ^ n) := by
  have hposS : (0 : Int) < bpsScale := by decide
  have hmono : ∀ g : Int, 0 ≤ g → MonotoneInt (thermalGrowthStep g) := fun g hg _ _ hab =>
    int_ediv_le_ediv_of_pos hposS (Int.mul_le_mul_of_nonneg_right hab (by unfold bpsScale at *; omega))
  have hge_add1 : ∀ s : Int, h0 ≤ s → s + 1 ≤ thermalGrowthStep gBaseBps s := by
    intro s hs; unfold thermalGrowthStep
    have hmul := Int.mul_le_mul_of_nonneg_right hs (Int.le_of_lt hgBase)
    have hnum : bpsScale * (s + 1) ≤ s * (bpsScale + gBaseBps) := by
      have : bpsScale * (s + 1) = s * bpsScale + bpsScale := by grind
      have : s * (bpsScale + gBaseBps) = s * bpsScale + s * gBaseBps := by grind
      omega
    have hdiv := int_ediv_le_ediv_of_pos hposS hnum
    rwa [int_mul_ediv_cancel_left_pos (s + 1) hposS] at hdiv
  have hinv : ∀ n : Nat, h0 ≤ iterateStep (thermalGrowthStep gBaseBps) n h0 := fun n =>
    iterateStep_invariant (P := fun s => h0 ≤ s) (fun s hs => by have := hge_add1 s hs; omega)
      (Int.le_refl h0) n
  refine ⟨?_, ?_, fun _ hn => int_pow_lt_pow_of_lt (by unfold bpsScale at *; omega) (by omega) hn⟩
  · let stepClip : Int → Int := fun s => if h0 ≤ s then thermalGrowthStep gBaseBps s else s + 1
    have hdrift : ∀ s : Int, s < pCrit → s + 1 ≤ stepClip s := by
      intro s _; dsimp only [stepClip]; split
      · rename_i hge; exact hge_add1 s hge
      · omega
    have hagree : ∀ n : Nat, iterateStep stepClip n h0 = iterateStep (thermalGrowthStep gBaseBps) n h0 := by
      intro n; induction n with
      | zero => rfl
      | succ n ih =>
          rw [iterateStep_succ, iterateStep_succ, ih]; dsimp only [stepClip]
          have hge := hinv n; simp [hge]
    rcases threshold_crossing_upper_explicit stepClip (fun s => s) pCrit 1 (by decide) hdrift h0 with
      ⟨k, hk, hcross⟩
    rw [hagree k] at hcross
    have hsimp : (pCrit - h0 + 1 - 1) / 1 = pCrit - h0 := by omega
    exact ⟨k, by rwa [hsimp] at hk, hcross⟩
  · intro n; induction n with
    | zero => exact Int.le_refl h0
    | succ n ih =>
        rw [iterateStep_succ, iterateStep_succ]
        have hnn := Int.le_trans (Int.le_of_lt hh0) (hinv n)
        have h1 : thermalGrowthStep gBaseBps (iterateStep (thermalGrowthStep gBaseBps) n h0) ≤
                  thermalGrowthStep gFusBps (iterateStep (thermalGrowthStep gBaseBps) n h0) :=
          int_ediv_le_ediv_of_pos hposS (Int.mul_le_mul_of_nonneg_left (by omega) hnn)
        exact Int.le_trans h1 (hmono gFusBps (by omega) ih)

/-- **Calibrated 510 TW Fusion-Acceleration Witness (`H1 §2.2.2` & `§4.3`)**:
    From `19.01 TW` to `510 TW`, exogenous fusion (`5.0% → 7.5%/yr`) advances thermal breach
    from year `68` to year `46` (**22 years earlier**); under `R_E` (`10% → 15%/yr`), from `35` to `24`. -/
theorem biosphere_510TW_fusion_acceleration_witness :
    let p0 := earth2026CalibratedModel.thermo.primaryPowerTW_x100
    let pc := earth2026CalibratedModel.thermo.bioHeatCritTW_x100
    (p0 * 21 ^ 67 < pc * 20 ^ 67 ∧ pc * 20 ^ 68 < p0 * 21 ^ 68) ∧
    (p0 * 43 ^ 45 < pc * 40 ^ 45 ∧ pc * 40 ^ 46 < p0 * 43 ^ 46) ∧
    (68 - 46 = (22 : Nat)) ∧
    (p0 * 11 ^ 34 < pc * 10 ^ 34 ∧ pc * 10 ^ 35 < p0 * 11 ^ 35) ∧
    (p0 * 23 ^ 23 < pc * 20 ^ 23 ∧ pc * 20 ^ 24 < p0 * 23 ^ 24) := by
  decide


/-! ## Section 4: Theorem 4 — Terrestrial–LEO Stefan-Boltzmann Compute Parity &
    Mandatory Orbital Escape (`T-PHYS-2`, Turyshev 2026) -/

/-- Exact integer-scaled Stefan-Boltzmann orbital vs terrestrial compute parity model. -/
structure OrbitalParityModel where
  mBaseKgPerKW   : Int
  rhoRadKgM2     : Int
  epsRadBps      : Int
  sigmaScaled    : Int
  tRadKelvin     : Int
  lEffHours      : Int
  kRadUSDPerKW   : Int
  cBaseTerrMills : Int
  tauHeatMills   : Int
  tauGridMills   : Int
  h_phys_pos     : 0 < mBaseKgPerKW ∧ 0 < rhoRadKgM2 ∧ 0 < epsRadBps ∧
                   0 < sigmaScaled ∧ 0 < tRadKelvin
  h_econ_pos     : 0 < lEffHours ∧ 0 ≤ kRadUSDPerKW ∧ 0 < cBaseTerrMills ∧
                   0 ≤ tauHeatMills ∧ 0 ≤ tauGridMills
  deriving DecidableEq, Repr

namespace OrbitalParityModel

/-- Scaled double-sided Stefan-Boltzmann radiated flux `2 · ε · σ · T^4`. -/
def radiatorFlux (m : OrbitalParityModel) (tK : Int) : Int :=
  2 * m.epsRadBps * m.sigmaScaled * tK ^ 4

/-- Exact `QPos` specific mass `m_base + (radMassScale * ρ_rad) / q_rad(T)`. -/
def specificMassQ (m : OrbitalParityModel) (radMassScale : Int) (tK : Int) (ht : 0 < tK) : QPos :=
  have hq : 0 < m.radiatorFlux tK := by
    rcases m.h_phys_pos with ⟨_, _, he, hs, _⟩
    unfold radiatorFlux
    exact Int.mul_pos (Int.mul_pos (Int.mul_pos (by decide) he) hs) (int_pow_pos ht 4)
  ⟨m.mBaseKgPerKW * m.radiatorFlux tK + radMassScale * m.rhoRadKgM2,
   (m.radiatorFlux tK).toNat, by omega⟩

/-- Total terrestrial power cost including waste-heat tax and grid congestion (mills/kWh). -/
def totalTerrCostMills (m : OrbitalParityModel) : Int :=
  m.cBaseTerrMills + m.tauHeatMills + m.tauGridMills

/-- Cleared orbital parity predicate: `1000 * (c_LEO * m_kW + K_rad) < L_eff * C_terr`. -/
def orbitalBeatsGround (m : OrbitalParityModel) (mKW cLEO : Int) : Prop :=
  1000 * (cLEO * mKW + m.kRadUSDPerKW) < m.lEffHours * m.totalTerrCostMills

end OrbitalParityModel

/-- **Theorem 4A (Stefan-Boltzmann `T^4` Radiator Specific-Mass Reduction)**:
    Raising radiator temperature `0 < T₁ < T₂` strictly increases vacuum infrared flux by
    `T^4` and strictly lowers orbital specific mass `m_kW(T₂) < m_kW(T₁)`. -/
theorem stefan_boltzmann_radiator_quartic_mass_reduction
    (m : OrbitalParityModel) {t1 t2 radMassScale : Int}
    (ht1 : 0 < t1) (hlt : t1 < t2) (hscale : 0 < radMassScale) :
    m.radiatorFlux t1 < m.radiatorFlux t2 ∧
    m.specificMassQ radMassScale t2 (Int.lt_trans ht1 hlt) <
      m.specificMassQ radMassScale t1 ht1 := by
  rcases m.h_phys_pos with ⟨_, hrho, he, hs, _⟩
  have hcoeff : 0 < 2 * m.epsRadBps * m.sigmaScaled := Int.mul_pos (Int.mul_pos (by decide) he) hs
  have hflux : m.radiatorFlux t1 < m.radiatorFlux t2 :=
    int_mul_lt_mul_of_pos_left hcoeff (int_pow_lt_pow_of_lt (Int.le_of_lt ht1) hlt (by decide))
  refine ⟨hflux, ?_⟩
  have hq1 : 0 < m.radiatorFlux t1 := Int.mul_pos hcoeff (int_pow_pos ht1 4)
  have hq2 : 0 < m.radiatorFlux t2 := Int.lt_trans hq1 hflux
  show (m.mBaseKgPerKW * m.radiatorFlux t2 + radMassScale * m.rhoRadKgM2) *
         ((m.radiatorFlux t1).toNat : Int) <
       (m.mBaseKgPerKW * m.radiatorFlux t1 + radMassScale * m.rhoRadKgM2) *
         ((m.radiatorFlux t2).toNat : Int)
  have hc1 : ((m.radiatorFlux t1).toNat : Int) = m.radiatorFlux t1 := by omega
  have hc2 : ((m.radiatorFlux t2).toNat : Int) = m.radiatorFlux t2 := by omega
  rw [hc1, hc2]
  have hdiff :
      (m.mBaseKgPerKW * m.radiatorFlux t1 + radMassScale * m.rhoRadKgM2) * m.radiatorFlux t2 -
      (m.mBaseKgPerKW * m.radiatorFlux t2 + radMassScale * m.rhoRadKgM2) * m.radiatorFlux t1 =
      (radMassScale * m.rhoRadKgM2) * (m.radiatorFlux t2 - m.radiatorFlux t1) := by grind
  have hpos := Int.mul_pos (Int.mul_pos hscale hrho) (by omega : 0 < m.radiatorFlux t2 - m.radiatorFlux t1)
  omega

/-- **Theorem 4B (Terrestrial–LEO Break-Even Launch Cost Equivalence & Tax Dominance)**:
    Orbital compute strictly beats ground expansion iff `1000 c_LEO m_kW < L_eff C_terr - 1000 K_rad`,
    and any waste-heat or grid-congestion surcharge strictly raises the break-even launch cap. -/
theorem orbital_compute_parity_iff_exact
    (m : OrbitalParityModel) (mKW cLEO dTax : Int) (hdTax : 0 < dTax) :
    (m.orbitalBeatsGround mKW cLEO ↔
      1000 * cLEO * mKW < m.lEffHours * m.totalTerrCostMills - 1000 * m.kRadUSDPerKW) ∧
    (m.lEffHours * m.totalTerrCostMills - 1000 * m.kRadUSDPerKW <
      m.lEffHours * (m.totalTerrCostMills + dTax) - 1000 * m.kRadUSDPerKW) := by
  constructor
  · unfold OrbitalParityModel.orbitalBeatsGround
    have : 1000 * (cLEO * mKW + m.kRadUSDPerKW) = 1000 * cLEO * mKW + 1000 * m.kRadUSDPerKW := by grind
    omega
  · have hmul := Int.mul_pos m.h_econ_pos.1 hdTax
    have : m.lEffHours * (m.totalTerrCostMills + dTax) =
           m.lEffHours * m.totalTerrCostMills + m.lEffHours * dTax := by grind
    omega

/-- **Theorem 4C (Mandatory Orbital Migration Under Biosphere Waste-Heat Ceiling)**:
    Whenever total demand `P_tot > P_crit` while ground dissipation obeys `P_terr ≤ P_crit`,
    mandatory off-world migrated power satisfies `P_orb ≥ P_tot - P_crit > 0`. -/
theorem mandatory_orbital_migration_under_heat_cap
    (sys : CivilizationalAxiomSystem) {pTot pTerr : Int}
    (hExceed : sys.thermo.bioHeatCritTW_x100 < pTot)
    (hBioCap : pTerr ≤ sys.thermo.bioHeatCritTW_x100) :
    0 < pTot - pTerr ∧ pTot - sys.thermo.bioHeatCritTW_x100 ≤ pTot - pTerr := by
  omega

def orbitalModel2035Congested : OrbitalParityModel :=
  ⟨42, 5, 9000, 56704, 350, 37072, 5000, 214, 0, 130, by decide, by decide⟩

/-- **2035 Starship-Era LEO Parity Witness**:
    At `m_kW = 45 kg/kW`, `K_rad = $5,000/kW`: 5-yr congested ground (`$0.344/kWh`) gives
    break-even `$172/kg` so Starship `$150/kg` strictly wins; heat-taxed (`$0.600/kWh`) lifts
    break-even to `$383/kg` (5-yr) and `$877/kg` (10-yr modular). -/
theorem orbital_parity_2035_witness :
    orbitalModel2035Congested.orbitalBeatsGround 45 150 ∧
    (1000 * 172 * 45 < orbitalModel2035Congested.lEffHours * orbitalModel2035Congested.totalTerrCostMills - 1000 * 5000) ∧
    (orbitalModel2035Congested.lEffHours * orbitalModel2035Congested.totalTerrCostMills - 1000 * 5000 < 1000 * 173 * 45) ∧
    (1000 * 383 * 45 < 37072 * 600 - 1000 * 5000) ∧
    (1000 * 877 * 45 < 74144 * 600 - 1000 * 5000) := by
  unfold OrbitalParityModel.orbitalBeatsGround OrbitalParityModel.totalTerrCostMills
    orbitalModel2035Congested
  decide


/-! ## Section 5: Theorem 5 — Kessler Cascade (`BS-1.3b`) Sanctuary Safe-Power
    Halving (`C1-T1`) & Sub-Landauer (`BS-1.4`) Unique Terrestrial Lifeline (`C1-T1b`) -/

/-- LEO exposed debris cross-section (in `0.01 km²`) per GW: `5.64` PV + `2.50` rad = `8.14 km²/GW`. -/
def leoCrossSectionKm2_x100 (pOrbGW : Int) : Int := 814 * pOrbGW

/-- **Theorem 5A (Endogenous LEO Orbital Cross-Section Feedback)**:
    Scaling orbital compute scales LEO collision cross-section at `8.14 km²/GW`
    (`100 GW = 814 km²`, equivalent to `8.14M` Starlink v2 satellites). -/
theorem kessler_cross_section_feedback {p1 p2 : Int} (hlt : p1 < p2) :
    leoCrossSectionKm2_x100 p1 < leoCrossSectionKm2_x100 p2 ∧
    leoCrossSectionKm2_x100 100 = 81400 := by
  unfold leoCrossSectionKm2_x100; omega

/-- **Theorem 5B (`C1-T1`: Kessler Cascade Sanctuary Safe-Power Halving & Exact `P_crit` Collapse)**:
    When `BS-1.3b` clamps orbital share `θ: 50% → 0%`, the sanctuary safe power ceiling collapses
    by EXACTLY `P_crit` (`P_orb = P_kess + P_crit`) and is UNIVERSALLY MORE THAN HALVED
    (`2 · P_kess < P_orb` for ALL positive `V₀, P_crit, R_moat > 0`). -/
theorem kessler_halves_and_collapses_sanctuary_power_ceiling
    {v0 pCrit rMoat pKess pOrb : Int}
    (hV0 : 0 < v0) (hPc : 0 < pCrit) (hR : 0 < rMoat)
    (hk : rMoat * (pCrit - pKess) = v0 * pCrit)
    (ho : rMoat * (2 * pCrit - pOrb) = v0 * pCrit) :
    pOrb = pKess + pCrit ∧ pKess < pOrb ∧ 2 * pKess < pOrb := by
  have h2 : pCrit - pKess = 2 * pCrit - pOrb :=
    Int.eq_of_mul_eq_mul_left (by omega) (by omega : rMoat * (pCrit - pKess) = rMoat * (2 * pCrit - pOrb))
  have hVP : 0 < v0 * pCrit := Int.mul_pos hV0 hPc
  have hdiff : rMoat * (pOrb - 2 * pKess) = v0 * pCrit := by
    have : rMoat * (pOrb - 2 * pKess) =
           2 * (rMoat * (pCrit - pKess)) - rMoat * (2 * pCrit - pOrb) := by grind
    omega
  have hHalf : 2 * pKess < pOrb := by
    by_cases hlt : 2 * pKess < pOrb
    · exact hlt
    · have := Int.mul_nonpos_of_nonneg_of_nonpos (Int.le_of_lt hR) (by omega : pOrb - 2 * pKess ≤ 0)
      omega
  exact ⟨by omega, by omega, hHalf⟩

/-- **Theorem 5C (`C1-T1b` + `T-PHYS-5`: Sub-Landauer Reversible Computing as Unique Terrestrial Lifeline)**:
    Under Kessler lock-in (`θ = 0`): (a) `k`-fold sub-Landauer heat reduction (`k ≥ 2`) strictly
    lifts safe power `P_kess < P_rev`; (b) exceeding `terrestrialThroughputCap` under `P ≤ P_crit`
    logically forces `etaCmosCeil < η` (`BS-1.4`); (c) still obeys Michael Frank's AM-GM floor
    and quadratic spacetime volume penalty. -/
theorem sub_landauer_unique_terrestrial_lifeline
    (sys : CivilizationalAxiomSystem)
    {v0 pCrit rMoat pKess pRev k : Int}
    (hV0 : 0 < v0) (hPc : 0 < pCrit) (hR : 0 < rMoat) (hk_ge : 2 ≤ k)
    (h_kess : rMoat * (pCrit - pKess) = v0 * pCrit)
    (h_rev : k * rMoat * (pCrit - pRev) = v0 * pCrit)
    {P η κ_ad P_leak τ V Φ P_max : Int}
    (hP_nn : 0 ≤ P) (hP_bio : P ≤ sys.thermo.bioHeatCritTW_x100) (hη_nn : 0 ≤ η)
    (hP_leak : 0 < P_leak) (hV : 0 < V)
    (h_ad_therm : κ_ad * Φ * Φ + P_leak * V * V ≤ P_max * V) :
    (pKess < pRev ∧ k * rMoat * (pRev - pKess) = (k - 1) * v0 * pCrit) ∧
    (sys.thermo.terrestrialThroughputCap < P * η → sys.thermo.etaCmosCeilTFlopJ_x100 < η) ∧
    (4 * κ_ad * P_leak * τ * τ ≤ (κ_ad + P_leak * τ * τ) * (κ_ad + P_leak * τ * τ) ∧
      κ_ad * Φ * Φ < P_max * V) := by
  have hgain_eq : k * rMoat * (pRev - pKess) = (k - 1) * v0 * pCrit := by
    have hid : k * rMoat * (pRev - pKess) =
               k * (rMoat * (pCrit - pKess)) - k * rMoat * (pCrit - pRev) := by grind
    rw [h_kess, h_rev] at hid
    have : k * (v0 * pCrit) - v0 * pCrit = (k - 1) * v0 * pCrit := by grind
    omega
  have hkR : 0 < k * rMoat := Int.mul_pos (by omega) hR
  have hgain_pos : 0 < (k - 1) * v0 * pCrit := Int.mul_pos (Int.mul_pos (by omega) hV0) hPc
  have hlt_rev : pKess < pRev := by
    by_cases hlt : pKess < pRev
    · exact hlt
    · have := Int.mul_nonpos_of_nonneg_of_nonpos (Int.le_of_lt hkR) (by omega : pRev - pKess ≤ 0)
      omega
  refine ⟨⟨hlt_rev, hgain_eq⟩, ?_, corollary_02_adiabatic_amgm_and_volume_penalty hP_leak hV h_ad_therm⟩
  intro hbreak
  by_cases hgt : sys.thermo.etaCmosCeilTFlopJ_x100 < η
  · exact hgt
  · have := corollary_01_landauer_terrestrial_throughput_cap sys hP_nn hP_bio hη_nn (by omega)
    omega

theorem kessler_and_sub_landauer_witness :
    (816 : Int) = 306 + 510 ∧ (2 : Int) * 306 < 816 ∧ (8 : Int) * 306 = 3 * 816 ∧
    (250 : Int) * (510 - 306) = 100 * 510 ∧ (250 : Int) * (2 * 510 - 816) = 100 * 510 ∧
    (2 * 250 : Int) * (510 - 408) = 100 * 510 ∧ (306 : Int) < 408 ∧
    (4 : Int) * 1000000 < earth2026CalibratedModel.thermo.landauerZJx1000 *
      earth2026CalibratedModel.thermo.landauerZJx1000 := by
  decide


/-! ## Section 6: Theorem 6 — Von Neumann Embodied Self-Replication EPBT Lower Bound,
    Dysprosium (Dy) Conservation Ceiling & 5–15 yr Singularity Lag -/

/-- Exact lower-bound approximation of `ln 2` in basis points (`6931 / 10000 < ln 2`). -/
def ln2LowerBps : Int := 6931

/-- **Theorem 6A (Von Neumann EPBT Growth Cap, Doubling Floor & Euler-Lotka Lag Tightening)**:
    Anchored to Axiom A3: energy conservation caps embodied growth `EPBT · g ≤ netReplicationMargin`,
    enforces the `ln 2` doubling floor, and any logistics lag `τ_lag > 0` strictly tightens it. -/
theorem von_neumann_epbt_doubling_lower_bound
    (sys : CivilizationalAxiomSystem) {gBps tauDup_x100 tauLag_x100 : Int}
    (hg_pos : 0 < gBps) (htau_nn : 0 ≤ tauDup_x100)
    (h_energy : sys.thermo.epbtYears_x100 * (gBps + sys.thermo.deprecBps) ≤ 100 * bpsScale)
    (h_dup : ln2LowerBps * 100 ≤ gBps * tauDup_x100) :
    sys.thermo.epbtYears_x100 * gBps ≤ sys.thermo.netReplicationMargin ∧
    ln2LowerBps * 100 * sys.thermo.epbtYears_x100 ≤
      sys.thermo.netReplicationMargin * tauDup_x100 ∧
    (0 < tauLag_x100 →
      sys.thermo.epbtYears_x100 * (gBps + sys.thermo.deprecBps) *
        (100 * bpsScale + (gBps + sys.thermo.deprecBps) * tauLag_x100) ≤
        100 * bpsScale * (100 * bpsScale) →
      sys.thermo.epbtYears_x100 * gBps < sys.thermo.netReplicationMargin) := by
  rcases sys.thermo.h_a3_epbt_net_pos with ⟨hepbt, hδ0, _, _⟩
  have hg_cap : sys.thermo.epbtYears_x100 * gBps ≤ sys.thermo.netReplicationMargin := by
    unfold ThermodynamicAxioms.netReplicationMargin
    have : sys.thermo.epbtYears_x100 * (gBps + sys.thermo.deprecBps) =
           sys.thermo.epbtYears_x100 * gBps + sys.thermo.epbtYears_x100 * sys.thermo.deprecBps := by grind
    omega
  have hdup_bound :
      ln2LowerBps * 100 * sys.thermo.epbtYears_x100 ≤
      sys.thermo.netReplicationMargin * tauDup_x100 := by
    have h1 := Int.mul_le_mul_of_nonneg_right h_dup (Int.le_of_lt hepbt)
    have h2 := Int.mul_le_mul_of_nonneg_right hg_cap htau_nn
    have : (gBps * tauDup_x100) * sys.thermo.epbtYears_x100 =
           (sys.thermo.epbtYears_x100 * gBps) * tauDup_x100 := by grind
    omega
  refine ⟨hg_cap, hdup_bound, ?_⟩
  intro hlag h_el
  have hgd : 0 < gBps + sys.thermo.deprecBps := by omega
  have hfac : 100 * bpsScale < 100 * bpsScale + (gBps + sys.thermo.deprecBps) * tauLag_x100 := by
    have := Int.mul_pos hgd hlag; omega
  have hlt := Int.lt_of_lt_of_le (int_mul_lt_mul_of_pos_left (Int.mul_pos hepbt hgd) hfac) h_el
  have hsum := int_lt_of_mul_lt_mul_right_pos (by decide : (0 : Int) < 100 * bpsScale) hlt
  unfold ThermodynamicAxioms.netReplicationMargin
  have : sys.thermo.epbtYears_x100 * (gBps + sys.thermo.deprecBps) =
         sys.thermo.epbtYears_x100 * gBps + sys.thermo.epbtYears_x100 * sys.thermo.deprecBps := by grind
  omega

/-- **Theorem 6B (Dysprosium Rare-Earth Conservation Ceiling — `2,750 t/yr` Hard Cap)**:
    Any non-shrinking embodied fleet obeying Dy mass conservation is strictly capped at
    `⌊(Q_Dy · 1000 · 10⁸) / mineralLossCoeff⌋`; on `earth2026CalibratedModel` (`2,750 t/yr`,
    `60 g/unit`, `30%` recycling, `10%` depreciation), the hard ceiling is `654,761,904 < 655M`. -/
theorem dysprosium_conservation_stock_ceiling
    (sys : CivilizationalAxiomSystem) {N dN : Int} (hdN : 0 ≤ dN)
    (h_mass : dN * sys.thermo.dyUnitGrams * (bpsScale * bpsScale) +
              sys.thermo.mineralLossCoeff * N ≤
              sys.thermo.dySupplyKgPerYr * 1000 * (bpsScale * bpsScale)) :
    N ≤ (sys.thermo.dySupplyKgPerYr * 1000 * (bpsScale * bpsScale)) / sys.thermo.mineralLossCoeff ∧
    (earth2026CalibratedModel.thermo.dySupplyKgPerYr * 1000 * (bpsScale * bpsScale)) /
      earth2026CalibratedModel.thermo.mineralLossCoeff = 654761904 := by
  have hc4 := corollary_04_von_neumann_mineral_stock_ceiling sys hdN h_mass
  constructor
  · have hdiv := int_ediv_le_ediv_of_pos hc4.2.1 hc4.2.2
    rwa [int_mul_ediv_cancel_left_pos N hc4.2.1] at hdiv
  · decide

/-- **Theorem 6C (5–15 Year Mandatory Cognitive–Physical Singularity Lag)**:
    Whenever `τ_cog < τ_min`, traversing `K > 0` embodied doublings enforces strictly positive lag
    `K · (τ_min - τ_cog)`. Calibrated 2026 anchors (`τ_cog = 0.50 yr`, `τ_min ∈ [1.56, 1.96] yr`,
    `K ∈ [6, 10]`) lock in `ΔT_lag ∈ [6.36, 14.60] yr ⊆ [5, 15] yr` (zero-lag floor `> 1.12 yr`). -/
theorem cognitive_physical_singularity_lag
    {tauCog_x100 tauMin_x100 K : Int}
    (h_sep : tauCog_x100 < tauMin_x100) (hK : 0 < K) :
    0 < K * (tauMin_x100 - tauCog_x100) ∧
    (500 ≤ 6 * (156 - 50) ∧ 10 * (196 - 50) ≤ 1500) ∧
    (112 * earth2026CalibratedModel.thermo.netReplicationMargin <
      ln2LowerBps * 100 * earth2026CalibratedModel.thermo.epbtYears_x100) :=
  ⟨Int.mul_pos hK (by omega), by decide, by decide⟩


/-! ## Section 7: Theorem 7 — Irreversible Urban Spatial Topology Decoupling
    (`T-PHYS-4`, `N_L* ≈ 16,863 workers/GW` vs `< 300` Actual) -/

/-- Exact integer-scaled Alonso-Muth-Mills thermodynamic bid-rent model (costs scaled by `10⁵`). -/
structure UrbanTopologyModel where
  pSiteKW          : Int
  hoursPerYr       : Int
  pueMetro_x100    : Int
  elecMetroMills   : Int
  rentMetroUSD     : Int
  pueExclave_x100  : Int
  elecExclaveMills : Int
  rentExclaveUSD   : Int
  latencyCostUSD   : Int
  wPremUSD         : Int
  h_pos            : 0 < pSiteKW ∧ 0 < hoursPerYr ∧ 0 < wPremUSD ∧ 0 ≤ latencyCostUSD
  h_phys_adv       : latencyCostUSD * 100000 <
                     pSiteKW * hoursPerYr *
                       (pueMetro_x100 * elecMetroMills - pueExclave_x100 * elecExclaveMills) +
                     (rentMetroUSD - rentExclaveUSD) * 100000
  deriving DecidableEq, Repr

namespace UrbanTopologyModel

def costMetroScaled (m : UrbanTopologyModel) : Int :=
  m.pSiteKW * m.hoursPerYr * m.pueMetro_x100 * m.elecMetroMills + m.rentMetroUSD * 100000

def costExclaveScaled (m : UrbanTopologyModel) (nL : Int) : Int :=
  m.pSiteKW * m.hoursPerYr * m.pueExclave_x100 * m.elecExclaveMills +
    (m.rentExclaveUSD + m.latencyCostUSD + m.wPremUSD * nL) * 100000

def physAdvantageScaled (m : UrbanTopologyModel) : Int :=
  m.pSiteKW * m.hoursPerYr *
    (m.pueMetro_x100 * m.elecMetroMills - m.pueExclave_x100 * m.elecExclaveMills) +
    (m.rentMetroUSD - m.rentExclaveUSD - m.latencyCostUSD) * 100000

def exclaveSavingsScaled (m : UrbanTopologyModel) (nL : Int) : Int :=
  m.costMetroScaled - m.costExclaveScaled nL

end UrbanTopologyModel

/-- **Theorem 7A (Exact Thermodynamic Urban Decoupling Equivalence)**:
    The energy-cooling exclave strictly beats the commuter metropolis iff
    `nL · w_prem · 10⁵ < physAdvantageScaled`. -/
theorem urban_spatial_decoupling_iff (m : UrbanTopologyModel) (nL : Int) :
    m.costExclaveScaled nL < m.costMetroScaled ↔
      nL * m.wPremUSD * 100000 < m.physAdvantageScaled := by
  unfold UrbanTopologyModel.costExclaveScaled UrbanTopologyModel.costMetroScaled
    UrbanTopologyModel.physAdvantageScaled
  have : (m.pSiteKW * m.hoursPerYr * m.pueMetro_x100 * m.elecMetroMills + m.rentMetroUSD * 100000) -
         (m.pSiteKW * m.hoursPerYr * m.pueExclave_x100 * m.elecExclaveMills +
           (m.rentExclaveUSD + m.latencyCostUSD + m.wPremUSD * nL) * 100000) =
         (m.pSiteKW * m.hoursPerYr *
           (m.pueMetro_x100 * m.elecMetroMills - m.pueExclave_x100 * m.elecExclaveMills) +
           (m.rentMetroUSD - m.rentExclaveUSD - m.latencyCostUSD) * 100000) -
         nL * m.wPremUSD * 100000 := by grind
  omega

/-- **Theorem 7B (Irreversible Spatial Decoupling Along Automation Trajectories)**:
    Under non-increasing automated staffing (`stepAuto n ≤ n`), once headcount falls below
    `N_L*`, the exclave strictly dominates for ALL future epochs `t` and savings monotonically grow. -/
theorem urban_decoupling_irreversibility_under_automation
    (m : UrbanTopologyModel) (stepAuto : Int → Int)
    (h_auto_dec : ∀ n, stepAuto n ≤ n)
    {n0 : Int} (h_below : n0 * m.wPremUSD * 100000 < m.physAdvantageScaled) :
    (∀ t : Nat, m.costExclaveScaled (iterateStep stepAuto t n0) < m.costMetroScaled) ∧
    (∀ t : Nat, m.exclaveSavingsScaled (iterateStep stepAuto t n0) ≤
                m.exclaveSavingsScaled (iterateStep stepAuto (t + 1) n0)) := by
  have hw_pos : 0 < m.wPremUSD * 100000 := Int.mul_pos m.h_pos.2.2.1 (by decide)
  have hle_n0 : ∀ t : Nat, iterateStep stepAuto t n0 ≤ n0 := fun t => by
    induction t with
    | zero => exact Int.le_refl n0
    | succ t ih => rw [iterateStep_succ]; exact Int.le_trans (h_auto_dec _) ih
  constructor
  · intro t; rw [urban_spatial_decoupling_iff]
    have hmul := Int.mul_le_mul_of_nonneg_right (hle_n0 t) (Int.le_of_lt hw_pos)
    have : iterateStep stepAuto t n0 * m.wPremUSD * 100000 =
           iterateStep stepAuto t n0 * (m.wPremUSD * 100000) := by grind
    have : n0 * m.wPremUSD * 100000 = n0 * (m.wPremUSD * 100000) := by grind
    omega
  · intro t; rw [iterateStep_succ]
    unfold UrbanTopologyModel.exclaveSavingsScaled UrbanTopologyModel.costExclaveScaled
    have hmul := Int.mul_le_mul_of_nonneg_right (h_auto_dec (iterateStep stepAuto t n0)) (Int.le_of_lt hw_pos)
    have : (m.rentExclaveUSD + m.latencyCostUSD +
             m.wPremUSD * stepAuto (iterateStep stepAuto t n0)) * 100000 =
           (m.rentExclaveUSD + m.latencyCostUSD) * 100000 +
             stepAuto (iterateStep stepAuto t n0) * (m.wPremUSD * 100000) := by grind
    have : (m.rentExclaveUSD + m.latencyCostUSD +
             m.wPremUSD * iterateStep stepAuto t n0) * 100000 =
           (m.rentExclaveUSD + m.latencyCostUSD) * 100000 +
             iterateStep stepAuto t n0 * (m.wPremUSD * 100000) := by grind
    omega

/-- **Theorem 7C (`C1 §2.2`: Positional Rent Split `Z = Z_metro + Z_thermo`)**:
    Spatial decoupling shifts positional rent from commuter CBD land (`Z_metro`) to
    thermodynamic energy-cooling nodes (`Z_thermo`), eroding legacy city bases while preserving `sZ`. -/
theorem positional_rent_bifurcation_metro_vs_thermo
    (sys : CivilizationalAxiomSystem) {sMetro sThermo delta : Int}
    (hsum : sMetro + sThermo = sys.macroFiscal.sZ) (hdelta : 0 < delta) :
    (sMetro - delta) + (sThermo + delta) = sys.macroFiscal.sZ ∧
    sMetro - delta < sMetro ∧ sThermo < sThermo + delta := by
  omega

def urbanModel1GW : UrbanTopologyModel :=
  ⟨1000000, 8760, 135, 140, 25000000, 108, 35, 500000, 0, 80000, by decide, by decide⟩

/-- **1 GW Urban Decoupling Witness (`N_L* = 16,862.65 ≈ 16,863` vs `< 300` Actual Staff)**:
    Exact physical advantage = `$1,349,012,000/yr`, critical threshold `16,862 < N_L* < 16,863`,
    and actual `300` staff sits `> 56×` below threshold with `$1.325B/yr` exclave advantage. -/
theorem urban_decoupling_1GW_witness :
    urbanModel1GW.physAdvantageScaled = 134901200000000 ∧
    (16862 * urbanModel1GW.wPremUSD * 100000 < urbanModel1GW.physAdvantageScaled) ∧
    (urbanModel1GW.physAdvantageScaled < 16863 * urbanModel1GW.wPremUSD * 100000) ∧
    urbanModel1GW.costExclaveScaled 300 < urbanModel1GW.costMetroScaled ∧
    56 * 300 < 16863 := by
  unfold UrbanTopologyModel.physAdvantageScaled UrbanTopologyModel.costExclaveScaled
    UrbanTopologyModel.costMetroScaled urbanModel1GW
  decide


/-! ## Section 8: Theorem 8 — 5 GW Monolithic Cluster Fragility vs Global CNPT
    Infrared Verifiability Physical Duality Impossibility (`C1-T3`) -/

/-- WAN distributed-training synchronization model (`C1 §4.1`). -/
structure WanTrainingModel where
  hLocal      : Int
  tStepMs     : Int
  tSyncMs     : Int
  kappaOptBps : Int
  h_valid     : 1 ≤ hLocal ∧ 0 < tStepMs ∧ 0 < tSyncMs ∧ 0 ≤ kappaOptBps ∧ kappaOptBps < bpsScale
  deriving DecidableEq, Repr

/-- **Theorem 8A (WAN AllReduce Communication Tax Strict Positivity)**:
    Any positive WAN synchronization latency `t_sync > 0` strictly depresses distributed
    utilization below `100%`, enforcing an unavoidable speed tax `tax_comm > 0`. -/
theorem wan_allreduce_communication_tax_bound (w : WanTrainingModel) :
    w.hLocal * w.tStepMs * (bpsScale - w.kappaOptBps) <
      (w.hLocal * w.tStepMs + w.tSyncMs) * bpsScale := by
  rcases w.h_valid with ⟨hH, ht, hs, hk0, _⟩
  have h1 := Int.mul_le_mul_of_nonneg_left (by omega : bpsScale - w.kappaOptBps ≤ bpsScale)
    (Int.le_of_lt (Int.mul_pos (by omega : 0 < w.hLocal) ht))
  have h2 := Int.mul_pos hs (by decide : (0 : Int) < bpsScale)
  have : (w.hLocal * w.tStepMs + w.tSyncMs) * bpsScale =
         w.hLocal * w.tStepMs * bpsScale + w.tSyncMs * bpsScale := by grind
  omega

/-- Coupled 5 GW Counterforce Fragility — CNPT Infrared Verifiability Architecture (`C1-T3`). -/
structure ClusterVerificationDualityModel where
  pTotalMW       : Int
  pIrThreshMW    : Int
  pVerifyFloor   : Bps
  lamMono        : Bps
  lamDist        : Bps
  vStrike        : Int
  taxComm        : Bps
  vRace          : Int
  dCInfra        : Int
  h_valid        : 0 < pIrThreshMW ∧ pIrThreshMW ≤ pTotalMW ∧
                   lamDist ≤ lamMono ∧ 0 ≤ vStrike ∧ 0 ≤ vRace ∧ 0 ≤ dCInfra
  pDetOfPower    : Int → Bps
  isFragileSite  : Int → Prop
  h_high_fragile : ∀ p, pIrThreshMW ≤ p → isFragileSite p
  h_low_blind    : ∀ p, p < pIrThreshMW → pDetOfPower p < pVerifyFloor

/-- **Theorem 8B (`C1-T3a`: Moloch Race Competition Locks Monolithic 5 GW Fragility)**:
    Under `R_E` race dominance, dispersing a 5 GW training cluster is strictly payoff-dominated,
    locking strategic rivals into high-IR, high-CER fragile counterforce targets. -/
theorem race_locks_monolithic_fragility (m : ClusterVerificationDualityModel)
    (h_race_dom : (m.lamMono.val - m.lamDist.val) * m.vStrike <
                  m.taxComm.val * m.vRace + bpsScale * m.dCInfra) :
    0 < (m.taxComm.val * m.vRace + bpsScale * m.dCInfra) -
        (m.lamMono.val - m.lamDist.val) * m.vStrike ∧
    m.isFragileSite m.pTotalMW :=
  ⟨by omega, m.h_high_fragile m.pTotalMW m.h_valid.2.1⟩

/-- **Theorem 8C (`C1-T3b`: Physical Duality Impossibility — Invulnerability vs CNPT Verifiability)**:
    No single physical site power `pNodeMW` can SIMULTANEOUSLY eliminate monolithic counterforce
    fragility (`¬ isFragileSite`) AND preserve satellite infrared CNPT treaty verifiability
    (`pVerifyFloor ≤ pDetOfPower`). Any low-heat breakthrough eliminating strike fragility
    necessarily drops CNPT infrared detection strictly below the verification floor. -/
theorem fragility_verifiability_duality_impossibility (m : ClusterVerificationDualityModel) :
    (¬ ∃ pNodeMW : Int, ¬ m.isFragileSite pNodeMW ∧ m.pVerifyFloor ≤ m.pDetOfPower pNodeMW) ∧
    (∀ pNodeMW : Int, ¬ m.isFragileSite pNodeMW → m.pDetOfPower pNodeMW < m.pVerifyFloor) := by
  have h_imp : ∀ pNodeMW : Int, ¬ m.isFragileSite pNodeMW →
      m.pDetOfPower pNodeMW < m.pVerifyFloor := by
    intro p hnf
    by_cases hge : m.pIrThreshMW ≤ p
    · exact False.elim (hnf (m.h_high_fragile p hge))
    · exact m.h_low_blind p (by omega)
  refine ⟨?_, h_imp⟩
  rintro ⟨p, hnf, hdet⟩
  have hlt := h_imp p hnf
  change (m.pDetOfPower p).val < m.pVerifyFloor.val at hlt
  change m.pVerifyFloor.val ≤ (m.pDetOfPower p).val at hdet
  omega

def ccdCnptModel2030 : ClusterVerificationDualityModel :=
  ⟨5000, 50, ⟨8000⟩, ⟨320⟩, ⟨40⟩, 10000, ⟨1970⟩, 20000, 2000, by decide,
   fun p => if 50 ≤ p then ⟨9800⟩ else ⟨3000⟩,
   fun p => 50 ≤ p,
   fun _ h => h,
   fun p h => by simp [show ¬ (50 ≤ p) by omega]⟩

/-- **2030 CCD–CNPT Numerical Witness (`C1 §4.1`)**:
    500 km sync AllReduce collapses utilization `< 9.5%`; DiLoCo still loses `19.7%`
    (`< 80.4%` util), locking in 5 GW monoliths; stealth `< 10 MW` blinds CNPT (`30% < 80%`). -/
theorem ccd_cnpt_duality_2030_witness :
    (250 * 1000 < 95 * (250 + 2405)) ∧
    (100 * 250 * 8800 * 1000 < 804 * (100 * 250 + 2405) * 10000) ∧
    ((ccdCnptModel2030.lamMono.val - ccdCnptModel2030.lamDist.val) * ccdCnptModel2030.vStrike <
      ccdCnptModel2030.taxComm.val * ccdCnptModel2030.vRace + bpsScale * ccdCnptModel2030.dCInfra) ∧
    (ccdCnptModel2030.pDetOfPower 10 < ccdCnptModel2030.pVerifyFloor) ∧
    (ccdCnptModel2030.pVerifyFloor ≤ ccdCnptModel2030.pDetOfPower 5000) := by
  unfold ccdCnptModel2030 bpsScale; decide

/-! ## Section 9: Master Synthesis Certificate Across All Eight Physical Theorems -/

/-- **Master Physical Morphology Synthesis Certificate (`earth2026CalibratedModel`)**:
    Jointly certifies all eight physical-thermodynamic-spatial laws on the empirically
    calibrated 2026–2077 Earth model with zero `sorry`, zero bare `axiom`, and zero Mathlib. -/
theorem physical_morphology_master_certificate :
    let sys := earth2026CalibratedModel
    (0 < sys.thermo.jevonsElasticityBps - bpsScale) ∧
    (deadZoneBacklogMultiplier sys.thermo = 64 ∧ (25 : Int) ^ 17 < 12 ^ 5 * 34 ^ 12) ∧
    (solarPvNetHeatInjection 2000 2000 100000 = 0 ∧
      sys.thermo.bioHeatCritTW_x100 * 40 ^ 46 < sys.thermo.primaryPowerTW_x100 * 43 ^ 46) ∧
    orbitalModel2035Congested.orbitalBeatsGround 45 150 ∧
    ((816 : Int) = 306 + 510 ∧ (2 : Int) * 306 < 816 ∧ (306 : Int) < 408) ∧
    ((sys.thermo.dySupplyKgPerYr * 1000 * (bpsScale * bpsScale)) / sys.thermo.mineralLossCoeff <
      655000000 ∧ 500 ≤ 6 * (156 - 50) ∧ 10 * (196 - 50) ≤ 1500) ∧
    urbanModel1GW.costExclaveScaled 300 < urbanModel1GW.costMetroScaled ∧
    (ccdCnptModel2030.isFragileSite 5000 ∧
      ¬ ∃ p : Int, ¬ ccdCnptModel2030.isFragileSite p ∧
        ccdCnptModel2030.pVerifyFloor ≤ ccdCnptModel2030.pDetOfPower p) :=
  ⟨(jevons_capital_electricity_split_rebound earth2026CalibratedModel 8000).1,
   ⟨(triple_impedance_backlog_multiplier earth2026CalibratedModel).2.2.2,
    euv_two_stage_2028_2030_witness.2.1⟩,
   ⟨(solar_albedo_neutral_vs_fusion_net_injection earth2026CalibratedModel (by decide : (0 : Int) < 1)).1,
    biosphere_510TW_fusion_acceleration_witness.2.1.2⟩,
   orbital_parity_2035_witness.1,
   ⟨kessler_and_sub_landauer_witness.1, kessler_and_sub_landauer_witness.2.1,
    kessler_and_sub_landauer_witness.2.2.2.2.2.2.1⟩,
   ⟨by decide, by decide, by decide⟩,
   urban_decoupling_1GW_witness.2.2.2.1,
   ⟨(race_locks_monolithic_fragility ccdCnptModel2030 ccd_cnpt_duality_2030_witness.2.2.1).2,
    (fragility_verifiability_duality_impossibility ccdCnptModel2030).1⟩⟩

end FutureHistory.PhysicalMorphology
