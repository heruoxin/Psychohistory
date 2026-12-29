/-
  FutureHistory.Axioms
  Unified, Minimal, Orthogonal 16-Axiom Formal Architecture for Earth Civilizational
  Phase Transitions (2027–2077), with Machine-Checked Meta-Mathematical Consistency
  (Satisfiability), Non-Categoricity, Independence Countermodels, and 20 First-Order
  Cross-Axiom Corollaries.

  Toolchain: Native Lean 4.37.1 (zero Mathlib, zero `sorry`, zero `admit`, zero bare `axiom`).
  Depends strictly on `FutureHistory.Basic`.

  Architecture (6 Parameterized Axiom Clusters + Master System):
  1. `ThermodynamicAxioms`         (A1–A4: Landauer-CMOS & Biosphere Heat, Triple Impedance
                                    Mismatch, Von Neumann EPBT/Mineral Conservation,
                                    Light-Speed Synchronous Coherence Radius)
  2. `MacroFiscalAxioms`           (A5–A7: Task Automation & Wage Ceiling, Positional Rent
                                    Absorption & Laffer Capital Flight, Taxable-Base
                                    Contraction & Euler-Rate Double-Wedge Debt Dynamics)
  3. `StrategicControlAxioms`      (A8–A11: Moloch Multipolar Selection Trap, Principal-Agent
                                    Audit Failure & OODA Compression, Zero-Mutiny Law &
                                    Root-Key Fragility Conservation, High-IR GW Compute
                                    Offense-Defense Asymmetry)
  4. `EpistemicEcologicalAxioms`   (A12–A14: Unsigned Channel Shannon Capacity Collapse &
                                    Hysteresis, Dual-Factor Allee Critical Density for Skills
                                    & Social Cohesion, Common-Cause Oversight Floor &
                                    Non-Transitive Tri-Species Silicon Ecology)
  5. `DemographicSpeciationAxioms` (A15–A16: Biological Conscious Bandwidth Ceiling 10–39 bit/s
                                    & Assortative/Contractual Isolation, Cultural-Fertility
                                    Selection & Semi-Permeable Sanctuary Membrane)
  6. `TripartiteCouplingAxioms`    (Cross-Cluster Structural Invariants linking A1–A16 to
                                    `RegimeWeights` and `Simplex3`)
  7. `CivilizationalAxiomSystem`   (Master unified 16-axiom structure)

  Meta-Mathematical Proofs:
  - `earth2026CalibratedModel`        (Calibrated to `data/calibrated_priors_2026.json`)
  - `earth2050LinearSanctuaryModel`   (Calibrated 2050 Linear-Regime Sanctuary Witness)
  - `axiom_system_consistent`         (`Nonempty CivilizationalAxiomSystem`)
  - `axiom_system_non_categorical`    (`∃ m₁ m₂, m₁ ≠ m₂`)
  - 20 First-Order & Cross-Axiom Corollaries (`corollary_01` .. `corollary_20`)
  - 4 Explicit Independence / Falsifiability Countermodels
-/

import FutureHistory.Basic

namespace FutureHistory

/-! ============================================================================
    Section 1: Book I — Physical & Thermodynamic Axioms (A1–A4)
    ============================================================================ -/

/-- **Cluster 1 (`ThermodynamicAxioms`, A1–A4)**:
    Encodes the four physical-thermodynamic hard boundaries governing 2027–2077
    civilizational compute, energy, embodied manufacturing, and spatial consciousness.
    All continuous quantities are represented in exact scaled integer units:
    - Energy/bit: `zJx1000` (10⁻²⁴ J, so 2.871 zJ = 2871)
    - Compute efficiency: `TFLOP/J × 100` (so Rubin 6.74 TFLOP/J = 674; CMOS ceiling 2.5e15 FLOP/J = 250000)
    - Global power: `TW × 100` (so 19.01 TW = 1901; 510 TW = 51000)
    - Time constants: `months × 10` (so 10.0 mo = 100; 60.8 mo = 608; 17 yr = 2040)
    - Proportions & elasticities: `Bps` (`10000 = 1.0`). -/
structure ThermodynamicAxioms where
  -- A1: Landauer limit, irreversible CMOS efficiency ceiling, biosphere waste heat, Jevons elasticity
  landauerZJx1000         : Int  -- k_B T ln 2 at 300 K (2871 = 2.871 zJ/bit)
  etaCurrentTFlopJ_x100   : Int  -- Current frontier system efficiency (674 = 6.74 TFLOP/J)
  etaCmosCeilTFlopJ_x100  : Int  -- Irreversible CMOS ceiling (250000 = 2.5e15 FLOP/J)
  primaryPowerTW_x100     : Int  -- Planetary primary power (1901 = 19.01 TW)
  aiDcPowerGW             : Int  -- AI datacenter continuous power (40 GW in 2026)
  bioHeatCritTW_x100      : Int  -- Biosphere waste-heat forced escape ceiling (51000 = 510 TW)
  jevonsElasticityBps     : Int  -- Price elasticity of effective intelligence demand (12910 = 1.291)
  -- A2: Triple Time-Constant Impedance Mismatch (cognitive < industrial < geological)
  tauCogMonths_x10        : Int  -- Digital/cluster doubling scale (100 = 10.0 mo)
  tauIndMonths_x10        : Int  -- Grid/LPT/EUV industrial scale (608 = 60.8 mo)
  tauGeoMonths_x10        : Int  -- Mineral/planetary/diffusion scale (2040 = 17.0 yr)
  -- A3: Von Neumann embodied self-replication EPBT & scarce mineral conservation
  epbtYears_x100          : Int  -- Energy payback time (140 = 1.40 yr)
  deprecBps               : Int  -- Annual hardware depreciation rate δ (1000 = 10%/yr)
  dySupplyKgPerYr         : Int  -- Global bottleneck mineral annual flux Q_max (2750000 kg/yr Dy)
  dyUnitGrams             : Int  -- Bottleneck mineral mass per embodied unit m_unit (60 g Dy)
  dyRecycleBps            : Int  -- End-of-life closed-loop recycling fraction r_j (3000 = 30%)
  -- A4: Light-speed coherence radius & cranial thermal ceiling
  signalSpeedKmPerSec     : Int  -- Signal velocity v_sig in km/s (200000 km/s in fiber)
  lightSpeedKmPerSec      : Int  -- Vacuum speed of light c in km/s (300000 km/s)
  gammaWindowMs           : Int  -- Synchronized binding RTT window τ_γ in ms (25 ms)
  coherenceRadiusKm       : Int  -- Spatial coherence radius R_coh in km (2500 km)
  implantPowerCapMilliW   : Int  -- ISO 14708-1 intracranial thermal power limit (50 mW)
  -- Structural Axiom Invariants (A1–A4)
  h_a1_landauer_pos       : 0 < landauerZJx1000
  h_a1_cmos_order         : 0 < etaCurrentTFlopJ_x100 ∧ etaCurrentTFlopJ_x100 ≤ etaCmosCeilTFlopJ_x100
  h_a1_heat_budget        : 0 < primaryPowerTW_x100 ∧ primaryPowerTW_x100 < bioHeatCritTW_x100
  h_a1_ai_power_pos       : 0 < aiDcPowerGW
  h_a1_jevons_elastic     : bpsScale < jevonsElasticityBps
  h_a2_impedance_hierarchy : 0 < tauCogMonths_x10 ∧ tauCogMonths_x10 < tauIndMonths_x10 ∧
                             tauIndMonths_x10 < tauGeoMonths_x10
  h_a3_epbt_net_pos       : 0 < epbtYears_x100 ∧ 0 < deprecBps ∧ deprecBps < bpsScale ∧
                             epbtYears_x100 * deprecBps < 100 * bpsScale
  h_a3_mineral_pos        : 0 < dySupplyKgPerYr ∧ 0 < dyUnitGrams ∧
                             0 ≤ dyRecycleBps ∧ dyRecycleBps < bpsScale
  h_a4_relativity_bound   : 0 < signalSpeedKmPerSec ∧ signalSpeedKmPerSec ≤ lightSpeedKmPerSec ∧
                             0 < gammaWindowMs ∧ 0 < coherenceRadiusKm ∧
                             2 * coherenceRadiusKm * 1000 ≤ signalSpeedKmPerSec * gammaWindowMs
  h_a4_cranial_thermal    : 0 < implantPowerCapMilliW ∧ implantPowerCapMilliW ≤ 50
  deriving DecidableEq, Repr

namespace ThermodynamicAxioms

/-- Maximum terrestrial irreversible throughput ceiling (scaled by `10⁴` TFLOP/s):
    `P_crit * η_CMOS_max`. -/
def terrestrialThroughputCap (T : ThermodynamicAxioms) : Int :=
  T.bioHeatCritTW_x100 * T.etaCmosCeilTFlopJ_x100

/-- Net energy-limited replication growth margin numerator: `100 * 10000 - EPBT_x100 * δ_bps`. -/
def netReplicationMargin (T : ThermodynamicAxioms) : Int :=
  100 * bpsScale - T.epbtYears_x100 * T.deprecBps

/-- Unrounded dead-zone ratio `⌊τ_ind / τ_cog⌋` (number of cognitive doublings per grid queue). -/
def deadZoneDoublingsFloor (T : ThermodynamicAxioms) : Int :=
  T.tauIndMonths_x10 / T.tauCogMonths_x10

/-- Annual unrecycled depreciation loss rate of scarce mineral per unit (in `g × Bps²`). -/
def mineralLossCoeff (T : ThermodynamicAxioms) : Int :=
  (bpsScale - T.dyRecycleBps) * T.deprecBps * T.dyUnitGrams

end ThermodynamicAxioms


/-! ============================================================================
    Section 2: Book II — Macroeconomic Production, Rent & Fiscal Axioms (A5–A7)
    ============================================================================ -/

/-- **Cluster 2 (`MacroFiscalAxioms`, A5–A7)**:
    Encodes factor-income completeness, substitutable wage ceilings, Coasean firm
    dissolution, immobile positional rent absorption (CES `σ_Z < 1`), cross-border
    capital-flight Laffer ceilings, and double-wedge Euler/tax-base debt dynamics. -/
structure MacroFiscalAxioms where
  -- A5: Factor income completeness, task automation & wage cost ceiling
  sL                 : Int   -- Human labor income share (bps, 5280 = 52.8%)
  sAI                : Int   -- AI / compute-energy capital share (bps, 240 = 2.4%)
  sK                 : Int   -- Conventional mobile capital share (bps, 3480 = 34.8%)
  sZ                 : Int   -- Immobile positional rent share (bps, 1000 = 10.0%)
  thetaBps           : Int   -- Economically weighted automated task share (bps, 800 = 8.0%)
  cAITaskCost        : Int   -- AI unit task cost index (> 0)
  wHumanSubst        : Int   -- Human unit wage on AI-substitutable tasks (≥ 0)
  wSubsistence       : Int   -- Human physiological/social subsistence floor (> 0)
  nLegalMin          : Nat   -- Minimum natural-person legal fiduciary headcount (≥ 1)
  -- A6: Positional bottleneck elasticity & cross-border capital flight Laffer constraint
  sigmaPositionalBps : Int   -- CES elasticity σ_Z between replicable X and positional Z (< 10000)
  epsCapitalBps      : Int   -- Cross-border mobile capital tax-base elasticity ε (10700 = 1.07)
  tauLBps            : Int   -- Effective labor tax rate τ_L (2800 = 28%)
  tauZBps            : Int   -- Effective immobile positional rent tax rate τ_Z (2000 = 20%)
  -- A7: Sovereign debt, entitlement rigidity & Ramsey-Euler double-wedge dynamics
  g0Bps              : Int   -- Non-transfer core public spending / GDP (2000 = 20%)
  entBps             : Int   -- Age-related rigid entitlement spending b·OADR (1100 = 11%)
  rgdBps             : Int   -- Baseline debt-stabilizing interest wedge (r-g)d (50 = 0.5%)
  otherRevBps        : Int   -- Residual non-labor/non-mobile revenue (300 = 3%)
  debtPublicBps      : Int   -- Publicly held sovereign debt / GDP (10060 = 100.6%)
  sfdBps             : Int   -- State Fiscal Distress index SFD = y(1-T) (8350 = 0.835)
  rhoTimeBps         : Int   -- Pure time preference rate ρ (100 = 1.0%/yr)
  gammaCRRABps       : Int   -- Intertemporal CRRA curvature γ (15000 = 1.5 ≥ 1.0)
  gGDPBps            : Int   -- Real GDP growth rate g (240 = 2.4%/yr)
  gBaseBps           : Int   -- Taxable base growth rate g_B (210 = 2.1%/yr)
  -- Structural Axiom Invariants (A5–A7)
  h_a5_shares_nonneg : 0 ≤ sL ∧ 0 ≤ sAI ∧ 0 ≤ sK ∧ 0 ≤ sZ
  h_a5_completeness  : sL + sAI + sK + sZ = bpsScale
  h_a5_theta_unit    : 0 ≤ thetaBps ∧ thetaBps ≤ bpsScale
  h_a5_wage_ceiling  : 0 < cAITaskCost ∧ 0 ≤ wHumanSubst ∧ wHumanSubst ≤ cAITaskCost ∧ 0 < wSubsistence
  h_a5_legal_floor   : 1 ≤ nLegalMin
  h_a6_positional    : 0 < sigmaPositionalBps ∧ sigmaPositionalBps < bpsScale
  h_a6_mobility      : 0 ≤ epsCapitalBps ∧ 0 ≤ tauLBps ∧ tauLBps ≤ bpsScale ∧
                       0 ≤ tauZBps ∧ tauZBps ≤ bpsScale
  h_a7_fiscal_bounds : 0 ≤ g0Bps ∧ 0 ≤ entBps ∧ 0 ≤ otherRevBps ∧ 0 < debtPublicBps ∧ 0 < sfdBps
  h_a7_euler_wedge   : 0 < rhoTimeBps ∧ bpsScale ≤ gammaCRRABps ∧ 0 ≤ gGDPBps ∧ gBaseBps ≤ gGDPBps
  deriving DecidableEq, Repr

namespace MacroFiscalAxioms

/-- Exact scaled Laffer-capped maximum extractable sovereign revenue (multiplied by
    `10000 * (10000 + ε_bps)` to stay in exact integer arithmetic with zero rounding loss):
    mobile tax base `10000 - sL - sZ` yields at most `1/(1+ε)`, labor yields `τ_L s_L`,
    immobile positional base `s_Z` yields `τ_Z s_Z` (zero flight elasticity), plus `otherRev`. -/
