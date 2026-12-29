/-
  FutureHistory.GovernanceSovereignty
  Wave 4 Machine-Checked Theorem Library for Geopolitics, Strategic Deterrence
  Instability, Autonomous Leviathan Cybernetics, Relativistic Sharding, and
  Quadripolar Sovereign Phase Transitions (2027–2077).

  Depends strictly on `FutureHistory.Basic` and `FutureHistory.Axioms`
  (native Lean 4.37.1, zero Mathlib, zero `sorry`, zero bare `axiom`).
-/

import FutureHistory.Basic
import FutureHistory.Axioms

namespace FutureHistory
namespace GovernanceSovereignty

/-- Exact scaled effective number of actors (`100 × N_eff = 10⁶ / HHI`). -/
def effectiveActorsX100 (hhi : Int) : Int := (bpsScale * 100) / hhi

private theorem int_lt_of_mul_lt_right_pos {a b c : Int} (hc : 0 < c) (h : a * c < b * c) : a < b := by
  by_cases hlt : a < b
  · exact hlt
  · have := Int.mul_le_mul_of_nonneg_right (by omega : b ≤ a) (Int.le_of_lt hc); omega

private theorem qpos_sub_nonneg_of_le {a b : QPos} (h : a ≤ b) : (b - a).isNonneg := by
  change a.num * b.denInt ≤ b.num * a.denInt at h
  change 0 ≤ b.num * a.denInt + (-a.num) * b.denInt
  have hid : (-a.num) * b.denInt = -(a.num * b.denInt) := by grind
  omega

private theorem qpos_one_add_nonneg_pos {x : QPos} (hx : x.isNonneg) : (QPos.one + x).isPos := by
  have hx0 : 0 ≤ x.num := hx; have hd : 0 < x.denInt := x.denInt_pos
  change 0 < (1 : Int) * x.denInt + x.num * (1 : Int); omega

/-! ============================================================================
    Theorem 1: Compute Unipolarity × Military Multipolarity & CCD Preemption
    ============================================================================ -/

def serialSupplyResilienceBps (S : StrategicControlAxioms) : Int :=
  min (bpsScale - S.hhiCompute2026) (min (bpsScale - S.hhiAdvLogic2026) (bpsScale - S.hhiEuv2026))

/-- **Theorem 1a (Triple Concentration Asymmetry & Serial Bottleneck Collapse)**. -/
theorem t1_triple_concentration_and_serial_collapse (S : StrategicControlAxioms) :
    S.hhiMilex2026 < S.hhiEuv2026 ∧ serialSupplyResilienceBps S = bpsScale - S.hhiEuv2026 ∧
    (3 * earth2026CalibratedModel.strategic.hhiMilex2026 < earth2026CalibratedModel.strategic.hhiCompute2026 ∧
     3 * effectiveActorsX100 earth2026CalibratedModel.strategic.hhiCompute2026 <
       effectiveActorsX100 earth2026CalibratedModel.strategic.hhiMilex2026 ∧
     serialSupplyResilienceBps earth2026CalibratedModel.strategic = 0) := by
  rcases S.h_a8_hhi_bounds with ⟨_, hmc, hca, hae, _⟩
  refine ⟨by omega, ?_, by decide, by decide, by decide⟩
  unfold serialSupplyResilienceBps; omega

structure CCDGameState where
  strat : StrategicControlAxioms
  phiStrikeBps : Int
  pDelayBps : Int
  pHegBps : Int
  vSurvGain : Int
  cRebuild : Int
  cStrike : Int
  rRetal : Int
  h_cer_100 : 100 ≤ strat.cerComputeRatio ∧ strat.cerComputeRatio * cStrike ≤ cRebuild
  h_ccd_bounds : 0 < phiStrikeBps ∧ phiStrikeBps ≤ bpsScale ∧ 0 < pDelayBps ∧ pDelayBps ≤ bpsScale ∧
                 0 < pHegBps ∧ pHegBps ≤ bpsScale ∧ 0 < vSurvGain ∧ 0 < cStrike ∧ 0 ≤ rRetal

namespace CCDGameState
def strikeBenefitScaled (g : CCDGameState) : Int := g.phiStrikeBps * g.pDelayBps * g.pHegBps * g.vSurvGain
def strikeCostScaled (g : CCDGameState) : Int := (g.cStrike + g.rRetal) * (bpsScale * bpsScale * bpsScale)
def strikeDominates (g : CCDGameState) : Prop := g.strikeCostScaled < g.strikeBenefitScaled
end CCDGameState

def cnptWindowFeasible (pDetBps pDetMinBps pParityBps vHeg cEnforce pEscBps dWar : Int) : Prop :=
  pDetMinBps ≤ pDetBps ∧ cEnforce * bpsScale + pEscBps * dWar < pParityBps * vHeg

def clusterNetAdvantageX100 (savingX100 dispCostX100 vulnNum vulnDen hStrikeBps : Int) : Int :=
  savingX100 - dispCostX100 - (hStrikeBps * vulnNum) / vulnDen

/-- **Theorem 1b (CCD Preemptive Strike Dominance & CNPT Verifiability Window)**. -/
theorem t1_ccd_preemptive_dominance_and_cnpt_window (g : CCDGameState)
    (h_erode : StrategicControlAxioms.retalCapacity g.strat.sigmaPostBps g.strat.warheadsC g.strat.penPostBps <
      g.strat.beliefStrikeBps * g.strat.assuredThreshA * bpsScale)
    (h_dom : g.strikeDominates) :
    100 * g.cStrike ≤ g.cRebuild ∧
    StrategicControlAxioms.retalCapacity g.strat.sigmaPostBps g.strat.warheadsC g.strat.penPostBps ≤
      StrategicControlAxioms.retalCapacity g.strat.sigmaNowBps g.strat.warheadsC g.strat.penNowBps ∧
    StrategicControlAxioms.preemptTriggered g.strat.beliefStrikeBps g.strat.assuredThreshA
      g.strat.sigmaPostBps g.strat.warheadsC g.strat.penPostBps ∧
    g.strikeDominates ∧
    (∀ phi2, g.phiStrikeBps < phi2 → g.strikeCostScaled < phi2 * g.pDelayBps * g.pHegBps * g.vSurvGain) ∧
    (∀ pDet pMin pPar vHeg cEnf pEsc dWar, 0 ≤ pEsc → 0 ≤ dWar →
      (pDet < pMin ∨ pPar * vHeg ≤ cEnf * bpsScale) → ¬ cnptWindowFeasible pDet pMin pPar vHeg cEnf pEsc dWar) := by
  rcases g.h_cer_100 with ⟨hcer, hcreb⟩
  rcases g.h_ccd_bounds with ⟨_, _, hpd, _, hph, _, hv, hcs, _⟩
  rcases g.strat.h_a11_ccd_valid with ⟨_, _, _, _, hD, hsp, hss, _, hpp, hpn, _, _, _, _⟩
  have h100 := Int.le_trans (Int.mul_le_mul_of_nonneg_right hcer (Int.le_of_lt hcs)) hcreb
  have hretal : StrategicControlAxioms.retalCapacity g.strat.sigmaPostBps g.strat.warheadsC g.strat.penPostBps ≤
      StrategicControlAxioms.retalCapacity g.strat.sigmaNowBps g.strat.warheadsC g.strat.penNowBps := by
    unfold StrategicControlAxioms.retalCapacity
    have s1 := Int.mul_le_mul_of_nonneg_right hss hD
    have hnn := Int.mul_nonneg (Int.le_trans hsp hss) hD
    exact Int.le_trans (Int.mul_le_mul_of_nonneg_right s1 hpp) (Int.mul_le_mul_of_nonneg_left hpn hnn)
  refine ⟨h100, hretal, h_erode, h_dom, ?_, ?_⟩
  · intro phi2 hphi
    have hlt := int_mul_lt_mul_of_pos_right (Int.mul_pos (Int.mul_pos hpd hph) hv) hphi
    have ha1 : g.phiStrikeBps * (g.pDelayBps * g.pHegBps * g.vSurvGain) = g.strikeBenefitScaled := by
      unfold CCDGameState.strikeBenefitScaled; grind
    have ha2 : phi2 * (g.pDelayBps * g.pHegBps * g.vSurvGain) = phi2 * g.pDelayBps * g.pHegBps * g.vSurvGain := by grind
    unfold CCDGameState.strikeDominates at h_dom; omega
  · intro pDet pMin pPar vHeg cEnf pEsc dWar hpEsc hdWar hfail ⟨_, _⟩
    rcases hfail with _ | _
    · omega
    · have := Int.mul_nonneg hpEsc hdWar; omega

def witnessCCD2035 : CCDGameState :=
  ⟨earth2026CalibratedModel.strategic, 9000, 8500, 6000, 50000, 76000, 500, 250, by decide, by decide⟩

/-- **Theorem 1c (2026→2035 CCD Witness & C4 Survival-Tax Dispersion Reversal)**. -/
theorem t1_witness_ccd_2035_and_dispersion_reversal :
    StrategicControlAxioms.madStable witnessCCD2035.strat.beliefStrikeBps witnessCCD2035.strat.assuredThreshA
      witnessCCD2035.strat.sigmaNowBps witnessCCD2035.strat.warheadsC witnessCCD2035.strat.penNowBps ∧
    StrategicControlAxioms.preemptTriggered witnessCCD2035.strat.beliefStrikeBps witnessCCD2035.strat.assuredThreshA
      witnessCCD2035.strat.sigmaPostBps witnessCCD2035.strat.warheadsC witnessCCD2035.strat.penPostBps ∧
    witnessCCD2035.strikeDominates ∧
    clusterNetAdvantageX100 674 0 28500 10000 20 > clusterNetAdvantageX100 674 127 5688 10000 20 ∧
    clusterNetAdvantageX100 674 0 28500 10000 320 < 0 ∧
    clusterNetAdvantageX100 674 0 28500 10000 320 < clusterNetAdvantageX100 674 127 5688 10000 320 := by
  unfold StrategicControlAxioms.madStable StrategicControlAxioms.preemptTriggered
    StrategicControlAxioms.retalCapacity CCDGameState.strikeDominates
    CCDGameState.strikeCostScaled CCDGameState.strikeBenefitScaled clusterNetAdvantageX100 witnessCCD2035
  decide

