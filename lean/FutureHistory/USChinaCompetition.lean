/-
  FutureHistory.USChinaCompetition
  Machine-Checked Formal Game-Theoretic & Dynamical Systems Theory of the
  US–China Decade AI Industrial Competition (2027–2037).
  Toolchain: Native Lean 4.37.1 (0 Mathlib, 0 `sorry`, 0 `admit`, 0 bare `axiom`, 0 `native_decide`).
  Imports strictly `Basic`, `Axioms`, `Regimes`, and `RegionalDivergence`.
-/

import FutureHistory.Basic
import FutureHistory.Axioms
import FutureHistory.Regimes
import FutureHistory.RegionalDivergence

namespace FutureHistory.USChinaCompetition
open FutureHistory FutureHistory.Regimes FutureHistory.RegionalDivergence

/-! ## Section 0: Shared Exact Rational & Six-Layer Min Helpers -/
local instance : DecidablePred QPos.isNonneg := fun q => inferInstanceAs (Decidable (0 ≤ q.num))
local instance : DecidablePred QPos.isPos := fun q => inferInstanceAs (Decidable (0 < q.num))
private theorem qpos_lt_of_cross {a b : QPos} (h : a.num * b.denInt < b.num * a.denInt) : a < b := h
private theorem qpos_le_of_cross {a b : QPos} (h : a.num * b.denInt ≤ b.num * a.denInt) : a ≤ b := h
private theorem int_toNat_eq_of_pos {z : Int} (hz : 0 < z) : (z.toNat : Int) = z := by omega

def min6 (a b c d e f : Int) : Int := min a (min b (min c (min d (min e f))))
theorem min6_le_components (a b c d e f : Int) :
    min6 a b c d e f ≤ a ∧ min6 a b c d e f ≤ b ∧ min6 a b c d e f ≤ c ∧
    min6 a b c d e f ≤ d ∧ min6 a b c d e f ≤ e ∧ min6 a b c d e f ≤ f := by
  unfold min6; refine ⟨by omega, by omega, by omega, by omega, by omega, by omega⟩
theorem lt_min6_iff (x a b c d e f : Int) :
    x < min6 a b c d e f ↔ x < a ∧ x < b ∧ x < c ∧ x < d ∧ x < e ∧ x < f := by
  unfold min6; omega

/-! ## Section 1: Six-Layer Industrial Stack Asymmetric Complementarity & Autarky Impossibility -/

/-- Six structural layers of the 2027–2037 AI industrial stack. -/
inductive StackLayer where
  | powerGrid | waferLitho | foundationAlgo
  | cloudEnterpriseSaaS | embodiedRareEarth | patientCapitalMarket
  deriving DecidableEq, Repr, BEq

/-- Normalized six-layer capability vector paired with embodied BOM ($k) and magnet share (bps). -/
structure SixLayerStack where
  (powerGrid waferLitho foundationAlgo cloudEnterpriseSaaS embodiedRareEarth patientCapitalMarket : Int)
  (bomUsdK magnetShareBps : Int)
  h_pos : 0 < powerGrid ∧ 0 < waferLitho ∧ 0 < foundationAlgo ∧ 0 < cloudEnterpriseSaaS ∧
          0 < embodiedRareEarth ∧ 0 < patientCapitalMarket ∧ 0 < bomUsdK ∧
          0 < magnetShareBps ∧ magnetShareBps ≤ bpsScale
  deriving DecidableEq, Repr

namespace SixLayerStack

def layerScore (s : SixLayerStack) : StackLayer → Int
  | .powerGrid => s.powerGrid | .waferLitho => s.waferLitho | .foundationAlgo => s.foundationAlgo
  | .cloudEnterpriseSaaS => s.cloudEnterpriseSaaS | .embodiedRareEarth => s.embodiedRareEarth
  | .patientCapitalMarket => s.patientCapitalMarket

def autarkyFullStackOutput (s : SixLayerStack) : Int :=
  min6 s.powerGrid s.waferLitho s.foundationAlgo s.cloudEnterpriseSaaS s.embodiedRareEarth s.patientCapitalMarket

def coupledLayerScore (own partner : SixLayerStack) (tradeAccessBps : Int) (l : StackLayer) : Int :=
  max (own.layerScore l) ((tradeAccessBps * partner.layerScore l) / bpsScale)

def coupledFullStackOutput (own partner : SixLayerStack) (tradeAccessBps : Int) : Int :=
  min6 (coupledLayerScore own partner tradeAccessBps .powerGrid)
       (coupledLayerScore own partner tradeAccessBps .waferLitho)
       (coupledLayerScore own partner tradeAccessBps .foundationAlgo)
       (coupledLayerScore own partner tradeAccessBps .cloudEnterpriseSaaS)
       (coupledLayerScore own partner tradeAccessBps .embodiedRareEarth)
       (coupledLayerScore own partner tradeAccessBps .patientCapitalMarket)

def cognitiveCloudRent (s : SixLayerStack) : Int := 4 * s.waferLitho + 3 * s.foundationAlgo + 3 * s.cloudEnterpriseSaaS

def physicalEmbodiedOutputQ (s : SixLayerStack) : QPos :=
  ⟨(4 * s.powerGrid + 4 * s.embodiedRareEarth + 2 * s.magnetShareBps) * 100,
   s.bomUsdK.toNat, by have := s.h_pos.2.2.2.2.2.2.1; omega⟩

theorem autarky_le_layer (s : SixLayerStack) (l : StackLayer) : s.autarkyFullStackOutput ≤ s.layerScore l := by
  have := min6_le_components s.powerGrid s.waferLitho s.foundationAlgo
    s.cloudEnterpriseSaaS s.embodiedRareEarth s.patientCapitalMarket
  cases l <;> simp only [autarkyFullStackOutput, layerScore] <;> omega

end SixLayerStack

/-- **Theorem 1 (`six_layer_asymmetric_complementarity`)**: Bilateral Leontief hard-decoupling loss
    and Ricardian specialization into US Cognitive Cloud Rent vs CN Physical Embodied Output. -/
theorem six_layer_asymmetric_complementarity (us cn : SixLayerStack) (tradeAccessBps : Int)
    (h_us_lead : cn.waferLitho < us.waferLitho ∧ cn.foundationAlgo ≤ us.foundationAlgo ∧ cn.cloudEnterpriseSaaS < us.cloudEnterpriseSaaS)
    (h_cn_lead : us.powerGrid < cn.powerGrid ∧ us.embodiedRareEarth < cn.embodiedRareEarth ∧ us.magnetShareBps < cn.magnetShareBps ∧ cn.bomUsdK < us.bomUsdK)
    (h_us_nb : min us.powerGrid us.embodiedRareEarth < us.waferLitho ∧ min us.powerGrid us.embodiedRareEarth < us.foundationAlgo ∧
               min us.powerGrid us.embodiedRareEarth < us.cloudEnterpriseSaaS ∧ min us.powerGrid us.embodiedRareEarth < us.patientCapitalMarket)
    (h_cn_nb : min cn.waferLitho cn.cloudEnterpriseSaaS < cn.powerGrid ∧ min cn.waferLitho cn.cloudEnterpriseSaaS < cn.foundationAlgo ∧
               min cn.waferLitho cn.cloudEnterpriseSaaS < cn.embodiedRareEarth ∧ min cn.waferLitho cn.cloudEnterpriseSaaS < cn.patientCapitalMarket)
    (h_tr_us : min us.powerGrid us.embodiedRareEarth < (tradeAccessBps * cn.powerGrid) / bpsScale ∧
               min us.powerGrid us.embodiedRareEarth < (tradeAccessBps * cn.embodiedRareEarth) / bpsScale)
    (h_tr_cn : min cn.waferLitho cn.cloudEnterpriseSaaS < (tradeAccessBps * us.waferLitho) / bpsScale ∧
               min cn.waferLitho cn.cloudEnterpriseSaaS < (tradeAccessBps * us.cloudEnterpriseSaaS) / bpsScale) :
    (us.autarkyFullStackOutput = min us.powerGrid us.embodiedRareEarth ∧
     cn.autarkyFullStackOutput = min cn.waferLitho cn.cloudEnterpriseSaaS) ∧
    (us.autarkyFullStackOutput < us.coupledFullStackOutput cn tradeAccessBps ∧
     cn.autarkyFullStackOutput < cn.coupledFullStackOutput us tradeAccessBps) ∧
    (cn.cognitiveCloudRent < us.cognitiveCloudRent ∧ us.physicalEmbodiedOutputQ < cn.physicalEmbodiedOutputQ ∧
     QPos.ofInt cn.cognitiveCloudRent * us.physicalEmbodiedOutputQ <
       QPos.ofInt us.cognitiveCloudRent * cn.physicalEmbodiedOutputQ) := by
  have hus_aut : us.autarkyFullStackOutput = min us.powerGrid us.embodiedRareEarth := by
    unfold SixLayerStack.autarkyFullStackOutput min6; omega
  have hcn_aut : cn.autarkyFullStackOutput = min cn.waferLitho cn.cloudEnterpriseSaaS := by
    unfold SixLayerStack.autarkyFullStackOutput min6; omega
  have hus_loss : us.autarkyFullStackOutput < us.coupledFullStackOutput cn tradeAccessBps := by
    rw [hus_aut]; unfold SixLayerStack.coupledFullStackOutput; rw [lt_min6_iff]
    simp only [SixLayerStack.coupledLayerScore, SixLayerStack.layerScore]
    refine ⟨by omega, by omega, by omega, by omega, by omega, by omega⟩
  have hcn_loss : cn.autarkyFullStackOutput < cn.coupledFullStackOutput us tradeAccessBps := by
    rw [hcn_aut]; unfold SixLayerStack.coupledFullStackOutput; rw [lt_min6_iff]
    simp only [SixLayerStack.coupledLayerScore, SixLayerStack.layerScore]
    refine ⟨by omega, by omega, by omega, by omega, by omega, by omega⟩
  have hcog : cn.cognitiveCloudRent < us.cognitiveCloudRent := by unfold SixLayerStack.cognitiveCloudRent; omega
  have hcog_cn_pos : 0 < cn.cognitiveCloudRent := by
    rcases cn.h_pos with ⟨_, hw, hf, hc, _⟩; unfold SixLayerStack.cognitiveCloudRent; omega
  have hphys_us_pos : 0 < (4 * us.powerGrid + 4 * us.embodiedRareEarth + 2 * us.magnetShareBps) * 100 := by
    rcases us.h_pos with ⟨hp, _, _, _, he, _, _, hm, _⟩; omega
  have hbom_us := us.h_pos.2.2.2.2.2.2.1; have hbom_cn := cn.h_pos.2.2.2.2.2.2.1
  have hphys : us.physicalEmbodiedOutputQ < cn.physicalEmbodiedOutputQ := by
    apply qpos_lt_of_cross; simp only [SixLayerStack.physicalEmbodiedOutputQ, QPos.denInt]
    rw [int_toNat_eq_of_pos hbom_cn, int_toNat_eq_of_pos hbom_us]
    exact Int.lt_trans (int_mul_lt_mul_of_pos_left hphys_us_pos h_cn_lead.2.2.2)
      (int_mul_lt_mul_of_pos_right hbom_us
        (by omega : (4 * us.powerGrid + 4 * us.embodiedRareEarth + 2 * us.magnetShareBps) * 100 <
                    (4 * cn.powerGrid + 4 * cn.embodiedRareEarth + 2 * cn.magnetShareBps) * 100))
  have hcog_q : QPos.ofInt cn.cognitiveCloudRent < QPos.ofInt us.cognitiveCloudRent := by
    change cn.cognitiveCloudRent * 1 < us.cognitiveCloudRent * 1; omega
  have hricardo : QPos.ofInt cn.cognitiveCloudRent * us.physicalEmbodiedOutputQ <
      QPos.ofInt us.cognitiveCloudRent * cn.physicalEmbodiedOutputQ :=
    QPos.lt_of_le_of_lt
      (QPos.mul_le_mul_of_nonneg_right (Int.le_of_lt hphys_us_pos) (QPos.le_of_lt hcog_q))
      (QPos.mul_lt_mul_of_pos_left (Int.lt_trans hcog_cn_pos hcog) hphys)
  exact ⟨⟨hus_aut, hcn_aut⟩, ⟨hus_loss, hcn_loss⟩, ⟨hcog, hphys, hricardo⟩⟩

def usStack2027 : SixLayerStack := ⟨4200, 9300, 9500, 9200, 3100, 8800, 131, 200, by decide⟩
def cnStack2027 : SixLayerStack := ⟨9100, 3800, 8400, 4400, 9400, 8200, 46, 9400, by decide⟩