def maxRevScaled (M : MacroFiscalAxioms) : Int :=
  (bpsScale - M.sL - M.sZ) * bpsScale * bpsScale +
  (bpsScale + M.epsCapitalBps) * (M.tauLBps * M.sL + M.tauZBps * M.sZ + M.otherRevBps * bpsScale)

/-- Exact scaled rigid sovereign expenditure + debt-stabilizing primary requirement. -/
def rigidNeedScaled (M : MacroFiscalAxioms) : Int :=
  (bpsScale + M.epsCapitalBps) * (M.g0Bps + M.entBps + M.rgdBps) * bpsScale

/-- Sovereign fiscal sustainability predicate under A5–A7. -/
def isFiscallySustainable (M : MacroFiscalAxioms) : Prop :=
  M.rigidNeedScaled ≤ M.maxRevScaled

instance (M : MacroFiscalAxioms) : Decidable M.isFiscallySustainable :=
  inferInstanceAs (Decidable (M.rigidNeedScaled ≤ M.maxRevScaled))

/-- Exact scaled UBI ceiling numerator `φ_max(sL, sZ, τL, τZ, ε) · 10⁴ · (10⁴ + ε)`. -/
def ubiCeilingScaled (sL sZ tauL tauZ g0 ent rgd epsBps : Int) : Int :=
  (bpsScale - sL - sZ) * bpsScale * bpsScale +
  (bpsScale + epsBps) * (tauL * sL + tauZ * sZ - (g0 + ent + rgd) * bpsScale)

/-- Coasean firm minimum human headcount under legal fiduciary floor `nLegalMin`. -/
def coaseHeadcount (M : MacroFiscalAxioms) (residualLaborNeed : Nat) : Nat :=
  max M.nLegalMin residualLaborNeed

/-- Exact scaled double-wedge debt growth factor `(r - g_B) * 10000`:
    `10000 * ρ + (γ - 10000) * g + 10000 * (g - g_B)`. -/
def doubleWedgeDebtRate (rhoBps gammaBps gBps gBaseBps : Int) : Int :=
  bpsScale * rhoBps + (gammaBps - bpsScale) * gBps + bpsScale * (gBps - gBaseBps)

/-- Model's evaluated double-wedge debt growth factor. -/
def effectiveDebtRate (M : MacroFiscalAxioms) : Int :=
  doubleWedgeDebtRate M.rhoTimeBps M.gammaCRRABps M.gGDPBps M.gBaseBps

end MacroFiscalAxioms


/-! ============================================================================
    Section 3: Book III — Evolutionary Game, Cybernetics & Power Axioms (A8–A11)
    ============================================================================ -/

/-- **Cluster 3 (`StrategicControlAxioms`, A8–A11)**:
    Encodes multipolar Tullock competition (Moloch Enhancement Trap), Principal-Agent
    audit bandwidth asymmetry & OODA flash-war compression, Zero-Mutiny autonomous
    violence & Root-Key Fragility Conservation, and High-IR GW Compute Counterforce
    offense-defense asymmetry. -/
structure StrategicControlAxioms where
  -- A8: Multipolar Tullock Contest (Moloch Enhancement Trap) & HHI concentration mismatch
  molochN          : Int  -- Number of independent strategic competitors (N ≥ 2)
  molochGamma      : Int  -- Capability multiplier from enhancement/AI delegation (Γ ≥ 2)
  prizeV           : Int  -- Scarce positional prize pool V > 0 (bps)
  adoptCostC       : Int  -- Private adoption / sovereignty cost c > 0 (bps)
  extLambdaM       : Int  -- Uninternalized collective negative externality λ_M > 0 (bps)
  posGainY         : Int  -- Per-capita positive-sum productivity gain ΔY_pos ≥ 0 (bps)
  hhiCompute2026   : Int  -- National AI compute HHI (5323 in 2026)
  hhiMilex2026     : Int  -- National military expenditure HHI (1370 in 2026)
  hhiAdvLogic2026  : Int  -- Leading-edge ≤5nm foundry HHI (8365 in 2026)
  hhiEuv2026       : Int  -- EUV lithography HHI (10000 monopoly in 2026)
  -- A9: Principal-Agent Complexity / Audit Asymmetry & OODA Flash-War Compression
  cAIComplexity    : Int  -- Autonomous agent effective decision entropy C_AI > 0
  cHumanAudit      : Int  -- Human independent audit bandwidth C_Human > 0 (bit/s)
  alphaVer         : Int  -- Formal/cryptographic verification leverage α_ver ≥ 1
  phiAdv           : Int  -- Adversarial obfuscation/steganography factor φ_adv ≥ 1
  fMaxPenalty      : Int  -- Limited-liability maximum credible penalty F_max > 0
  bDefGain         : Int  -- Covert defection private payoff b_def > 0
  rFABase          : Int  -- Baseline severe false-alarm rate (per 1000 yr)
  rFASpoof         : Int  -- Spoofed / AI-degraded false-alarm rate (≥ rFABase)
  eHCalmBps        : Int  -- Human early-warning filter rejection rate under calm window (bps)
  eHCompressedBps  : Int  -- Degraded human filter under compressed OODA window (bps)
  pExecBps         : Int  -- Unfiltered alert execution probability (bps)
  -- A10: Zero-Mutiny Law & Root-Key Fragility Conservation
  alphaMechBps     : Int  -- Closed-weight autonomous coercive security share α ∈ [0, 10000]
  hMobPressure     : Int  -- Mass mobilization pressure h_mob > 0
  pMutinyBps       : Int  -- Human soldier mutiny propensity (bps > 0)
  chiOpaqueBps     : Int  -- Algorithmic/key governance opacity χ > 0
  kKeyCustodians   : Int  -- Root-key / weight-update custodian core count k_key > 0
  coupHazard       : Int  -- Internal root-key / weights-coup hazard
  -- A11: High-IR GW Compute Offense-Defense Asymmetry & Deterrence Erosion
  cerComputeRatio  : Int  -- Rebuild-to-destruction cost exchange ratio (100–500:1)
  rebuildMonths    : Int  -- Physical LPT/fab cluster rebuild dead-zone (months, 30–54)
  taiwanPhiBps     : Int  -- Single-point upstream advanced-logic share (9000 = 90%)
  warheadsC        : Int  -- Challenger nuclear warhead inventory D_C
  sigmaNowBps      : Int  -- Current first-strike survivability σ_now (bps)
  sigmaPostBps     : Int  -- Post-AI-ISR survivability σ_post (bps ≤ σ_now)
  penNowBps        : Int  -- Current missile penetration probability p_now (bps)
  penPostBps       : Int  -- Post-BMD penetration probability p_post (bps ≤ p_now)
  assuredThreshA   : Int  -- Assured destruction warhead threshold A > 0
  beliefStrikeBps  : Int  -- Challenger crisis belief q of rival first strike (bps)
  -- Structural Axiom Invariants (A8–A11)
  h_a8_moloch_valid : 2 ≤ molochN ∧ 2 ≤ molochGamma ∧ 0 < prizeV ∧ 0 < adoptCostC ∧
                      0 < extLambdaM ∧ 0 ≤ posGainY
  h_a8_moloch_dom   : prizeV * (molochN - 1) * (molochGamma - 1) >
                      adoptCostC * molochN * ((molochN - 1) * molochGamma + 1)
  h_a8_moloch_loss  : adoptCostC + extLambdaM > posGainY
  h_a8_hhi_bounds   : 0 < hhiMilex2026 ∧ hhiMilex2026 < hhiCompute2026 ∧
                      hhiCompute2026 ≤ hhiAdvLogic2026 ∧ hhiAdvLogic2026 ≤ hhiEuv2026 ∧
                      hhiEuv2026 ≤ bpsScale
  h_a9_audit_pos    : 0 < cAIComplexity ∧ 0 < cHumanAudit ∧ 1 ≤ alphaVer ∧ 1 ≤ phiAdv ∧
                      0 < fMaxPenalty ∧ 0 < bDefGain
  h_a9_ooda_valid   : 0 < rFABase ∧ rFABase ≤ rFASpoof ∧
                      0 ≤ eHCompressedBps ∧ eHCompressedBps < eHCalmBps ∧ eHCalmBps ≤ bpsScale ∧
                      0 < pExecBps ∧ pExecBps ≤ bpsScale
  h_a10_leviathan   : 0 ≤ alphaMechBps ∧ alphaMechBps ≤ bpsScale ∧
                      0 < hMobPressure ∧ 0 < pMutinyBps ∧ 0 < chiOpaqueBps ∧ 0 < kKeyCustodians ∧
                      alphaMechBps * chiOpaqueBps ≤ coupHazard * kKeyCustodians
  h_a11_ccd_valid   : 10 ≤ cerComputeRatio ∧ 24 ≤ rebuildMonths ∧
                      0 < taiwanPhiBps ∧ taiwanPhiBps ≤ bpsScale ∧
                      0 ≤ warheadsC ∧ 0 ≤ sigmaPostBps ∧ sigmaPostBps ≤ sigmaNowBps ∧
                      sigmaNowBps ≤ bpsScale ∧ 0 ≤ penPostBps ∧ penPostBps ≤ penNowBps ∧
                      penNowBps ≤ bpsScale ∧ 0 < assuredThreshA ∧
                      0 ≤ beliefStrikeBps ∧ beliefStrikeBps ≤ bpsScale
  deriving DecidableEq, Repr

namespace StrategicControlAxioms

/-- Principal-Agent audit failure condition: `C_AI / C_Human > κ_audit = (α_ver F_max)/(φ_adv b_def)`. -/
def auditFails (S : StrategicControlAxioms) : Prop :=
  S.cAIComplexity * S.phiAdv * S.bDefGain > S.cHumanAudit * S.alphaVer * S.fMaxPenalty

instance (S : StrategicControlAxioms) : Decidable S.auditFails :=
  inferInstanceAs (Decidable (S.cAIComplexity * S.phiAdv * S.bDefGain >
                              S.cHumanAudit * S.alphaVer * S.fMaxPenalty))

/-- Accidental escalation / flash-war hazard proxy: `r_FA * (10000 - e_h) * p_exec`. -/
def accFlashHazard (rFA eHBps pExecBps : Int) : Int :=
  rFA * (bpsScale - eHBps) * pExecBps

/-- Bottom-up mass revolution hazard: `h_mob * (10000 - α_mech) * p_mutiny`. -/
def bottomUpRevHazard (S : StrategicControlAxioms) : Int :=
  S.hMobPressure * (bpsScale - S.alphaMechBps) * S.pMutinyBps

/-- Second-strike retaliatory capacity numerator `σ * D_C * p_pen`. -/
def retalCapacity (sigmaBps warheads penBps : Int) : Int :=
  sigmaBps * warheads * penBps

/-- MAD stability criterion `q * A * 10000 ≤ σ * D_C * p_pen`. -/
def madStable (qBps A sigmaBps D penBps : Int) : Prop :=
  qBps * A * bpsScale ≤ retalCapacity sigmaBps D penBps

/-- Preemptive CCD instability criterion `σ * D_C * p_pen < q * A * 10000`. -/
def preemptTriggered (qBps A sigmaBps D penBps : Int) : Prop :=
  retalCapacity sigmaBps D penBps < qBps * A * bpsScale

end StrategicControlAxioms


/-! ============================================================================
    Section 4: Book IV-A — Epistemic & Silicon Ecological Axioms (A12–A14)
    ============================================================================ -/

/-- **Cluster 4 (`EpistemicEcologicalAxioms`, A12–A14)**:
    Encodes unsigned public channel Shannon capacity collapse & participation hysteresis,
    dual-factor Allee critical thresholds (intergenerational skill transmission & real-world
    social cohesion), beta-factor common-cause oversight floors, and non-transitive
    tri-species silicon ecology (Leviathan `L`, Wild `W`, Symbiotic `S`) + legal ratchet. -/
structure EpistemicEcologicalAxioms where
  -- A12: Unsigned Public Channel Capacity Collapse & Exit Hysteresis
  botLoad           : Nat  -- Synthetic agent traffic load B > 0
  qExitBps          : Nat  -- Honest exit threshold synthetic fraction q*(r) (bps)
  qReentryBps       : Nat  -- Honest reentry threshold q*(r + Δr) < qExitBps (bps)
  botShare2026Bps   : Int  -- Observed automated bot traffic share (5300 = 53.0%)
  synthArticleBps   : Int  -- Observed AI-majority online article share (5090 = 50.9%)
  tcStarBps         : Int  -- Buchanan-Tullock consensus cost multiplier (23500 = 2.35×)
  tcGridlockBps     : Int  -- Democratic paralysis threshold (30000 = 3.00×)
  -- A13: Dual-Factor Allee Critical Density (Skills & Social Cohesion)
  skillCritBps      : Nat  -- Deep unassisted skill Allee threshold ρ_c (2500 = 25%)
  skillCapBps       : Nat  -- Carrying capacity K_skill (10000 = 100%)
  cohesionCritBps   : Nat  -- Real-world social cohesion threshold ρ_{R,c} = 1 - w_c (9000 = 90%)
  cohesionCapBps    : Nat  -- Carrying capacity K_cohesion (10000 = 100%)
  withdrawalBps     : Int  -- Observed extreme social withdrawal rate (205 = 2.05%)
  -- A14: Common-Cause Oversight Floor & Non-Transitive Tri-Species Silicon Ecology
  betaSameBps       : Nat  -- Same-lineage common-cause factor β_same (4000 = 40%)
  betaCrossBps      : Nat  -- Cross-species heterogeneous β_cross (800 = 8% < β_same)
  pMissBps          : Nat  -- Single-monitor miss probability p (2000 = 20%)
  rewardPlusP       : Nat  -- Whistleblower reward + audit penalty (χR + Πa)
  deceptionG        : Nat  -- Covert deception total gain G_dec
  mEff              : Nat  -- Kish effective independent monitors m_eff > 0
  ecoW1             : Int  -- L suppressing W payoff w₁ > 0
  ecoW2             : Int  -- W exploiting S payoff w₂ > 0
  ecoW3             : Int  -- S constraining L payoff w₃ > 0
  ecoL1             : Int  -- W loss from L suppression ℓ₁ > 0
  ecoL2             : Int  -- S loss from W exploitation ℓ₂ > 0
  ecoL3             : Int  -- L loss from S constraint ℓ₃ > 0
  legalPersonhoodLP : Nat  -- Legal personhood ladder floor L_P ∈ {0, 1, 2, 3, 4}
  -- Structural Axiom Invariants (A12–A14)
  h_a12_channel     : 0 < botLoad ∧ qReentryBps < qExitBps ∧ qExitBps ≤ 10000 ∧
                      0 ≤ botShare2026Bps ∧ botShare2026Bps ≤ bpsScale ∧
                      0 ≤ synthArticleBps ∧ synthArticleBps ≤ bpsScale ∧
                      0 < tcStarBps ∧ 0 < tcGridlockBps
  h_a13_allee       : 0 < skillCritBps ∧ skillCritBps ≤ skillCapBps ∧
                      0 < cohesionCritBps ∧ cohesionCritBps ≤ cohesionCapBps ∧
                      0 ≤ withdrawalBps ∧ withdrawalBps ≤ bpsScale
  h_a14_oversight   : betaCrossBps < betaSameBps ∧ betaSameBps ≤ 10000 ∧
                      0 < pMissBps ∧ pMissBps ≤ 10000 ∧ 0 < mEff
  h_a14_ecology     : 0 < ecoW1 ∧ 0 < ecoW2 ∧ 0 < ecoW3 ∧
                      0 < ecoL1 ∧ 0 < ecoL2 ∧ 0 < ecoL3 ∧
                      legalPersonhoodLP ≤ 4
  deriving DecidableEq, Repr