/-! ============================================================================
    Theorem 2: 2031–2036 Sovereign Debt Squeeze × Taiwan Wafer Chokepoint Pulse
    ============================================================================ -/

structure TaiwanFiscalPulseState where
  hBaseBpsYr : Int
  taiwanFabShareBps : Int
  iRevBps : Int
  pH21CliffBps : Int
  psiUsExcessBps : Int
  kFiscBps : Int
  kPsiBps : Int
  h_valid : 0 < hBaseBpsYr ∧ 0 ≤ taiwanFabShareBps ∧ taiwanFabShareBps ≤ bpsScale ∧
            0 ≤ iRevBps ∧ 0 ≤ pH21CliffBps ∧ pH21CliffBps ≤ bpsScale ∧
            0 ≤ psiUsExcessBps ∧ 0 < kFiscBps ∧ 0 < kPsiBps

namespace TaiwanFiscalPulseState
def interestExcessBps (s : TaiwanFiscalPulseState) : Int := max 0 (s.iRevBps - 2200)
def projectionDiscountDenom (s : TaiwanFiscalPulseState) (xiFisc xiCrisis : Int) : Int :=
  bpsScale * bpsScale + xiFisc * s.interestExcessBps + xiCrisis * s.pH21CliffBps
def stressFactorScaled (s : TaiwanFiscalPulseState) : Int :=
  bpsScale * bpsScale + s.kFiscBps * s.pH21CliffBps + s.kPsiBps * s.psiUsExcessBps
theorem stressFactorScaled_pos (s : TaiwanFiscalPulseState) : 0 < s.stressFactorScaled := by
  rcases s.h_valid with ⟨_, _, _, _, hp0, _, hpsi0, kf, kp⟩
  unfold stressFactorScaled bpsScale
  have := Int.mul_nonneg (Int.le_of_lt kf) hp0; have := Int.mul_nonneg (Int.le_of_lt kp) hpsi0; omega
def hazardPulseScaled (s : TaiwanFiscalPulseState) : Int := s.hBaseBpsYr * s.taiwanFabShareBps * s.stressFactorScaled
def hazardBpsYr (s : TaiwanFiscalPulseState) : Int := s.hazardPulseScaled / (8000 * bpsScale * bpsScale)
end TaiwanFiscalPulseState

/-- **Theorem 2a (Interest Squeeze Erodes Projection & Two-Factor Pulse Monotonicity)**. -/
theorem t2_projection_squeeze_and_pulse_monotonicity
    (s₁ s₂ : TaiwanFiscalPulseState) (xiFisc xiCrisis : Int) (hxi1 : 0 < xiFisc) (hxi2 : 0 < xiCrisis)
    (hsame_base : s₁.hBaseBpsYr = s₂.hBaseBpsYr)
    (hsame_k : s₁.kFiscBps = s₂.kFiscBps ∧ s₁.kPsiBps = s₂.kPsiBps) :
    (2200 ≤ s₁.iRevBps → s₁.iRevBps < s₂.iRevBps → s₁.pH21CliffBps ≤ s₂.pH21CliffBps →
      s₁.projectionDiscountDenom xiFisc xiCrisis < s₂.projectionDiscountDenom xiFisc xiCrisis) ∧
    (0 < s₁.taiwanFabShareBps → s₁.taiwanFabShareBps ≤ s₂.taiwanFabShareBps →
      s₁.pH21CliffBps < s₂.pH21CliffBps → s₁.psiUsExcessBps ≤ s₂.psiUsExcessBps →
      s₁.hazardPulseScaled < s₂.hazardPulseScaled) := by
  constructor
  · intro h22 hlt hp
    unfold TaiwanFiscalPulseState.projectionDiscountDenom TaiwanFiscalPulseState.interestExcessBps
    have h1 := int_mul_lt_mul_of_pos_left hxi1 (by omega : max 0 (s₁.iRevBps - 2200) < max 0 (s₂.iRevBps - 2200))
    have h2 := Int.mul_le_mul_of_nonneg_left hp (Int.le_of_lt hxi2); omega
  · intro hfab hle hplt hpsile
    rcases s₂.h_valid with ⟨hb2, _, _, _, _, _, _, kf2, kp2⟩
    have hsf : s₁.stressFactorScaled < s₂.stressFactorScaled := by
      unfold TaiwanFiscalPulseState.stressFactorScaled; rw [hsame_k.1, hsame_k.2]
      have h1 := int_mul_lt_mul_of_pos_left kf2 hplt
      have h2 := Int.mul_le_mul_of_nonneg_left hpsile (Int.le_of_lt kp2); omega
    unfold TaiwanFiscalPulseState.hazardPulseScaled; rw [hsame_base]
    have hm1 := Int.mul_le_mul_of_nonneg_left hle (Int.le_of_lt hb2)
    have hm2 := int_mul_lt_mul_of_pos_left (Int.mul_pos hb2 hfab) hsf
    exact Int.lt_of_lt_of_le hm2 (Int.mul_le_mul_of_nonneg_right hm1 (Int.le_of_lt s₂.stressFactorScaled_pos))

/-- **Theorem 2b (2031–2036 Fiscal-Cliff × Wafer Chokepoint Unique Peak Pulse)**. -/
theorem t2_cliff_window_unique_peak (pre cliff post late : TaiwanFiscalPulseState)
    (h_base : pre.hBaseBpsYr = cliff.hBaseBpsYr ∧ cliff.hBaseBpsYr = post.hBaseBpsYr ∧ post.hBaseBpsYr = late.hBaseBpsYr)
    (h_surge : pre.taiwanFabShareBps * pre.stressFactorScaled < cliff.taiwanFabShareBps * cliff.stressFactorScaled)
    (h_post : post.taiwanFabShareBps < cliff.taiwanFabShareBps ∧ post.stressFactorScaled ≤ cliff.stressFactorScaled)
    (h_late : late.taiwanFabShareBps ≤ post.taiwanFabShareBps ∧ late.stressFactorScaled < post.stressFactorScaled) :
    pre.hazardPulseScaled < cliff.hazardPulseScaled ∧
    post.hazardPulseScaled < cliff.hazardPulseScaled ∧
    late.hazardPulseScaled < cliff.hazardPulseScaled := by
  rcases h_base with ⟨hb1, hb2, hb3⟩
  rcases cliff.h_valid with ⟨hbc, hfc, _⟩; rcases post.h_valid with ⟨_, hfp0, _⟩; rcases late.h_valid with ⟨_, hfl0, _⟩
  have hs_post_pos := post.stressFactorScaled_pos; have hs_cliff_pos := cliff.stressFactorScaled_pos
  have hm_cliff : post.taiwanFabShareBps * post.stressFactorScaled < cliff.taiwanFabShareBps * cliff.stressFactorScaled :=
    Int.lt_of_lt_of_le (int_mul_lt_mul_of_pos_right hs_post_pos h_post.1) (Int.mul_le_mul_of_nonneg_left h_post.2 hfc)
  have h1 : pre.hazardPulseScaled < cliff.hazardPulseScaled := by
    unfold TaiwanFiscalPulseState.hazardPulseScaled; rw [hb1]; have := int_mul_lt_mul_of_pos_left hbc h_surge; grind
  have h2 : post.hazardPulseScaled < cliff.hazardPulseScaled := by
    unfold TaiwanFiscalPulseState.hazardPulseScaled; rw [← hb2]; have := int_mul_lt_mul_of_pos_left hbc hm_cliff; grind
  have h3 : late.hazardPulseScaled < cliff.hazardPulseScaled := by
    have hm_lc : late.taiwanFabShareBps * late.stressFactorScaled < cliff.taiwanFabShareBps * cliff.stressFactorScaled := by
      by_cases hfp_pos : 0 < post.taiwanFabShareBps
      · have hm_post : late.taiwanFabShareBps * late.stressFactorScaled < post.taiwanFabShareBps * post.stressFactorScaled := by
          by_cases hl0 : 0 < late.taiwanFabShareBps
          · exact Int.lt_of_lt_of_le (int_mul_lt_mul_of_pos_left hl0 h_late.2)
              (Int.mul_le_mul_of_nonneg_right h_late.1 (Int.le_of_lt hs_post_pos))
          · have heq : late.taiwanFabShareBps = 0 := by omega
            rw [heq, Int.zero_mul]; exact Int.mul_pos hfp_pos hs_post_pos
        exact Int.lt_trans hm_post hm_cliff
      · have hfz : late.taiwanFabShareBps = 0 := by omega
        rw [hfz, Int.zero_mul]; exact Int.mul_pos (by omega) hs_cliff_pos
    unfold TaiwanFiscalPulseState.hazardPulseScaled; rw [← hb3, ← hb2]
    have := int_mul_lt_mul_of_pos_left hbc hm_lc; grind
  exact ⟨h1, h2, h3⟩