theorem witness_six_layer_2027_decoupling :
    cnStack2027.magnetShareBps = magnetShare2026.share .EastAsia ∧
    usStack2027.magnetShareBps = magnetShare2026.share .NorthAmerica ∧
    usStack2027.autarkyFullStackOutput < usStack2027.coupledFullStackOutput cnStack2027 6000 ∧
    cnStack2027.autarkyFullStackOutput < cnStack2027.coupledFullStackOutput usStack2027 6000 ∧
    cnStack2027.cognitiveCloudRent < usStack2027.cognitiveCloudRent ∧
    usStack2027.physicalEmbodiedOutputQ < cnStack2027.physicalEmbodiedOutputQ := by
  have h := six_layer_asymmetric_complementarity usStack2027 cnStack2027 6000
    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  exact ⟨by decide, by decide, h.2.1.1, h.2.1.2, h.2.2.1, h.2.2.2.1⟩

/-! ## Section 2: "Commoditize Your Complement" Open-Weight Disruption & Perez FCF Squeeze -/

structure OpenWeightDuopolyModel where
  (capClosed lagMonths lagDecayPerMoBps pMono cClosedMarginal cOpenDeploy : Int)
  (valEnterprise enterpriseMinSurp enterpriseVolume perezAnnualDeprec revComplementOpen revSubordinateApi : Int)
  h_valid : 0 < capClosed ∧ 0 < lagMonths ∧ 0 < lagDecayPerMoBps ∧ lagMonths * lagDecayPerMoBps < bpsScale ∧
            0 < cClosedMarginal ∧ cClosedMarginal < pMono ∧ 0 < cOpenDeploy ∧ 0 < valEnterprise ∧
            0 ≤ enterpriseMinSurp ∧ 0 < enterpriseVolume ∧ 0 < perezAnnualDeprec
  deriving DecidableEq, Repr

namespace OpenWeightDuopolyModel

def capOpen (m : OpenWeightDuopolyModel) : Int := ((bpsScale - m.lagMonths * m.lagDecayPerMoBps) * m.capClosed) / bpsScale
def enterpriseSurplusClosed (m : OpenWeightDuopolyModel) (p : Int) : Int := (m.valEnterprise * m.capClosed) / bpsScale - p
def enterpriseSurplusOpen (m : OpenWeightDuopolyModel) : Int := (m.valEnterprise * m.capOpen) / bpsScale - m.cOpenDeploy
def limitApiPrice (m : OpenWeightDuopolyModel) : Int :=
  (m.valEnterprise * m.capClosed) / bpsScale - (m.valEnterprise * m.capOpen) / bpsScale + m.cOpenDeploy
def apiGrossMarginQ (m : OpenWeightDuopolyModel) (p : Int) (hp : 0 < p) : QPos := ⟨p - m.cClosedMarginal, p.toNat, by omega⟩
def closedFreeCashFlow (m : OpenWeightDuopolyModel) (p : Int) : Int :=
  m.enterpriseVolume * (p - m.cClosedMarginal) - m.perezAnnualDeprec

end OpenWeightDuopolyModel

/-- **Theorem 2 (`open_weight_commoditizes_closed_rent`)**: Open-sourcing a `δ`-month-lagging model
    meeting the "90% capability × 10% cost" threshold compresses closed API gross margin and flips
    closed-lab FCF negative during the 2029–2032 Perez CapEx depreciation window. -/
theorem open_weight_commoditizes_closed_rent (m : OpenWeightDuopolyModel)
    (h_90_cap : 9 * m.capClosed ≤ 10 * m.capOpen) (h_10_cost : 10 * m.cOpenDeploy ≤ m.pMono)
    (h_thresh : m.enterpriseMinSurp ≤ m.enterpriseSurplusOpen)
    (h_undercut : m.enterpriseSurplusClosed m.pMono < m.enterpriseSurplusOpen)
    (h_plim_pos : 0 < m.limitApiPrice) (h_mono_solvent : 0 ≤ m.closedFreeCashFlow m.pMono)
    (h_perez_squeeze : m.enterpriseVolume * (m.limitApiPrice - m.cClosedMarginal) < m.perezAnnualDeprec)
    (h_complement_dom : m.revSubordinateApi < m.revComplementOpen) :
    (9 * m.capClosed ≤ 10 * m.capOpen ∧ 10 * m.cOpenDeploy ≤ m.pMono ∧ m.enterpriseMinSurp ≤ m.enterpriseSurplusOpen) ∧
    (∀ p : Int, m.limitApiPrice < p → m.enterpriseSurplusClosed p < m.enterpriseSurplusOpen) ∧
    m.limitApiPrice < m.pMono ∧
    m.apiGrossMarginQ m.limitApiPrice h_plim_pos <
      m.apiGrossMarginQ m.pMono (Int.lt_trans m.h_valid.2.2.2.2.1 m.h_valid.2.2.2.2.2.1) ∧
    (m.closedFreeCashFlow m.limitApiPrice < 0 ∧ 0 ≤ m.closedFreeCashFlow m.pMono) ∧
    m.revSubordinateApi < m.revComplementOpen := by
  have hdef : ∀ p : Int, m.limitApiPrice < p → m.enterpriseSurplusClosed p < m.enterpriseSurplusOpen := by
    intro p hp
    unfold OpenWeightDuopolyModel.limitApiPrice OpenWeightDuopolyModel.enterpriseSurplusClosed
      OpenWeightDuopolyModel.enterpriseSurplusOpen at *; omega
  have hlt_mono : m.limitApiPrice < m.pMono := by
    unfold OpenWeightDuopolyModel.limitApiPrice OpenWeightDuopolyModel.enterpriseSurplusClosed
      OpenWeightDuopolyModel.enterpriseSurplusOpen at *; omega
  have hp_mono_pos : 0 < m.pMono := Int.lt_trans m.h_valid.2.2.2.2.1 m.h_valid.2.2.2.2.2.1
  have hgm : m.apiGrossMarginQ m.limitApiPrice h_plim_pos < m.apiGrossMarginQ m.pMono hp_mono_pos := by
    apply qpos_lt_of_cross; simp only [OpenWeightDuopolyModel.apiGrossMarginQ, QPos.denInt]
    rw [int_toNat_eq_of_pos hp_mono_pos, int_toNat_eq_of_pos h_plim_pos]
    have hcmul := int_mul_lt_mul_of_pos_left m.h_valid.2.2.2.2.1 hlt_mono
    have hid : (m.pMono - m.cClosedMarginal) * m.limitApiPrice -
        (m.limitApiPrice - m.cClosedMarginal) * m.pMono =
        m.cClosedMarginal * m.pMono - m.cClosedMarginal * m.limitApiPrice := by grind
    omega
  have hfcf_neg : m.closedFreeCashFlow m.limitApiPrice < 0 := by unfold OpenWeightDuopolyModel.closedFreeCashFlow; omega
  exact ⟨⟨h_90_cap, h_10_cost, h_thresh⟩, hdef, hlt_mono, hgm, ⟨hfcf_neg, h_mono_solvent⟩, h_complement_dom⟩

def perezOpenSqueeze2030 : OpenWeightDuopolyModel :=
  ⟨10000, 5, 200, 1000, 180, 100, 1500, 200, 300, 180000, 95000, 22000, by decide⟩

theorem witness_open_weight_perez_squeeze_2030 :
    perezOpenSqueeze2030.capOpen = 9000 ∧ perezOpenSqueeze2030.limitApiPrice = 250 ∧
    perezOpenSqueeze2030.limitApiPrice < perezOpenSqueeze2030.pMono ∧
    perezOpenSqueeze2030.apiGrossMarginQ perezOpenSqueeze2030.limitApiPrice (by decide) <
      perezOpenSqueeze2030.apiGrossMarginQ perezOpenSqueeze2030.pMono (by decide) ∧
    perezOpenSqueeze2030.closedFreeCashFlow perezOpenSqueeze2030.limitApiPrice < 0 ∧
    0 < perezOpenSqueeze2030.closedFreeCashFlow perezOpenSqueeze2030.pMono := by
  have h := open_weight_commoditizes_closed_rent perezOpenSqueeze2030
    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  exact ⟨by decide, by decide, h.2.2.1, h.2.2.2.1, h.2.2.2.2.1.1, by decide⟩

/-! ## Section 3: Power-Price + Silicon-Photonics Parity (`↔`) & HBM Bandwidth Hard Ceiling -/

structure ClusterArchitectureSpec where
  (chipCapexAmort etaPenaltyBps pueBps elecPriceUsdMWh opticalScaleBps peakCardTFlops hbmBandwidthGBs : Int)
  cardPowerWatts : Nat
  h_valid : 0 < chipCapexAmort ∧ bpsScale ≤ etaPenaltyBps ∧ 0 < pueBps ∧ 0 < elecPriceUsdMWh ∧
            0 < opticalScaleBps ∧ 0 < peakCardTFlops ∧ 0 < hbmBandwidthGBs ∧ 0 < cardPowerWatts
  deriving DecidableEq, Repr

namespace ClusterArchitectureSpec

def rawAnnualCostScaled (s : ClusterArchitectureSpec) : Int :=
  s.chipCapexAmort * (bpsScale * bpsScale) + s.etaPenaltyBps * s.pueBps * s.elecPriceUsdMWh
def deliveredUnitTcoQ (s : ClusterArchitectureSpec) : QPos :=
  ⟨s.rawAnnualCostScaled, s.opticalScaleBps.toNat, by have := s.h_valid.2.2.2.2.1; omega⟩
def perCardRooflineTFlops (s : ClusterArchitectureSpec) (arithInt : Int) : Int :=
  min s.peakCardTFlops (s.hbmBandwidthGBs * arithInt)
def syncStepRateQ (s : ClusterArchitectureSpec) (unshardedBytesGB allReduceBytesGB : Int)
    (hunsharded : 0 < unshardedBytesGB) (hallred : 0 ≤ allReduceBytesGB) (gridPowerWatts nCards : Nat) : QPos :=
  let activeCards := min (max 1 nCards) (max 1 (gridPowerWatts / s.cardPowerWatts))
  let stepBytes := unshardedBytesGB + (if 1 < activeCards then allReduceBytesGB else 0)
  ⟨s.hbmBandwidthGBs, stepBytes.toNat, by dsimp only [stepBytes]; split <;> omega⟩

end ClusterArchitectureSpec

/-- **Theorem 3 (`power_price_compensates_fab_penalty_iff`)**: Exact `↔` TCO parity criterion for
    electricity tariff + optical supernodes vs `η_pen > 1`, paired with the HBM roofline ceiling. -/
theorem power_price_compensates_fab_penalty_iff
    (us cn : ClusterArchitectureSpec) (arithInt unshardedBytesGB allReduceBytesGB : Int)
    (hunsharded : 0 < unshardedBytesGB) (hallred : 0 ≤ allReduceBytesGB)
    (h_mem_bound : cn.hbmBandwidthGBs * arithInt < cn.peakCardTFlops) (targetRateQ : QPos)
    (h_hbm_floor : (⟨cn.hbmBandwidthGBs, unshardedBytesGB.toNat, by omega⟩ : QPos) < targetRateQ) :
    (cn.deliveredUnitTcoQ ≤ us.deliveredUnitTcoQ ↔
      (cn.chipCapexAmort * (bpsScale * bpsScale) + cn.etaPenaltyBps * cn.pueBps * cn.elecPriceUsdMWh) * us.opticalScaleBps ≤
      (us.chipCapexAmort * (bpsScale * bpsScale) + us.etaPenaltyBps * us.pueBps * us.elecPriceUsdMWh) * cn.opticalScaleBps) ∧
    (cn.perCardRooflineTFlops arithInt = cn.hbmBandwidthGBs * arithInt ∧
     cn.perCardRooflineTFlops arithInt < cn.peakCardTFlops) ∧
    (∀ (gridPowerWatts nCards : Nat),
      cn.syncStepRateQ unshardedBytesGB allReduceBytesGB hunsharded hallred gridPowerWatts nCards ≤
        (⟨cn.hbmBandwidthGBs, unshardedBytesGB.toNat, by omega⟩ : QPos) ∧
      cn.syncStepRateQ unshardedBytesGB allReduceBytesGB hunsharded hallred gridPowerWatts nCards < targetRateQ) := by
  have hus_sc := us.h_valid.2.2.2.2.1; have hcn_sc := cn.h_valid.2.2.2.2.1
  have hiff : cn.deliveredUnitTcoQ ≤ us.deliveredUnitTcoQ ↔
      (cn.chipCapexAmort * (bpsScale * bpsScale) + cn.etaPenaltyBps * cn.pueBps * cn.elecPriceUsdMWh) * us.opticalScaleBps ≤
      (us.chipCapexAmort * (bpsScale * bpsScale) + us.etaPenaltyBps * us.pueBps * us.elecPriceUsdMWh) * cn.opticalScaleBps := by
    change cn.rawAnnualCostScaled * (us.opticalScaleBps.toNat : Int) ≤
           us.rawAnnualCostScaled * (cn.opticalScaleBps.toNat : Int) ↔ _
    rw [int_toNat_eq_of_pos hus_sc, int_toNat_eq_of_pos hcn_sc]; rfl
  have hroof : cn.perCardRooflineTFlops arithInt = cn.hbmBandwidthGBs * arithInt ∧
      cn.perCardRooflineTFlops arithInt < cn.peakCardTFlops := by
    unfold ClusterArchitectureSpec.perCardRooflineTFlops; exact ⟨by omega, by omega⟩
  refine ⟨hiff, hroof, fun gridPowerWatts nCards => ?_⟩
  have hle_ceil :
      cn.syncStepRateQ unshardedBytesGB allReduceBytesGB hunsharded hallred gridPowerWatts nCards ≤
      (⟨cn.hbmBandwidthGBs, unshardedBytesGB.toNat, by omega⟩ : QPos) := by
    apply qpos_le_of_cross; simp only [ClusterArchitectureSpec.syncStepRateQ, QPos.denInt]
    let activeCards := min (max 1 nCards) (max 1 (gridPowerWatts / cn.cardPowerWatts))
    let stepBytes := unshardedBytesGB + (if 1 < activeCards then allReduceBytesGB else 0)
    have hstep_pos : 0 < stepBytes := by dsimp only [stepBytes]; split <;> omega
    have hstep_ge : unshardedBytesGB ≤ stepBytes := by dsimp only [stepBytes]; split <;> omega
    rw [int_toNat_eq_of_pos hunsharded, int_toNat_eq_of_pos hstep_pos]
    exact Int.mul_le_mul_of_nonneg_left hstep_ge (Int.le_of_lt cn.h_valid.2.2.2.2.2.2.1)
  exact ⟨hle_ceil, QPos.lt_of_le_of_lt hle_ceil h_hbm_floor⟩