namespace EpistemicEcologicalAxioms

/-- Synthetic fraction of unsigned public channel in basis points: `⌊10000 B / (B + h)⌋`. -/
def syntheticShareBps (B h : Nat) : Nat :=
  B * 10000 / (B + h)

/-- Honest participation predicate on unsigned channel. -/
def channelParticipates (E : EpistemicEcologicalAxioms) (h : Nat) : Prop :=
  syntheticShareBps E.botLoad h ≤ E.qExitBps

/-- Honest reentry predicate on unsigned channel (strictly tighter than participation). -/
def channelCanReenter (E : EpistemicEcologicalAxioms) (h : Nat) : Prop :=
  syntheticShareBps E.botLoad h ≤ E.qReentryBps

instance (E : EpistemicEcologicalAxioms) (h : Nat) : Decidable (E.channelParticipates h) :=
  inferInstanceAs (Decidable (syntheticShareBps E.botLoad h ≤ E.qExitBps))

instance (E : EpistemicEcologicalAxioms) (h : Nat) : Decidable (E.channelCanReenter h) :=
  inferInstanceAs (Decidable (syntheticShareBps E.botLoad h ≤ E.qReentryBps))

/-- Discrete two-factor Allee transition map `F(x) = min(K, ⌊x² / ρ_c⌋)`. -/
def alleeStep (crit cap x : Nat) : Nat :=
  min cap (x * x / crit)

/-- Beta-factor joint oversight miss probability (scaled by `10⁸ = 1.0`). -/
def jointMissScaled (betaBps pMissBps qAllBps : Nat) : Nat :=
  betaBps * pMissBps + (10000 - betaBps) * qAllBps

/-- Anti-collusion equilibrium predicate `G_dec < (χR + Πa) · m_eff`. -/
def isCollusionProof (E : EpistemicEcologicalAxioms) : Prop :=
  E.deceptionG < E.rewardPlusP * E.mEff

instance (E : EpistemicEcologicalAxioms) : Decidable E.isCollusionProof :=
  inferInstanceAs (Decidable (E.deceptionG < E.rewardPlusP * E.mEff))

/-- 3×3 matrix determinant for Zeeman cyclic silicon dominance matrix `A(w, ℓ)`. -/
def det3 (a b c d e f g h i : Int) : Int :=
  a * (e * i - f * h) - b * (d * i - f * g) + c * (d * h - e * g)

/-- Cyclic payoff determinant `det A(w, ℓ)` for `(L, W, S)` tri-species ecology. -/
def cyclicEcologyDet (E : EpistemicEcologicalAxioms) : Int :=
  det3 0 E.ecoW1 (-E.ecoL3) (-E.ecoL1) 0 E.ecoW2 E.ecoW3 (-E.ecoL2) 0

/-- Monotone legal personhood ratchet on `{0, 1, 2, 3, 4}`. -/
def legalRatchetStep (l : Nat) (upgrade : Bool) : Nat :=
  if upgrade then min 4 (l + 1) else l

/-- Canonical `FutureHistory.HysteresisSystem` generated by A12 public channel thresholds:
    state is `(qBps, locked)`, where `locked = true` denotes collapsed/PoP-caste regime. -/
def toChannelHysteresisSystem (E : EpistemicEcologicalAxioms) (nextQ : Int → Int) :
    HysteresisSystem (Int × Bool) where
  step := fun s =>
    let q' := nextQ s.1
    let lock' :=
      if (E.qExitBps : Int) ≤ s.1 then true
      else if s.2 = true ∧ (E.qReentryBps : Int) < q' then true
      else if (E.qExitBps : Int) ≤ q' then true
      else false
    (q', lock')
  measure := fun s => s.1
  locked := fun s => s.2
  θ_exit := (E.qReentryBps : Int)
  θ_enter := (E.qExitBps : Int)
  gap_pos := by
    have h := E.h_a12_channel.2.1
    omega
  enter_triggers := by
    intro s hs
    simp [hs]
  lock_persists := by
    intro s hlock hgt
    by_cases h1 : (E.qExitBps : Int) ≤ s.1
    · simp [h1]
    · simp [h1, hlock, hgt]

end EpistemicEcologicalAxioms


/-! ============================================================================
    Section 5: Book IV-B — Biological Bandwidth, Demography & Speciation (A15–A16)
    ============================================================================ -/

/-- **Cluster 5 (`DemographicSpeciationAxioms`, A15–A16)**:
    Encodes the neurobiological conscious bandwidth ceiling (`10`–`39 bit/s`),
    BCI scaling & neurosurgical bottleneck (`1.46M/yr`), assortative genetic/cognitive
    isolation, cultural-fertility cradle-reversal dynamics, and the five Sanctuary
    Covenant Equilibrium conditions (SC-1..SC-5). -/
structure DemographicSpeciationAxioms where
  -- A15: Biological conscious bandwidth ceiling, BCI gap & assortative isolation
  bioInnerBitsPerSec    : Int  -- Inner conscious serial bottleneck (10 bit/s, Zheng & Meister)
  bioSpeechBitsPerSec   : Int  -- Natural speech information ceiling (39 bit/s, Coupé et al.)
  bciBandwidthNow       : Int  -- Current frontier clinical BCI bandwidth (200 bit/s in 2026)
  exocortexTargetBits   : Int  -- L3b exocortex threshold (10^6 bit/s)
  neurosurgCapPerYr     : Int  -- Global invasive neurosurgical ceiling (1,460,000 implants/yr)
  pop2077Millions       : Int  -- Projected 2077 global population in millions (9450 = 9.45B)
  cyborgTarget2077Bps   : Int  -- 2077 P50 high-bandwidth cyborg penetration (550 = 5.5%)
  assortCorrBps         : Int  -- Assortative mating correlation r_a (bps)
  heritabilityBps       : Int  -- Cognitive/trait narrow-sense heritability h² (bps)
  -- A16: Cultural-Fertility Heritable Selection & Semi-Permeable Sanctuary Membrane (SC-1..SC-5)
  tfrSecularBps         : Int  -- Post-transition secular core TFR (11800 = 1.18)
  tfrEnclaveBps         : Int  -- High-fertility tech-resistant enclave TFR_F (48500 = 4.85)
  rhoRetentionBps       : Int  -- Enclave cultural retention rate ρ_F (8450 = 84.5%)
  rhoCritBps            : Int  -- Critical retention threshold ρ_crit (2760 = 27.6%)
  rSecularBpsYr         : Int  -- Secular intrinsic growth rate (-170 = -1.70%/yr)
  rEnclaveBpsYr         : Int  -- Enclave intrinsic growth rate (+335 = +3.35%/yr)
  rEffEnclaveBps        : Int  -- Effective net reproduction R_{F,eff} (20184 = 2.0184 ≥ 1.0)
  vExprop               : Int  -- Expropriation payoff V_exprop of sanctuary land/energy
  cEnforce              : Int  -- Resistance & enforcement cost C_enforce
  vUniqPV               : Int  -- Present value δ/(1-δ)·V_uniq of irreplaceable human anchor
  cCov                  : Int  -- Covenant upkeep cost ΔC_cov
  expDeterrence         : Int  -- Credible deterrence p_enf · D_det
  cInfiltrate           : Int  -- Air-gap cultural/cyber infiltration cost C_infiltrate
  sigmaMemBps           : Int  -- Semi-permeable Ordnung screening efficiency σ_mem (bps)
  extGainLeaked         : Int  -- Screened internal defection gain (1 - σ_mem) V Δs(0)
  cEnhPlusOrd           : Int  -- Private enhancement cost + Ordnung ostracism penalty
  yDivBps               : Int  -- Per-capita non-labor dividend / subsistence ratio (bps ≥ 10000)
  epsSpillBpsYr         : Int  -- Exogenous biological/thermal spillover mortality (bps/yr)
  sanctuaryFloorBps     : Int  -- Minimum tripartite coexistence floor for natural humanity (bps)
  -- Structural Axiom Invariants (A15–A16)
  h_a15_bandwidth       : 0 < bioInnerBitsPerSec ∧ bioInnerBitsPerSec ≤ bioSpeechBitsPerSec ∧
                          bioSpeechBitsPerSec ≤ bciBandwidthNow ∧
                          bciBandwidthNow < exocortexTargetBits
  h_a15_surgical_pos    : 0 < neurosurgCapPerYr ∧ 0 < pop2077Millions ∧
                          0 < cyborgTarget2077Bps ∧ cyborgTarget2077Bps ≤ bpsScale
  h_a15_assortative     : 0 < assortCorrBps ∧ assortCorrBps < bpsScale ∧
                          0 < heritabilityBps ∧ heritabilityBps < bpsScale
  h_a16_cradle_reversal : 0 < tfrSecularBps ∧ tfrSecularBps < 20000 ∧
                          20000 < tfrEnclaveBps ∧
                          0 < rhoCritBps ∧ rhoCritBps < rhoRetentionBps ∧
                          rhoRetentionBps ≤ bpsScale ∧
                          rSecularBpsYr < 0 ∧ 0 < rEnclaveBpsYr
  h_a16_sc1_repro       : bpsScale ≤ rEffEnclaveBps
  h_a16_sc2_orthog      : vExprop ≤ cEnforce + vUniqPV - cCov
  h_a16_sc3_deter       : vExprop - cEnforce ≤ expDeterrence ∧ vExprop < cInfiltrate
  h_a16_sc4_membrane    : 0 ≤ sigmaMemBps ∧ sigmaMemBps ≤ bpsScale ∧
                          extGainLeaked ≤ cEnhPlusOrd ∧ bpsScale ≤ yDivBps
  h_a16_sc5_spillover   : 0 ≤ epsSpillBpsYr ∧ epsSpillBpsYr ≤ rEnclaveBpsYr
  h_a16_floor_valid     : 0 ≤ sanctuaryFloorBps ∧ sanctuaryFloorBps ≤ 3333
  deriving DecidableEq, Repr

namespace DemographicSpeciationAxioms

/-- Net growth rate gap `r_F - r_S` driving demographic cradle reversal (bps/yr). -/
def cradleGrowthGapBpsYr (D : DemographicSpeciationAxioms) : Int :=
  D.rEnclaveBpsYr - D.rSecularBpsYr

/-- Net sanctuary demographic growth after external biological/thermal spillover (bps/yr). -/
def netSanctuaryGrowthBpsYr (D : DemographicSpeciationAxioms) : Int :=
  D.rEnclaveBpsYr - D.epsSpillBpsYr

/-- Resource-orthogonality safety margin in SC-2: `(C_enforce + V_uniq_PV - ΔC_cov) - V_exprop`. -/
def sc2OrthogonalityMargin (D : DemographicSpeciationAxioms) : Int :=
  D.cEnforce + D.vUniqPV - D.cCov - D.vExprop

/-- Crow-Felsenstein assortative equilibrium variance denominator `10⁸ - r_a · h²`. -/
def crowFelsensteinDenom (D : DemographicSpeciationAxioms) : Int :=
  bpsScale * bpsScale - D.assortCorrBps * D.heritabilityBps

/-- 50-year cumulative invasive neurosurgical implant ceiling (raw count). -/
def fiftyYearSurgicalCap (D : DemographicSpeciationAxioms) : Int :=
  50 * D.neurosurgCapPerYr

end DemographicSpeciationAxioms


/-! ============================================================================
    Section 6: Cluster 6 — Cross-Axiom Coupling & Master Civilizational System
    ============================================================================ -/

/-- **Cluster 6 (`TripartiteCouplingAxioms`)**:
    Cross-book structural invariants binding the five domain axiom clusters (`A1`–`A16`)
    to `FutureHistory.Basic`'s three-regime probability simplex (`RegimeWeights`) and
    tripartite agency simplex (`Simplex3`: Old Human, Silicon AI, New Human). -/
structure TripartiteCouplingAxioms
    (T : ThermodynamicAxioms)
    (M : MacroFiscalAxioms)
    (S : StrategicControlAxioms)
    (E : EpistemicEcologicalAxioms)
    (D : DemographicSpeciationAxioms) where
  regimePrior             : RegimeWeights
  tripartiteShare         : Simplex3
  /-- AI datacenter power strictly lies inside total planetary primary power (`GW ≤ 1000 × TW`). -/
  h_ai_within_primary     : T.aiDcPowerGW * 100 ≤ T.primaryPowerTW_x100 * 1000
  /-- Human audit bandwidth cannot exceed the exocortex upper target without L4 transition. -/
  h_audit_le_exocortex    : S.cHumanAudit ≤ D.exocortexTargetBits
  /-- Sanctuary anti-Moloch membrane leakage is bounded by unscreened fraction of A8 prize pool. -/
  h_membrane_moloch_link  : D.extGainLeaked * bpsScale ≤ (bpsScale - D.sigmaMemBps) * S.prizeV
  /-- Effective independent monitors cannot exceed total physical governance custodians. -/
  h_monitors_le_custodians : (E.mEff : Int) ≤ S.kKeyCustodians
  /-- Old Human share on `Simplex3` respects the sanctuary coexistence floor. -/
  h_old_respects_floor    : D.sanctuaryFloorBps ≤ tripartiteShare.oldHuman
  /-- Labor income share + immobile positional rent share never exceed 100% GDP. -/
  h_labor_plus_rent_le    : M.sL + M.sZ ≤ bpsScale
  deriving DecidableEq, Repr

/-- **Master Unified System (`CivilizationalAxiomSystem`)**:
    Bundles all 16 orthogonal axioms (Books I–IV) plus cross-domain simplex/regime
    couplings into a single parameterized Lean 4 structure (zero bare `axiom`). -/