/-- **Theorem 2c (C4-03 Coupling: BS-4.1 Hardware Shock Suppresses Capital Flight `ε`)**. -/
theorem t2_c4_03_wartime_flight_suppression_lifts_fiscal_margin
    (M : MacroFiscalAxioms) (epsWar : Int) (heps0 : 0 ≤ epsWar) (hdrop : epsWar < M.epsCapitalBps)
    (hgap : M.tauLBps * M.sL + M.tauZBps * M.sZ + M.otherRevBps * bpsScale <
            (M.g0Bps + M.entBps + M.rgdBps) * bpsScale) :
    let M_war : MacroFiscalAxioms :=
      { M with epsCapitalBps := epsWar,
               h_a6_mobility := ⟨heps0, M.h_a6_mobility.2.1, M.h_a6_mobility.2.2.1,
                                 M.h_a6_mobility.2.2.2.1, M.h_a6_mobility.2.2.2.2⟩ }
    M.maxRevScaled - M.rigidNeedScaled < M_war.maxRevScaled - M_war.rigidNeedScaled := by
  intro M_war; unfold MacroFiscalAxioms.maxRevScaled MacroFiscalAxioms.rigidNeedScaled; dsimp only [M_war]
  let gap := (M.g0Bps + M.entBps + M.rgdBps) * bpsScale - (M.tauLBps * M.sL + M.tauZBps * M.sZ + M.otherRevBps * bpsScale)
  have hlt := int_mul_lt_mul_of_pos_right (by omega : 0 < gap) (by omega : bpsScale + epsWar < bpsScale + M.epsCapitalBps)
  have hid1 : ((bpsScale - M.sL - M.sZ) * bpsScale * bpsScale +
        (bpsScale + M.epsCapitalBps) * (M.tauLBps * M.sL + M.tauZBps * M.sZ + M.otherRevBps * bpsScale)) -
      (bpsScale + M.epsCapitalBps) * (M.g0Bps + M.entBps + M.rgdBps) * bpsScale =
      (bpsScale - M.sL - M.sZ) * bpsScale * bpsScale - (bpsScale + M.epsCapitalBps) * gap := by grind
  have hid2 : ((bpsScale - M.sL - M.sZ) * bpsScale * bpsScale +
        (bpsScale + epsWar) * (M.tauLBps * M.sL + M.tauZBps * M.sZ + M.otherRevBps * bpsScale)) -
      (bpsScale + epsWar) * (M.g0Bps + M.entBps + M.rgdBps) * bpsScale =
      (bpsScale - M.sL - M.sZ) * bpsScale * bpsScale - (bpsScale + epsWar) * gap := by grind
  omega

def c4Epoch2027_30 : TaiwanFiscalPulseState := ⟨160, 8600, 2100, 1500, 0, 20000, 10000, by decide⟩
def c4Epoch2031_36 : TaiwanFiscalPulseState := ⟨160, 7500, 2850, 5500, 8000, 20000, 10000, by decide⟩
def c4Epoch2037_45 : TaiwanFiscalPulseState := ⟨160, 5600, 2300, 1500, 1000, 20000, 10000, by decide⟩
def c4Epoch2046_77 : TaiwanFiscalPulseState := ⟨160, 2800, 2000, 500, 0, 20000, 10000, by decide⟩

theorem t2_witness_c4_2031_2036_pulse :
    c4Epoch2027_30.hazardBpsYr < c4Epoch2031_36.hazardBpsYr ∧
    c4Epoch2037_45.hazardBpsYr < c4Epoch2031_36.hazardBpsYr ∧
    c4Epoch2046_77.hazardBpsYr < c4Epoch2031_36.hazardBpsYr ∧
    c4Epoch2027_30.projectionDiscountDenom 16000 3000 < c4Epoch2031_36.projectionDiscountDenom 16000 3000 := by
  unfold TaiwanFiscalPulseState.hazardBpsYr TaiwanFiscalPulseState.hazardPulseScaled
    TaiwanFiscalPulseState.stressFactorScaled TaiwanFiscalPulseState.projectionDiscountDenom
    TaiwanFiscalPulseState.interestExcessBps c4Epoch2027_30 c4Epoch2031_36 c4Epoch2037_45 c4Epoch2046_77
  decide

/-! ============================================================================
    Theorem 3: Swarm CER (100:1) Air-Defense Exhaustion & Transparent Oceans
    ============================================================================ -/

structure SwarmAttritionModel where
  defenderStock0 : Int
  defenderCostUnit : Int
  salvoSizeK : Int
  defenderProdPerRound : Int
  attackerStock0 : Int
  attackerCostUnit : Int
  attackRatePerRound : Int
  attackerProdPerRound : Int
  interceptEffBps : Int
  h_cer_100 : 100 * attackerCostUnit ≤ salvoSizeK * defenderCostUnit
  h_valid : 0 < defenderStock0 ∧ 0 < defenderCostUnit ∧ 1 ≤ salvoSizeK ∧ 0 ≤ defenderProdPerRound ∧
            0 < attackerStock0 ∧ 0 < attackerCostUnit ∧ 0 < attackRatePerRound ∧ 0 ≤ attackerProdPerRound ∧
            0 < interceptEffBps ∧ interceptEffBps ≤ bpsScale
  h_drain_pos : defenderProdPerRound * bpsScale < salvoSizeK * attackRatePerRound * interceptEffBps

namespace SwarmAttritionModel
def defDrainScaled (m : SwarmAttritionModel) : Int :=
  m.salvoSizeK * m.attackRatePerRound * m.interceptEffBps - m.defenderProdPerRound * bpsScale
def defStepScaled (m : SwarmAttritionModel) (s : Int) : Int := s - m.defDrainScaled
def clampedStock (s : Int) : Int := max 0 s
def attStep (m : SwarmAttritionModel) (s : Int) : Int := s + m.attackerProdPerRound - m.attackRatePerRound