def usEuvCluster2030 : ClusterArchitectureSpec := ⟨100, 10000, 11800, 95, 8400, 5000, 8000, 1200, by decide⟩
def cnOpticalSupernode2030 : ClusterArchitectureSpec := ⟨115, 22000, 11200, 34, 9200, 2200, 2400, 1400, by decide⟩

theorem witness_power_photonics_parity_and_hbm_wall_2030 :
    bpsScale < cnOpticalSupernode2030.etaPenaltyBps ∧
    usEuvCluster2030.chipCapexAmort < cnOpticalSupernode2030.chipCapexAmort ∧
    cnOpticalSupernode2030.deliveredUnitTcoQ < usEuvCluster2030.deliveredUnitTcoQ ∧
    (∀ gridW nC : Nat, cnOpticalSupernode2030.syncStepRateQ 120 40 (by decide) (by decide) gridW nC < QPos.ofInt 30) := by
  have h := power_price_compensates_fab_penalty_iff
    usEuvCluster2030 cnOpticalSupernode2030 0 120 40 (by decide) (by decide) (by decide) (QPos.ofInt 30) (by decide)
  exact ⟨by decide, by decide, by decide, fun g n => (h.2.2 g n).2⟩

/-! ## Section 4: Export Control Leakage, Allee Trap & Domestic Indigenization J-Curve -/

structure ExportControlJCurveModel where
  (qTotalDemand qMinScale foreignDumpShareBps greyLeakShareBps : Int)
  (yInitBps yFloorBps yCrossBps yCeilBps yForeignBps learnGainBpsYr alleeDecayBpsYr fabExpansionMult yExitHysteresisBps : Int)
  h_valid : 0 < qMinScale ∧ qMinScale < qTotalDemand ∧ 0 ≤ greyLeakShareBps ∧
            greyLeakShareBps < foreignDumpShareBps ∧ foreignDumpShareBps ≤ bpsScale ∧
            0 < yFloorBps ∧ yFloorBps ≤ yInitBps ∧ yInitBps < yCrossBps ∧ yCrossBps ≤ yCeilBps ∧
            0 < yForeignBps ∧ 0 < learnGainBpsYr ∧ 0 ≤ alleeDecayBpsYr ∧
            bpsScale < fabExpansionMult ∧ yExitHysteresisBps < yCrossBps
  deriving DecidableEq, Repr

namespace ExportControlJCurveModel

def legalForeignShareEmbargoBps (_m : ExportControlJCurveModel) : Int := 0
def qDomNoEmbargo (m : ExportControlJCurveModel) : Int := ((bpsScale - m.foreignDumpShareBps) * m.qTotalDemand) / bpsScale
def qDomEmbargo (m : ExportControlJCurveModel) : Int := ((bpsScale - m.greyLeakShareBps) * m.qTotalDemand) / bpsScale
def yieldStep (m : ExportControlJCurveModel) (qDom y : Int) : Int :=
  if m.qMinScale ≤ qDom then min m.yCeilBps (y + m.learnGainBpsYr) else max m.yFloorBps (y - m.alleeDecayBpsYr)
def yieldTrajNoEmbargo (m : ExportControlJCurveModel) (t : Nat) : Int := iterateStep (m.yieldStep m.qDomNoEmbargo) t m.yInitBps
def yieldTrajEmbargo (m : ExportControlJCurveModel) (t : Nat) : Int := iterateStep (m.yieldStep m.qDomEmbargo) t m.yInitBps
def computeAddNoEmbargoScaled (m : ExportControlJCurveModel) (yDom : Int) : Int :=
  m.foreignDumpShareBps * m.qTotalDemand * m.yForeignBps + (bpsScale - m.foreignDumpShareBps) * m.qTotalDemand * yDom
def computeAddEmbargoScaled (m : ExportControlJCurveModel) (yDom : Int) : Int :=
  m.greyLeakShareBps * m.qTotalDemand * m.yForeignBps +
  (((bpsScale - m.greyLeakShareBps) * m.fabExpansionMult) / bpsScale) * m.qTotalDemand * yDom