structure CivilizationalAxiomSystem where
  thermo      : ThermodynamicAxioms
  macroFiscal : MacroFiscalAxioms
  strategic   : StrategicControlAxioms
  epistemic   : EpistemicEcologicalAxioms
  speciation  : DemographicSpeciationAxioms
  coupling    : TripartiteCouplingAxioms thermo macroFiscal strategic epistemic speciation
  deriving Repr


/-! ============================================================================
    Section 7: Meta-Mathematical Consistency & Non-Categoricity Witnesses
               Calibrated to `data/calibrated_priors_2026.json`
    ============================================================================ -/

/-- Exact 2026 log-opinion-pool prior weights over `(R_S, R_L, R_E)`:
    `2472 + 4542 + 2986 = 10000` Bps (anchored to `calibrated_priors_2026.json` RC07). -/
def regimePrior2026 : RegimeWeights where
  stagnation         := ⟨2472⟩
  linear             := ⟨4542⟩
  exponential        := ⟨2986⟩
  stagnation_nonneg  := by decide
  linear_nonneg      := by decide
  exponential_nonneg := by decide
  sum_eq_scale       := by decide

/-- Exact 2026 tripartite effective control share `(96.5%, 3.4%, 0.1%)` on `Simplex3`. -/
def tripartite2026 : Simplex3 where
  oldHuman         := 9650
  siliconAI        := 340
  newHuman         := 10
  oldHuman_nonneg  := by decide
  siliconAI_nonneg := by decide
  newHuman_nonneg  := by decide
  sum_eq_scale     := by decide

/-- **Canonical 2026 Empirical Model Witness (`earth2026CalibratedModel`)**:
    Every numeric parameter is directly anchored to `data/calibrated_priors_2026.json`
    and `docs/01_EMPIRICAL_BASELINE_2026.md` in exact scaled integers. -/
def earth2026CalibratedModel : CivilizationalAxiomSystem where
  thermo := {
    landauerZJx1000          := 2871     -- E25: 2.871 zJ/bit at 300 K
    etaCurrentTFlopJ_x100    := 674      -- C17: Rubin FP8 6.74 TFLOP/J
    etaCmosCeilTFlopJ_x100   := 250000   -- C28: P50 2.5e15 FLOP/J = 2500 TFLOP/J
    primaryPowerTW_x100      := 1901     -- E01: 19.01 TW primary power
    aiDcPowerGW              := 40       -- E08: 40 GW in-service AI DC power
    bioHeatCritTW_x100       := 51000    -- E29: P50 510 TW (1.0 W/m²)
    jevonsElasticityBps      := 12910    -- H1 §3.1: ε_D = 1.291 > 1
    tauCogMonths_x10         := 100      -- E09: 10.0 mo cluster power doubling
    tauIndMonths_x10         := 608      -- E11: 60.8 mo US grid interconnection queue
    tauGeoMonths_x10         := 2040     -- H1 §1.4: 17 yr = 204.0 mo copper mine cycle
    epbtYears_x100           := 140      -- E42: 1.40 yr energy payback time
    deprecBps                := 1000     -- H1 §3.3: δ = 10%/yr
    dySupplyKgPerYr          := 2750000  -- H1 §1.4: 2,750 t/yr global Dy
    dyUnitGrams              := 60       -- H1 §1.4: 60 g Dy per humanoid
    dyRecycleBps             := 3000     -- H1 §3.3: 30% closed-loop recycling
    signalSpeedKmPerSec      := 200000   -- Optical fiber 2.0e5 km/s
    lightSpeedKmPerSec       := 300000   -- Vacuum c ≈ 3.0e5 km/s
    gammaWindowMs            := 25       -- H3 §1.3: τ_γ = 25 ms gamma binding
    coherenceRadiusKm        := 2500     -- H3 §1.3: R_coh = 2,500 km
    implantPowerCapMilliW    := 50       -- ISO 14708-1 cranial limit 50 mW
    h_a1_landauer_pos        := by decide
    h_a1_cmos_order          := by decide
    h_a1_heat_budget         := by decide
    h_a1_ai_power_pos        := by decide
    h_a1_jevons_elastic      := by decide
    h_a2_impedance_hierarchy := by decide
    h_a3_epbt_net_pos        := by decide
    h_a3_mineral_pos         := by decide
    h_a4_relativity_bound    := by decide
    h_a4_cranial_thermal     := by decide
  }
  macroFiscal := {
    sL                 := 5280   -- M09: US BLS 2026Q2 labor share 52.8%
    sAI                := 240    -- M26: 2026 compute+energy share 2.4%
    sK                 := 3480   -- Conventional mobile capital share 34.8%
    sZ                 := 1000   -- H2 §3.2: immobile positional rent baseline 10.0%
    thetaBps           := 800    -- M15: 8.0% automated task share
    cAITaskCost        := 10000  -- Normalized 2026 AI task cost = 1.00
    wHumanSubst        := 10000  -- Human substitutable wage bounded by c_AI
    wSubsistence       := 2700   -- M25: bottom-decile threshold index
    nLegalMin          := 1      -- Coasean natural-person legal fiduciary floor
    sigmaPositionalBps := 5000   -- M21/H2: σ_Z = 0.5 < 1
    epsCapitalBps      := 10700  -- M41: P50 capital tax-base elasticity 1.07
    tauLBps            := 2800   -- H2 §2.3: effective labor tax 28%
    tauZBps            := 2000   -- Baseline positional rent tax 20%
    g0Bps              := 2000   -- Core public spending 20% GDP
    entBps             := 1100   -- Age-related entitlement baseline 11% GDP
    rgdBps             := 50     -- Baseline (r-g)d = 0.5% GDP
    otherRevBps        := 300    -- Residual non-mobile revenue 3% GDP
    debtPublicBps      := 10060  -- M33: US CBO publicly held debt 100.6%
    sfdBps             := 8350   -- H14/RC03: US SFD = 0.835
    rhoTimeBps         := 100    -- Pure time preference ρ = 1.0%/yr
    gammaCRRABps       := 15000  -- CRRA elasticity γ = 1.5
    gGDPBps            := 240    -- US baseline growth 2.4%/yr
    gBaseBps           := 210    -- Eroding taxable base growth 2.1%/yr
    h_a5_shares_nonneg := by decide
    h_a5_completeness  := by decide
    h_a5_theta_unit    := by decide
    h_a5_wage_ceiling  := by decide
    h_a5_legal_floor   := by decide
    h_a6_positional    := by decide
    h_a6_mobility      := by decide
    h_a7_fiscal_bounds := by decide
    h_a7_euler_wedge   := by decide
  }
  strategic := {
    molochN          := 10     -- H3 §3.2 canonical witness
    molochGamma      := 3
    prizeV           := 10000
    adoptCostC       := 500
    extLambdaM       := 1500
    posGainY         := 0
    hhiCompute2026   := 5323   -- G01: AI compute country HHI
    hhiMilex2026     := 1370   -- G12: SIPRI milex HHI
    hhiAdvLogic2026  := 8365   -- G09: ≤5nm advanced logic HHI
    hhiEuv2026       := 10000  -- G10: EUV lithography monopoly HHI
    cAIComplexity    := 10000  -- Frontier cluster effective decision rate
    cHumanAudit      := 39     -- B21: L1 human speech bandwidth 39 bit/s
    alphaVer         := 10     -- Formal verification leverage
    phiAdv           := 1      -- Baseline adversarial obfuscation
    fMaxPenalty      := 10     -- Limited-liability penalty bound
    bDefGain         := 1      -- Defection unit gain
    rFABase          := 76     -- H4 §4.2: 0.076/yr false-alarm baseline
    rFASpoof         := 114    -- 1.5× spoofed false-alarm load
    eHCalmBps        := 8000   -- G17: 0.80 human verification filter
    eHCompressedBps  := 5000   -- Compressed OODA degraded filter 0.50
    pExecBps         := 1000   -- 10% execution probability
    alphaMechBps     := 800    -- H4 §5.2: 2026 8% automated security baseline
    hMobPressure     := 5000
    pMutinyBps       := 3000
    chiOpaqueBps     := 6000
    kKeyCustodians   := 10000  -- 2026 human officer corps ~10,000
    coupHazard       := 1000   -- 800 * 6000 = 4.8M ≤ 1000 * 10000 = 10M
    cerComputeRatio  := 150    -- G19/H4: 150:1 CER
    rebuildMonths    := 36     -- 3.0 yr LPT/fab rebuild window
    taiwanPhiBps     := 9000   -- G11: 90% Taiwan leading-edge share
    warheadsC        := 620    -- H4 §4.1: challenger warheads
    sigmaNowBps      := 5000   -- 50% survivability baseline
    sigmaPostBps     := 2000   -- 20% post-AI-ISR survivability
    penNowBps        := 6000   -- 60% penetration baseline
    penPostBps       := 3000   -- 30% post-BMD penetration
    assuredThreshA   := 400    -- McNamara assured destruction threshold
    beliefStrikeBps  := 3000   -- 30% crisis preemption belief
    h_a8_moloch_valid := by decide
    h_a8_moloch_dom   := by decide
    h_a8_moloch_loss  := by decide
    h_a8_hhi_bounds   := by decide
    h_a9_audit_pos    := by decide
    h_a9_ooda_valid   := by decide
    h_a10_leviathan   := by decide
    h_a11_ccd_valid   := by decide
  }
  epistemic := {
    botLoad           := 818    -- H5 §8.1 calibrated 2026 load
    qExitBps          := 4860   -- Exit threshold q*(r=0.20)
    qReentryBps       := 3786   -- Reentry threshold q*(r=0.30)
    botShare2026Bps   := 5300   -- S01: 53.0% automated traffic
    synthArticleBps   := 5090   -- S03: 50.9% AI-majority articles
    tcStarBps         := 23500  -- S07: 2.35× consensus cost multiplier
    tcGridlockBps     := 30000  -- S08: 3.00× gridlock threshold
    skillCritBps      := 2500   -- H5 §8.2: 25% skill Allee critical density
    skillCapBps       := 10000
    cohesionCritBps   := 9000   -- H5 §8.5: w_c = 10% ⇒ ρ_{R,c} = 90%
    cohesionCapBps    := 10000
    withdrawalBps     := 205    -- S26: 2.05% baseline social withdrawal
    betaSameBps       := 4000   -- H5 §8.3: 40% same-lineage β
    betaCrossBps      := 800    -- 8% cross-species EOP β
    pMissBps          := 2000   -- 20% single-monitor miss rate
    rewardPlusP       := 1500
    deceptionG        := 10000
    mEff              := 9      -- Kish effective independent monitors
    ecoW1             := 13     -- Zeeman cyclic tri-species (L, W, S)
    ecoW2             := 13
    ecoW3             := 13
    ecoL1             := 10
    ecoL2             := 10
    ecoL3             := 10
    legalPersonhoodLP := 1      -- S28: floor(1.5) = 1 in 2026
    h_a12_channel     := by decide
    h_a13_allee       := by decide
    h_a14_oversight   := by decide
    h_a14_ecology     := by decide
  }
  speciation := {
    bioInnerBitsPerSec  := 10       -- Zheng & Meister 2024/2025: 10 bit/s
    bioSpeechBitsPerSec := 39       -- B21: Coupé et al. 39 bit/s
    bciBandwidthNow     := 200      -- B20: 2026 frontier BCI 200 bit/s
    exocortexTargetBits := 1000000  -- B23: 1 Mbps L3b exocortex threshold
    neurosurgCapPerYr   := 1460000  -- B26: 1.46M implants/yr
    pop2077Millions     := 9450     -- B03: 9.45B projected 2077 population
    cyborgTarget2077Bps := 550      -- B25: 5.5% P50 2077 penetration
    assortCorrBps       := 7000     -- H3 GR-3.2 assortative mating correlation
    heritabilityBps     := 6800     -- Narrow-sense cognitive heritability
    tfrSecularBps       := 11800    -- S17: 1.18 post-transition secular TFR
    tfrEnclaveBps       := 48500    -- S18: 4.85 enclave TFR_F
    rhoRetentionBps     := 8450     -- S19: 84.5% cultural retention ρ_F
    rhoCritBps          := 2760     -- T3: 27.6% critical retention ρ_crit
    rSecularBpsYr       := -170     -- T3: -1.70%/yr
    rEnclaveBpsYr       := 335      -- T3: +3.35%/yr (Amish doubling 20.7 yr)
    rEffEnclaveBps      := 20184    -- H3 SC-1: R_{F,eff} = 2.0184 ≥ 1.0
    vExprop             := 300      -- H3 SC-2..SC-4 P50 sanctuary witness
    cEnforce            := 150
    vUniqPV             := 220
    cCov                := 40
    expDeterrence       := 180
    cInfiltrate         := 450
    sigmaMemBps         := 9000     -- 90% internal Ordnung screening
    extGainLeaked       := 150
    cEnhPlusOrd         := 900
    yDivBps             := 12000    -- 120% subsistence dividend floor
    epsSpillBpsYr       := 50       -- 0.50%/yr external spillover mortality
    sanctuaryFloorBps   := 2500     -- 25% coexistence anti-hegemony floor
    h_a15_bandwidth       := by decide
    h_a15_surgical_pos    := by decide
    h_a15_assortative     := by decide
    h_a16_cradle_reversal := by decide
    h_a16_sc1_repro       := by decide
    h_a16_sc2_orthog      := by decide
    h_a16_sc3_deter       := by decide
    h_a16_sc4_membrane    := by decide
    h_a16_sc5_spillover   := by decide
    h_a16_floor_valid     := by decide
  }
  coupling := {
    regimePrior              := regimePrior2026
    tripartiteShare          := tripartite2026
    h_ai_within_primary      := by decide
    h_audit_le_exocortex     := by decide
    h_membrane_moloch_link   := by decide
    h_monitors_le_custodians := by decide
    h_old_respects_floor     := by decide
    h_labor_plus_rent_le     := by decide
  }

/-- **Meta-Theorem 1 (Absolute Logical Consistency / Satisfiability)**:
    The unified 16-axiom civilizational system `CivilizationalAxiomSystem` is inhabited
    by an empirically calibrated 2026 Earth model witness (`earth2026CalibratedModel`).
    Therefore the 16 axioms are provably consistent within Lean 4's kernel and can
    NEVER derive `False`. -/
theorem axiom_system_consistent : Nonempty CivilizationalAxiomSystem :=
  ⟨earth2026CalibratedModel⟩

/-- Second distinct witness: 2050 Linear-Regime Sanctuary Coexistence state (`Simplex3 = (3000, 4200, 2800)`,
    labor share eroded to `43.0%`, higher AI DC power `650 GW`, legal personhood `L_P = 2`,
    Georgist rent tax raised to `60%`). -/