theorem attStep_iterate (m : SwarmAttritionModel) (s : Int) (k : Nat) :
    iterateStep m.attStep k s = s + (k : Int) * (m.attackerProdPerRound - m.attackRatePerRound) := by
  induction k generalizing s with
  | zero => simp
  | succ k ih => rw [iterateStep_succ', ih]; unfold attStep; rw [Int.natCast_succ k]; grind
end SwarmAttritionModel

/-- **Theorem 3a (Swarm CER 100:1 Finite-Round Air-Defense Exhaustion Before Attacker)**. -/
theorem t3_swarm_exhausts_air_defense_before_attacker (m : SwarmAttritionModel) (N : Nat)
    (h_rounds : m.defenderStock0 * bpsScale ≤ (N : Int) * m.defDrainScaled) :
    ∃ k : Nat, k ≤ N ∧
      SwarmAttritionModel.clampedStock (iterateStep m.defStepScaled k (m.defenderStock0 * bpsScale)) = 0 ∧
      (m.attackRatePerRound ≤ m.attackerProdPerRound → m.attackerStock0 ≤ iterateStep m.attStep k m.attackerStock0) ∧
      ((N : Int) * (m.attackRatePerRound - m.attackerProdPerRound) < m.attackerStock0 →
        0 < iterateStep m.attStep k m.attackerStock0) := by
  have hcross := threshold_crossing_lower m.defStepScaled (fun s => s) 0 m.defDrainScaled
    (fun _ _ => by unfold SwarmAttritionModel.defStepScaled; exact Int.le_refl _)
    N (m.defenderStock0 * bpsScale) (by omega)
  rcases hcross with ⟨k, hkN, hle0⟩
  refine ⟨k, hkN, by unfold SwarmAttritionModel.clampedStock; omega, ?_, ?_⟩
  · intro hsust; rw [m.attStep_iterate]
    have := Int.mul_nonneg (Int.natCast_nonneg k) (by omega : 0 ≤ m.attackerProdPerRound - m.attackRatePerRound); omega
  · intro hbuf; rw [m.attStep_iterate]
    by_cases hsign : 0 ≤ m.attackerProdPerRound - m.attackRatePerRound
    · have := Int.mul_nonneg (Int.natCast_nonneg k) hsign; have := m.h_valid.2.2.2.2.1; omega
    · have hmul := Int.mul_le_mul_of_nonneg_right (Int.ofNat_le.mpr hkN) (by omega : 0 ≤ m.attackRatePerRound - m.attackerProdPerRound)
      grind

structure TransparentOceanState where
  warheadsSea : Int
  warheadsLand : Int
  sigmaLandBps : Int
  vDetectNowBps : Int
  vDetectPostBps : Int
  penBps : Int
  assuredThreshA : Int
  madTargetBps : Int
  h_valid : 0 < warheadsSea ∧ 0 ≤ warheadsLand ∧ 0 ≤ sigmaLandBps ∧ sigmaLandBps ≤ bpsScale ∧
            0 ≤ vDetectNowBps ∧ vDetectNowBps ≤ 3000 ∧ 3000 < vDetectPostBps ∧ vDetectPostBps ≤ bpsScale ∧
            0 < penBps ∧ penBps ≤ bpsScale ∧ 0 < assuredThreshA ∧ 0 < madTargetBps

def TransparentOceanState.totalRetalCap (o : TransparentOceanState) (vDetectBps : Int) : Int :=
  ((bpsScale - vDetectBps) * o.warheadsSea + o.sigmaLandBps * o.warheadsLand) * o.penBps

/-- **Theorem 3b (Transparent Oceans Collapse Second-Strike Margin & Breach MAD Floor)**. -/
theorem t3_transparent_oceans_erode_deterrence (o : TransparentOceanState) :
    bpsScale - o.vDetectPostBps < 7000 ∧ 7000 ≤ bpsScale - o.vDetectNowBps ∧
    o.totalRetalCap o.vDetectPostBps < o.totalRetalCap o.vDetectNowBps ∧
    (o.madTargetBps * o.assuredThreshA * bpsScale ≤ o.totalRetalCap o.vDetectNowBps →
     o.totalRetalCap o.vDetectPostBps < o.madTargetBps * o.assuredThreshA * bpsScale →
     o.totalRetalCap o.vDetectPostBps < o.madTargetBps * o.assuredThreshA * bpsScale ∧
       o.madTargetBps * o.assuredThreshA * bpsScale ≤ o.totalRetalCap o.vDetectNowBps) := by
  rcases o.h_valid with ⟨hws, _, _, _, _, hvn, hvp, _, hpen, _, _, _⟩
  have hsea_lt := int_mul_lt_mul_of_pos_right hws (by omega : bpsScale - o.vDetectPostBps < bpsScale - o.vDetectNowBps)
  have hsum_lt := Int.add_lt_add_right hsea_lt (o.sigmaLandBps * o.warheadsLand)
  have hcap_lt : o.totalRetalCap o.vDetectPostBps < o.totalRetalCap o.vDetectNowBps := by
    unfold TransparentOceanState.totalRetalCap; exact int_mul_lt_mul_of_pos_right hpen hsum_lt
  unfold bpsScale at *; exact ⟨by omega, by omega, hcap_lt, fun h1 h2 => ⟨h2, h1⟩⟩

def witnessSwarmPAC3 : SwarmAttritionModel :=
  ⟨1000, 4000, 2, 2, 5000, 35, 200, 215, 8500, by decide, by decide, by decide⟩
def witnessSSBNTransparent : TransparentOceanState :=
  ⟨1200, 570, 2000, 500, 7000, 8000, 400, 10000, by decide⟩

theorem t3_witness_swarm_and_ssbn :
    witnessSwarmPAC3.defDrainScaled * 3 ≥ witnessSwarmPAC3.defenderStock0 * bpsScale ∧
    (witnessSSBNTransparent.madTargetBps * witnessSSBNTransparent.assuredThreshA * bpsScale ≤
      witnessSSBNTransparent.totalRetalCap witnessSSBNTransparent.vDetectNowBps) ∧
    (witnessSSBNTransparent.totalRetalCap witnessSSBNTransparent.vDetectPostBps <
      witnessSSBNTransparent.madTargetBps * witnessSSBNTransparent.assuredThreshA * bpsScale) := by
  unfold SwarmAttritionModel.defDrainScaled TransparentOceanState.totalRetalCap
    witnessSwarmPAC3 witnessSSBNTransparent bpsScale
  decide

/-! ============================================================================
    Theorem 4: OODA Compression & Bilateral Homogeneous NC3 Common-Cause Surge
    ============================================================================ -/

def bilateralNC3EscalationScaled (betaNC3Bps pFABps : Int) : Int :=
  betaNC3Bps * pFABps * bpsScale + (bpsScale - betaNC3Bps) * pFABps * pFABps

def bilateralIndepEscalationScaled (pFABps : Int) : Int := pFABps * pFABps * bpsScale

/-- **Theorem 4a (Bilateral NC3 Common-Cause Excess & Strict Monotonicity)**. -/
theorem t4_bilateral_nc3_common_cause_properties :
    (∀ beta pFA : Int, bilateralNC3EscalationScaled beta pFA - bilateralIndepEscalationScaled pFA =
      beta * pFA * (bpsScale - pFA)) ∧
    (∀ beta pFA : Int, 0 < beta → 0 < pFA → pFA < bpsScale →
      bilateralIndepEscalationScaled pFA < bilateralNC3EscalationScaled beta pFA) ∧
    (∀ b1 b2 pFA : Int, b1 < b2 → 0 < pFA → pFA < bpsScale →
      bilateralNC3EscalationScaled b1 pFA < bilateralNC3EscalationScaled b2 pFA) ∧
    (∀ beta p1 p2 : Int, 0 ≤ beta → beta ≤ bpsScale → 0 ≤ p1 → p1 < p2 → p2 ≤ bpsScale →
      bilateralNC3EscalationScaled beta p1 < bilateralNC3EscalationScaled beta p2) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro beta pFA; unfold bilateralNC3EscalationScaled bilateralIndepEscalationScaled bpsScale; grind
  · intro beta pFA hb hp1 hp2
    have hid : bilateralNC3EscalationScaled beta pFA - bilateralIndepEscalationScaled pFA =
        beta * pFA * (bpsScale - pFA) := by
      unfold bilateralNC3EscalationScaled bilateralIndepEscalationScaled bpsScale; grind
    have := Int.mul_pos (Int.mul_pos hb hp1) (by omega : 0 < bpsScale - pFA); omega
  · intro b1 b2 pFA hlt hp1 hp2
    have hid : bilateralNC3EscalationScaled b2 pFA - bilateralNC3EscalationScaled b1 pFA =
        (b2 - b1) * pFA * (bpsScale - pFA) := by
      unfold bilateralNC3EscalationScaled bpsScale; grind
    have := Int.mul_pos (Int.mul_pos (by omega : 0 < b2 - b1) hp1) (by omega : 0 < bpsScale - pFA); omega
  · intro beta p1 p2 hb0 hb1 hp1 hplt hp2
    have hsq_pos : 0 < p2 * p2 - p1 * p1 := by
      have hid : p2 * p2 - p1 * p1 = (p2 - p1) * (p1 + p2) := by grind
      rw [hid]; exact Int.mul_pos (by omega) (by omega)
    have hid : bilateralNC3EscalationScaled beta p2 - bilateralNC3EscalationScaled beta p1 =
        beta * (p2 - p1) * bpsScale + (bpsScale - beta) * (p2 * p2 - p1 * p1) := by
      unfold bilateralNC3EscalationScaled; grind
    have ht2 := Int.mul_nonneg (by omega : 0 ≤ bpsScale - beta) (Int.le_of_lt hsq_pos)
    by_cases hbz : beta = 0
    · subst hbz; have := Int.mul_pos (by decide : 0 < bpsScale - 0) hsq_pos; omega
    · have := Int.mul_pos (Int.mul_pos (by omega : 0 < beta) (by omega : 0 < p2 - p1)) (by decide : 0 < bpsScale); omega

/-- **Theorem 4b (H4-T2 OODA Removal × C5 NC3 Compounding Flash-War Amplification)**. -/
theorem t4_ooda_removal_compounds_nc3_flash_war
    (S : StrategicControlAxioms) {betaNC3Bps pFACalmBps pFACompBps : Int}
    (hb0 : 0 < betaNC3Bps) (hb1 : betaNC3Bps ≤ bpsScale)
    (hp1 : 0 < pFACalmBps) (hp12 : pFACalmBps < pFACompBps) (hp2 : pFACompBps < bpsScale) :
    StrategicControlAxioms.accFlashHazard S.rFABase S.eHCalmBps S.pExecBps <
      StrategicControlAxioms.accFlashHazard S.rFASpoof S.eHCompressedBps S.pExecBps ∧
    StrategicControlAxioms.accFlashHazard S.rFASpoof S.eHCompressedBps S.pExecBps ≤
      StrategicControlAxioms.accFlashHazard S.rFASpoof 0 S.pExecBps ∧
    bilateralIndepEscalationScaled pFACalmBps < bilateralNC3EscalationScaled betaNC3Bps pFACompBps ∧
    bilateralNC3EscalationScaled betaNC3Bps pFACalmBps < bilateralNC3EscalationScaled betaNC3Bps pFACompBps := by
  rcases S.h_a9_ooda_valid with ⟨hr1, hr2, he_nn, he_lt, _, hp_pos, _⟩
  have hsingle : StrategicControlAxioms.accFlashHazard S.rFABase S.eHCalmBps S.pExecBps <
      StrategicControlAxioms.accFlashHazard S.rFASpoof S.eHCompressedBps S.pExecBps := by
    unfold StrategicControlAxioms.accFlashHazard
    have s1 := int_mul_lt_mul_of_pos_left hr1 (by omega : bpsScale - S.eHCalmBps < bpsScale - S.eHCompressedBps)
    have s2 := Int.mul_le_mul_of_nonneg_right hr2 (by omega : 0 ≤ bpsScale - S.eHCompressedBps)
    exact int_mul_lt_mul_of_pos_right hp_pos (Int.lt_of_lt_of_le s1 s2)
  have hzero_max : StrategicControlAxioms.accFlashHazard S.rFASpoof S.eHCompressedBps S.pExecBps ≤
      StrategicControlAxioms.accFlashHazard S.rFASpoof 0 S.pExecBps := by
    unfold StrategicControlAxioms.accFlashHazard
    have hm := Int.mul_le_mul_of_nonneg_left (by omega : bpsScale - S.eHCompressedBps ≤ bpsScale - 0)
      (Int.le_of_lt (Int.lt_of_lt_of_le hr1 hr2))
    exact Int.mul_le_mul_of_nonneg_right hm (Int.le_of_lt hp_pos)
  have hprop := t4_bilateral_nc3_common_cause_properties
  have hmono_p := hprop.2.2.2 betaNC3Bps pFACalmBps pFACompBps (Int.le_of_lt hb0) hb1 (Int.le_of_lt hp1) hp12 (Int.le_of_lt hp2)
  have hexcess := hprop.2.1 betaNC3Bps pFACalmBps hb0 hp1 (Int.lt_trans hp12 hp2)
  exact ⟨hsingle, hzero_max, Int.lt_trans hexcess hmono_p, hmono_p⟩

theorem t4_witness_ooda_and_nc3_amplification :
    let s := earth2026CalibratedModel.strategic
    StrategicControlAxioms.accFlashHazard s.rFABase s.eHCalmBps s.pExecBps * 3 <
      StrategicControlAxioms.accFlashHazard s.rFASpoof s.eHCompressedBps s.pExecBps ∧
    StrategicControlAxioms.accFlashHazard s.rFABase s.eHCalmBps s.pExecBps * 5 =
      StrategicControlAxioms.accFlashHazard s.rFABase 0 s.pExecBps ∧
    bilateralIndepEscalationScaled 500 * 6 < bilateralNC3EscalationScaled 3000 500 := by
  unfold StrategicControlAxioms.accFlashHazard bilateralIndepEscalationScaled
    bilateralNC3EscalationScaled earth2026CalibratedModel bpsScale
  decide

/-! ============================================================================
    Theorem 5: Zero-Mutiny Algorithmic Leviathan & Root-Key Fragility Conservation
    ============================================================================ -/

/-- **Theorem 5a (Zero-Mutiny Biconditional & Strict Antitonicity in `α_mech`)**. -/
theorem t5_zero_mutiny_iff_and_antitone (S : StrategicControlAxioms)
    {alpha1 alpha2 : Int} (h12 : alpha1 < alpha2) :
    (S.hMobPressure * (bpsScale - alpha2) * S.pMutinyBps <
       S.hMobPressure * (bpsScale - alpha1) * S.pMutinyBps) ∧
    (S.bottomUpRevHazard = 0 ↔ S.alphaMechBps = bpsScale) := by
  rcases S.h_a10_leviathan with ⟨_, ha1, hmob, hmut, _⟩
  refine ⟨int_mul_lt_mul_of_pos_right hmut (int_mul_lt_mul_of_pos_left hmob (by omega)), ?_⟩
  unfold StrategicControlAxioms.bottomUpRevHazard
  constructor
  · intro hz; by_cases heq : S.alphaMechBps = bpsScale
    · exact heq
    · have := Int.mul_pos (Int.mul_pos hmob (by omega : 0 < bpsScale - S.alphaMechBps)) hmut; omega
  · intro heq; rw [heq]; simp

/-- **Theorem 5b (Universal Fragility Conservation & Root-Key Singularity Concentration)**. -/
theorem t5_fragility_conservation_and_root_key_transfer (S : StrategicControlAxioms) :
    bpsScale * (S.hMobPressure * S.pMutinyBps) * S.chiOpaqueBps ≤
      S.bottomUpRevHazard * S.chiOpaqueBps + S.coupHazard * S.kKeyCustodians * (S.hMobPressure * S.pMutinyBps) ∧
    (∀ thresh : Int, 0 < thresh → S.alphaMechBps = bpsScale → ¬ (thresh ≤ S.bottomUpRevHazard) ∧ 0 < S.coupHazard) ∧
    (∀ S2 : StrategicControlAxioms, S.alphaMechBps ≤ S2.alphaMechBps → S.chiOpaqueBps ≤ S2.chiOpaqueBps →
      0 < S.alphaMechBps → S2.kKeyCustodians < S.kKeyCustodians →
      S.coupHazard * S.kKeyCustodians = S.alphaMechBps * S.chiOpaqueBps → S.coupHazard < S2.coupHazard) := by
  rcases S.h_a10_leviathan with ⟨_, _, hmob, hmut, hchi, hk1, hcons⟩
  refine ⟨?_, ?_, ?_⟩
  · unfold StrategicControlAxioms.bottomUpRevHazard
    have hterm2 := Int.mul_le_mul_of_nonneg_right hcons (Int.mul_nonneg (Int.le_of_lt hmob) (Int.le_of_lt hmut))
    have hid : (S.hMobPressure * (bpsScale - S.alphaMechBps) * S.pMutinyBps) * S.chiOpaqueBps +
        S.alphaMechBps * S.chiOpaqueBps * (S.hMobPressure * S.pMutinyBps) =
        bpsScale * (S.hMobPressure * S.pMutinyBps) * S.chiOpaqueBps := by grind
    omega
  · intro thresh hth hfull
    have hzero := (t5_zero_mutiny_iff_and_antitone S (by decide : (0 : Int) < 1)).2.mpr hfull
    have h2 : 0 < S.coupHazard * S.kKeyCustodians :=
      Int.lt_of_lt_of_le (by rw [hfull]; exact Int.mul_pos (by decide) hchi) hcons
    have hcpos : 0 < S.coupHazard := by
      by_cases hc : 0 < S.coupHazard
      · exact hc
      · have := Int.mul_nonpos_of_nonpos_of_nonneg (by omega : S.coupHazard ≤ 0) (Int.le_of_lt hk1); omega
    exact ⟨by omega, hcpos⟩
  · intro S2 ha_le hchi_le ha_pos hk_lt htight
    rcases S2.h_a10_leviathan with ⟨_, _, _, _, _, hk2, hcons2⟩
    have hm1 := int_mul_le_mul_of_nonneg ha_le hchi_le (Int.le_of_lt hchi) (by omega)
    have hpos1 : 0 < S.coupHazard * S.kKeyCustodians := by rw [htight]; exact Int.mul_pos ha_pos hchi
    have hc1_pos : 0 < S.coupHazard := by
      by_cases hc : 0 < S.coupHazard
      · exact hc
      · have := Int.mul_nonpos_of_nonpos_of_nonneg (by omega : S.coupHazard ≤ 0) (Int.le_of_lt hk1); omega
    have hlt_k := int_mul_lt_mul_of_pos_left hc1_pos hk_lt; rw [htight] at hlt_k
    exact int_lt_of_mul_lt_right_pos hk2 (Int.lt_of_lt_of_le hlt_k (Int.le_trans hm1 hcons2))

/-! ============================================================================
    Theorem 6: Kish Effective Gatekeeper Ceiling & Autocratic Purge Paradox
    ============================================================================ -/

def kishEffScaled (k rhoBps : Nat) : Nat := k * 100000000 / (10000 + (k - 1) * rhoBps)

def kishEffQ (k : Nat) (hk : 1 ≤ k) (rhoBps : Int) (hr : 0 < rhoBps) : QPos :=
  ⟨(k : Int) * bpsScale, (bpsScale + ((k : Int) - 1) * rhoBps).toNat, by
    have := Int.mul_nonneg (by omega : (0 : Int) ≤ (k : Int) - 1) (Int.le_of_lt hr); unfold bpsScale; omega⟩

def rhoInvQ (rhoBps : Int) (hr : 0 < rhoBps) : QPos := ⟨bpsScale, rhoBps.toNat, by omega⟩

theorem kishEffQ_pos (k : Nat) (hk : 1 ≤ k) (rhoBps : Int) (hr : 0 < rhoBps) :
    (kishEffQ k hk rhoBps hr).isPos := by
  unfold QPos.isPos kishEffQ bpsScale; exact Int.mul_pos (by omega) (by decide)

theorem kishEffQ_antitone_rho (k : Nat) (hk : 2 ≤ k) {r1 r2 : Int}
    (hr1 : 0 < r1) (hr2 : 0 < r2) (hlt : r1 < r2) :
    kishEffQ k (by omega) r2 hr2 < kishEffQ k (by omega) r1 hr1 := by
  change (kishEffQ k (by omega) r2 hr2).num * (kishEffQ k (by omega) r1 hr1).denInt <
         (kishEffQ k (by omega) r1 hr1).num * (kishEffQ k (by omega) r2 hr2).denInt
  unfold kishEffQ QPos.denInt bpsScale; dsimp only
  have := Int.mul_nonneg (by omega : (0 : Int) ≤ (k : Int) - 1) (Int.le_of_lt hr1)
  have := Int.mul_nonneg (by omega : (0 : Int) ≤ (k : Int) - 1) (Int.le_of_lt hr2)
  have hd1 : ((10000 + ((k : Int) - 1) * r1).toNat : Int) = 10000 + ((k : Int) - 1) * r1 := by omega
  have hd2 : ((10000 + ((k : Int) - 1) * r2).toNat : Int) = 10000 + ((k : Int) - 1) * r2 := by omega
  rw [hd1, hd2]
  have hden := int_mul_lt_mul_of_pos_left (by omega : 0 < (k : Int) - 1) hlt
  exact int_mul_lt_mul_of_pos_left (Int.mul_pos (by omega : (0 : Int) < (k : Int)) (by decide)) (by omega)

/-- **Theorem 6a (Kish Common-Cause Ceiling `< 1 / ρ_c` & Homogeneous Saturation)**. -/
theorem t6_kish_saturation_ceiling (k : Nat) (hk : 1 ≤ k) (rhoBps : Int)
    (hr0 : 0 < rhoBps) (hr1 : rhoBps < bpsScale) :
    kishEffQ k hk rhoBps hr0 < rhoInvQ rhoBps hr0 ∧
    (∀ kNat rhoNat : Nat, 1 ≤ kNat → 0 < rhoNat → rhoNat ≤ 10000 → kishEffScaled kNat rhoNat ≤ 100000000 / rhoNat) ∧
    (∀ k1 k2 : Nat, (h1 : 1 ≤ k1) → (h2 : 1 ≤ k2) → k1 ≤ k2 →
      kishEffQ k1 h1 rhoBps hr0 ≤ kishEffQ k2 h2 rhoBps hr0) := by
  refine ⟨?_, ?_, ?_⟩
  · change (kishEffQ k hk rhoBps hr0).num * (rhoInvQ rhoBps hr0).denInt <
           (rhoInvQ rhoBps hr0).num * (kishEffQ k hk rhoBps hr0).denInt
    unfold kishEffQ rhoInvQ QPos.denInt bpsScale; dsimp only
    have := Int.mul_nonneg (by omega : (0 : Int) ≤ (k : Int) - 1) (Int.le_of_lt hr0)
    have hd1 : ((10000 + ((k : Int) - 1) * rhoBps).toNat : Int) = 10000 + ((k : Int) - 1) * rhoBps := by omega
    have hd2 : (rhoBps.toNat : Int) = rhoBps := by omega
    rw [hd1, hd2]
    have hcore : (k : Int) * rhoBps < 10000 + ((k : Int) - 1) * rhoBps := by
      have hid : (k : Int) * rhoBps - ((k : Int) - 1) * rhoBps = rhoBps := by grind
      unfold bpsScale at hr1; omega
    have hlt := int_mul_lt_mul_of_pos_left (by decide : (0 : Int) < 10000) hcore; grind
  · intro kNat rhoNat hkNat hrPos _; unfold kishEffScaled
    have hden : kNat * rhoNat ≤ 10000 + (kNat - 1) * rhoNat := by
      have hk1 : kNat = 1 + (kNat - 1) := by omega
      have hmul : kNat * rhoNat = rhoNat + (kNat - 1) * rhoNat := by
        conv => lhs; rw [hk1]; rw [Nat.add_mul, Nat.one_mul]
      omega
    have hstep : kNat * 100000000 / (10000 + (kNat - 1) * rhoNat) ≤ kNat * 100000000 / (kNat * rhoNat) :=
      Nat.div_le_div_left hden (Nat.mul_pos (by omega) hrPos)
    have hcancel : kNat * 100000000 / (kNat * rhoNat) = 100000000 / rhoNat :=
      Nat.mul_div_mul_left 100000000 rhoNat (by omega)
    omega
  · intro k1 k2 h1 h2 hk12
    change (kishEffQ k1 h1 rhoBps hr0).num * (kishEffQ k2 h2 rhoBps hr0).denInt ≤
           (kishEffQ k2 h2 rhoBps hr0).num * (kishEffQ k1 h1 rhoBps hr0).denInt
    unfold kishEffQ QPos.denInt bpsScale; dsimp only
    have := Int.mul_nonneg (by omega : (0 : Int) ≤ (k1 : Int) - 1) (Int.le_of_lt hr0)
    have := Int.mul_nonneg (by omega : (0 : Int) ≤ (k2 : Int) - 1) (Int.le_of_lt hr0)
    have hd1 : ((10000 + ((k1 : Int) - 1) * rhoBps).toNat : Int) = 10000 + ((k1 : Int) - 1) * rhoBps := by omega
    have hd2 : ((10000 + ((k2 : Int) - 1) * rhoBps).toNat : Int) = 10000 + ((k2 : Int) - 1) * rhoBps := by omega
    rw [hd1, hd2]
    have hdiff_nn := Int.mul_nonneg (by unfold bpsScale at hr1; omega : 0 ≤ 10000 - rhoBps)
      (by have := Int.ofNat_le.mpr hk12; omega : 0 ≤ (k2 : Int) - (k1 : Int))
    have h10k := Int.mul_nonneg (by decide : (0 : Int) ≤ 10000) hdiff_nn
    have hid : ((k2 : Int) * 10000) * (10000 + ((k1 : Int) - 1) * rhoBps) -
        ((k1 : Int) * 10000) * (10000 + ((k2 : Int) - 1) * rhoBps) =
        10000 * ((10000 - rhoBps) * ((k2 : Int) - (k1 : Int))) := by grind
    omega

def collusionDeficitQ (k : Nat) (hk : 1 ≤ k) (rho : Int) (hr : 0 < rho) (incentive coupGain : Int) : QPos :=
  let m := kishEffQ k hk rho hr
  let ratio := QPos.divPos (QPos.ofInt coupGain) m (kishEffQ_pos k hk rho hr)
  if QPos.ofInt incentive ≤ ratio then ratio - QPos.ofInt incentive else QPos.zero

theorem collusionDeficitQ_nonneg (k : Nat) (hk : 1 ≤ k) (rho : Int) (hr : 0 < rho) (inc gain : Int) :
    (collusionDeficitQ k hk rho hr inc gain).isNonneg := by
  unfold collusionDeficitQ
  by_cases hle : QPos.ofInt inc ≤ QPos.divPos (QPos.ofInt gain) (kishEffQ k hk rho hr) (kishEffQ_pos k hk rho hr)
  · simp only [hle, ite_true]; exact qpos_sub_nonneg_of_le hle
  · simp only [hle, ite_false]; exact Int.le_refl 0

theorem collusionDeficitQ_mono {m1 m2 : QPos} (hm1 : m1.isPos) (hm2 : m2.isPos)
    (hm_le : m2 ≤ m1) {inc1 inc2 gain : Int} (hgain : 0 ≤ gain) (hinc : inc2 ≤ inc1) :
    (if QPos.ofInt inc1 ≤ QPos.divPos (QPos.ofInt gain) m1 hm1
      then QPos.divPos (QPos.ofInt gain) m1 hm1 - QPos.ofInt inc1 else QPos.zero) ≤
    (if QPos.ofInt inc2 ≤ QPos.divPos (QPos.ofInt gain) m2 hm2
      then QPos.divPos (QPos.ofInt gain) m2 hm2 - QPos.ofInt inc2 else QPos.zero) := by
  have hr_le := @QPos.divPos_antitone_right (QPos.ofInt gain) m2 m1 hgain hm2 hm1 hm_le
  have hinc_le : QPos.ofInt inc2 ≤ QPos.ofInt inc1 := by change inc2 * 1 ≤ inc1 * 1; omega
  by_cases h1 : QPos.ofInt inc1 ≤ QPos.divPos (QPos.ofInt gain) m1 hm1
  · by_cases h2 : QPos.ofInt inc2 ≤ QPos.divPos (QPos.ofInt gain) m2 hm2
    · simp only [h1, h2, ite_true]; exact QPos.sub_le_sub hr_le hinc_le
    · exfalso; exact h2 (QPos.le_trans hinc_le (QPos.le_trans h1 hr_le))
  · by_cases h2 : QPos.ofInt inc2 ≤ QPos.divPos (QPos.ofInt gain) m2 hm2
    · simp only [h1, h2, ite_false, ite_true]; rw [← QPos.nonneg_iff_zero_le]; exact qpos_sub_nonneg_of_le h2
    · simp only [h1, h2, ite_false]; exact QPos.le_refl QPos.zero

def unifiedCoupHazardQ (k : Nat) (hk : 1 ≤ k) (rho : Int) (hr : 0 < rho)
    (alpha chiLam etaColl incentive coupGain hDec : Int) : QPos :=
  let m := kishEffQ k hk rho hr
  let base := QPos.divPos (QPos.ofInt chiLam) m (kishEffQ_pos k hk rho hr)
  let mult := QPos.one + QPos.ofInt etaColl * collusionDeficitQ k hk rho hr incentive coupGain
  QPos.ofInt alpha * (base * mult + QPos.ofInt hDec)

/-- **Theorem 6b (Autocratic Loyalty Purge Paradox: C5-T1c & Unified Coup Hazard Surge)**. -/
theorem t6_autocratic_loyalty_purge_paradox :
    (∀ k rhoBps incentive coupGain : Nat, 1 ≤ k → 0 < rhoBps → rhoBps ≤ 10000 →
      incentive * (100000000 / rhoBps) ≤ coupGain * 10000 →
      ¬ (coupGain * 10000 < incentive * kishEffScaled k rhoBps)) ∧
    (∀ (k : Nat) (hk : 2 ≤ k) (r1 r2 : Int) (hr1 : 0 < r1) (hr2 : 0 < r2), r1 < r2 →
      ∀ (alpha chiLam etaColl inc1 inc2 gain hDec1 hDec2 : Int),
        0 < alpha → 0 < chiLam → 0 ≤ etaColl → 0 ≤ gain → inc2 ≤ inc1 → hDec1 ≤ hDec2 →
        unifiedCoupHazardQ k (by omega) r1 hr1 alpha chiLam etaColl inc1 gain hDec1 <
        unifiedCoupHazardQ k (by omega) r2 hr2 alpha chiLam etaColl inc2 gain hDec2) ∧
    (kishEffScaled 500 5500 < 20000 ∧ kishEffScaled 15 1000 > 60000) := by
  refine ⟨?_, ?_, by decide, by decide⟩
  · intro k rhoBps incentive coupGain hk hr0 hr1 htrap
    have hceil := (t6_kish_saturation_ceiling 1 (by decide) 5000 (by decide) (by decide)).2.1 k rhoBps hk hr0 hr1
    have := Nat.mul_le_mul_left incentive hceil; omega
  · intro k hk r1 r2 hr1 hr2 hlt alpha chiLam etaColl inc1 inc2 gain hDec1 hDec2 ha hcl heta hgain hinc hdec
    have hm_lt := kishEffQ_antitone_rho k hk hr1 hr2 hlt
    have hm1 := kishEffQ_pos k (by omega) r1 hr1; have hm2 := kishEffQ_pos k (by omega) r2 hr2
    have hbase_lt : QPos.divPos (QPos.ofInt chiLam) (kishEffQ k (by omega) r1 hr1) hm1 <
        QPos.divPos (QPos.ofInt chiLam) (kishEffQ k (by omega) r2 hr2) hm2 := by
      unfold QPos.divPos
      have hinv_lt : (kishEffQ k (by omega) r1 hr1).inv hm1 < (kishEffQ k (by omega) r2 hr2).inv hm2 := by
        change (kishEffQ k (by omega) r1 hr1).denInt * (kishEffQ k (by omega) r2 hr2).num <
               (kishEffQ k (by omega) r2 hr2).denInt * (kishEffQ k (by omega) r1 hr1).num
        change (kishEffQ k (by omega) r2 hr2).num * (kishEffQ k (by omega) r1 hr1).denInt <
               (kishEffQ k (by omega) r1 hr1).num * (kishEffQ k (by omega) r2 hr2).denInt at hm_lt; grind
      exact QPos.mul_lt_mul_of_pos_left hcl hinv_lt
    have hdef_le : collusionDeficitQ k (by omega) r1 hr1 inc1 gain ≤ collusionDeficitQ k (by omega) r2 hr2 inc2 gain := by
      unfold collusionDeficitQ; exact collusionDeficitQ_mono hm1 hm2 (QPos.le_of_lt hm_lt) hgain hinc
    have heta_nn : (QPos.ofInt etaColl).isNonneg := heta
    have hmult_le := QPos.add_le_add (QPos.le_refl QPos.one) (QPos.mul_le_mul_of_nonneg_left heta_nn hdef_le)
    have hmult1_pos := qpos_one_add_nonneg_pos (QPos.mul_nonneg heta_nn (collusionDeficitQ_nonneg k (by omega) r1 hr1 inc1 gain))
    have hbase2_nn : (QPos.divPos (QPos.ofInt chiLam) (kishEffQ k (by omega) r2 hr2) hm2).isNonneg :=
      Int.le_of_lt (QPos.mul_pos hcl (by change 0 < (kishEffQ k (by omega) r2 hr2).denInt; exact QPos.denInt_pos _))
    have hprod_lt := QPos.lt_of_lt_of_le (QPos.mul_lt_mul_of_pos_right hmult1_pos hbase_lt) (QPos.mul_le_mul_of_nonneg_left hbase2_nn hmult_le)
    have hsum_lt := QPos.lt_of_lt_of_le (QPos.add_lt_add_left hprod_lt (QPos.ofInt hDec1))
      (QPos.add_le_add (by change hDec1 * 1 ≤ hDec2 * 1; omega : QPos.ofInt hDec1 ≤ QPos.ofInt hDec2) (QPos.le_refl _))
    have hsum_lt' := QPos.lt_of_le_of_lt (QPos.le_of_equiv (QPos.add_comm _ _))
      (QPos.lt_of_lt_of_le hsum_lt (QPos.le_of_equiv (QPos.equiv_symm (QPos.add_comm _ _))))
    exact QPos.mul_lt_mul_of_pos_left ha hsum_lt'

/-! ============================================================================
    Theorem 7: 25ms Speed-of-Light Coherence Radius & Relativistic Sharding
    ============================================================================ -/

structure SpatialCoherenceLink where
  distKm : Int
  detourBps : Int
  signalSpeedKmPerSec : Int
  lightSpeedKmPerSec : Int
  tauGammaMs : Int
  h_valid : 0 < distKm ∧ bpsScale ≤ detourBps ∧
            0 < signalSpeedKmPerSec ∧ signalSpeedKmPerSec ≤ lightSpeedKmPerSec ∧ 0 < tauGammaMs

namespace SpatialCoherenceLink
def exceedsCoherenceRTT (L : SpatialCoherenceLink) : Prop :=
  L.tauGammaMs * L.signalSpeedKmPerSec * 10 < 2 * L.distKm * L.detourBps
def exceedsVacuumLightLimit (L : SpatialCoherenceLink) : Prop :=
  L.tauGammaMs * L.lightSpeedKmPerSec * 10 < 2 * L.distKm * bpsScale
def isCoherentLink (L : SpatialCoherenceLink) : Prop :=
  2 * L.distKm * L.detourBps ≤ L.tauGammaMs * L.signalSpeedKmPerSec * 10
end SpatialCoherenceLink

/-- **Theorem 7a (Relativistic Sharding, Vacuum Impossibility & Moloch Reactivation)**. -/
theorem t7_relativistic_sharding_and_moloch_reactivation :
    (∀ L : SpatialCoherenceLink, L.exceedsVacuumLightLimit → L.exceedsCoherenceRTT) ∧
    (∀ L₁ L₂ : SpatialCoherenceLink, L₁.distKm ≤ L₂.distKm → L₁.detourBps ≤ L₂.detourBps →
      L₂.signalSpeedKmPerSec ≤ L₁.signalSpeedKmPerSec → L₂.tauGammaMs ≤ L₁.tauGammaMs →
      L₁.exceedsCoherenceRTT → L₂.exceedsCoherenceRTT) ∧
    (∀ T : ThermodynamicAxioms, ∀ L : SpatialCoherenceLink,
      L.signalSpeedKmPerSec = T.signalSpeedKmPerSec → L.tauGammaMs = T.gammaWindowMs →
      2 * T.coherenceRadiusKm * 1000 = T.signalSpeedKmPerSec * T.gammaWindowMs →
      T.coherenceRadiusKm * bpsScale < L.distKm * L.detourBps → L.exceedsCoherenceRTT) ∧
    (∀ S : StrategicControlAxioms, ∀ nShards : Int,
      (∀ L : SpatialCoherenceLink, L.exceedsCoherenceRTT → 2 ≤ nShards) →
      ∀ L : SpatialCoherenceLink, L.exceedsCoherenceRTT → 2 ≤ max nShards S.molochN) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro L hvac; rcases L.h_valid with ⟨hd, hdet, _, hvc, ht⟩
    unfold SpatialCoherenceLink.exceedsVacuumLightLimit SpatialCoherenceLink.exceedsCoherenceRTT at *
    have h1 := Int.mul_le_mul_of_nonneg_left hvc (Int.le_of_lt ht)
    have h2 := Int.mul_le_mul_of_nonneg_left hdet (by omega : 0 ≤ 2 * L.distKm)
    have : L.tauGammaMs * L.signalSpeedKmPerSec * 10 ≤ L.tauGammaMs * L.lightSpeedKmPerSec * 10 := by omega
    have : 2 * L.distKm * bpsScale ≤ 2 * L.distKm * L.detourBps := by omega
    omega
  · intro L1 L2 hd hdet hv ht hs1; rcases L1.h_valid with ⟨_, _, _, _, _⟩; rcases L2.h_valid with ⟨_, _, hv2, _, ht2⟩
    unfold SpatialCoherenceLink.exceedsCoherenceRTT at *
    have hm_lhs := int_mul_le_mul_of_nonneg hd hdet (by unfold bpsScale at *; omega) (by omega)
    have hm_rhs := int_mul_le_mul_of_nonneg ht hv (by omega) (by omega)
    have e1 : 2 * L1.distKm * L1.detourBps = 2 * (L1.distKm * L1.detourBps) := by grind
    have e2 : 2 * L2.distKm * L2.detourBps = 2 * (L2.distKm * L2.detourBps) := by grind
    have ha2 : L2.tauGammaMs * L2.signalSpeedKmPerSec * 10 ≤ L1.tauGammaMs * L1.signalSpeedKmPerSec * 10 := by omega
    omega
  · intro T L hspd htau htight hfar; unfold SpatialCoherenceLink.exceedsCoherenceRTT; rw [hspd, htau]
    have hmul := congrArg (· * 10) htight
    have hid1 : (2 * T.coherenceRadiusKm * 1000) * 10 = 2 * (T.coherenceRadiusKm * bpsScale) := by unfold bpsScale; grind
    have hid2 : (T.signalSpeedKmPerSec * T.gammaWindowMs) * 10 = T.gammaWindowMs * T.signalSpeedKmPerSec * 10 := by grind
    have hid3 : 2 * (L.distKm * L.detourBps) = 2 * L.distKm * L.detourBps := by grind
    omega
  · intro S nShards hsh L hex; have := hsh L hex; omega

def linkNY_DC_Boston     : SpatialCoherenceLink := ⟨700, 14000, 200000, 300000, 25, by decide⟩
def linkBeijing_Shanghai : SpatialCoherenceLink := ⟨1070, 14000, 200000, 300000, 25, by decide⟩
def linkBeijing_Urumqi   : SpatialCoherenceLink := ⟨2410, 14000, 200000, 300000, 25, by decide⟩
def linkSF_NY            : SpatialCoherenceLink := ⟨4130, 14000, 200000, 300000, 25, by decide⟩
def linkEarth_LEO        : SpatialCoherenceLink := ⟨600, 10000, 300000, 300000, 25, by decide⟩
def linkEarth_Moon       : SpatialCoherenceLink := ⟨384400, 10000, 300000, 300000, 25, by decide⟩
def linkEarthAntipodal   : SpatialCoherenceLink := ⟨20000, 10000, 300000, 300000, 25, by decide⟩

/-- **Theorem 7b (Verified Continental, Earth–Moon & Global Anti-Leviathan Witnesses)**. -/
theorem t7_witness_continental_and_earth_moon_sharding :
    linkNY_DC_Boston.isCoherentLink ∧ linkBeijing_Shanghai.isCoherentLink ∧ linkEarth_LEO.isCoherentLink ∧
    linkBeijing_Urumqi.exceedsCoherenceRTT ∧ linkSF_NY.exceedsCoherenceRTT ∧
    linkEarth_Moon.exceedsVacuumLightLimit ∧ linkEarthAntipodal.exceedsVacuumLightLimit := by
  unfold SpatialCoherenceLink.isCoherentLink SpatialCoherenceLink.exceedsCoherenceRTT
    SpatialCoherenceLink.exceedsVacuumLightLimit linkNY_DC_Boston linkBeijing_Shanghai
    linkEarth_LEO linkBeijing_Urumqi linkSF_NY linkEarth_Moon linkEarthAntipodal bpsScale
  decide

/-! ============================================================================
    Theorem 8: Buchanan–Tullock Consensus Gridlock & Quadripolar Phase Partition
    ============================================================================ -/

def tcStarWithBotJump (tcBaseBps botShareBps : Int) : Int := if 6500 < botShareBps then tcBaseBps + 6500 else tcBaseBps

inductive PolityAttractor where
  | ComputeHegemon | AlgorithmicLeviathan | ProtocolCityState | SanctuaryOrBuffer
  deriving DecidableEq, Repr

inductive Pole4Subtype where | CovenantSanctuary | FailedBufferZone deriving DecidableEq, Repr

structure SovereignPolityState where
  sCompBps : Int
  fTaxBps : Int
  mForceBps : Int
  alphaMechBps : Int
  tcStarBps : Int
  vGovBps : Int
  hasUmbrella : Bool
  hasOrdnungCovenant : Bool
  zetaGeoBps : Int
  zetaCritBps : Int
  h_bounds : 0 ≤ sCompBps ∧ sCompBps ≤ bpsScale ∧ 0 ≤ fTaxBps ∧ fTaxBps ≤ bpsScale ∧
             0 ≤ mForceBps ∧ mForceBps ≤ bpsScale ∧ 0 ≤ alphaMechBps ∧ alphaMechBps ≤ bpsScale ∧
             0 < tcStarBps ∧ 0 < vGovBps ∧ 0 ≤ zetaGeoBps ∧ zetaGeoBps ≤ bpsScale ∧
             0 ≤ zetaCritBps ∧ zetaCritBps ≤ bpsScale

namespace SovereignPolityState
def isClassicWestphalian (p : SovereignPolityState) : Prop :=
  7000 ≤ p.mForceBps ∧ 2000 ≤ p.fTaxBps ∧ p.tcStarBps ≤ p.vGovBps ∧ p.sCompBps < 1500 ∧ p.hasUmbrella = false
def classifyPolity (p : SovereignPolityState) : PolityAttractor :=
  if 1500 ≤ p.sCompBps ∧ 7000 ≤ p.mForceBps ∧ 2000 ≤ p.fTaxBps then .ComputeHegemon
  else if 7000 ≤ p.mForceBps ∧ 7000 ≤ p.alphaMechBps then .AlgorithmicLeviathan
  else if p.hasOrdnungCovenant = false ∧ p.hasUmbrella = true ∧ p.tcStarBps ≤ p.vGovBps ∧ 1000 ≤ p.fTaxBps then .ProtocolCityState
  else .SanctuaryOrBuffer
def classifyPole4 (p : SovereignPolityState) : Pole4Subtype :=
  if p.hasOrdnungCovenant = true ∧ p.hasUmbrella = true ∧ p.zetaGeoBps ≤ p.zetaCritBps then .CovenantSanctuary else .FailedBufferZone
end SovereignPolityState

/-- **Theorem 8a (Buchanan–Tullock Consensus Gridlock & Westphalian Collapse)**. -/
theorem t8_consensus_gridlock_and_westphalian_collapse :
    (∀ botShare : Int, 6500 < botShare →
      earth2026CalibratedModel.epistemic.tcGridlockBps ≤ tcStarWithBotJump earth2026CalibratedModel.epistemic.tcStarBps botShare) ∧
    (∀ p : SovereignPolityState, (p.fTaxBps < 2000 ∨ p.mForceBps < 7000 ∨ p.vGovBps < p.tcStarBps) → ¬ p.isClassicWestphalian) := by
  constructor
  · intro botShare hbot; unfold tcStarWithBotJump earth2026CalibratedModel; simp [hbot]
  · intro p hshock ⟨hm, hf, htc, _, _⟩; rcases hshock with h1 | h2 | h3 <;> omega

/-- **Theorem 8b (Quadripolar Complete Classification & Pole-4 Bifurcation Theorem)**. -/
theorem t8_quadripolar_complete_classification (p : SovereignPolityState) :
    (p.classifyPolity = .ComputeHegemon ↔ 1500 ≤ p.sCompBps ∧ 7000 ≤ p.mForceBps ∧ 2000 ≤ p.fTaxBps) ∧
    (p.classifyPolity = .AlgorithmicLeviathan ↔ ¬ (1500 ≤ p.sCompBps ∧ 7000 ≤ p.mForceBps ∧ 2000 ≤ p.fTaxBps) ∧
      7000 ≤ p.mForceBps ∧ 7000 ≤ p.alphaMechBps) ∧
    (p.classifyPolity = .ProtocolCityState ↔ ¬ (1500 ≤ p.sCompBps ∧ 7000 ≤ p.mForceBps ∧ 2000 ≤ p.fTaxBps) ∧
      ¬ (7000 ≤ p.mForceBps ∧ 7000 ≤ p.alphaMechBps) ∧
      p.hasOrdnungCovenant = false ∧ p.hasUmbrella = true ∧ p.tcStarBps ≤ p.vGovBps ∧ 1000 ≤ p.fTaxBps) ∧
    (p.classifyPolity = .SanctuaryOrBuffer ↔ ¬ (1500 ≤ p.sCompBps ∧ 7000 ≤ p.mForceBps ∧ 2000 ≤ p.fTaxBps) ∧
      ¬ (7000 ≤ p.mForceBps ∧ 7000 ≤ p.alphaMechBps) ∧
      ¬ (p.hasOrdnungCovenant = false ∧ p.hasUmbrella = true ∧ p.tcStarBps ≤ p.vGovBps ∧ 1000 ≤ p.fTaxBps)) ∧
    ((p.mForceBps < 7000 ∧ p.hasUmbrella = false) → p.classifyPolity = .SanctuaryOrBuffer) ∧
    ((p.classifyPolity = .SanctuaryOrBuffer ∧ (p.hasUmbrella = false ∨ p.zetaCritBps < p.zetaGeoBps)) →
      p.classifyPole4 = .FailedBufferZone) := by
  unfold SovereignPolityState.classifyPolity SovereignPolityState.classifyPole4
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · split
    · rename_i h1; exact ⟨fun _ => h1, fun _ => rfl⟩
    · rename_i h1; split
      · exact ⟨PolityAttractor.noConfusion, fun h => absurd h h1⟩
      · split <;> exact ⟨PolityAttractor.noConfusion, fun h => absurd h h1⟩
  · split
    · rename_i h1; exact ⟨PolityAttractor.noConfusion, fun ⟨hn, _⟩ => absurd h1 hn⟩
    · rename_i h1; split
      · rename_i h2; exact ⟨fun _ => ⟨h1, h2⟩, fun _ => rfl⟩
      · rename_i h2; split <;> exact ⟨PolityAttractor.noConfusion, fun ⟨_, hc2⟩ => absurd hc2 h2⟩
  · split
    · rename_i h1; exact ⟨PolityAttractor.noConfusion, fun ⟨hn, _⟩ => absurd h1 hn⟩
    · rename_i h1; split
      · rename_i h2; exact ⟨PolityAttractor.noConfusion, fun ⟨_, hn, _⟩ => absurd h2 hn⟩
      · rename_i h2; split
        · rename_i h3; exact ⟨fun _ => ⟨h1, h2, h3⟩, fun _ => rfl⟩
        · rename_i h3; exact ⟨PolityAttractor.noConfusion, fun ⟨_, _, hc3⟩ => absurd hc3 h3⟩
  · split
    · rename_i h1; exact ⟨PolityAttractor.noConfusion, fun ⟨hn, _⟩ => absurd h1 hn⟩
    · rename_i h1; split
      · rename_i h2; exact ⟨PolityAttractor.noConfusion, fun ⟨_, hn, _⟩ => absurd h2 hn⟩
      · rename_i h2; split
        · rename_i h3; exact ⟨PolityAttractor.noConfusion, fun ⟨_, _, hn⟩ => absurd h3 hn⟩
        · rename_i h3; exact ⟨fun _ => ⟨h1, h2, h3⟩, fun _ => rfl⟩
  · rintro ⟨hm, hu⟩
    have h1 : ¬ (1500 ≤ p.sCompBps ∧ 7000 ≤ p.mForceBps ∧ 2000 ≤ p.fTaxBps) := by omega
    have h2 : ¬ (7000 ≤ p.mForceBps ∧ 7000 ≤ p.alphaMechBps) := by omega
    have h3 : ¬ (p.hasOrdnungCovenant = false ∧ p.hasUmbrella = true ∧ p.tcStarBps ≤ p.vGovBps ∧ 1000 ≤ p.fTaxBps) := by simp [hu]
    simp [h1, h2, h3]
  · rintro ⟨_, hfail⟩; rcases hfail with hu | hzeta
    · simp [hu]
    · have hnot : ¬ (p.hasOrdnungCovenant = true ∧ p.hasUmbrella = true ∧ p.zetaGeoBps ≤ p.zetaCritBps) := by omega
      simp [hnot]

def polityWitnessHegemon   : SovereignPolityState := ⟨5500, 2400, 8800, 5000, 30000, 26000, false, false, 3000, 2000, by decide⟩
def polityWitnessLeviathan : SovereignPolityState := ⟨1200, 2800, 9200, 8500, 32000, 24000, false, false, 4000, 2000, by decide⟩
def polityWitnessCityState : SovereignPolityState := ⟨300, 1500, 1000, 2000, 8000, 25000, true, false, 1000, 2000, by decide⟩
def polityWitnessSanctuary : SovereignPolityState := ⟨10, 1200, 1500, 0, 5000, 20000, true, true, 500, 2000, by decide⟩
def polityWitnessBuffer    : SovereignPolityState := ⟨0, 700, 3500, 500, 31000, 15000, false, false, 8000, 2000, by decide⟩

theorem t8_witness_five_archetypes_and_global_2077_shift :
    polityWitnessHegemon.classifyPolity = .ComputeHegemon ∧ polityWitnessLeviathan.classifyPolity = .AlgorithmicLeviathan ∧
    polityWitnessCityState.classifyPolity = .ProtocolCityState ∧ polityWitnessSanctuary.classifyPolity = .SanctuaryOrBuffer ∧
    polityWitnessSanctuary.classifyPole4 = .CovenantSanctuary ∧ polityWitnessBuffer.classifyPolity = .SanctuaryOrBuffer ∧
    polityWitnessBuffer.classifyPole4 = .FailedBufferZone ∧ ¬ polityWitnessHegemon.isClassicWestphalian ∧
    ¬ polityWitnessLeviathan.isClassicWestphalian ∧ ¬ polityWitnessCityState.isClassicWestphalian ∧
    ¬ polityWitnessSanctuary.isClassicWestphalian ∧ ¬ polityWitnessBuffer.isClassicWestphalian ∧
    (2400 + 1200 + 0 + 400 + 0 + 6000 = bpsScale) ∧ (1800 + 3000 + 400 + 1800 + 2600 + 400 = bpsScale) := by
  unfold SovereignPolityState.classifyPolity SovereignPolityState.classifyPole4
    SovereignPolityState.isClassicWestphalian polityWitnessHegemon polityWitnessLeviathan
    polityWitnessCityState polityWitnessSanctuary polityWitnessBuffer bpsScale
  decide

end GovernanceSovereignty
end FutureHistory