def toIndigenizationHysteresis (m : ExportControlJCurveModel) (nextYield : Int → Int) : HysteresisSystem (Int × Bool) where
  step := fun s =>
    let y' := nextYield s.1
    (y', if m.yCrossBps ≤ s.1 then true else if s.2 = true ∧ m.yExitHysteresisBps < y' then true else if m.yCrossBps ≤ y' then true else false)
  measure := fun s => s.1
  locked := fun s => s.2
  θ_exit := m.yExitHysteresisBps
  θ_enter := m.yCrossBps
  gap_pos := m.h_valid.2.2.2.2.2.2.2.2.2.2.2.2.2
  enter_triggers := by intro s hs; simp [hs]
  lock_persists := by intro s hlock hgt; by_cases h1 : m.yCrossBps ≤ s.1 <;> simp [h1, hlock, hgt]

theorem yieldStep_embargo_mono (m : ExportControlJCurveModel) (hq : m.qMinScale ≤ m.qDomEmbargo) :
    MonotoneInt (m.yieldStep m.qDomEmbargo) := by
  intro a b hab; unfold yieldStep; simp only [hq, ↓reduceIte]; omega

end ExportControlJCurveModel

/-- **Theorem 4 (`export_control_indigenization_j_curve`)**: Sanctions-catalyzed domestic closed-loop
    paradox — Allee trap without embargo vs short-term J-curve dip and finite-time parity crossing. -/
theorem export_control_indigenization_j_curve (m : ExportControlJCurveModel)
    (h_dump_allee : m.qDomNoEmbargo < m.qMinScale) (h_embargo_mes : m.qMinScale ≤ m.qDomEmbargo)
    (h_j_dip0 : m.computeAddEmbargoScaled m.yInitBps < m.computeAddNoEmbargoScaled m.yInitBps)
    (h_j_surpass : m.computeAddNoEmbargoScaled m.yInitBps < m.computeAddEmbargoScaled m.yCrossBps) :
    (m.legalForeignShareEmbargoBps = 0 ∧ m.qDomNoEmbargo < m.qMinScale ∧ m.qMinScale ≤ m.qDomEmbargo) ∧
    (∀ t : Nat, m.yieldTrajNoEmbargo t ≤ m.yInitBps ∧ m.yieldTrajNoEmbargo t < m.yCrossBps) ∧
    (m.computeAddEmbargoScaled (m.yieldTrajEmbargo 0) < m.computeAddNoEmbargoScaled (m.yieldTrajNoEmbargo 0)) ∧
    (∃ tCross : Nat, 0 < tCross ∧
      tCross ≤ ((m.yCrossBps - m.yInitBps + m.learnGainBpsYr - 1) / m.learnGainBpsYr).toNat ∧
      (∀ j : Nat, j < tCross → m.yieldTrajEmbargo j < m.yCrossBps) ∧
      (∀ t : Nat, tCross ≤ t → m.yCrossBps ≤ m.yieldTrajEmbargo t ∧
        m.computeAddNoEmbargoScaled (m.yieldTrajNoEmbargo t) < m.computeAddEmbargoScaled (m.yieldTrajEmbargo t))) := by
  rcases m.h_valid with ⟨hqmin, hqtot, hleak0, hleak_lt, hfd_le, _, _, hyic, hycc, _, hlearn, _, hmult, _⟩
  have htrap_le : ∀ t : Nat, m.yieldTrajNoEmbargo t ≤ m.yInitBps := fun t =>
    iterateStep_invariant (P := fun y => y ≤ m.yInitBps)
      (fun y hy => by
        unfold ExportControlJCurveModel.yieldStep
        have hnot : ¬ (m.qMinScale ≤ m.qDomNoEmbargo) := by omega
        simp only [hnot, ↓reduceIte]; omega)
      (Int.le_refl m.yInitBps) t
  have htrap : ∀ t : Nat, m.yieldTrajNoEmbargo t ≤ m.yInitBps ∧ m.yieldTrajNoEmbargo t < m.yCrossBps :=
    fun t => ⟨htrap_le t, Int.lt_of_le_of_lt (htrap_le t) hyic⟩
  have hstep_eq : ∀ z : Int, m.yieldStep m.qDomEmbargo z = min m.yCeilBps (z + m.learnGainBpsYr) := by
    intro z; unfold ExportControlJCurveModel.yieldStep; simp only [h_embargo_mes, ↓reduceIte]
  have haux : ∀ k : Nat, min m.yCrossBps (m.yInitBps + (k : Int) * m.learnGainBpsYr) ≤ m.yieldTrajEmbargo k := by
    intro k; induction k with
    | zero => unfold ExportControlJCurveModel.yieldTrajEmbargo; simp; omega
    | succ k ih =>
        have hstep : m.yieldStep m.qDomEmbargo (min m.yCrossBps (m.yInitBps + (k : Int) * m.learnGainBpsYr)) ≤
            m.yieldTrajEmbargo (k + 1) := by
          unfold ExportControlJCurveModel.yieldTrajEmbargo at ih ⊢
          rw [iterateStep_succ]; exact m.yieldStep_embargo_mono h_embargo_mes ih
        rw [hstep_eq] at hstep
        have hcast : ((k + 1 : Nat) : Int) * m.learnGainBpsYr = (k : Int) * m.learnGainBpsYr + m.learnGainBpsYr := by
          rw [Int.natCast_add, Int.add_mul]; simp
        rw [hcast]
        by_cases h1 : m.yCrossBps ≤ m.yInitBps + (k : Int) * m.learnGainBpsYr
        · have hmin1 : min m.yCrossBps (m.yInitBps + (k : Int) * m.learnGainBpsYr) = m.yCrossBps := by omega
          rw [hmin1] at hstep; omega
        · have hmin1 : min m.yCrossBps (m.yInitBps + (k : Int) * m.learnGainBpsYr) =
              m.yInitBps + (k : Int) * m.learnGainBpsYr := by omega
          rw [hmin1] at hstep; omega
  let q : Int := (m.yCrossBps - m.yInitBps + m.learnGainBpsYr - 1) / m.learnGainBpsYr
  have hq_nn : 0 ≤ q := int_ediv_nonneg_of_pos (by omega) hlearn
  have hdiv := Int.mul_ediv_add_emod (m.yCrossBps - m.yInitBps + m.learnGainBpsYr - 1) m.learnGainBpsYr
  have hrem := Int.emod_lt_of_pos (m.yCrossBps - m.yInitBps + m.learnGainBpsYr - 1) hlearn
  have hq_mul : m.yCrossBps ≤ m.yInitBps + q * m.learnGainBpsYr := by
    have : m.learnGainBpsYr * q = q * m.learnGainBpsYr := Int.mul_comm _ _; dsimp only [q] at *; omega
  have hreachN : m.yCrossBps ≤ m.yieldTrajEmbargo q.toNat := by
    have hN := haux q.toNat
    have hqc : (q.toNat : Int) = q := by omega
    rw [hqc] at hN; omega
  rcases exists_first_crossing (m.yieldStep m.qDomEmbargo) (fun y => m.yCrossBps ≤ y)
      m.yInitBps q.toNat hreachN with ⟨tCross, htCrossN, hcrossAt, hbefore⟩
  have htCrossPos : 0 < tCross := by
    by_cases hz : tCross = 0
    · subst hz; simp only [iterateStep_zero] at hcrossAt; omega
    · omega
  have habsorb : ∀ y : Int, m.yCrossBps ≤ y → m.yCrossBps ≤ m.yieldStep m.qDomEmbargo y := by
    intro y hy; rw [hstep_eq]; omega
  refine ⟨⟨rfl, h_dump_allee, h_embargo_mes⟩, htrap, h_j_dip0,
    ⟨tCross, htCrossPos, htCrossN,
     fun j hj => by have := hbefore j hj; unfold ExportControlJCurveModel.yieldTrajEmbargo; omega, ?_⟩⟩
  intro t ht; obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le ht
  have hpost : m.yCrossBps ≤ m.yieldTrajEmbargo (tCross + k) := by
    unfold ExportControlJCurveModel.yieldTrajEmbargo; rw [Nat.add_comm]
    exact irreversible_upper_trap (m.yieldStep m.qDomEmbargo) (fun y => y) m.yCrossBps habsorb hcrossAt k
  have hno_le : m.computeAddNoEmbargoScaled (m.yieldTrajNoEmbargo (tCross + k)) ≤ m.computeAddNoEmbargoScaled m.yInitBps := by
    unfold ExportControlJCurveModel.computeAddNoEmbargoScaled
    have hm := Int.mul_le_mul_of_nonneg_left (htrap_le (tCross + k))
      (Int.mul_nonneg (by omega : 0 ≤ bpsScale - m.foreignDumpShareBps) (by omega : 0 ≤ m.qTotalDemand))
    omega
  have hemb_ge : m.computeAddEmbargoScaled m.yCrossBps ≤ m.computeAddEmbargoScaled (m.yieldTrajEmbargo (tCross + k)) := by
    unfold ExportControlJCurveModel.computeAddEmbargoScaled
    have h1 : 0 ≤ bpsScale - m.greyLeakShareBps := by omega
    have h2 : 0 ≤ m.fabExpansionMult := by unfold bpsScale at hmult; omega
    have hdiv_nn := int_ediv_nonneg_of_pos (Int.mul_nonneg h1 h2) (by decide : (0 : Int) < bpsScale)
    have hm := Int.mul_le_mul_of_nonneg_left hpost (Int.mul_nonneg hdiv_nn (by omega : 0 ≤ m.qTotalDemand))
    omega
  exact ⟨hpost, Int.lt_of_le_of_lt hno_le (Int.lt_of_lt_of_le h_j_surpass hemb_ge)⟩

def cnIndigenization2027 : ExportControlJCurveModel :=
  ⟨1000, 350, 8500, 1200, 3000, 2000, 7500, 9200, 10000, 950, 200, 13500, 5000, by decide⟩

theorem witness_j_curve_crossing_2027_2032 :
    cnIndigenization2027.qDomNoEmbargo < cnIndigenization2027.qMinScale ∧
    cnIndigenization2027.qMinScale ≤ cnIndigenization2027.qDomEmbargo ∧
    cnIndigenization2027.yieldTrajNoEmbargo 5 < cnIndigenization2027.yCrossBps ∧
    cnIndigenization2027.computeAddEmbargoScaled (cnIndigenization2027.yieldTrajEmbargo 0) <
      cnIndigenization2027.computeAddNoEmbargoScaled (cnIndigenization2027.yieldTrajNoEmbargo 0) ∧
    cnIndigenization2027.yCrossBps ≤ cnIndigenization2027.yieldTrajEmbargo 5 ∧
    cnIndigenization2027.computeAddNoEmbargoScaled (cnIndigenization2027.yieldTrajNoEmbargo 5) <
      cnIndigenization2027.computeAddEmbargoScaled (cnIndigenization2027.yieldTrajEmbargo 5) ∧
    (cnIndigenization2027.toIndigenizationHysteresis
      (cnIndigenization2027.yieldStep cnIndigenization2027.qDomEmbargo)).locked
      (iterateStep (cnIndigenization2027.toIndigenizationHysteresis
        (cnIndigenization2027.yieldStep cnIndigenization2027.qDomEmbargo)).step
        6 (cnIndigenization2027.yInitBps, false)) = true :=
  ⟨by decide, by decide, by decide, by decide, by decide, by decide, by decide⟩

/-! ## Section 5: US Grid Permitting Dead-Zone vs China Lithography Dead-Zone Decade Race -/

def deadzoneCap (cap0 slowAdd fastAdd : Int) (tUnlock t : Nat) : Int :=
  if t ≤ tUnlock then cap0 + (t : Int) * slowAdd
  else cap0 + (tUnlock : Int) * slowAdd + ((t - tUnlock : Nat) : Int) * fastAdd

theorem deadzoneCap_strict_antitone_unlock {cap0 slowAdd fastAdd : Int}
    (h_accel : slowAdd < fastAdd) {u₁ u₂ t : Nat} (hu : u₁ < u₂) (ht : u₁ < t) :
    deadzoneCap cap0 slowAdd fastAdd u₂ t < deadzoneCap cap0 slowAdd fastAdd u₁ t := by
  unfold deadzoneCap; have hnot1 : ¬ (t ≤ u₁) := by omega
  simp only [hnot1, ↓reduceIte]
  split
  · have hcast_t : (t : Int) = (u₁ : Int) + ((t - u₁ : Nat) : Int) := by omega
    have hmul := int_mul_lt_mul_of_pos_left (by omega : 0 < ((t - u₁ : Nat) : Int)) h_accel
    rw [hcast_t, Int.add_mul]; omega
  · have hsub : ((t - u₁ : Nat) : Int) = ((u₂ - u₁ : Nat) : Int) + ((t - u₂ : Nat) : Int) := by omega
    have hu2 : (u₂ : Int) = (u₁ : Int) + ((u₂ - u₁ : Nat) : Int) := by omega
    have hmul := int_mul_lt_mul_of_pos_left (by omega : 0 < ((u₂ - u₁ : Nat) : Int)) h_accel
    rw [hu2, Int.add_mul, hsub, Int.add_mul]; omega

structure DualDeadzoneRaceModel where
  (usWafer0 usWaferAdd usGrid0 usGridSlowAdd usGridFastAdd cnGrid0 cnGridAdd cnChip0 cnChipSlowAdd cnChipFastAdd : Int)
  h_valid : 0 < usGrid0 ∧ usGrid0 < usWafer0 ∧ 0 ≤ usGridSlowAdd ∧ usGridSlowAdd < usGridFastAdd ∧
            0 < usWaferAdd ∧ 0 < cnChip0 ∧ cnChip0 < cnGrid0 ∧ 0 ≤ cnChipSlowAdd ∧
            cnChipSlowAdd < cnChipFastAdd ∧ 0 < cnGridAdd
  deriving DecidableEq, Repr

namespace DualDeadzoneRaceModel

def usWaferCap (r : DualDeadzoneRaceModel) (t : Nat) : Int := r.usWafer0 + (t : Int) * r.usWaferAdd
def usGridCap (r : DualDeadzoneRaceModel) (uUS t : Nat) : Int := deadzoneCap r.usGrid0 r.usGridSlowAdd r.usGridFastAdd uUS t
def usDeployedCompute (r : DualDeadzoneRaceModel) (uUS t : Nat) : Int := min (r.usWaferCap t) (r.usGridCap uUS t)
def cnGridCap (r : DualDeadzoneRaceModel) (t : Nat) : Int := r.cnGrid0 + (t : Int) * r.cnGridAdd
def cnChipCap (r : DualDeadzoneRaceModel) (uCN t : Nat) : Int := deadzoneCap r.cnChip0 r.cnChipSlowAdd r.cnChipFastAdd uCN t
def cnDeployedCompute (r : DualDeadzoneRaceModel) (uCN t : Nat) : Int := min (r.cnChipCap uCN t) (r.cnGridCap t)

theorem usDeployedCompute_pos (r : DualDeadzoneRaceModel) (uUS t : Nat) : 0 < r.usDeployedCompute uUS t := by
  rcases r.h_valid with ⟨hg0, hgw0, hgs, hgf, hwa, _⟩
  unfold usDeployedCompute usWaferCap usGridCap deadzoneCap
  have := Int.mul_nonneg (Int.natCast_nonneg t) (Int.le_of_lt hwa)
  split
  · have := Int.mul_nonneg (Int.natCast_nonneg t) hgs; omega
  · have := Int.mul_nonneg (Int.natCast_nonneg uUS) hgs
    have := Int.mul_nonneg (Int.natCast_nonneg (t - uUS)) (Int.le_of_lt (Int.lt_of_le_of_lt hgs hgf)); omega

theorem cnDeployedCompute_pos (r : DualDeadzoneRaceModel) (uCN t : Nat) : 0 < r.cnDeployedCompute uCN t := by
  rcases r.h_valid with ⟨_, _, _, _, _, hc0, _, hcs, hcf, hga⟩
  unfold cnDeployedCompute cnChipCap cnGridCap deadzoneCap
  have := Int.mul_nonneg (Int.natCast_nonneg t) (Int.le_of_lt hga)
  split
  · have := Int.mul_nonneg (Int.natCast_nonneg t) hcs; omega
  · have := Int.mul_nonneg (Int.natCast_nonneg uCN) hcs
    have := Int.mul_nonneg (Int.natCast_nonneg (t - uCN)) (Int.le_of_lt (Int.lt_of_le_of_lt hcs hcf)); omega

def deployedRatioQ (r : DualDeadzoneRaceModel) (uUS uCN t : Nat) : QPos :=
  ⟨r.usDeployedCompute uUS t, (r.cnDeployedCompute uCN t).toNat, by have := r.cnDeployedCompute_pos uCN t; omega⟩

end DualDeadzoneRaceModel

/-- **Theorem 5 (`dual_deadzone_race_theorem`)**: 2027–2032 Chip-Rich/Power-Poor vs Power-Rich/Chip-Poor
    mirror mismatch and strict sensitivity of the 2035 (`t = 8`) deployed compute ratio to `(uUS, uCN)`. -/
theorem dual_deadzone_race_theorem (r : DualDeadzoneRaceModel) {uUS₁ uUS₂ uCN₁ uCN₂ : Nat}
    (h_deadzone_5yr : 5 ≤ uUS₁ ∧ 5 ≤ uCN₁)
    (h_us_mismatch_2032 : r.usGrid0 + 5 * r.usGridSlowAdd < r.usWafer0 + 5 * r.usWaferAdd)
    (h_cn_mismatch_2032 : r.cnChip0 + 5 * r.cnChipSlowAdd < r.cnGrid0 + 5 * r.cnGridAdd)
    (h_us_delay : uUS₁ < uUS₂ ∧ uUS₁ < 8) (h_cn_accel : uCN₁ < uCN₂ ∧ uCN₁ < 8)
    (h_us_grid_binds_2035 : r.usGridCap uUS₁ 8 ≤ r.usWaferCap 8)
    (h_cn_chip_binds_2035 : r.cnChipCap uCN₁ 8 ≤ r.cnGridCap 8) :
    (∀ t : Nat, t ≤ 5 →
      r.usDeployedCompute uUS₁ t = r.usGridCap uUS₁ t ∧ 0 < r.usWaferCap t - r.usDeployedCompute uUS₁ t ∧
      (∀ dW : Int, 0 ≤ dW → min (r.usWaferCap t + dW) (r.usGridCap uUS₁ t) = r.usDeployedCompute uUS₁ t) ∧
      r.cnDeployedCompute uCN₁ t = r.cnChipCap uCN₁ t ∧ 0 < r.cnGridCap t - r.cnDeployedCompute uCN₁ t ∧
      (∀ dP : Int, 0 ≤ dP → min (r.cnChipCap uCN₁ t) (r.cnGridCap t + dP) = r.cnDeployedCompute uCN₁ t)) ∧
    (r.usDeployedCompute uUS₂ 8 < r.usDeployedCompute uUS₁ 8 ∧ r.deployedRatioQ uUS₂ uCN₁ 8 < r.deployedRatioQ uUS₁ uCN₁ 8) ∧
    (r.cnDeployedCompute uCN₂ 8 < r.cnDeployedCompute uCN₁ 8 ∧ r.deployedRatioQ uUS₁ uCN₁ 8 < r.deployedRatioQ uUS₁ uCN₂ 8) := by
  rcases r.h_valid with ⟨_, hgw0, _, hgf, _, _, hcg0, _, hcf, _⟩
  have hmirror : ∀ t : Nat, t ≤ 5 →
      r.usDeployedCompute uUS₁ t = r.usGridCap uUS₁ t ∧ 0 < r.usWaferCap t - r.usDeployedCompute uUS₁ t ∧
      (∀ dW : Int, 0 ≤ dW → min (r.usWaferCap t + dW) (r.usGridCap uUS₁ t) = r.usDeployedCompute uUS₁ t) ∧
      r.cnDeployedCompute uCN₁ t = r.cnChipCap uCN₁ t ∧ 0 < r.cnGridCap t - r.cnDeployedCompute uCN₁ t ∧
      (∀ dP : Int, 0 ≤ dP → min (r.cnChipCap uCN₁ t) (r.cnGridCap t + dP) = r.cnDeployedCompute uCN₁ t) := by
    intro t ht5
    have ht_us : t ≤ uUS₁ := by omega
    have ht_cn : t ≤ uCN₁ := by omega
    have hus_lt : r.usGridCap uUS₁ t < r.usWaferCap t := by
      unfold DualDeadzoneRaceModel.usGridCap DualDeadzoneRaceModel.usWaferCap deadzoneCap; simp only [ht_us, ↓reduceIte]
      by_cases hs : r.usGridSlowAdd ≤ r.usWaferAdd
      · have := Int.mul_le_mul_of_nonneg_left hs (Int.natCast_nonneg t); omega
      · have hm := Int.mul_le_mul_of_nonneg_right (by omega : (t : Int) ≤ 5) (by omega : 0 ≤ r.usGridSlowAdd - r.usWaferAdd)
        rw [Int.mul_sub, Int.mul_sub] at hm; omega
    have hcn_lt : r.cnChipCap uCN₁ t < r.cnGridCap t := by
      unfold DualDeadzoneRaceModel.cnChipCap DualDeadzoneRaceModel.cnGridCap deadzoneCap; simp only [ht_cn, ↓reduceIte]
      by_cases hs : r.cnChipSlowAdd ≤ r.cnGridAdd
      · have := Int.mul_le_mul_of_nonneg_left hs (Int.natCast_nonneg t); omega
      · have hm := Int.mul_le_mul_of_nonneg_right (by omega : (t : Int) ≤ 5) (by omega : 0 ≤ r.cnChipSlowAdd - r.cnGridAdd)
        rw [Int.mul_sub, Int.mul_sub] at hm; omega
    unfold DualDeadzoneRaceModel.usDeployedCompute DualDeadzoneRaceModel.cnDeployedCompute
    refine ⟨by omega, by omega, fun dW hdW => by omega, by omega, by omega, fun dP hdP => by omega⟩
  have hus_grid_lt := deadzoneCap_strict_antitone_unlock (cap0 := r.usGrid0) hgf h_us_delay.1 h_us_delay.2
  have hus_dep_lt : r.usDeployedCompute uUS₂ 8 < r.usDeployedCompute uUS₁ 8 := by
    unfold DualDeadzoneRaceModel.usDeployedCompute DualDeadzoneRaceModel.usGridCap at *; omega
  have hcn_chip_lt := deadzoneCap_strict_antitone_unlock (cap0 := r.cnChip0) hcf h_cn_accel.1 h_cn_accel.2
  have hcn_dep_lt : r.cnDeployedCompute uCN₂ 8 < r.cnDeployedCompute uCN₁ 8 := by
    unfold DualDeadzoneRaceModel.cnDeployedCompute DualDeadzoneRaceModel.cnChipCap at *; omega
  have hus_pos := r.usDeployedCompute_pos uUS₁ 8
  have hcn1_pos := r.cnDeployedCompute_pos uCN₁ 8; have hcn2_pos := r.cnDeployedCompute_pos uCN₂ 8
  have hrat_us : r.deployedRatioQ uUS₂ uCN₁ 8 < r.deployedRatioQ uUS₁ uCN₁ 8 := by
    apply qpos_lt_of_cross; simp only [DualDeadzoneRaceModel.deployedRatioQ, QPos.denInt]
    rw [int_toNat_eq_of_pos hcn1_pos]; exact int_mul_lt_mul_of_pos_right hcn1_pos hus_dep_lt
  have hrat_cn : r.deployedRatioQ uUS₁ uCN₁ 8 < r.deployedRatioQ uUS₁ uCN₂ 8 := by
    apply qpos_lt_of_cross; simp only [DualDeadzoneRaceModel.deployedRatioQ, QPos.denInt]
    rw [int_toNat_eq_of_pos hcn2_pos, int_toNat_eq_of_pos hcn1_pos]; exact int_mul_lt_mul_of_pos_left hus_pos hcn_dep_lt
  exact ⟨hmirror, ⟨hus_dep_lt, hrat_us⟩, ⟨hcn_dep_lt, hrat_cn⟩⟩

def calibratedDualDeadzone2027 : DualDeadzoneRaceModel := ⟨38, 18, 28, 6, 22, 45, 20, 14, 4, 22, by decide⟩

theorem witness_dual_deadzone_2027_2035 :
    earth2026CalibratedModel.thermo.tauIndMonths_x10 / 120 = 5 ∧
    calibratedDualDeadzone2027.usDeployedCompute 5 3 < calibratedDualDeadzone2027.usWaferCap 3 ∧
    calibratedDualDeadzone2027.cnDeployedCompute 5 3 < calibratedDualDeadzone2027.cnGridCap 3 ∧
    calibratedDualDeadzone2027.deployedRatioQ 7 5 8 < calibratedDualDeadzone2027.deployedRatioQ 5 5 8 ∧
    calibratedDualDeadzone2027.deployedRatioQ 5 5 8 < calibratedDualDeadzone2027.deployedRatioQ 5 7 8 := by
  have h := dual_deadzone_race_theorem calibratedDualDeadzone2027 (uUS₁ := 5) (uUS₂ := 7) (uCN₁ := 5) (uCN₂ := 7)
    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  exact ⟨by decide, by decide, by decide, h.2.1.2, h.2.2.2⟩

/-! ## Section 6: Aging PSR × 94% Rare-Earth Magnet Monopoly Embodied Scissors (2028–2035) -/

def withMagnetRestriction (b : RobotDensityBloc) (reCutBps : Int)
    (hcut : 0 < reCutBps ∧ reCutBps < b.reAccessBps) : RobotDensityBloc :=
  { b with reAccessBps := reCutBps
           h_valid := ⟨b.h_valid.1, b.h_valid.2.1, hcut.1, Int.le_trans (Int.le_of_lt hcut.2) b.h_valid.2.2.2.1,
                       b.h_valid.2.2.2.2.1, b.h_valid.2.2.2.2.2.1, b.h_valid.2.2.2.2.2.2.1,
                       b.h_valid.2.2.2.2.2.2.2.1, b.h_valid.2.2.2.2.2.2.2.2⟩ }

def grossDoublingYearsQ (dens0 : Int) {grossAdd : Int} (hadd : 0 < grossAdd) : QPos := ⟨dens0, grossAdd.toNat, by omega⟩
def bilateralInstallShareQ (cnUnits usUnits : Int) (htot : 0 < cnUnits + usUnits) : QPos :=
  ⟨cnUnits, (cnUnits + usUnits).toNat, by omega⟩

/-- **Theorem 6 (`embodied_scissors_crossover`)**: East Asian aging (`PSR < 2.0`), `$46k vs $131k`
    BOM, and `94%` rare-earth magnet share drive China's 2028–2035 embodied dominance and elongate
    Western doubling cycles under rare-earth magnet counter-sanctions. -/
theorem embodied_scissors_crossover
    (cn us : RobotDensityBloc) (cnWorkforce10k usWorkforce10k reCutBps : Int)
    (h_aging : cn.psrBps < psrCritBps ∧ psrCritBps ≤ us.psrBps ∧ 0 < cn.careGainBps)
    (h_care_jump : bpsScale ≤ cn.careGainBps * (psrCritBps - cn.psrBps))
    (h_bom_magnet : cn.bomUsdK < us.bomUsdK ∧ us.reAccessBps ≤ cn.reAccessBps)
    (h_inflow : us.grossAdd < cn.grossAdd) (h_decay : cn.effDecayBps ≤ us.effDecayBps)
    (h_scissor : us.capexPer10kW * us.careUrgencyBps * us.reAccessBps * (cn.bomUsdK * cn.effDecayBps) <
                 cn.capexPer10kW * cn.careUrgencyBps * cn.reAccessBps * (us.bomUsdK * us.effDecayBps))
    (h_workforce : 0 < usWorkforce10k ∧ usWorkforce10k ≤ cnWorkforce10k)
    (h_us_dens_pos : 0 < us.dens0) (h_cut : 0 < reCutBps ∧ reCutBps < us.reAccessBps)
    (h_cut_drop : 0 < (withMagnetRestriction us reCutBps h_cut).grossAdd ∧
                  (withMagnetRestriction us reCutBps h_cut).grossAdd < us.grossAdd) :
    let usCut := withMagnetRestriction us reCutBps h_cut
    let cnUnitsYr := cn.grossAdd * cnWorkforce10k
    let usUnitsYr := us.grossAdd * usWorkforce10k
    have htot_pos : 0 < cnUnitsYr + usUnitsYr := by
      have hus_add : 0 < us.grossAdd := Int.lt_trans h_cut_drop.1 h_cut_drop.2
      have h1 := Int.mul_pos hus_add h_workforce.1
      have h2 := Int.mul_pos (Int.lt_trans hus_add h_inflow) (Int.lt_of_lt_of_le h_workforce.1 h_workforce.2)
      dsimp only [cnUnitsYr, usUnitsYr]; omega
    (cn.bomUsdK < us.bomUsdK ∧ us.reAccessBps ≤ cn.reAccessBps ∧ us.careUrgencyBps < cn.careUrgencyBps ∧
     us.grossAdd < cn.grossAdd ∧ us.steadyDensityQ < cn.steadyDensityQ ∧
     (⟨1, 2, by decide⟩ : QPos) < bilateralInstallShareQ cnUnitsYr usUnitsYr htot_pos) ∧
    (∀ dCN dUS : Int, 0 ≤ dUS → dUS ≤ dCN → us.densityStep dUS < cn.densityStep dCN ∧
      (us.densityStep dUS - dUS < cn.densityStep dCN - dCN → dCN - dUS < cn.densityStep dCN - us.densityStep dUS)) ∧
    ((∀ t : Nat, iterateStep usCut.densityStep t us.dens0 ≤ iterateStep us.densityStep t us.dens0) ∧
     grossDoublingYearsQ us.dens0 (Int.lt_trans h_cut_drop.1 h_cut_drop.2) < grossDoublingYearsQ us.dens0 h_cut_drop.1) := by
  intro usCut cnUnitsYr usUnitsYr htot_pos
  have hus_care : us.careUrgencyBps = bpsScale := by
    unfold RobotDensityBloc.careUrgencyBps; have hmax : max 0 (psrCritBps - us.psrBps) = 0 := by omega
    rw [hmax, Int.mul_zero]; simp
  have hcn_care_gt : bpsScale < cn.careUrgencyBps := by
    unfold RobotDensityBloc.careUrgencyBps; have hmax : max 0 (psrCritBps - cn.psrBps) = psrCritBps - cn.psrBps := by omega
    rw [hmax]; have hm := int_ediv_le_ediv_of_pos (by decide : (0 : Int) < bpsScale) h_care_jump
    rw [Int.ediv_self (by decide : (bpsScale : Int) ≠ 0)] at hm; omega
  have hus_add_pos : 0 < us.grossAdd := Int.lt_trans h_cut_drop.1 h_cut_drop.2
  have hunits_lt : usUnitsYr < cnUnitsYr :=
    Int.lt_of_le_of_lt (Int.mul_le_mul_of_nonneg_left h_workforce.2 (Int.le_of_lt hus_add_pos))
      (int_mul_lt_mul_of_pos_right (Int.lt_of_lt_of_le h_workforce.1 h_workforce.2) h_inflow)
  have hmaj : (⟨1, 2, by decide⟩ : QPos) < bilateralInstallShareQ cnUnitsYr usUnitsYr htot_pos := by
    apply qpos_lt_of_cross; simp only [bilateralInstallShareQ, QPos.denInt]; rw [int_toNat_eq_of_pos htot_pos]; omega
  have htraj_cut : ∀ t : Nat, iterateStep usCut.densityStep t us.dens0 ≤ iterateStep us.densityStep t us.dens0 := by
    intro t; induction t with
    | zero => exact Int.le_refl _
    | succ t ih =>
        rw [iterateStep_succ, iterateStep_succ]
        have h2 : usCut.densityStep (iterateStep us.densityStep t us.dens0) ≤
                  us.densityStep (iterateStep us.densityStep t us.dens0) := by
          dsimp only [usCut]; unfold RobotDensityBloc.densityStep
          have heq_dec : (withMagnetRestriction us reCutBps h_cut).effDecayBps = us.effDecayBps := rfl
          rw [heq_dec]; have := h_cut_drop.2; omega
        exact Int.le_trans (usCut.densityStep_mono ih) h2
  have hdouble : grossDoublingYearsQ us.dens0 hus_add_pos < grossDoublingYearsQ us.dens0 h_cut_drop.1 := by
    apply qpos_lt_of_cross; simp only [grossDoublingYearsQ, QPos.denInt]
    rw [int_toNat_eq_of_pos h_cut_drop.1, int_toNat_eq_of_pos hus_add_pos]
    exact int_mul_lt_mul_of_pos_left h_us_dens_pos h_cut_drop.2
  exact ⟨⟨h_bom_magnet.1, h_bom_magnet.2, by omega, h_inflow,
          east_asia_steady_state_density_dominates cn us h_scissor, hmaj⟩,
         fun dCN dUS hdUS hle =>
           ⟨east_asia_permanent_overtake_after_crossing cn us h_inflow h_decay hdUS hle, fun _ => by omega⟩,
         ⟨htraj_cut, hdouble⟩⟩

theorem witness_embodied_scissors_2028_2035 :
    magnetShare2026.share .EastAsia = 9400 ∧
    iterateStep naBlocComputeRich2026.densityStep 2 naBlocComputeRich2026.dens0 <
      iterateStep eaBlocHandicap2026.densityStep 2 eaBlocHandicap2026.dens0 ∧
    23 * iterateStep naBlocComputeRich2026.densityStep 9 naBlocComputeRich2026.dens0 <
      10 * iterateStep eaBlocHandicap2026.densityStep 9 eaBlocHandicap2026.dens0 ∧
    8500 < (Bps.ratio (eaBlocHandicap2026.grossAdd * 42000)
      (eaBlocHandicap2026.grossAdd * 42000 + naBlocComputeRich2026.grossAdd * 16500)).val ∧
    grossDoublingYearsQ naBlocComputeRich2026.dens0 (by decide : 0 < naBlocComputeRich2026.grossAdd) <
      grossDoublingYearsQ naBlocComputeRich2026.dens0
        (by decide : 0 < (withMagnetRestriction naBlocComputeRich2026 2000 (by decide)).grossAdd) := by
  have h := embodied_scissors_crossover eaBlocHandicap2026 naBlocComputeRich2026 42000 16500 2000
    (by decide) (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide)
  have _ := h.1.2.2.2.2.2
  exact ⟨by decide, by decide, by decide, by decide, h.2.2.2⟩

/-! ## Section 7: Three-Regime (`R_S / R_L / R_E`) Bilateral Gap Institutional Sensitivity -/

def compositeIndustrialPowerQ (wCog cogCap physCap : QPos) : QPos := wCog * cogCap + (QPos.one - wCog) * physCap

structure BilateralRegimeSensitivityModel where
  (cMaxStagnation aUsPlat aCnPlat alphaDiff wCogStagnation physPowerUS physPowerCN : QPos)
  (cogBaseUS_L cogBaseCN_L cogStepUS_L cogStepCN_L physBaseUS_L physBaseCN_L physStepUS_L physStepCN_L : Int)
  (cInitUS_E cInitCN_E mRsiUS mRsiCN : QPos)
  (rhoBps gammaCRRABps gLinearBps gBaseLinearBps gExpBps gBaseExpBps hBaseTaiwan taiwanPhiBps stressLinear stressExp : Int)
  h_RS : aCnPlat.isNonneg ∧ aCnPlat < aUsPlat ∧ aUsPlat ≤ cMaxStagnation ∧ alphaDiff.isPos ∧ alphaDiff < QPos.one ∧
         wCogStagnation.isPos ∧ wCogStagnation < QPos.one ∧ physPowerUS < physPowerCN
  h_RL : cogBaseCN_L < cogBaseUS_L ∧ cogStepCN_L ≤ cogStepUS_L ∧ physBaseUS_L < physBaseCN_L ∧ physStepUS_L ≤ physStepCN_L
  h_RE : cInitCN_E.isPos ∧ cInitCN_E ≤ cInitUS_E ∧ QPos.one ≤ mRsiCN ∧ mRsiCN < mRsiUS ∧
         0 < rhoBps ∧ bpsScale < gammaCRRABps ∧ gLinearBps < gExpBps ∧ gLinearBps - gBaseLinearBps ≤ gExpBps - gBaseExpBps ∧
         0 < hBaseTaiwan ∧ 0 < taiwanPhiBps ∧ 0 < stressLinear ∧ stressLinear < stressExp

namespace BilateralRegimeSensitivityModel

def usAbsorbedRS (M : BilateralRegimeSensitivityModel) (k : Nat) : QPos :=
  absorbedSeqQ M.alphaDiff (fun _ => M.cMaxStagnation) M.aUsPlat k
def cnAbsorbedRS (M : BilateralRegimeSensitivityModel) (k : Nat) : QPos :=
  absorbedSeqQ M.alphaDiff (fun _ => M.cMaxStagnation) M.aCnPlat k

theorem rs_bilateral_gap_contraction_equiv (M : BilateralRegimeSensitivityModel) (k : Nat) :
    (M.usAbsorbedRS k - M.cnAbsorbedRS k).equiv (qpow (QPos.one - M.alphaDiff) k * (M.aUsPlat - M.aCnPlat)) := by
  induction k with
  | zero =>
      unfold usAbsorbedRS cnAbsorbedRS; simp only [absorbedSeqQ_zero, qpow_zero]
      exact QPos.equiv_symm (QPos.equiv_trans (QPos.mul_comm QPos.one _) (QPos.mul_one _))
  | succ k ih =>
      unfold usAbsorbedRS cnAbsorbedRS; rw [absorbedSeqQ_succ, absorbedSeqQ_succ, qpow_succ]
      have hstep : (diffuseStepQ M.alphaDiff M.cMaxStagnation (M.usAbsorbedRS k) -
           diffuseStepQ M.alphaDiff M.cMaxStagnation (M.cnAbsorbedRS k)).equiv
          ((QPos.one - M.alphaDiff) * (M.usAbsorbedRS k - M.cnAbsorbedRS k)) := by
        unfold diffuseStepQ QPos.equiv
        simp only [qpos_sub_num, qpos_add_num, qpos_mul_num, qpos_sub_denInt,
          QPos.add_denInt, QPos.mul_denInt, qpos_one_num, qpos_one_denInt]; grind
      exact QPos.equiv_trans hstep
        (QPos.equiv_trans (QPos.mul_congr (QPos.equiv_refl _) ih) (QPos.equiv_symm (qpos_mul_assoc _ _ _)))

end BilateralRegimeSensitivityModel

/-- **Theorem 7 (`regime_conditional_gap_theorem`)**: `R_S` geometric gap decay to zero & China
    composite overtake; `R_L` cognitive/physical bipolarity; `R_E` RSI amplification + US debt
    double-wedge + Taiwan Strait pulse escalation. -/
theorem regime_conditional_gap_theorem (M : BilateralRegimeSensitivityModel) :
    ((∀ k : Nat, (M.usAbsorbedRS k - M.cnAbsorbedRS k).equiv (qpow (QPos.one - M.alphaDiff) k * (M.aUsPlat - M.aCnPlat)) ∧
        M.usAbsorbedRS (k + 1) - M.cnAbsorbedRS (k + 1) < M.usAbsorbedRS k - M.cnAbsorbedRS k) ∧
     (∀ eps : QPos, eps.isPos → ∃ K : Nat, M.usAbsorbedRS K - M.cnAbsorbedRS K < eps) ∧
     (∃ T_over : Nat, compositeIndustrialPowerQ M.wCogStagnation (M.usAbsorbedRS T_over) M.physPowerUS <
                      compositeIndustrialPowerQ M.wCogStagnation (M.cnAbsorbedRS T_over) M.physPowerCN)) ∧
    (∀ t : Nat, M.cogBaseCN_L + (t : Int) * M.cogStepCN_L < M.cogBaseUS_L + (t : Int) * M.cogStepUS_L ∧
                M.physBaseUS_L + (t : Int) * M.physStepUS_L < M.physBaseCN_L + (t : Int) * M.physStepCN_L) ∧
    ((∀ t : Nat, qpow M.mRsiUS t * M.cInitUS_E - qpow M.mRsiCN t * M.cInitCN_E <
                 qpow M.mRsiUS (t + 1) * M.cInitUS_E - qpow M.mRsiCN (t + 1) * M.cInitCN_E) ∧
     (∀ B : QPos, ∃ T : Nat, B * (qpow M.mRsiCN T * M.cInitCN_E) ≤ qpow M.mRsiUS T * M.cInitUS_E) ∧
     MacroFiscalAxioms.doubleWedgeDebtRate M.rhoBps M.gammaCRRABps M.gLinearBps M.gBaseLinearBps <
       MacroFiscalAxioms.doubleWedgeDebtRate M.rhoBps M.gammaCRRABps M.gExpBps M.gBaseExpBps ∧
     M.hBaseTaiwan * M.taiwanPhiBps * M.stressLinear < M.hBaseTaiwan * M.taiwanPhiBps * M.stressExp) := by
  rcases M.h_RS with ⟨_, ha_lt, _, hα_pos, hα_lt1, hw_pos, hw_lt1, hphys_lt⟩
  rcases M.h_RL with ⟨hcog0, hcogS, hph0, hphS⟩
  rcases M.h_RE with ⟨hcCN_pos, hc_le, hmCN_ge1, hm_lt, _, hgam, hg_lt, herode, hhb, htw, _, hstr⟩
  let q := QPos.one - M.alphaDiff
  have hq_pos : q.isPos := qpos_sub_pos_of_lt hα_lt1
  have hq_lt1 : q < QPos.one := qpos_one_sub_lt_one hα_pos
  have hgap0_pos : (M.aUsPlat - M.aCnPlat).isPos := qpos_sub_pos_of_lt ha_lt
  have hrs_step : ∀ k : Nat, (M.usAbsorbedRS k - M.cnAbsorbedRS k).equiv (qpow q k * (M.aUsPlat - M.aCnPlat)) ∧
      M.usAbsorbedRS (k + 1) - M.cnAbsorbedRS (k + 1) < M.usAbsorbedRS k - M.cnAbsorbedRS k := by
    intro k; let rhs := qpow q k * (M.aUsPlat - M.aCnPlat)
    have heqk := M.rs_bilateral_gap_contraction_equiv k
    have heqk1 := M.rs_bilateral_gap_contraction_equiv (k + 1)
    have hrhs_pos : rhs.isPos := QPos.mul_pos (qpow_pos hq_pos k) hgap0_pos
    have hmul_lt := QPos.mul_lt_mul_of_pos_right hrhs_pos hq_lt1
    have hL := qpos_mul_assoc q (qpow q k) (M.aUsPlat - M.aCnPlat)
    have hR := QPos.equiv_trans (QPos.mul_comm QPos.one rhs) (QPos.mul_one rhs)
    exact ⟨heqk, qpos_equiv_lt_left (QPos.equiv_symm (QPos.equiv_trans heqk1 hL))
      (qpos_equiv_lt_right (QPos.equiv_trans hR (QPos.equiv_symm heqk)) hmul_lt)⟩
  have hrs_eps : ∀ eps : QPos, eps.isPos → ∃ K : Nat, M.usAbsorbedRS K - M.cnAbsorbedRS K < eps := by
    intro eps heps; have hq_num : 0 < q.num := hq_pos; let qInv := q.inv hq_num
    have hqInv_gt1 : QPos.one < qInv := by
      have hden : qInv.denInt = q.num := QPos.inv_denInt q hq_num
      have hnum : qInv.num = q.denInt := rfl
      change 1 * qInv.denInt < qInv.num * 1; rw [hden, hnum]
      have : q.num * 1 < 1 * q.denInt := hq_lt1
      omega
    have hinv_pow : ∀ n : Nat, (qpow q n * qpow qInv n).equiv QPos.one := by
      intro n; induction n with
      | zero => exact QPos.mul_one QPos.one
      | succ n ihn =>
          have hpair : ((q * qpow q n) * (qInv * qpow qInv n)).equiv ((q * qInv) * (qpow q n * qpow qInv n)) := by
            unfold QPos.equiv; simp only [qpos_mul_num, QPos.mul_denInt]; grind
          exact QPos.equiv_trans hpair
            (QPos.equiv_trans (QPos.mul_congr (QPos.mul_inv_self q hq_num) ihn) (QPos.mul_one QPos.one))
    rcases qpos_archimedean_pow hqInv_gt1 (QPos.divPos (M.aUsPlat - M.aCnPlat) eps heps + QPos.one) with ⟨K, hK⟩
    have hone_pos : QPos.one.isPos := by decide
    have hmul1 := (qpos_divPos_lt_iff heps).mp (QPos.lt_of_lt_of_le (qpos_lt_add_of_pos hone_pos) hK)
    have hmul2 := QPos.mul_lt_mul_of_pos_left (qpow_pos hq_pos K) hmul1
    have hrhs_eq : (qpow q K * (qpow qInv K * eps)).equiv eps :=
      QPos.equiv_trans (QPos.equiv_symm (qpos_mul_assoc _ _ _))
        (QPos.equiv_trans (QPos.mul_congr (hinv_pow K) (QPos.equiv_refl eps))
          (QPos.equiv_trans (QPos.mul_comm QPos.one eps) (QPos.mul_one eps)))
    exact ⟨K, qpos_equiv_lt_left (QPos.equiv_symm (M.rs_bilateral_gap_contraction_equiv K))
      (qpos_equiv_lt_right hrhs_eq hmul2)⟩
  have hrs_overtake : ∃ T_over : Nat,
      compositeIndustrialPowerQ M.wCogStagnation (M.usAbsorbedRS T_over) M.physPowerUS <
      compositeIndustrialPowerQ M.wCogStagnation (M.cnAbsorbedRS T_over) M.physPowerCN := by
    let physAdv := (QPos.one - M.wCogStagnation) * (M.physPowerCN - M.physPowerUS)
    have hphysAdv_pos := QPos.mul_pos (qpos_sub_pos_of_lt hw_lt1) (qpos_sub_pos_of_lt hphys_lt)
    rcases hrs_eps (QPos.divPos physAdv M.wCogStagnation hw_pos) (qpos_divPos_pos hphysAdv_pos hw_pos) with ⟨T_over, hT⟩
    refine ⟨T_over, qpos_lt_of_sub_pos ?_⟩
    have hid : (compositeIndustrialPowerQ M.wCogStagnation (M.cnAbsorbedRS T_over) M.physPowerCN -
        compositeIndustrialPowerQ M.wCogStagnation (M.usAbsorbedRS T_over) M.physPowerUS).equiv
        (physAdv - (M.usAbsorbedRS T_over - M.cnAbsorbedRS T_over) * M.wCogStagnation) := by
      dsimp only [physAdv]; unfold compositeIndustrialPowerQ QPos.equiv
      simp only [qpos_add_num, qpos_sub_num, qpos_mul_num, QPos.add_denInt, qpos_sub_denInt, QPos.mul_denInt]; grind
    exact qpos_pos_of_equiv (QPos.equiv_symm hid) (qpos_sub_pos_of_lt ((qpos_lt_divPos_iff hw_pos).mp hT))
  have hrl_bipolar : ∀ t : Nat,
      M.cogBaseCN_L + (t : Int) * M.cogStepCN_L < M.cogBaseUS_L + (t : Int) * M.cogStepUS_L ∧
      M.physBaseUS_L + (t : Int) * M.physStepUS_L < M.physBaseCN_L + (t : Int) * M.physStepCN_L := by
    intro t
    have := Int.mul_le_mul_of_nonneg_left hcogS (Int.natCast_nonneg t)
    have := Int.mul_le_mul_of_nonneg_left hphS (Int.natCast_nonneg t)
    exact ⟨by omega, by omega⟩
  have hmCN_pos : M.mRsiCN.isPos :=
    (QPos.pos_iff_zero_lt _).mpr (QPos.lt_of_lt_of_le (by decide : QPos.zero < QPos.one) hmCN_ge1)
  have hmUS_pos : M.mRsiUS.isPos :=
    (QPos.pos_iff_zero_lt _).mpr (QPos.lt_trans ((QPos.pos_iff_zero_lt _).mp hmCN_pos) hm_lt)
  have hcUS_pos : M.cInitUS_E.isPos :=
    (QPos.pos_iff_zero_lt _).mpr (QPos.lt_of_lt_of_le ((QPos.pos_iff_zero_lt _).mp hcCN_pos) hc_le)
  have hre_pow_le : ∀ t : Nat, qpow M.mRsiCN t * M.cInitCN_E ≤ qpow M.mRsiUS t * M.cInitUS_E := by
    intro t
    have hp : qpow M.mRsiCN t ≤ qpow M.mRsiUS t := by
      induction t with
      | zero => exact QPos.le_refl QPos.one
      | succ t iht =>
          exact QPos.mul_le_mul (QPos.le_of_lt hm_lt) iht (qpow_nonneg (Int.le_of_lt hmCN_pos) t) (Int.le_of_lt hmUS_pos)
    exact QPos.mul_le_mul hp hc_le (Int.le_of_lt hcCN_pos) (qpow_nonneg (Int.le_of_lt hmUS_pos) t)
  have hre_amp : ∀ t : Nat, qpow M.mRsiUS t * M.cInitUS_E - qpow M.mRsiCN t * M.cInitCN_E <
      qpow M.mRsiUS (t + 1) * M.cInitUS_E - qpow M.mRsiCN (t + 1) * M.cInitCN_E := by
    intro t; let U := qpow M.mRsiUS t * M.cInitUS_E; let V := qpow M.mRsiCN t * M.cInitCN_E
    have ht1_nn := QPos.mul_nonneg (qpos_sub_nonneg_of_le hmCN_ge1) (qpos_sub_nonneg_of_le (hre_pow_le t))
    have ht2_pos := QPos.mul_pos (qpos_sub_pos_of_lt hm_lt) (QPos.mul_pos (qpow_pos hmUS_pos t) hcUS_pos)
    have hsum_pos : (((M.mRsiCN - QPos.one) * (U - V)) + ((M.mRsiUS - M.mRsiCN) * U)).isPos :=
      (QPos.pos_iff_zero_lt _).mpr (QPos.lt_of_lt_of_le ((QPos.pos_iff_zero_lt _).mp ht2_pos)
        (qpos_equiv_le_right (QPos.add_comm _ _) (qpos_le_add_of_nonneg ht1_nn)))
    apply qpos_lt_of_sub_pos
    have hid : ((qpow M.mRsiUS (t + 1) * M.cInitUS_E - qpow M.mRsiCN (t + 1) * M.cInitCN_E) - (U - V)).equiv
        (((M.mRsiCN - QPos.one) * (U - V)) + ((M.mRsiUS - M.mRsiCN) * U)) := by
      dsimp only [U, V]; simp only [qpow_succ]; unfold QPos.equiv
      simp only [qpos_add_num, qpos_sub_num, qpos_mul_num,
        QPos.add_denInt, qpos_sub_denInt, QPos.mul_denInt, qpos_one_num, qpos_one_denInt]; grind
    exact qpos_pos_of_equiv (QPos.equiv_symm hid) hsum_pos
  have hre_unbounded : ∀ B : QPos, ∃ T : Nat, B * (qpow M.mRsiCN T * M.cInitCN_E) ≤ qpow M.mRsiUS T * M.cInitUS_E := by
    intro B; let ratioM := QPos.divPos M.mRsiUS M.mRsiCN hmCN_pos
    have hpow_rat : ∀ n : Nat, (qpow ratioM n * qpow M.mRsiCN n).equiv (qpow M.mRsiUS n) := by
      intro n; induction n with
      | zero => exact QPos.mul_one QPos.one
      | succ n ihn =>
          have hpair : ((ratioM * qpow ratioM n) * (M.mRsiCN * qpow M.mRsiCN n)).equiv
              ((ratioM * M.mRsiCN) * (qpow ratioM n * qpow M.mRsiCN n)) := by
            unfold QPos.equiv; simp only [qpos_mul_num, QPos.mul_denInt]; grind
          exact QPos.equiv_trans hpair (QPos.mul_congr (qpos_divPos_mul_self M.mRsiUS M.mRsiCN hmCN_pos) ihn)
    have hrat_gt1 : QPos.one < ratioM :=
      (qpos_lt_divPos_iff hmCN_pos).mpr
        (qpos_equiv_lt_left (QPos.equiv_symm (QPos.equiv_trans (QPos.mul_comm QPos.one _) (QPos.mul_one _))) hm_lt)
    rcases qpos_archimedean_pow hrat_gt1 B with ⟨T, hT⟩
    have hm1 := QPos.mul_le_mul_of_nonneg_right (qpow_nonneg (Int.le_of_lt hmCN_pos) T) hT
    have hm2 := qpos_equiv_le_right (hpow_rat T) hm1
    have hm3 := QPos.mul_le_mul hm2 hc_le (Int.le_of_lt hcCN_pos) (qpow_nonneg (Int.le_of_lt hmUS_pos) T)
    exact ⟨T, qpos_equiv_le_left (qpos_mul_assoc B (qpow M.mRsiCN T) M.cInitCN_E) hm3⟩
  have hwedge :
      MacroFiscalAxioms.doubleWedgeDebtRate M.rhoBps M.gammaCRRABps M.gLinearBps M.gBaseLinearBps <
      MacroFiscalAxioms.doubleWedgeDebtRate M.rhoBps M.gammaCRRABps M.gExpBps M.gBaseExpBps := by
    unfold MacroFiscalAxioms.doubleWedgeDebtRate
    have := int_mul_lt_mul_of_pos_left (by omega : 0 < M.gammaCRRABps - bpsScale) hg_lt
    have := Int.mul_le_mul_of_nonneg_left herode (by decide : (0 : Int) ≤ bpsScale); omega
  exact ⟨⟨hrs_step, hrs_eps, hrs_overtake⟩, hrl_bipolar,
         ⟨hre_amp, hre_unbounded, hwedge, int_mul_lt_mul_of_pos_left (Int.mul_pos hhb htw) hstr⟩⟩

def calibratedRegimeSensitivity2027 : BilateralRegimeSensitivityModel :=
  ⟨QPos.ofInt 100, QPos.ofInt 55, QPos.ofInt 35, ⟨1, 4, by decide⟩, ⟨1, 2, by decide⟩,
   QPos.ofInt 52, QPos.ofInt 82, 9200, 7600, 450, 420, 4800, 8900, 320, 540,
   QPos.ofInt 100, QPos.ofInt 75, ⟨11, 5, by decide⟩, ⟨3, 2, by decide⟩,
   100, 15000, 240, 190, 650, 350, 160, 8000, 14000, 29000, by decide, by decide, by decide⟩

theorem witness_regime_conditional_2027_2037 :
    regimePrior2026.stagnation.val + regimePrior2026.linear.val + regimePrior2026.exponential.val = bpsScale ∧
    compositeIndustrialPowerQ calibratedRegimeSensitivity2027.wCogStagnation
      (calibratedRegimeSensitivity2027.usAbsorbedRS 1) calibratedRegimeSensitivity2027.physPowerUS <
    compositeIndustrialPowerQ calibratedRegimeSensitivity2027.wCogStagnation
      (calibratedRegimeSensitivity2027.cnAbsorbedRS 1) calibratedRegimeSensitivity2027.physPowerCN ∧
    MacroFiscalAxioms.doubleWedgeDebtRate 100 15000 240 190 <
      MacroFiscalAxioms.doubleWedgeDebtRate 100 15000 650 350 :=
  ⟨regimePrior2026.sum_eq_scale, by decide, by decide⟩

/-! ## Section 8: Swing-Market Dual-Stack Multi-Homing & MSAD Stability Corridor (2027–2035) -/

structure SwingMarketMultiHomingGame where
  (vCogFrontierUS vCogOpenCN pApiMonoUS pApiOpenCN pBlendedDualCog : Int)
  (vEmbodiedInfra bomInfraWest bomInfraCN lockInSovereignTax cInteropOverhead : Int)
  h_valid : vCogOpenCN < vCogFrontierUS ∧ 0 < pApiOpenCN ∧ pApiOpenCN ≤ pBlendedDualCog ∧
            pBlendedDualCog < pApiMonoUS ∧ 0 < bomInfraCN ∧ bomInfraCN < bomInfraWest ∧
            0 < lockInSovereignTax ∧ 0 ≤ cInteropOverhead
  deriving DecidableEq, Repr

namespace SwingMarketMultiHomingGame

def payoffSingleUS (g : SwingMarketMultiHomingGame) : Int :=
  (g.vCogFrontierUS - g.pApiMonoUS) + (g.vEmbodiedInfra - g.bomInfraWest) - g.lockInSovereignTax
def payoffSingleCN (g : SwingMarketMultiHomingGame) : Int :=
  (g.vCogOpenCN - g.pApiOpenCN) + (g.vEmbodiedInfra - g.bomInfraCN) - g.lockInSovereignTax
def payoffDualStack (g : SwingMarketMultiHomingGame) (sanctionTariff : Int) : Int :=
  (g.vCogFrontierUS - g.pBlendedDualCog) + (g.vEmbodiedInfra - g.bomInfraCN) - g.cInteropOverhead - sanctionTariff
def criticalSanctionThreshold (g : SwingMarketMultiHomingGame) : Int :=
  min (g.payoffDualStack 0 - g.payoffSingleUS) (g.payoffDualStack 0 - g.payoffSingleCN)

end SwingMarketMultiHomingGame

structure MSADCorridorModel where
  (taiwanWaferShareBps fabRebuildMonths usPeaceDigitalGain cnPeaceDigitalGain : Int)
  (usSiliconShockPer100 cnSiliconShockPer100 usDirectWarCost cnBlockadeWarCost usPreemptPrize cnChokepointPrize : Int)
  h_valid : 7500 < taiwanWaferShareBps ∧ taiwanWaferShareBps ≤ bpsScale ∧ 36 ≤ fabRebuildMonths ∧
            0 < usPeaceDigitalGain ∧ 0 < cnPeaceDigitalGain ∧ 0 < usSiliconShockPer100 ∧
            0 < cnSiliconShockPer100 ∧ 0 < usDirectWarCost ∧ 0 < cnBlockadeWarCost ∧
            0 ≤ usPreemptPrize ∧ 0 ≤ cnChokepointPrize
  deriving DecidableEq, Repr

namespace MSADCorridorModel

def usKineticNetScaled (m : MSADCorridorModel) : Int :=
  m.usPreemptPrize * bpsScale - (m.taiwanWaferShareBps * m.usSiliconShockPer100 + m.usDirectWarCost * bpsScale)
def cnKineticNetScaled (m : MSADCorridorModel) : Int :=
  m.cnChokepointPrize * bpsScale - (m.taiwanWaferShareBps * m.cnSiliconShockPer100 + m.cnBlockadeWarCost * bpsScale)
def usPeaceNetScaled (m : MSADCorridorModel) : Int := m.usPeaceDigitalGain * bpsScale
def cnPeaceNetScaled (m : MSADCorridorModel) : Int := m.cnPeaceDigitalGain * bpsScale

end MSADCorridorModel

/-- **Theorem 8 (`third_market_multihoming_and_msad_corridor`)**: Dual-Stack Multi-Homing Pareto
    dominance & exact sanction tipping (`↔`) for swing states, paired with the `>75%` Taiwan wafer
    Mutual Silicon Assured Destruction (MSAD) peaceful-race stability corridor (`↔`). -/
theorem third_market_multihoming_and_msad_corridor (g : SwingMarketMultiHomingGame) (m : MSADCorridorModel)
    (h_interop_us : g.cInteropOverhead <
      (g.pApiMonoUS - g.pBlendedDualCog) + (g.bomInfraWest - g.bomInfraCN) + g.lockInSovereignTax)
    (h_interop_cn : g.cInteropOverhead + (g.pBlendedDualCog - g.pApiOpenCN) <
      (g.vCogFrontierUS - g.vCogOpenCN) + g.lockInSovereignTax)
    (h_msad_75_us : m.usPreemptPrize * bpsScale ≤ 7500 * m.usSiliconShockPer100 + m.usDirectWarCost * bpsScale)
    (h_msad_75_cn : m.cnChokepointPrize * bpsScale ≤ 7500 * m.cnSiliconShockPer100 + m.cnBlockadeWarCost * bpsScale) :
    (0 < g.criticalSanctionThreshold ∧ g.payoffSingleUS < g.payoffDualStack 0 ∧ g.payoffSingleCN < g.payoffDualStack 0 ∧
     (∀ tau : Int, (g.payoffSingleUS < g.payoffDualStack tau ∧ g.payoffSingleCN < g.payoffDualStack tau) ↔
                   tau < g.criticalSanctionThreshold)) ∧
    (7500 < m.taiwanWaferShareBps ∧ m.usKineticNetScaled < 0 ∧ m.cnKineticNetScaled < 0) ∧
    ((m.usKineticNetScaled < m.usPeaceNetScaled ∧ m.cnKineticNetScaled < m.cnPeaceNetScaled) ↔
     ((m.usPreemptPrize - m.usPeaceDigitalGain) * bpsScale <
        m.taiwanWaferShareBps * m.usSiliconShockPer100 + m.usDirectWarCost * bpsScale ∧
      (m.cnChokepointPrize - m.cnPeaceDigitalGain) * bpsScale <
        m.taiwanWaferShareBps * m.cnSiliconShockPer100 + m.cnBlockadeWarCost * bpsScale)) := by
  have hgain_us : g.payoffSingleUS < g.payoffDualStack 0 := by
    unfold SwingMarketMultiHomingGame.payoffSingleUS SwingMarketMultiHomingGame.payoffDualStack; omega
  have hgain_cn : g.payoffSingleCN < g.payoffDualStack 0 := by
    unfold SwingMarketMultiHomingGame.payoffSingleCN SwingMarketMultiHomingGame.payoffDualStack; omega
  have hcrit_pos : 0 < g.criticalSanctionThreshold := by
    unfold SwingMarketMultiHomingGame.criticalSanctionThreshold; omega
  have htau_iff : ∀ tau : Int,
      (g.payoffSingleUS < g.payoffDualStack tau ∧ g.payoffSingleCN < g.payoffDualStack tau) ↔
      tau < g.criticalSanctionThreshold := by
    intro tau; unfold SwingMarketMultiHomingGame.criticalSanctionThreshold SwingMarketMultiHomingGame.payoffDualStack; omega
  rcases m.h_valid with ⟨htw75, _, _, _, _, hus_shk, hcn_shk, _, _, _, _⟩
  have hus_75_lt := int_mul_lt_mul_of_pos_right hus_shk htw75
  have hcn_75_lt := int_mul_lt_mul_of_pos_right hcn_shk htw75
  have hus_neg : m.usKineticNetScaled < 0 := by unfold MSADCorridorModel.usKineticNetScaled; omega
  have hcn_neg : m.cnKineticNetScaled < 0 := by unfold MSADCorridorModel.cnKineticNetScaled; omega
  have hmsad_iff :
      (m.usKineticNetScaled < m.usPeaceNetScaled ∧ m.cnKineticNetScaled < m.cnPeaceNetScaled) ↔
      ((m.usPreemptPrize - m.usPeaceDigitalGain) * bpsScale <
         m.taiwanWaferShareBps * m.usSiliconShockPer100 + m.usDirectWarCost * bpsScale ∧
       (m.cnChokepointPrize - m.cnPeaceDigitalGain) * bpsScale <
         m.taiwanWaferShareBps * m.cnSiliconShockPer100 + m.cnBlockadeWarCost * bpsScale) := by
    unfold MSADCorridorModel.usKineticNetScaled MSADCorridorModel.cnKineticNetScaled
      MSADCorridorModel.usPeaceNetScaled MSADCorridorModel.cnPeaceNetScaled
    rw [Int.sub_mul, Int.sub_mul]; omega
  exact ⟨⟨hcrit_pos, hgain_us, hgain_cn, htau_iff⟩, ⟨htw75, hus_neg, hcn_neg⟩, hmsad_iff⟩

def gulfAseanSwing2030 : SwingMarketMultiHomingGame := ⟨1000, 880, 320, 45, 100, 900, 480, 190, 90, 55, by decide⟩
def taiwanMsad2030 : MSADCorridorModel := ⟨8200, 36, 650, 580, 3200, 2900, 1400, 1650, 900, 1100, by decide⟩

theorem witness_multihoming_and_msad_2027_2035 :
    gulfAseanSwing2030.criticalSanctionThreshold = 100 ∧
    gulfAseanSwing2030.payoffSingleUS < gulfAseanSwing2030.payoffDualStack 0 ∧
    gulfAseanSwing2030.payoffSingleCN < gulfAseanSwing2030.payoffDualStack 0 ∧
    gulfAseanSwing2030.payoffSingleUS < gulfAseanSwing2030.payoffDualStack 80 ∧
    taiwanMsad2030.usKineticNetScaled < 0 ∧ taiwanMsad2030.cnKineticNetScaled < 0 ∧
    taiwanMsad2030.usKineticNetScaled < taiwanMsad2030.usPeaceNetScaled ∧
    taiwanMsad2030.cnKineticNetScaled < taiwanMsad2030.cnPeaceNetScaled := by
  have h := third_market_multihoming_and_msad_corridor gulfAseanSwing2030 taiwanMsad2030 (by decide) (by decide) (by decide) (by decide)
  exact ⟨by decide, h.1.2.1, h.1.2.2.1, by decide, h.2.1.2.1, h.2.1.2.2, by decide, by decide⟩

/-! ## Section 9: Unified 2027–2037 Decadal Competition Master Synthesis Certificate -/

theorem us_china_2027_2037_master_synthesis :
    (usStack2027.autarkyFullStackOutput < usStack2027.coupledFullStackOutput cnStack2027 6000 ∧
     cnStack2027.autarkyFullStackOutput < cnStack2027.coupledFullStackOutput usStack2027 6000 ∧
     cnStack2027.cognitiveCloudRent < usStack2027.cognitiveCloudRent ∧
     usStack2027.physicalEmbodiedOutputQ < cnStack2027.physicalEmbodiedOutputQ) ∧
    (perezOpenSqueeze2030.closedFreeCashFlow perezOpenSqueeze2030.limitApiPrice < 0 ∧
     0 < perezOpenSqueeze2030.closedFreeCashFlow perezOpenSqueeze2030.pMono) ∧
    (cnOpticalSupernode2030.deliveredUnitTcoQ < usEuvCluster2030.deliveredUnitTcoQ ∧
     cnOpticalSupernode2030.syncStepRateQ 120 40 (by decide) (by decide) 1000000000 4096 < QPos.ofInt 30) ∧
    (cnIndigenization2027.yieldTrajNoEmbargo 5 < cnIndigenization2027.yCrossBps ∧
     cnIndigenization2027.yCrossBps ≤ cnIndigenization2027.yieldTrajEmbargo 5) ∧
    (calibratedDualDeadzone2027.deployedRatioQ 7 5 8 < calibratedDualDeadzone2027.deployedRatioQ 5 5 8 ∧
     calibratedDualDeadzone2027.deployedRatioQ 5 5 8 < calibratedDualDeadzone2027.deployedRatioQ 5 7 8) ∧
    (23 * iterateStep naBlocComputeRich2026.densityStep 9 naBlocComputeRich2026.dens0 <
     10 * iterateStep eaBlocHandicap2026.densityStep 9 eaBlocHandicap2026.dens0) ∧
    (compositeIndustrialPowerQ calibratedRegimeSensitivity2027.wCogStagnation (calibratedRegimeSensitivity2027.usAbsorbedRS 1) calibratedRegimeSensitivity2027.physPowerUS <
     compositeIndustrialPowerQ calibratedRegimeSensitivity2027.wCogStagnation (calibratedRegimeSensitivity2027.cnAbsorbedRS 1) calibratedRegimeSensitivity2027.physPowerCN) ∧
    (gulfAseanSwing2030.payoffSingleUS < gulfAseanSwing2030.payoffDualStack 0 ∧ gulfAseanSwing2030.payoffSingleCN < gulfAseanSwing2030.payoffDualStack 0 ∧
     taiwanMsad2030.usKineticNetScaled < 0 ∧ taiwanMsad2030.cnKineticNetScaled < 0) :=
  ⟨⟨witness_six_layer_2027_decoupling.2.2.1, witness_six_layer_2027_decoupling.2.2.2.1, witness_six_layer_2027_decoupling.2.2.2.2.1, witness_six_layer_2027_decoupling.2.2.2.2.2⟩,
   ⟨witness_open_weight_perez_squeeze_2030.2.2.2.2.1, witness_open_weight_perez_squeeze_2030.2.2.2.2.2⟩,
   ⟨witness_power_photonics_parity_and_hbm_wall_2030.2.2.1, witness_power_photonics_parity_and_hbm_wall_2030.2.2.2 1000000000 4096⟩,
   ⟨witness_j_curve_crossing_2027_2032.2.2.1, witness_j_curve_crossing_2027_2032.2.2.2.2.1⟩,
   ⟨witness_dual_deadzone_2027_2035.2.2.2.1, witness_dual_deadzone_2027_2035.2.2.2.2⟩,
   witness_embodied_scissors_2028_2035.2.2.1, witness_regime_conditional_2027_2037.2.1,
   ⟨witness_multihoming_and_msad_2027_2035.2.1, witness_multihoming_and_msad_2027_2035.2.2.1, witness_multihoming_and_msad_2027_2035.2.2.2.2.1, witness_multihoming_and_msad_2027_2035.2.2.2.2.2.1⟩⟩
end FutureHistory.USChinaCompetition