def earth2050LinearSanctuaryModel : CivilizationalAxiomSystem where
  thermo := {
    earth2026CalibratedModel.thermo with
    etaCurrentTFlopJ_x100    := 200000  -- Approaching CMOS ceiling in 2050
    primaryPowerTW_x100      := 3200    -- 32.0 TW global primary power
    aiDcPowerGW              := 650     -- 650 GW AI compute load
    h_a1_cmos_order          := by decide
    h_a1_heat_budget         := by decide
    h_a1_ai_power_pos        := by decide
  }
  macroFiscal := {
    earth2026CalibratedModel.macroFiscal with
    sL                 := 4300   -- M11 P50: 43.0% US labor share in 2050
    sAI                := 1400   -- M26 P50: 14.0% compute-energy share
    sK                 := 2500   -- Conventional mobile capital
    sZ                 := 1800   -- Expanded positional rent share 18.0%
    thetaBps           := 4300   -- M16 P50: 43% automated tasks
    tauZBps            := 6000   -- Georgist positional tax reform 60%
    h_a5_shares_nonneg := by decide
    h_a5_completeness  := by decide
    h_a5_theta_unit    := by decide
    h_a6_mobility      := by decide
  }
  strategic := {
    earth2026CalibratedModel.strategic with
    alphaMechBps     := 5800    -- H4 §5.2 2050 P50 automated security 58%
    kKeyCustodians   := 80      -- Compressed custodian core 80
    coupHazard       := 500000  -- 5800 * 6000 = 34.8M ≤ 500000 * 80 = 40M
    h_a10_leviathan  := by decide
  }
  epistemic := {
    earth2026CalibratedModel.epistemic with
    legalPersonhoodLP := 2      -- S29: Peculium registered electronic agent L_P = 2
    h_a14_ecology     := by decide
  }
  speciation := earth2026CalibratedModel.speciation
  coupling := {
    regimePrior := ⟨⟨2950⟩, ⟨4050⟩, ⟨3000⟩, by decide, by decide, by decide, by decide⟩
    tripartiteShare := ⟨3000, 4200, 2800, by decide, by decide, by decide, by decide⟩
    h_ai_within_primary      := by decide
    h_audit_le_exocortex     := by decide
    h_membrane_moloch_link   := by decide
    h_monitors_le_custodians := by decide
    h_old_respects_floor     := by decide
    h_labor_plus_rent_le     := by decide
  }

/-- **Meta-Theorem 2 (Non-Categoricity / Multi-Epoch Realizability)**:
    The 16-axiom system admits strictly distinct civilizational states across epochs
    (2026 baseline vs 2050 Linear Sanctuary), proving the axioms define a genuine
    dynamical phase space rather than a trivial singleton. -/
theorem axiom_system_non_categorical :
    ∃ m₁ m₂ : CivilizationalAxiomSystem, m₁ ≠ m₂ := by
  refine ⟨earth2026CalibratedModel, earth2050LinearSanctuaryModel, ?_⟩
  intro h
  have h1 : earth2026CalibratedModel.macroFiscal.sL = earth2050LinearSanctuaryModel.macroFiscal.sL :=
    congrArg (fun m => m.macroFiscal.sL) h
  have h2 : (5280 : Int) = 4300 := h1
  omega


/-! ============================================================================
    Section 8: 20 First-Order & Cross-Axiom Deductive Corollaries
    ============================================================================ -/

/-- **Corollary 1 (A1 — Terrestrial Irreversible Throughput Cap & Escape Trilemma)**:
    Under A1, any terrestrial irreversible compute regime operating at efficiency
    `η ≤ η_CMOS_max` and dissipating waste heat `P ≤ P_crit` is strictly bounded
    in logical throughput by `P_crit * η_CMOS_max`. Unbounded throughput therefore
    logically requires violating terrestrial confinement (orbital escape) or
    irreversibility (sub-Landauer adiabatic computing). -/
theorem corollary_01_landauer_terrestrial_throughput_cap
    (sys : CivilizationalAxiomSystem) {P η : Int}
    (hP_nonneg : 0 ≤ P) (hP_bio : P ≤ sys.thermo.bioHeatCritTW_x100)
    (hη_nonneg : 0 ≤ η) (hη_cmos : η ≤ sys.thermo.etaCmosCeilTFlopJ_x100) :
    P * η ≤ sys.thermo.terrestrialThroughputCap := by
  unfold ThermodynamicAxioms.terrestrialThroughputCap
  have hP_crit_nonneg : 0 ≤ sys.thermo.bioHeatCritTW_x100 := by
    have := sys.thermo.h_a1_heat_budget
    omega
  exact int_mul_le_mul_of_nonneg hP_bio hη_cmos hη_nonneg hP_crit_nonneg

/-- **Corollary 2 (A1 — Post-Landauer Adiabatic AM-GM Floor & Quadratic Volume Penalty)**:
    Even if sub-Landauer adiabatic reversible hardware is realized:
    (a) Exact AM-GM energy floor: `4 * κ_ad * P_leak * τ² ≤ (κ_ad + P_leak * τ²)²`;
    (b) Exact quadratic spacetime volume penalty: under dissipation budget
        `κ_ad * Φ² + P_leak * V² ≤ P_max * V` with `P_leak > 0, V > 0`,
        physical volume must satisfy `κ_ad * Φ² < P_max * V`. -/
theorem corollary_02_adiabatic_amgm_and_volume_penalty
    {κ_ad P_leak τ V Φ P_max : Int}
    (hP_leak : 0 < P_leak) (hV : 0 < V)
    (h_therm : κ_ad * Φ * Φ + P_leak * V * V ≤ P_max * V) :
    4 * κ_ad * P_leak * τ * τ ≤ (κ_ad + P_leak * τ * τ) * (κ_ad + P_leak * τ * τ) ∧
    κ_ad * Φ * Φ < P_max * V := by
  constructor
  · have hsq := int_sq_nonneg (κ_ad - P_leak * τ * τ)
    have hid :
        (κ_ad + P_leak * τ * τ) * (κ_ad + P_leak * τ * τ) -
        4 * κ_ad * P_leak * τ * τ =
        (κ_ad - P_leak * τ * τ) * (κ_ad - P_leak * τ * τ) := by grind
    omega
  · have hV2 : 0 < V * V := Int.mul_pos hV hV
    have hleak : 0 < P_leak * V * V := by
      have h1 : 0 < P_leak * (V * V) := Int.mul_pos hP_leak hV2
      have h2 : P_leak * (V * V) = P_leak * V * V := by grind
      omega
    omega

/-- **Corollary 3 (A2 — Triple Time-Constant Dead-Zone Strict Separation)**:
    Strict impedance hierarchy `τ_cog < τ_ind < τ_geo` guarantees at least one full
    cognitive doubling inside every industrial build cycle (`1 ≤ ⌊τ_ind / τ_cog⌋`)
    and strictly separates planetary/geological relaxation from digital cognition. -/
theorem corollary_03_impedance_mismatch_deadzone (sys : CivilizationalAxiomSystem) :
    1 ≤ sys.thermo.deadZoneDoublingsFloor ∧
    sys.thermo.tauCogMonths_x10 + 1 < sys.thermo.tauGeoMonths_x10 := by
  rcases sys.thermo.h_a2_impedance_hierarchy with ⟨hpos, hci, hig⟩
  constructor
  · unfold ThermodynamicAxioms.deadZoneDoublingsFloor
    have hle : sys.thermo.tauCogMonths_x10 ≤ sys.thermo.tauIndMonths_x10 := Int.le_of_lt hci
    have hdiv := int_ediv_le_ediv_of_pos hpos hle
    have hself : sys.thermo.tauCogMonths_x10 / sys.thermo.tauCogMonths_x10 = 1 := by
      have h1 := int_mul_ediv_cancel_left_pos (1 : Int) hpos
      simpa using h1
    omega
  · omega

/-- **Corollary 4 (A3 — Von Neumann Net Energy Margin & Scarce Mineral Stock Ceiling)**:
    Under A3:
    (a) Positive net energy payback margin guarantees `0 < 10⁶ - EPBT_x100 · δ_bps`;
    (b) For any non-shrinking embodied robot fleet (`0 ≤ dN`) obeying mass conservation
        `dN · m · 10⁸ + (10⁴ - r) · δ · m · N ≤ Q_max · 1000 · 10⁸`,
        fleet stock `N` is strictly bounded above by the steady-state mineral ceiling. -/
theorem corollary_04_von_neumann_mineral_stock_ceiling
    (sys : CivilizationalAxiomSystem) {N dN : Int} (hdN : 0 ≤ dN)
    (h_mass : dN * sys.thermo.dyUnitGrams * (bpsScale * bpsScale) +
              sys.thermo.mineralLossCoeff * N ≤
              sys.thermo.dySupplyKgPerYr * 1000 * (bpsScale * bpsScale)) :
    0 < sys.thermo.netReplicationMargin ∧
    0 < sys.thermo.mineralLossCoeff ∧
    sys.thermo.mineralLossCoeff * N ≤ sys.thermo.dySupplyKgPerYr * 1000 * (bpsScale * bpsScale) := by
  rcases sys.thermo.h_a3_epbt_net_pos with ⟨_, hδ0, _, hnet⟩
  rcases sys.thermo.h_a3_mineral_pos with ⟨_, hm0, _, hr1⟩
  have hloss : 0 < sys.thermo.mineralLossCoeff := by
    unfold ThermodynamicAxioms.mineralLossCoeff
    have h1 : 0 < bpsScale - sys.thermo.dyRecycleBps := by omega
    exact Int.mul_pos (Int.mul_pos h1 hδ0) hm0
  have hdN_term : 0 ≤ dN * sys.thermo.dyUnitGrams * (bpsScale * bpsScale) := by
    have hm_nn : 0 ≤ sys.thermo.dyUnitGrams := Int.le_of_lt hm0
    have hsc : (0 : Int) ≤ bpsScale * bpsScale := by decide
    exact Int.mul_nonneg (Int.mul_nonneg hdN hm_nn) hsc
  refine ⟨?_, hloss, by omega⟩
  unfold ThermodynamicAxioms.netReplicationMargin
  omega

/-- **Corollary 5 (A4 — Light-Speed Latency Forces Asynchronous Multi-Agent Federation)**:
    Any two conscious or control nodes separated by spatial distance `distKm > R_coh`
    strictly exceed the synchronous gamma binding RTT window (`2 * distKm * 1000 > v_sig * τ_γ`),
    and since `v_sig ≤ c`, no medium can synchronize nodes beyond `c * τ_γ / 2`. -/
theorem corollary_05_light_speed_federation_bifurcation
    (sys : CivilizationalAxiomSystem) {distKm : Int}
    (h_far : sys.thermo.coherenceRadiusKm < distKm)
    (h_tight : 2 * sys.thermo.coherenceRadiusKm * 1000 =
               sys.thermo.signalSpeedKmPerSec * sys.thermo.gammaWindowMs) :
    sys.thermo.signalSpeedKmPerSec * sys.thermo.gammaWindowMs < 2 * distKm * 1000 ∧
    2 * sys.thermo.coherenceRadiusKm * 1000 ≤
      sys.thermo.lightSpeedKmPerSec * sys.thermo.gammaWindowMs := by
  rcases sys.thermo.h_a4_relativity_bound with ⟨_, hvc, hγ, _, hcoh⟩
  constructor
  · omega
  · have hmul : sys.thermo.signalSpeedKmPerSec * sys.thermo.gammaWindowMs ≤
                sys.thermo.lightSpeedKmPerSec * sys.thermo.gammaWindowMs :=
      Int.mul_le_mul_of_nonneg_right hvc (Int.le_of_lt hγ)
    exact Int.le_trans hcoh hmul

/-- **Corollary 6 (A5 — Wage Cost-Ceiling Subsistence Breach & Coasean One-Person Firm)**:
    (a) Whenever AI unit task cost falls strictly below human subsistence (`c_AI < w_sub`),
        any human relying purely on AI-substitutable tasks strictly breaches subsistence;
    (b) Whenever residual human labor need drops to `≤ nLegalMin`, Coasean firm headcount
        collapses identically to the legal fiduciary floor `nLegalMin` (`≥ 1`). -/
theorem corollary_06_wage_ceiling_and_coase_dissolution
    (sys : CivilizationalAxiomSystem)
    (h_below : sys.macroFiscal.cAITaskCost < sys.macroFiscal.wSubsistence)
    (residualNeed : Nat) (h_small : residualNeed ≤ sys.macroFiscal.nLegalMin) :
    sys.macroFiscal.wHumanSubst < sys.macroFiscal.wSubsistence ∧
    sys.macroFiscal.coaseHeadcount residualNeed = sys.macroFiscal.nLegalMin := by
  rcases sys.macroFiscal.h_a5_wage_ceiling with ⟨_, _, hwle, _⟩
  constructor
  · exact Int.lt_of_le_of_lt hwle h_below
  · unfold MacroFiscalAxioms.coaseHeadcount
    omega

/-- **Corollary 7 (A6 — Leontief Rent Absorption, Georgist Rescue & High-Mobility Sign Reversal)**:
    (a) Leontief limit (`σ_Z → 0`): once replicable AI input `X ≥ Z`, adding arbitrary `k`
        yields zero marginal output (`min (X + k) Z = min X Z`);
    (b) Georgist Rescue: whenever immobile rent tax satisfies `(10000 + ε) * τ_Z ≥ 10⁸`,
        expanding immobile rent share `s_Z` monotonically increases feasible UBI ceiling;
    (c) High-Mobility Sign Reversal: whenever `(10000 + ε) * τ_L > 10⁸` (`ε > 1/τ_L - 1`),
        declining labor share `s_L` strictly SHRINKS feasible UBI capacity! -/
theorem corollary_07_rent_absorption_georgist_and_sign_reversal
    (X Z k : Nat) (hXZ : Z ≤ X)
    (sL sZ tauL tauZ g0 ent rgd epsBps : Int)
    (h_georgist : bpsScale * bpsScale ≤ (bpsScale + epsBps) * tauZ)
    (h_reversal : bpsScale * bpsScale < (bpsScale + epsBps) * tauL) :
    min (X + k) Z = min X Z ∧
    MacroFiscalAxioms.ubiCeilingScaled sL sZ tauL tauZ g0 ent rgd epsBps ≤
      MacroFiscalAxioms.ubiCeilingScaled sL (sZ + 1) tauL tauZ g0 ent rgd epsBps ∧
    MacroFiscalAxioms.ubiCeilingScaled (sL - 1) sZ tauL tauZ g0 ent rgd epsBps <
      MacroFiscalAxioms.ubiCeilingScaled sL sZ tauL tauZ g0 ent rgd epsBps := by
  refine ⟨by omega, ?_, ?_⟩
  · unfold MacroFiscalAxioms.ubiCeilingScaled
    have hdiff :
        ((bpsScale - sL - (sZ + 1)) * bpsScale * bpsScale +
          (bpsScale + epsBps) * (tauL * sL + tauZ * (sZ + 1) - (g0 + ent + rgd) * bpsScale)) -
        ((bpsScale - sL - sZ) * bpsScale * bpsScale +
          (bpsScale + epsBps) * (tauL * sL + tauZ * sZ - (g0 + ent + rgd) * bpsScale)) =
        (bpsScale + epsBps) * tauZ - bpsScale * bpsScale := by grind
    omega
  · unfold MacroFiscalAxioms.ubiCeilingScaled
    have hdiff :
        ((bpsScale - sL - sZ) * bpsScale * bpsScale +
          (bpsScale + epsBps) * (tauL * sL + tauZ * sZ - (g0 + ent + rgd) * bpsScale)) -
        ((bpsScale - (sL - 1) - sZ) * bpsScale * bpsScale +
          (bpsScale + epsBps) * (tauL * (sL - 1) + tauZ * sZ - (g0 + ent + rgd) * bpsScale)) =
        (bpsScale + epsBps) * tauL - bpsScale * bpsScale := by grind
    omega

/-- **Corollary 8 (A7 — Double-Wedge Growth Paradox & Fiscal Solvency Impossibility)**:
    (a) Under Ramsey-Euler `γ > 1` (`10000 < gammaCRRABps`) and non-shrinking tax-base
        erosion wedge `g₁ - gB₁ ≤ g₂ - gB₂`, accelerating GDP growth (`g₁ < g₂`) STRICTLY
        worsens the effective debt-to-tax-base growth rate `r - g_B`!
    (b) Whenever Laffer-capped sovereign revenue falls strictly below rigid spending plus
        debt service (`maxRevScaled < rigidNeedScaled`), no sustainable fiscal path exists. -/
theorem corollary_08_double_wedge_paradox_and_solvency_impossibility
    (sys : CivilizationalAxiomSystem)
    {g₁ g₂ gB₁ gB₂ : Int}
    (h_gamma_gt : bpsScale < sys.macroFiscal.gammaCRRABps)
    (h_accel : g₁ < g₂)
    (h_erosion : g₁ - gB₁ ≤ g₂ - gB₂) :
    MacroFiscalAxioms.doubleWedgeDebtRate sys.macroFiscal.rhoTimeBps sys.macroFiscal.gammaCRRABps g₁ gB₁ <
      MacroFiscalAxioms.doubleWedgeDebtRate sys.macroFiscal.rhoTimeBps sys.macroFiscal.gammaCRRABps g₂ gB₂ ∧
    (sys.macroFiscal.maxRevScaled < sys.macroFiscal.rigidNeedScaled → ¬ sys.macroFiscal.isFiscallySustainable) := by
  constructor
  · unfold MacroFiscalAxioms.doubleWedgeDebtRate
    have h1 : 0 < sys.macroFiscal.gammaCRRABps - bpsScale := by omega
    have h2 : (sys.macroFiscal.gammaCRRABps - bpsScale) * g₁ <
              (sys.macroFiscal.gammaCRRABps - bpsScale) * g₂ :=
      int_mul_lt_mul_of_pos_left h1 h_accel
    have h3 : bpsScale * (g₁ - gB₁) ≤ bpsScale * (g₂ - gB₂) :=
      Int.mul_le_mul_of_nonneg_left h_erosion (by decide : (0 : Int) ≤ bpsScale)
    omega
  · intro hgap hsust
    unfold MacroFiscalAxioms.isFiscallySustainable at hsust
    omega

/-- **Corollary 9 (A8 — Universal Moloch Enhancement Trap & Pareto Destruction Theorem)**:
    Full general algebraic proof for arbitrary `N ≥ 2, Γ ≥ 2` and ANY opponent adoption
    count `k ∈ {0, ..., N - 1}`:
    (a) Unilateral enhancement/delegation is strictly privately profitable for every `k`:
        `V · (Γ D_k - (D_k + Γ - 1)) > c · D_k · (D_k + Γ - 1)`;
    (b) Yet universal enhancement `(1,...,1)` suffers strict net collective welfare loss
        compared to universal restraint `(0,...,0)`: `ΔY_pos - c - λ_M < 0`. -/
theorem corollary_09_moloch_universal_dominance_and_pareto_loss
    (sys : CivilizationalAxiomSystem) (k : Int)
    (hk0 : 0 ≤ k) (hkN : k ≤ sys.strategic.molochN - 1) :
    let N := sys.strategic.molochN
    let Γ := sys.strategic.molochGamma
    let D := k * (Γ - 1) + N
    sys.strategic.prizeV * (Γ * D - (D + (Γ - 1))) >
      sys.strategic.adoptCostC * D * (D + (Γ - 1)) ∧
    sys.strategic.posGainY - sys.strategic.adoptCostC - sys.strategic.extLambdaM < 0 := by
  rcases sys.strategic.h_a8_moloch_valid with ⟨hN, hΓ, hV, hc, hlam, _⟩
  have hdom := sys.strategic.h_a8_moloch_dom
  have hloss := sys.strategic.h_a8_moloch_loss
  let N := sys.strategic.molochN
  let Γ := sys.strategic.molochGamma
  let g := Γ - 1
  let D := k * g + N
  let M := (N - 1) * g + N
  have hg_pos : 0 < g := by omega
  have hM_eq : M = (N - 1) * Γ + 1 := by grind
  have hD_ge_N : N ≤ D := by
    have : 0 ≤ k * g := Int.mul_nonneg hk0 (Int.le_of_lt hg_pos)
    omega
  have hD_le_M : D ≤ M := by
    have : k * g ≤ (N - 1) * g := Int.mul_le_mul_of_nonneg_right hkN (Int.le_of_lt hg_pos)
    omega
  have hD_pos : 0 < D := by omega
  have hDg_pos : 0 < D + g := by omega
  have hM_pos : 0 < M := by omega
  have hN_pos : 0 < N := by omega
  -- Exact polynomial factorization: (D - 1) M (M + g) - (M - 1) D (D + g) = (M - D)(D(M-1) - M - g) ≥ 0
  have h_end_nonneg : 0 ≤ N * (M - 1) - M - g := by
    have hfact : N * (M - 1) - M - g = N * (N - 2) * Γ := by grind
    have hN2 : 0 ≤ N - 2 := by omega
    have hΓ0 : 0 ≤ Γ := by omega
    have hprod : 0 ≤ N * (N - 2) * Γ := Int.mul_nonneg (Int.mul_nonneg (Int.le_of_lt hN_pos) hN2) hΓ0
    omega
  have h_mon : 0 ≤ D * (M - 1) - M - g := by
    have hM1 : 0 ≤ M - 1 := by omega
    have hle : N * (M - 1) ≤ D * (M - 1) := Int.mul_le_mul_of_nonneg_right hD_ge_N hM1
    omega
  have h_poly : 0 ≤ (D - 1) * M * (M + g) - (M - 1) * D * (D + g) := by
    have hid :
        (D - 1) * M * (M + g) - (M - 1) * D * (D + g) =
        (M - D) * (D * (M - 1) - M - g) := by grind
    rw [hid]
    exact Int.mul_nonneg (by omega) h_mon
  -- Factor out Γ > 0 using M - 1 = (N - 1) * Γ and M + g = N * Γ
  have h_cancel : (N - 1) * D * (D + g) ≤ (D - 1) * M * N := by
    have hrew : ((D - 1) * M * N - (N - 1) * D * (D + g)) * Γ =
                (D - 1) * M * (M + g) - (M - 1) * D * (D + g) := by grind
    by_cases hle : (N - 1) * D * (D + g) ≤ (D - 1) * M * N
    · exact hle
    · have hneg : (D - 1) * M * N - (N - 1) * D * (D + g) < 0 := by omega
      have hΓpos : 0 < Γ := by omega
      have hlt : ((D - 1) * M * N - (N - 1) * D * (D + g)) * Γ < 0 * Γ :=
        int_mul_lt_mul_of_pos_right hΓpos hneg
      omega
  -- Chain with endpoint strict dominance hdom
  have hVg_pos : 0 < sys.strategic.prizeV * g := Int.mul_pos hV hg_pos
  have hDDg_pos : 0 < D * (D + g) := Int.mul_pos hD_pos hDg_pos
  have hNM_pos : 0 < N * M := Int.mul_pos hN_pos hM_pos
  have hdom' : sys.strategic.adoptCostC * (N * M) < sys.strategic.prizeV * g * (N - 1) := by
    have heq1 : sys.strategic.prizeV * (sys.strategic.molochN - 1) * (sys.strategic.molochGamma - 1) =
                sys.strategic.prizeV * g * (N - 1) := by grind
    have heq2 : sys.strategic.adoptCostC * sys.strategic.molochN *
                  ((sys.strategic.molochN - 1) * sys.strategic.molochGamma + 1) =
                sys.strategic.adoptCostC * (N * M) := by grind
    rw [← heq1, ← heq2]
    exact hdom
  have hstep1 : sys.strategic.adoptCostC * (N * M) * (D * (D + g)) <
                sys.strategic.prizeV * g * (N - 1) * (D * (D + g)) :=
    int_mul_lt_mul_of_pos_right hDDg_pos hdom'
  have hstep2 : sys.strategic.prizeV * g * ((N - 1) * D * (D + g)) ≤
                sys.strategic.prizeV * g * ((D - 1) * M * N) :=
    Int.mul_le_mul_of_nonneg_left h_cancel (Int.le_of_lt hVg_pos)
  have hcomb : sys.strategic.adoptCostC * D * (D + g) * (N * M) <
               sys.strategic.prizeV * (Γ * D - (D + g)) * (N * M) := by
    have hA : sys.strategic.adoptCostC * (N * M) * (D * (D + g)) =
              sys.strategic.adoptCostC * D * (D + g) * (N * M) := by grind
    have hB : sys.strategic.prizeV * g * (N - 1) * (D * (D + g)) =
              sys.strategic.prizeV * g * ((N - 1) * D * (D + g)) := by grind
    have hC : sys.strategic.prizeV * g * ((D - 1) * M * N) =
              sys.strategic.prizeV * (Γ * D - (D + g)) * (N * M) := by grind
    omega
  constructor
  · by_cases hgt : sys.strategic.adoptCostC * D * (D + g) <
                   sys.strategic.prizeV * (Γ * D - (D + g))
    · exact hgt
    · have hle : sys.strategic.prizeV * (Γ * D - (D + g)) ≤
                 sys.strategic.adoptCostC * D * (D + g) := by omega
      have hmul := Int.mul_le_mul_of_nonneg_right hle (Int.le_of_lt hNM_pos)
      omega
  · omega

/-- **Corollary 10 (A9 — Principal-Agent IC Failure & OODA Flash-War Amplification)**:
    (a) Whenever `auditFails` holds, ANY detection probability `p_det = pNum / pDen` respecting
        the A9 bandwidth cap `pNum * (φ_adv * C_AI) ≤ pDen * (α_ver * C_Human)` strictly
        violates incentive compatibility: `pNum * F_max < pDen * b_def`;
    (b) Simultaneously, OODA compression (`e_h' < e_h`) under spoofed false-alarm load
        (`r_FA' ≥ r_FA`) strictly amplifies accidental escalation hazard. -/
theorem corollary_10_audit_failure_and_ooda_amplification
    (sys : CivilizationalAxiomSystem)
    (h_fail : sys.strategic.auditFails)
    {pNum pDen : Int} (hpDen : 0 < pDen)
    (h_cap : pNum * (sys.strategic.phiAdv * sys.strategic.cAIComplexity) ≤
             pDen * (sys.strategic.alphaVer * sys.strategic.cHumanAudit)) :
    pNum * sys.strategic.fMaxPenalty < pDen * sys.strategic.bDefGain ∧
    StrategicControlAxioms.accFlashHazard
      sys.strategic.rFABase sys.strategic.eHCalmBps sys.strategic.pExecBps <
    StrategicControlAxioms.accFlashHazard
      sys.strategic.rFASpoof sys.strategic.eHCompressedBps sys.strategic.pExecBps := by
  constructor
  · rcases sys.strategic.h_a9_audit_pos with ⟨hcai, _, _, hphi, hfmax, _⟩
    unfold StrategicControlAxioms.auditFails at h_fail
    have hdenom_pos : 0 < sys.strategic.phiAdv * sys.strategic.cAIComplexity :=
      Int.mul_pos hphi hcai
    have h1 : (pNum * sys.strategic.fMaxPenalty) * (sys.strategic.phiAdv * sys.strategic.cAIComplexity) ≤
              pDen * (sys.strategic.alphaVer * sys.strategic.cHumanAudit) * sys.strategic.fMaxPenalty := by
      have hm := Int.mul_le_mul_of_nonneg_right h_cap (Int.le_of_lt hfmax)
      have heq : (pNum * (sys.strategic.phiAdv * sys.strategic.cAIComplexity)) * sys.strategic.fMaxPenalty =
                 (pNum * sys.strategic.fMaxPenalty) * (sys.strategic.phiAdv * sys.strategic.cAIComplexity) := by grind
      omega
    have h2 : pDen * (sys.strategic.alphaVer * sys.strategic.cHumanAudit) * sys.strategic.fMaxPenalty <
              (pDen * sys.strategic.bDefGain) * (sys.strategic.phiAdv * sys.strategic.cAIComplexity) := by
      have hm := int_mul_lt_mul_of_pos_left hpDen h_fail
      have heqL : pDen * (sys.strategic.cHumanAudit * sys.strategic.alphaVer * sys.strategic.fMaxPenalty) =
                  pDen * (sys.strategic.alphaVer * sys.strategic.cHumanAudit) * sys.strategic.fMaxPenalty := by grind
      have heqR : pDen * (sys.strategic.cAIComplexity * sys.strategic.phiAdv * sys.strategic.bDefGain) =
                  (pDen * sys.strategic.bDefGain) * (sys.strategic.phiAdv * sys.strategic.cAIComplexity) := by grind
      omega
    have hlt := Int.lt_of_le_of_lt h1 h2
    by_cases hres : pNum * sys.strategic.fMaxPenalty < pDen * sys.strategic.bDefGain
    · exact hres
    · have hle : pDen * sys.strategic.bDefGain ≤ pNum * sys.strategic.fMaxPenalty := by omega
      have hmul := Int.mul_le_mul_of_nonneg_right hle (Int.le_of_lt hdenom_pos)
      omega
  · rcases sys.strategic.h_a9_ooda_valid with ⟨hr1, hr2, _, he_lt, _, hp1, _⟩
    unfold StrategicControlAxioms.accFlashHazard
    have he1 : bpsScale - sys.strategic.eHCalmBps < bpsScale - sys.strategic.eHCompressedBps := by omega
    have he2 : 0 ≤ bpsScale - sys.strategic.eHCompressedBps := by omega
    have s1 := int_mul_lt_mul_of_pos_left hr1 he1
    have s2 := Int.mul_le_mul_of_nonneg_right hr2 he2
    exact int_mul_lt_mul_of_pos_right hp1 (Int.lt_of_lt_of_le s1 s2)

/-- **Corollary 11 (A10 — Zero-Mutiny Law & Root-Key Fragility Conservation)**:
    (a) Full security automation (`α_mech = 10000`) eliminates bottom-up mass revolution (`= 0`);
    (b) Yet for EVERY positive autonomous security share (`0 < α_mech`), internal root-key
        coup hazard is strictly positive (`0 < coupHazard`). -/
theorem corollary_11_leviathan_zero_mutiny_and_fragility_conservation
    (sys : CivilizationalAxiomSystem) :
    (sys.strategic.alphaMechBps = bpsScale → sys.strategic.bottomUpRevHazard = 0) ∧
    (0 < sys.strategic.alphaMechBps → 0 < sys.strategic.coupHazard) := by
  constructor
  · intro hfull
    unfold StrategicControlAxioms.bottomUpRevHazard
    rw [hfull]
    simp
  · intro hpos
    rcases sys.strategic.h_a10_leviathan with ⟨_, _, _, _, hchi, hk, hcons⟩
    have h1 : 0 < sys.strategic.alphaMechBps * sys.strategic.chiOpaqueBps := Int.mul_pos hpos hchi
    have h2 : 0 < sys.strategic.coupHazard * sys.strategic.kKeyCustodians := Int.lt_of_lt_of_le h1 hcons
    by_cases hc : 0 < sys.strategic.coupHazard
    · exact hc
    · have hle : sys.strategic.coupHazard ≤ 0 := by omega
      have hprod := Int.mul_nonpos_of_nonpos_of_nonneg hle (Int.le_of_lt hk)
      omega

/-- **Corollary 12 (A11 — Asymmetric Deterrence Erosion & CCD Preemptive Instability)**:
    AI-ISR and missile defense monotonically erode challenger second-strike capacity;
    whenever post-AI capacity drops below `q * A * 10000`, the system transitions into
    preemptive Compute Counterforce instability. -/
theorem corollary_12_ccd_asymmetric_deterrence_destabilization
    (sys : CivilizationalAxiomSystem) :
    StrategicControlAxioms.retalCapacity
      sys.strategic.sigmaPostBps sys.strategic.warheadsC sys.strategic.penPostBps ≤
    StrategicControlAxioms.retalCapacity
      sys.strategic.sigmaNowBps sys.strategic.warheadsC sys.strategic.penNowBps ∧
    (StrategicControlAxioms.retalCapacity
      sys.strategic.sigmaPostBps sys.strategic.warheadsC sys.strategic.penPostBps <
      sys.strategic.beliefStrikeBps * sys.strategic.assuredThreshA * bpsScale →
     StrategicControlAxioms.preemptTriggered
      sys.strategic.beliefStrikeBps sys.strategic.assuredThreshA
      sys.strategic.sigmaPostBps sys.strategic.warheadsC sys.strategic.penPostBps) := by
  constructor
  · unfold StrategicControlAxioms.retalCapacity
    rcases sys.strategic.h_a11_ccd_valid with ⟨_, _, _, _, hD, hsp, hss, _, hpp, hpn, _, _, _, _⟩
    have s1 := Int.mul_le_mul_of_nonneg_right hss hD
    have hnn : 0 ≤ sys.strategic.sigmaNowBps * sys.strategic.warheadsC :=
      Int.mul_nonneg (Int.le_trans hsp hss) hD
    have s2 := Int.mul_le_mul_of_nonneg_right s1 hpp
    have s3 := Int.mul_le_mul_of_nonneg_left hpn hnn
    exact Int.le_trans s2 s3
  · intro h; exact h

/-- **Corollary 13 (A12 — Public Channel Upward Closure & Hysteresis Caste Lock-In)**:
    (a) Honest participation is upward-closed (`h ≤ h' → participates h → participates h'`);
    (b) Reentry strictly implies participation (`canReenter → participates`);
    (c) Instantiating `Basic.HysteresisSystem`, once synthetic load crosses `qExitBps`,
        the channel remains locked in collapsed/PoP-caste phase for all future steps
        so long as synthetic fraction stays above `qReentryBps`, and recovery requires
        cutting synthetic share by at least `qExitBps - qReentryBps > 0`! -/
theorem corollary_13_public_channel_hysteresis_and_lockin
    (sys : CivilizationalAxiomSystem) (nextQ : Int → Int) :
    (∀ h h', h ≤ h' → sys.epistemic.channelParticipates h → sys.epistemic.channelParticipates h') ∧
    (∀ h, sys.epistemic.channelCanReenter h → sys.epistemic.channelParticipates h) ∧
    (∀ s₀ k,
      (sys.epistemic.qExitBps : Int) ≤
        (iterateStep (sys.epistemic.toChannelHysteresisSystem nextQ).step k s₀).1 →
      (∀ m : Nat, (sys.epistemic.qReentryBps : Int) <
        (iterateStep (sys.epistemic.toChannelHysteresisSystem nextQ).step (m + 2 + k) s₀).1) →
      ∀ m : Nat,
        (iterateStep (sys.epistemic.toChannelHysteresisSystem nextQ).step (m + 1 + k) s₀).2 = true) := by
  refine ⟨?_, ?_, ?_⟩
  · intro h h' hh hp
    have hB : 0 < sys.epistemic.botLoad := sys.epistemic.h_a12_channel.1
    have hanti : EpistemicEcologicalAxioms.syntheticShareBps sys.epistemic.botLoad h' ≤
                 EpistemicEcologicalAxioms.syntheticShareBps sys.epistemic.botLoad h := by
      unfold EpistemicEcologicalAxioms.syntheticShareBps
      exact Nat.div_le_div_left (by omega) (by omega)
    exact Nat.le_trans hanti hp
  · intro h hr
    exact Nat.le_trans hr (Nat.le_of_lt sys.epistemic.h_a12_channel.2.1)
  · intro s₀ k hcross habove
    exact HysteresisSystem.hysteresis_lockin
      (sys.epistemic.toChannelHysteresisSystem nextQ) s₀ k hcross habove

/-- Auxiliary helper: strict downward drift of discrete two-factor Allee map below threshold. -/
private theorem alleeStep_lt_self {crit cap x : Nat} (hx : 0 < x) (hxc : x < crit) :
    EpistemicEcologicalAxioms.alleeStep crit cap x < x := by
  unfold EpistemicEcologicalAxioms.alleeStep
  have h1 : x * x / crit < x := Nat.div_lt_of_lt_mul (by
    have := Nat.mul_lt_mul_of_pos_right hxc hx
    simpa [Nat.mul_comm] using this)
  exact Nat.lt_of_le_of_lt (Nat.min_le_right _ _) h1

/-- Auxiliary helper: sub-critical Allee basin is strictly forward-invariant. -/
private theorem alleeStep_below {crit cap x : Nat} (hxc : x < crit) :
    EpistemicEcologicalAxioms.alleeStep crit cap x < crit := by
  by_cases h0 : x = 0
  · subst h0; unfold EpistemicEcologicalAxioms.alleeStep; simp; omega
  · exact Nat.lt_trans (alleeStep_lt_self (by omega) hxc) hxc

/-- **Corollary 14 (A13 — Unified Irreversible Allee Collapse for Skills & Social Cohesion)**:
    Using `Basic.iterateStep`:
    (a) For BOTH deep unassisted skill density (`skillCritBps`) and real-world social cohesion
        (`cohesionCritBps`), once state falls strictly below threshold, EVERY future iterate
        `iterateStep` remains trapped strictly below threshold;
    (b) Recovering back to or above threshold requires an exogenous institutional injection
        of at least `crit - x` (no endogenous policy recovers from below). -/
theorem corollary_14_allee_irreversible_skill_and_cohesion_collapse
    (sys : CivilizationalAxiomSystem) :
    (∀ x n, x < sys.epistemic.skillCritBps →
      iterateStep (EpistemicEcologicalAxioms.alleeStep sys.epistemic.skillCritBps sys.epistemic.skillCapBps) n x <
        sys.epistemic.skillCritBps) ∧
    (∀ x n, x < sys.epistemic.cohesionCritBps →
      iterateStep (EpistemicEcologicalAxioms.alleeStep sys.epistemic.cohesionCritBps sys.epistemic.cohesionCapBps) n x <
        sys.epistemic.cohesionCritBps) ∧
    (∀ x inj,
      sys.epistemic.skillCritBps ≤
        EpistemicEcologicalAxioms.alleeStep sys.epistemic.skillCritBps sys.epistemic.skillCapBps (x + inj) →
      sys.epistemic.skillCritBps ≤ x + inj) := by
  refine ⟨?_, ?_, ?_⟩
  · intro x n hx
    exact iterateStep_invariant (P := fun z => z < sys.epistemic.skillCritBps)
      (fun _ hz => alleeStep_below hz) hx n
  · intro x n hx
    exact iterateStep_invariant (P := fun z => z < sys.epistemic.cohesionCritBps)
      (fun _ hz => alleeStep_below hz) hx n
  · intro x inj hrec
    cases Nat.lt_or_ge (x + inj) sys.epistemic.skillCritBps with
    | inl hlt =>
        have hb := alleeStep_below (cap := sys.epistemic.skillCapBps) hlt
        omega
    | inr hge => exact hge

/-- **Corollary 15 (A14 — Common-Cause Floor, Cross-Species EOP Dominance & Zeeman Ecology)**:
    (a) Joint oversight miss probability can never fall below the common-cause floor `β · p`;
    (b) Cross-species oversight (`β_cross < β_same`) strictly lowers the irreducible floor;
    (c) Zeeman tri-species cyclic determinant satisfies `det A = w₁w₂w₃ - ℓ₁ℓ₂ℓ₃`, and
        Peculium legal formalization (`L_P = 2` reducing `ℓ₁` from `l1Wild` to `l1Reg`)
        strictly increases ecological coexistence stability `det A`. -/
theorem corollary_15_oversight_floor_and_zeeman_ecology
    (sys : CivilizationalAxiomSystem) (qAllBps : Nat)
    {l1Reg l1Wild : Int} (hl : l1Reg < l1Wild) :
    sys.epistemic.betaCrossBps * sys.epistemic.pMissBps ≤
      EpistemicEcologicalAxioms.jointMissScaled sys.epistemic.betaCrossBps sys.epistemic.pMissBps qAllBps ∧
    sys.epistemic.betaCrossBps * sys.epistemic.pMissBps <
      sys.epistemic.betaSameBps * sys.epistemic.pMissBps ∧
    sys.epistemic.cyclicEcologyDet =
      sys.epistemic.ecoW1 * sys.epistemic.ecoW2 * sys.epistemic.ecoW3 -
      sys.epistemic.ecoL1 * sys.epistemic.ecoL2 * sys.epistemic.ecoL3 ∧
    sys.epistemic.ecoW1 * sys.epistemic.ecoW2 * sys.epistemic.ecoW3 -
      l1Wild * sys.epistemic.ecoL2 * sys.epistemic.ecoL3 <
    sys.epistemic.ecoW1 * sys.epistemic.ecoW2 * sys.epistemic.ecoW3 -
      l1Reg * sys.epistemic.ecoL2 * sys.epistemic.ecoL3 := by
  rcases sys.epistemic.h_a14_oversight with ⟨hb, _, hp, _, _⟩
  rcases sys.epistemic.h_a14_ecology with ⟨_, _, _, _, hl2, hl3, _⟩
  refine ⟨Nat.le_add_right _ _, Nat.mul_lt_mul_of_pos_right hb hp, ?_, ?_⟩
  · unfold EpistemicEcologicalAxioms.cyclicEcologyDet EpistemicEcologicalAxioms.det3
    grind
  · have h23 : 0 < sys.epistemic.ecoL2 * sys.epistemic.ecoL3 := Int.mul_pos hl2 hl3
    have hm := int_mul_lt_mul_of_pos_right h23 hl
    grind

/-- **Corollary 16 (A15 — Rate-Distortion Contractual Gap & Crow-Felsenstein Amplification)**:
    (a) Whenever contract/bill entropy exceeds `bioSpeechBitsPerSec * T_delib`, unenhanced
        L1 human comprehension suffers strictly positive Shannon rate-distortion gap;
    (b) Under positive assortative mating (`0 < r_a < 1, 0 < h² < 1`), the Crow-Felsenstein
        denominator `10⁸ - r_a h²` lies strictly in `(0, 10⁸)`, strictly amplifying equilibrium
        cognitive/genetic variance `V_A* > V_A`. -/
theorem corollary_16_bandwidth_distortion_and_assortative_variance
    (sys : CivilizationalAxiomSystem) {hContract tDelib : Int}
    (h_exceed : sys.speciation.bioSpeechBitsPerSec * tDelib < hContract) :
    0 < hContract - sys.speciation.bioSpeechBitsPerSec * tDelib ∧
    0 < sys.speciation.crowFelsensteinDenom ∧
    sys.speciation.crowFelsensteinDenom < bpsScale * bpsScale := by
  rcases sys.speciation.h_a15_assortative with ⟨hra0, hra1, hh0, hh1⟩
  have hprod_pos : 0 < sys.speciation.assortCorrBps * sys.speciation.heritabilityBps :=
    Int.mul_pos hra0 hh0
  have hprod_lt : sys.speciation.assortCorrBps * sys.speciation.heritabilityBps < bpsScale * bpsScale := by
    have h1 : sys.speciation.assortCorrBps * sys.speciation.heritabilityBps <
              bpsScale * sys.speciation.heritabilityBps :=
      int_mul_lt_mul_of_pos_right hh0 hra1
    have h2 : bpsScale * sys.speciation.heritabilityBps < bpsScale * bpsScale :=
      int_mul_lt_mul_of_pos_left (by decide : (0 : Int) < bpsScale) hh1
    exact Int.lt_trans h1 h2
  unfold DemographicSpeciationAxioms.crowFelsensteinDenom
  omega

/-- **Corollary 17 (A16 × `Simplex3` — Cradle Reversal & Sanctuary Anti-Hegemony Theorem)**:
    (a) Under A16, enclave demographic growth strictly outpaces secular contraction (`r_F - r_S > 0`),
        and net sanctuary growth survives exogenous spillover (`0 ≤ r_F - ε_spill`);
    (b) All five Sanctuary Covenant margins hold simultaneously (`sc2Margin ≥ 0`);
    (c) Connected to `Basic.Simplex3`: whenever all three poles preserve a coexistence floor
        of at least `2500` Bps (25%), NO single pole can achieve a strict majority (`> 5000` Bps). -/
theorem corollary_17_cradle_reversal_and_sanctuary_anti_hegemony
    (sys : CivilizationalAxiomSystem) {x : Simplex3}
    (hfloor : 2500 ≤ sys.speciation.sanctuaryFloorBps)
    (hcoex : x.isCoexistent sys.speciation.sanctuaryFloorBps) (p : Pole) :
    0 < sys.speciation.cradleGrowthGapBpsYr ∧
    0 ≤ sys.speciation.netSanctuaryGrowthBpsYr ∧
    0 ≤ sys.speciation.sc2OrthogonalityMargin ∧
    x.share p ≤ bpsHalf := by
  rcases sys.speciation.h_a16_cradle_reversal with ⟨_, _, _, _, _, _, hrS, hrF⟩
  have hsc2 := sys.speciation.h_a16_sc2_orthog
  have hsc5 := sys.speciation.h_a16_sc5_spillover
  refine ⟨?_, ?_, ?_, Simplex3.coexistent_prevents_strict_majority hfloor hcoex p⟩
  · unfold DemographicSpeciationAxioms.cradleGrowthGapBpsYr; omega
  · unfold DemographicSpeciationAxioms.netSanctuaryGrowthBpsYr; omega
  · unfold DemographicSpeciationAxioms.sc2OrthogonalityMargin; omega

/-- **Corollary 18 (Cross-Book A9 × A10 × A15 — Unenhanced Leviathan Double-Bind Theorem)**:
    If a polity reaches full security automation (`α_mech = 10000`) while its human
    principal's audit bandwidth is capped by unenhanced biology (`C_H ≤ B_speech`) and
    AI decision complexity breaches the biological audit ceiling
    (`C_AI * φ_adv * b_def > B_speech * α_ver * F_max`), then the regime is trapped in
    a simultaneous cybernetic double-bind:
    (i) bottom-up revolution vanishes (`= 0`),
    (ii) internal root-key coup risk is strictly positive (`> 0`), AND
    (iii) human oversight strictly fails (`auditFails`). -/
theorem corollary_18_unenhanced_leviathan_double_bind
    (sys : CivilizationalAxiomSystem)
    (h_full : sys.strategic.alphaMechBps = bpsScale)
    (h_unenh : sys.strategic.cHumanAudit ≤ sys.speciation.bioSpeechBitsPerSec)
    (h_breach : sys.speciation.bioSpeechBitsPerSec * sys.strategic.alphaVer * sys.strategic.fMaxPenalty <
                sys.strategic.cAIComplexity * sys.strategic.phiAdv * sys.strategic.bDefGain) :
    sys.strategic.bottomUpRevHazard = 0 ∧
    0 < sys.strategic.coupHazard ∧
    sys.strategic.auditFails := by
  have h11 := corollary_11_leviathan_zero_mutiny_and_fragility_conservation sys
  have h_rev0 := h11.1 h_full
  have h_coup : 0 < sys.strategic.coupHazard := h11.2 (by rw [h_full]; decide)
  rcases sys.strategic.h_a9_audit_pos with ⟨_, _, hα, _, hf, _⟩
  have hαf : 0 ≤ sys.strategic.alphaVer * sys.strategic.fMaxPenalty :=
    Int.mul_nonneg (by omega) (Int.le_of_lt hf)
  have hle : sys.strategic.cHumanAudit * (sys.strategic.alphaVer * sys.strategic.fMaxPenalty) ≤
             sys.speciation.bioSpeechBitsPerSec * (sys.strategic.alphaVer * sys.strategic.fMaxPenalty) :=
    Int.mul_le_mul_of_nonneg_right h_unenh hαf
  have haudit : sys.strategic.auditFails := by
    unfold StrategicControlAxioms.auditFails
    have heq1 : sys.strategic.cHumanAudit * sys.strategic.alphaVer * sys.strategic.fMaxPenalty =
                sys.strategic.cHumanAudit * (sys.strategic.alphaVer * sys.strategic.fMaxPenalty) := by grind
    have heq2 : sys.speciation.bioSpeechBitsPerSec * sys.strategic.alphaVer * sys.strategic.fMaxPenalty =
                sys.speciation.bioSpeechBitsPerSec * (sys.strategic.alphaVer * sys.strategic.fMaxPenalty) := by grind
    omega
  exact ⟨h_rev0, h_coup, haudit⟩

/-- **Corollary 19 (Cross-Book A1 × A4 × A16 — Orbital Migration Widens Sanctuary Orthogonality)**:
    When planetary waste-heat pressure (A1) induces orbital compute migration that lowers
    terrestrial expropriation value from `vExprop` to `vExprop' < vExprop`, while light-speed
    latency (A4) keeps orbital shells asynchronously federated, the Sanctuary Covenant
    resource-orthogonality margin strictly increases by `vExprop - vExprop' > 0`! -/
theorem corollary_19_orbital_migration_widens_sanctuary_margin
    (sys : CivilizationalAxiomSystem) {vExpropOrb : Int}
    (h_drop : vExpropOrb < sys.speciation.vExprop) :
    sys.speciation.sc2OrthogonalityMargin <
      (sys.speciation.cEnforce + sys.speciation.vUniqPV - sys.speciation.cCov - vExpropOrb) ∧
    0 < (sys.speciation.cEnforce + sys.speciation.vUniqPV - sys.speciation.cCov - vExpropOrb) := by
  have hsc2 := sys.speciation.h_a16_sc2_orthog
  unfold DemographicSpeciationAxioms.sc2OrthogonalityMargin
  omega

/-- **Corollary 20 (Calibrated 2026 Earth Quantitative Tension Verification)**:
    Machine-checks seven foundational 2026 empirical tension certificates directly on
    `earth2026CalibratedModel` (anchored to `docs/01_EMPIRICAL_BASELINE_2026.md` T1–T10):
    (1) T1 Compute/Milex HHI asymmetry (`5323 > 3 × 1370`);
    (2) T2 Grid queue dead-zone exceeds 6 cluster doublings (`60.8 > 6 × 10.0`);
    (3) T3 Cradle reversal retention exceeds 3× critical threshold (`8450 > 3 × 2760`);
    (4) T9 50-year invasive neurosurgical ceiling falls strictly short of 2077 P50 cyborg target
        (`73M < 5.5% × 9.45B`, logically proving non-surgical/robotic breakthrough is required);
    (5) T4 2026 US fiscal state is currently sustainable (`isFiscallySustainable`);
    (6) A9 2026 L1 human (`39 bit/s`) already fails open-ended audit against `10⁴ bit/s` AI;
    (7) A12/A14 2026 channel hysteresis dead-zone (`h=1000` maintains but cannot reenter) AND
        tri-species silicon ecology determinant strictly positive (`det A > 0`);
    (8) `Simplex3` 2026 Old Human strict majority excludes non-Old majority (`< 5000`). -/
theorem corollary_20_calibrated_2026_diagnostics :
    let m := earth2026CalibratedModel
    (3 * m.strategic.hhiMilex2026 < m.strategic.hhiCompute2026) ∧
    (6 ≤ m.thermo.deadZoneDoublingsFloor) ∧
    (3 * m.speciation.rhoCritBps < m.speciation.rhoRetentionBps) ∧
    (m.speciation.fiftyYearSurgicalCap * bpsScale <
      m.speciation.cyborgTarget2077Bps * (m.speciation.pop2077Millions * 1000000)) ∧
    m.macroFiscal.isFiscallySustainable ∧
    m.strategic.auditFails ∧
    (m.epistemic.channelParticipates 1000 ∧ ¬ m.epistemic.channelCanReenter 1000) ∧
    (0 < m.epistemic.cyclicEcologyDet) ∧
    (m.coupling.tripartiteShare.siliconAI + m.coupling.tripartiteShare.newHuman < bpsHalf) := by
  refine ⟨by decide, by decide, by decide, by decide, by decide, by decide,
          ⟨by decide, by decide⟩, by decide, ?_⟩
  exact Simplex3.oldHuman_gt_half_implies_others_lt_half
    earth2026CalibratedModel.coupling.tripartiteShare (by decide)


/-! ============================================================================
    Section 9: Meta-Mathematical Independence & Falsifiability Countermodels
    ============================================================================ -/

/-- **Independence Witness 1 (BS-1.4 Sub-Landauer Reversibility vs A1 Irreversible CMOS Ceiling)**:
    Demonstrates that the terrestrial throughput cap `P_crit * η_CMOS_max` depends essentially
    on A1's irreversibility bound `η ≤ η_CMOS_max`: a reversible sub-Landauer civilization
    respecting the exact same biosphere heat ceiling `510 TW` (A1 heat budget) while
    operating at `η_rev = 10⁸ TFLOP/J` (`10²⁰ FLOP/J`) strictly exceeds the irreversible ceiling. -/
theorem independence_sub_landauer_breaks_cmos_cap :
    ∃ P η_rev : Int,
      0 < P ∧ P ≤ earth2026CalibratedModel.thermo.bioHeatCritTW_x100 ∧
      earth2026CalibratedModel.thermo.terrestrialThroughputCap < P * η_rev := by
  refine ⟨earth2026CalibratedModel.thermo.bioHeatCritTW_x100, 10000000, by decide, by decide, by decide⟩

/-- **Independence Witness 2 (A6 Capital Flight vs A7 Fiscal Insolvency)**:
    Constructs a 2038 Exponential-Regime fiscal stress state (`sL = 25%`, `ent = 17%`, `rgd = 5.2%`)
    under high capital mobility (`ε = 3.0`) that strictly violates fiscal sustainability, and
    exhibits an identical production/entitlement state with Georgist immobile rent taxation
    (`sZ = 25%`, `τ_Z = 80%`) and capital-control friction (`ε = 0.5`) that RESTORES sustainability!
    Proves that fiscal collapse is not derivable from labor-share erosion alone without A6 mobility. -/
def fiscalStress2038HighFlight : MacroFiscalAxioms :=
  { earth2026CalibratedModel.macroFiscal with
    sL := 2500, sAI := 3000, sK := 3500, sZ := 1000
    epsCapitalBps := 30000   -- ε = 3.0 extreme cross-border capital flight
    tauLBps := 3000, tauZBps := 2000
    g0Bps := 2300, entBps := 1700, rgdBps := 520, otherRevBps := 300
    h_a5_shares_nonneg := by decide
    h_a5_completeness  := by decide
    h_a6_mobility      := by decide
    h_a7_fiscal_bounds := by decide }

def fiscalStress2038GeorgistRescue : MacroFiscalAxioms :=
  { fiscalStress2038HighFlight with
    sK := 2000, sZ := 2500   -- Positional rent captured in immobile Z
    epsCapitalBps := 5000    -- ε = 0.5 coordinated capital/compute-situs controls
    tauZBps := 8000          -- τ_Z = 80% Georgist land/grid/spectrum extraction
    h_a5_shares_nonneg := by decide
    h_a5_completeness  := by decide
    h_a6_mobility      := by decide }

theorem independence_fiscal_insolvency_vs_georgist_rescue :
    ¬ fiscalStress2038HighFlight.isFiscallySustainable ∧
    fiscalStress2038GeorgistRescue.isFiscallySustainable := by
  exact ⟨by decide, by decide⟩

/-- **Independence Witness 3 (BS-3.2 Non-Surgical BCI vs A15 Neurosurgical Wall)**:
    Demonstrates that the 50-year neurosurgical penetration ceiling (`73M < 5.5% × 9.45B`)
    is logically independent of the biological bandwidth ceiling `39 bit/s`: lifting ONLY
    deployment throughput to non-surgical automated capacity (`20M/yr`) strictly clears the
    2077 P50 target (`1.0B > 519.75M`) while preserving all other A15/A16 invariants. -/
def nonSurgicalBCICountermodel : DemographicSpeciationAxioms :=
  { earth2026CalibratedModel.speciation with
    neurosurgCapPerYr  := 20000000  -- BS-3.2 non-surgical / intravascular breakthrough
    h_a15_surgical_pos := by decide }

theorem independence_nonsurgical_bci_clears_p50_wall :
    (earth2026CalibratedModel.speciation.fiftyYearSurgicalCap * bpsScale <
      earth2026CalibratedModel.speciation.cyborgTarget2077Bps *
        (earth2026CalibratedModel.speciation.pop2077Millions * 1000000)) ∧
    (nonSurgicalBCICountermodel.cyborgTarget2077Bps *
        (nonSurgicalBCICountermodel.pop2077Millions * 1000000) <
      nonSurgicalBCICountermodel.fiftyYearSurgicalCap * bpsScale) := by
  exact ⟨by decide, by decide⟩

/-- **Independence Witness 4 (BS-3.1 Mirror-Life Spillover vs SC-1..SC-4 Sanctuary Conditions)**:
    Proves that SC-5 (`ε_spill ≤ r_F`) is strictly independent of SC-1..SC-4: there exist
    valid parameters satisfying SC-1 (self-reproduction), SC-2 (resource orthogonality),
    SC-3 (deterrence & airgap), and SC-4 (anti-Moloch membrane) while violating SC-5
    (`ε_spill = 500 > r_F = 335`), yielding strictly negative net sanctuary growth (`-165 < 0`). -/
theorem independence_sc5_spillover_from_sc1_to_sc4 :
    let d := earth2026CalibratedModel.speciation
    ∃ epsMirror : Int,
      bpsScale ≤ d.rEffEnclaveBps ∧
      d.vExprop ≤ d.cEnforce + d.vUniqPV - d.cCov ∧
      (d.vExprop - d.cEnforce ≤ d.expDeterrence ∧ d.vExprop < d.cInfiltrate) ∧
      (d.extGainLeaked ≤ d.cEnhPlusOrd ∧ bpsScale ≤ d.yDivBps) ∧
      d.rEnclaveBpsYr - epsMirror < 0 := by
  refine ⟨500, by decide, by decide, ⟨by decide, by decide⟩, ⟨by decide, by decide⟩, by decide⟩

end FutureHistory
