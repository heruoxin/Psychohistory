/-
  FutureHistory.StochasticCI
  Stochastic Shock Propagation, 60% Credible Interval `[P20, P80]` Algebra,
  Discrete-Time Hazard Survival Bounds, Subcritical Hawkes Spectral Bounds,
  Cross-Regime Mixture CI Envelopes, and Decidable Civilizational Snapshot
  Certificates (2027–2077).

  Depends strictly on `FutureHistory.Basic`, `FutureHistory.Axioms`, and
  `FutureHistory.Regimes` (native Lean 4.37.1, zero Mathlib).
  Zero `sorry`, zero bare `axiom`. All theorems are machine-checked.
-/

import FutureHistory.Basic
import FutureHistory.Axioms
import FutureHistory.Regimes

namespace FutureHistory
namespace StochasticCI

/-! ============================================================================
    Section 1: Quantile 5-Tuple (`QuantileBand5`) & 60% CI Algebra
    ============================================================================ -/

/-- Ordered 5-quantile summary `(P10 ≤ P20 ≤ P50 ≤ P80 ≤ P90)` over scaled integers. -/
structure QuantileBand5 where
  (p10 p20 p50 p80 p90 : Int)
  h10_20 : p10 ≤ p20
  h20_50 : p20 ≤ p50
  h50_80 : p50 ≤ p80
  h80_90 : p80 ≤ p90
  deriving DecidableEq, Repr

namespace QuantileBand5
theorem ext {a b : QuantileBand5}
    (h10 : a.p10 = b.p10) (h20 : a.p20 = b.p20) (h50 : a.p50 = b.p50)
    (h80 : a.p80 = b.p80) (h90 : a.p90 = b.p90) : a = b := by
  cases a; cases b; simp only at h10 h20 h50 h80 h90
  subst h10; subst h20; subst h50; subst h80; subst h90; rfl

/-- Central 60% credible interval `[P20, P80]`. -/
def ci60 (q : QuantileBand5) : Interval := ⟨q.p20, q.p80, Int.le_trans q.h20_50 q.h50_80⟩

/-- Outer 80% credible interval `[P10, P90]`. -/
def ci80 (q : QuantileBand5) : Interval :=
  ⟨q.p10, q.p90, Int.le_trans q.h10_20 (Int.le_trans q.h20_50 (Int.le_trans q.h50_80 q.h80_90))⟩

/-- Degenerate singleton quantile band concentrated at `x`. -/
def point (x : Int) : QuantileBand5 :=
  ⟨x, x, x, x, x, Int.le_refl x, Int.le_refl x, Int.le_refl x, Int.le_refl x⟩

def width60 (q : QuantileBand5) : Int := q.ci60.width
def width80 (q : QuantileBand5) : Int := q.ci80.width
def lowerHalf60 (q : QuantileBand5) : Int := q.p50 - q.p20
def upperHalf60 (q : QuantileBand5) : Int := q.p80 - q.p50
def skew60 (q : QuantileBand5) : Int := q.upperHalf60 - q.lowerHalf60
def isUnitBps (q : QuantileBand5) : Prop := q.ci80.isUnitBps
def isNonneg (q : QuantileBand5) : Prop := 0 ≤ q.p10
/-- Bottom 20% catastrophic tail (`x < P20`). -/
def inLowerTail20 (q : QuantileBand5) (x : Int) : Prop := x < q.p20
/-- Top 20% hyper-singularity tail (`x > P80`). -/
def inUpperTail20 (q : QuantileBand5) (x : Int) : Prop := q.p80 < x

instance (q : QuantileBand5) : DecidablePred q.inLowerTail20 :=
  fun x => inferInstanceAs (Decidable (x < q.p20))
instance (q : QuantileBand5) : DecidablePred q.inUpperTail20 :=
  fun x => inferInstanceAs (Decidable (q.p80 < x))

theorem p50_mem_ci60 (q : QuantileBand5) : q.ci60.contains q.p50 := ⟨q.h20_50, q.h50_80⟩
theorem p50_mem_ci80 (q : QuantileBand5) : q.ci80.contains q.p50 :=
  ⟨Int.le_trans q.h10_20 q.h20_50, Int.le_trans q.h50_80 q.h80_90⟩
theorem ci60_subset_ci80 (q : QuantileBand5) : q.ci60.subset q.ci80 := ⟨q.h10_20, q.h80_90⟩
theorem width60_le_width80 (q : QuantileBand5) : q.width60 ≤ q.width80 :=
  Interval.width_le_of_subset q.ci60_subset_ci80
theorem ci60_isUnitBps_of_ci80 {q : QuantileBand5} (h : q.isUnitBps) : q.ci60.isUnitBps :=
  ⟨Int.le_trans h.1 q.h10_20, Int.le_trans q.h80_90 h.2⟩

theorem lowerHalf60_add_upperHalf60 (q : QuantileBand5) :
    q.lowerHalf60 + q.upperHalf60 = q.width60 := by
  simp only [lowerHalf60, upperHalf60, width60, Interval.width, ci60]; omega

/-- **Mutual Exclusivity & Exhaustive Partition Theorem (`tail_partition_60ci`)**:
    Every realization `x : Int` falls into **exactly one** of: Bottom 20% catastrophic
    tail (`x < P20`), central 60% corridor (`P20 ≤ x ≤ P80`), or Top 20% tail (`P80 < x`). -/
theorem tail_partition_60ci (q : QuantileBand5) (x : Int) :
    (q.inLowerTail20 x ∨ q.ci60.contains x ∨ q.inUpperTail20 x) ∧
    ¬ (q.inLowerTail20 x ∧ q.ci60.contains x) ∧
    ¬ (q.ci60.contains x ∧ q.inUpperTail20 x) ∧
    ¬ (q.inLowerTail20 x ∧ q.inUpperTail20 x) := by
  have h20_80 : q.p20 ≤ q.p80 := Int.le_trans q.h20_50 q.h50_80
  simp only [inLowerTail20, inUpperTail20, Interval.contains, ci60]; omega

theorem lowerTail_excludes_central_and_upper {q : QuantileBand5} {x : Int}
    (hx : q.inLowerTail20 x) : ¬ q.ci60.contains x ∧ ¬ q.inUpperTail20 x := by
  have hp := q.tail_partition_60ci x
  exact ⟨fun hc => hp.2.1 ⟨hx, hc⟩, fun hu => hp.2.2.2 ⟨hx, hu⟩⟩

theorem upperTail_excludes_central_and_lower {q : QuantileBand5} {x : Int}
    (hx : q.inUpperTail20 x) : ¬ q.ci60.contains x ∧ ¬ q.inLowerTail20 x := by
  have hp := q.tail_partition_60ci x
  exact ⟨fun hc => hp.2.2.1 ⟨hc, hx⟩, fun hl => hp.2.2.2 ⟨hl, hx⟩⟩

/-- Forward image under a monotone map `f`. -/
def mapMonotone (f : Int → Int) (hf : MonotoneInt f) (q : QuantileBand5) : QuantileBand5 :=
  ⟨f q.p10, f q.p20, f q.p50, f q.p80, f q.p90,
   hf q.h10_20, hf q.h20_50, hf q.h50_80, hf q.h80_90⟩

/-- Forward image under an antitone map `f` (reverses quantile order). -/
def mapAntitone (f : Int → Int) (hf : AntitoneInt f) (q : QuantileBand5) : QuantileBand5 :=
  ⟨f q.p90, f q.p80, f q.p50, f q.p20, f q.p10,
   hf q.h80_90, hf q.h50_80, hf q.h20_50, hf q.h10_20⟩

theorem mapMonotone_ci60_eq (f : Int → Int) (hf : MonotoneInt f) (q : QuantileBand5) :
    (q.mapMonotone f hf).ci60 = q.ci60.mapMonotone f hf := rfl
theorem mapAntitone_ci60_eq (f : Int → Int) (hf : AntitoneInt f) (q : QuantileBand5) :
    (q.mapAntitone f hf).ci60 = q.ci60.mapAntitone f hf := rfl
theorem mapMonotone_ci60_contains (f : Int → Int) (hf : MonotoneInt f)
    (q : QuantileBand5) {x : Int} (hx : q.ci60.contains x) :
    (q.mapMonotone f hf).ci60.contains (f x) :=
  Interval.monotone_interval_propagation f hf q.ci60 hx
theorem mapAntitone_ci60_contains (f : Int → Int) (hf : AntitoneInt f)
    (q : QuantileBand5) {x : Int} (hx : q.ci60.contains x) :
    (q.mapAntitone f hf).ci60.contains (f x) :=
  Interval.antitone_interval_propagation f hf q.ci60 hx
theorem mapMonotone_subset_of_subset (f : Int → Int) (hf : MonotoneInt f)
    {a b : QuantileBand5} (hsub : a.ci60.subset b.ci60) :
    (a.mapMonotone f hf).ci60.subset (b.mapMonotone f hf).ci60 :=
  Interval.mapMonotone_subset f hf hsub

/-- Comonotonic addition of two 5-quantile bands. -/
def add (a b : QuantileBand5) : QuantileBand5 :=
  ⟨a.p10 + b.p10, a.p20 + b.p20, a.p50 + b.p50, a.p80 + b.p80, a.p90 + b.p90,
   Int.add_le_add a.h10_20 b.h10_20, Int.add_le_add a.h20_50 b.h20_50,
   Int.add_le_add a.h50_80 b.h50_80, Int.add_le_add a.h80_90 b.h80_90⟩

/-- Non-negative scaling of a 5-quantile band (`c ≥ 0`). -/
def scaleNonneg (c : Int) (hc : 0 ≤ c) (q : QuantileBand5) : QuantileBand5 :=
  ⟨c * q.p10, c * q.p20, c * q.p50, c * q.p80, c * q.p90,
   Int.mul_le_mul_of_nonneg_left q.h10_20 hc, Int.mul_le_mul_of_nonneg_left q.h20_50 hc,
   Int.mul_le_mul_of_nonneg_left q.h50_80 hc, Int.mul_le_mul_of_nonneg_left q.h80_90 hc⟩

/-- Non-negative linear combination `c₁ * a + c₂ * b`. -/
def linearComb2 (c₁ c₂ : Int) (hc₁ : 0 ≤ c₁) (hc₂ : 0 ≤ c₂)
    (a b : QuantileBand5) : QuantileBand5 :=
  add (scaleNonneg c₁ hc₁ a) (scaleNonneg c₂ hc₂ b)

theorem linearComb2_ci60_contains {c₁ c₂ : Int} (hc₁ : 0 ≤ c₁) (hc₂ : 0 ≤ c₂)
    (a b : QuantileBand5) {x y : Int}
    (hx : a.ci60.contains x) (hy : b.ci60.contains y) :
    (linearComb2 c₁ c₂ hc₁ hc₂ a b).ci60.contains (c₁ * x + c₂ * y) :=
  Interval.add_contains
    (Interval.scaleNonneg_contains hc₁ hx) (Interval.scaleNonneg_contains hc₂ hy)

/-- Convex basis-point combination of two 5-quantile bands (`w ∈ [0, 10000]`). -/
def convexBps (w : Bps) (hw : w.isUnit) (a b : QuantileBand5) : QuantileBand5 :=
  mapMonotone (fun z => z / bpsScale)
    (fun _ _ h => int_ediv_le_ediv_of_pos (by decide : (0 : Int) < bpsScale) h)
    (linearComb2 w.val (bpsScale - w.val) hw.1
      (by unfold Bps.isUnit bpsScale at *; omega) a b)

theorem convexBps_ci60_eq (w : Bps) (hw : w.isUnit) (a b : QuantileBand5) :
    (convexBps w hw a b).ci60 = Interval.convex w hw a.ci60 b.ci60 := rfl

end QuantileBand5


/-! ============================================================================
    Section 2: Discrete-Time Hazard Rates, Cumulative Survival Lower Bounds,
               and Subcritical Hawkes Spectral Radius Theory
    ============================================================================ -/

/-- Pointwise dominance relation for equal-length discrete hazard lists. -/
inductive HazardLe {α : Type} [LE α] : List α → List α → Prop where
  | nil : HazardLe [] []
  | cons {a b : α} {tl₁ tl₂ : List α} : a ≤ b → HazardLe tl₁ tl₂ → HazardLe (a :: tl₁) (b :: tl₂)

/-- Exact rational cumulative survival probability `∏_t (1 - h_t)`. -/
def survivalProbQ : List QPos → QPos
  | [] => QPos.one
  | h :: hs => (QPos.one - h) * survivalProbQ hs

/-- Exact rational cumulative outbreak probability `1 - ∏_t (1 - h_t)`. -/
def cumEventProbQ (hs : List QPos) : QPos := QPos.one - survivalProbQ hs

/-- Sum of discrete rational hazard rates `∑_t h_t`. -/
def hazardSumQ : List QPos → QPos
  | [] => QPos.zero
  | h :: hs => h + hazardSumQ hs

def allUnitQ (hs : List QPos) : Prop := ∀ h ∈ hs, h.isUnit

private theorem qpos_one_isNonneg : QPos.one.isNonneg := by change (0 : Int) ≤ 1; omega
private theorem qpos_one_isPos : QPos.one.isPos := by change (0 : Int) < 1; omega

theorem hazardSumQ_nonneg {hs : List QPos} (hu : allUnitQ hs) : (hazardSumQ hs).isNonneg := by
  induction hs with
  | nil => simp [hazardSumQ, QPos.isNonneg]
  | cons h tl ih =>
      exact Regimes.qpos_add_nonneg (hu h (by simp)).1 (ih (fun x hx => hu x (by simp [hx])))

theorem survivalProbQ_isUnit {hs : List QPos} (hu : allUnitQ hs) : (survivalProbQ hs).isUnit := by
  induction hs with
  | nil => exact ⟨qpos_one_isNonneg, by change (1 : Int) ≤ 1; omega⟩
  | cons h tl ih =>
      have hh : h.isUnit := hu h (by simp)
      have htl : (survivalProbQ tl).isUnit := ih (fun x hx => hu x (by simp [hx]))
      have h1h_nn : (QPos.one - h).isNonneg :=
        Regimes.qpos_sub_nonneg_of_le ((QPos.unit_iff h).mp hh).2
      have h1h_le1 : QPos.one - h ≤ QPos.one := by
        rw [Regimes.qpos_sub_le_iff_le_add]; exact Regimes.qpos_le_add_of_nonneg hh.1
      rw [QPos.unit_iff]
      refine ⟨(QPos.nonneg_iff_zero_le _).mp (QPos.mul_nonneg h1h_nn htl.1), ?_⟩
      have hm := QPos.mul_le_mul h1h_le1 ((QPos.unit_iff _).mp htl).2 htl.1 qpos_one_isNonneg
      exact QPos.le_trans hm (QPos.le_of_equiv (QPos.mul_one QPos.one))

theorem survivalProbQ_append (hs₁ hs₂ : List QPos) :
    (survivalProbQ (hs₁ ++ hs₂)).equiv (survivalProbQ hs₁ * survivalProbQ hs₂) := by
  induction hs₁ with
  | nil =>
      exact QPos.equiv_symm (QPos.equiv_trans (QPos.mul_comm QPos.one _) (QPos.mul_one _))
  | cons h tl ih =>
      simp only [List.cons_append, survivalProbQ]
      exact QPos.equiv_trans (QPos.mul_congr (QPos.equiv_refl _) ih)
        (QPos.equiv_symm (Regimes.qpos_mul_assoc _ _ _))

/-- **Exact Discrete-Time Bernoulli Survival Lower Bound**: `1 - ∑ h_t ≤ ∏ (1 - h_t)`. -/
theorem survivalProbQ_bernoulli_lower_bound {hs : List QPos} (hu : allUnitQ hs) :
    QPos.one - hazardSumQ hs ≤ survivalProbQ hs := by
  induction hs with
  | nil =>
      apply QPos.le_of_equiv; unfold QPos.equiv
      simp only [Regimes.qpos_sub_num, Regimes.qpos_sub_denInt, Regimes.qpos_one_num,
        Regimes.qpos_one_denInt]; decide
  | cons h tl ih =>
      have hh : h.isUnit := hu h (by simp)
      have hutl : allUnitQ tl := fun x hx => hu x (by simp [hx])
      have h1h_nn : (QPos.one - h).isNonneg :=
        Regimes.qpos_sub_nonneg_of_le ((QPos.unit_iff h).mp hh).2
      have hmul := QPos.mul_le_mul_of_nonneg_left h1h_nn (ih hutl)
      have hstep := Regimes.qpos_le_add_of_nonneg (a := QPos.one - (h + hazardSumQ tl))
        (QPos.mul_nonneg hh.1 (hazardSumQ_nonneg hutl))
      have hid : ((QPos.one - (h + hazardSumQ tl)) + h * hazardSumQ tl).equiv
          ((QPos.one - h) * (QPos.one - hazardSumQ tl)) := by
        unfold QPos.equiv
        simp only [Regimes.qpos_add_num, Regimes.qpos_sub_num, Regimes.qpos_mul_num,
          QPos.add_denInt, Regimes.qpos_sub_denInt, QPos.mul_denInt,
          Regimes.qpos_one_num, Regimes.qpos_one_denInt]; grind
      exact QPos.le_trans (Regimes.qpos_equiv_le_right hid hstep) hmul

/-- **Exact Union Upper Bound**: `1 - ∏ (1 - h_t) ≤ ∑ h_t`. -/
theorem cumEventProbQ_le_hazardSumQ {hs : List QPos} (hu : allUnitQ hs) :
    cumEventProbQ hs ≤ hazardSumQ hs := by
  have hb := survivalProbQ_bernoulli_lower_bound hu
  rw [Regimes.qpos_sub_le_iff_le_add] at hb
  unfold cumEventProbQ; rw [Regimes.qpos_sub_le_iff_le_add]
  exact Regimes.qpos_equiv_le_right (QPos.add_comm (survivalProbQ hs) (hazardSumQ hs)) hb

theorem survivalProbQ_antitone_pointwise {hs₁ hs₂ : List QPos}
    (hu₁ : allUnitQ hs₁) (hu₂ : allUnitQ hs₂) (hle : HazardLe hs₁ hs₂) :
    survivalProbQ hs₂ ≤ survivalProbQ hs₁ := by
  induction hle with
  | nil => exact QPos.le_refl QPos.one
  | @cons a b tl₁ tl₂ hab _ ih =>
      have h1a_nn : (QPos.one - a).isNonneg :=
        Regimes.qpos_sub_nonneg_of_le ((QPos.unit_iff a).mp (hu₁ a (by simp))).2
      have hu₁' : allUnitQ tl₁ := fun x hx => hu₁ x (by simp [hx])
      have hu₂' : allUnitQ tl₂ := fun x hx => hu₂ x (by simp [hx])
      exact QPos.mul_le_mul (QPos.sub_le_sub (QPos.le_refl _) hab)
        (ih hu₁' hu₂') (survivalProbQ_isUnit hu₂').1 h1a_nn

/-- **Pointwise Hazard Monotonicity**: `∀ t, h_t ≤ h'_t → P_cum(h) ≤ P_cum(h')`. -/
theorem cumEventProbQ_mono_pointwise {hs₁ hs₂ : List QPos}
    (hu₁ : allUnitQ hs₁) (hu₂ : allUnitQ hs₂) (hle : HazardLe hs₁ hs₂) :
    cumEventProbQ hs₁ ≤ cumEventProbQ hs₂ :=
  QPos.sub_le_sub (QPos.le_refl QPos.one) (survivalProbQ_antitone_pointwise hu₁ hu₂ hle)

/-- Basis-point floor-scaled cumulative survival `∏_t (1 - h_t)`. -/
def survivalProbBps : List Bps → Bps
  | [] => Bps.one
  | h :: hs => (survivalProbBps hs).mul h.comp

def cumEventProbBps (hs : List Bps) : Bps := (survivalProbBps hs).comp

def hazardSumBps : List Bps → Int
  | [] => 0
  | h :: hs => h.val + hazardSumBps hs

def allUnitBps (hs : List Bps) : Prop := ∀ h ∈ hs, h.isUnit

theorem survivalProbBps_isUnit {hs : List Bps} (hu : allUnitBps hs) :
    (survivalProbBps hs).isUnit := by
  induction hs with
  | nil => exact ⟨by decide, by decide⟩
  | cons h tl ih =>
      exact Bps.mul_isUnit (ih (fun x hx => hu x (by simp [hx])))
        (Bps.comp_isUnit (hu h (by simp)))

theorem cumEventProbBps_isUnit {hs : List Bps} (hu : allUnitBps hs) :
    (cumEventProbBps hs).isUnit :=
  Bps.comp_isUnit (survivalProbBps_isUnit hu)

/-- **Rounding-Adjusted Bernoulli Lower Bound in `Bps`**:
    Each floor multiply loses `< 1 Bps`, so `10000 - ∑ h_t - |hs| ≤ survivalProbBps hs`. -/
theorem survivalProbBps_bernoulli_floor_bound {hs : List Bps} (hu : allUnitBps hs) :
    bpsScale - hazardSumBps hs - (hs.length : Int) ≤ (survivalProbBps hs).val := by
  induction hs with
  | nil => simp [survivalProbBps, hazardSumBps, Bps.one]
  | cons h tl ih =>
      have hh : h.isUnit := hu h (by simp)
      have hutl : allUnitBps tl := fun x hx => hu x (by simp [hx])
      have hih := ih hutl
      have hs_unit := survivalProbBps_isUnit hutl
      let s := (survivalProbBps tl).val
      let c := bpsScale - h.val
      have hdiv := Int.mul_ediv_add_emod (s * c) bpsScale
      have hrem_lt : (s * c) % bpsScale < bpsScale :=
        Int.emod_lt_of_pos _ (by decide : (0 : Int) < bpsScale)
      have hprod_ge : bpsScale * (s - h.val) ≤ s * c := by
        have hsc : 0 ≤ h.val * (bpsScale - s) := Int.mul_nonneg hh.1 (by have := hs_unit.2; omega)
        have hid : s * c - bpsScale * (s - h.val) = h.val * (bpsScale - s) := by dsimp [c]; grind
        omega
      have hstep_ge : s - h.val - 1 ≤ (s * c) / bpsScale := by
        by_cases hle : s - h.val - 1 ≤ (s * c) / bpsScale
        · exact hle
        · have hm := Int.mul_le_mul_of_nonneg_left (show (s * c) / bpsScale + 1 ≤ s - h.val - 1 by omega)
            (by decide : (0 : Int) ≤ bpsScale)
          rw [Int.mul_add, Int.mul_one] at hm
          have hsub : bpsScale * (s - h.val - 1) = bpsScale * (s - h.val) - bpsScale := by
            rw [Int.mul_sub, Int.mul_one]
          unfold bpsScale at *; omega
      change bpsScale - (h.val + hazardSumBps tl) - ((tl.length + 1 : Nat) : Int) ≤ (s * c) / bpsScale
      rw [Int.natCast_add, Int.natCast_one]; omega

/-- Pointwise dominance of `Bps` hazard sequences preserves cumulative event probability. -/
theorem cumEventProbBps_mono_pointwise {hs₁ hs₂ : List Bps}
    (hu₁ : allUnitBps hs₁) (hu₂ : allUnitBps hs₂) (hle : HazardLe hs₁ hs₂) :
    cumEventProbBps hs₁ ≤ cumEventProbBps hs₂ := by
  have hsurv : survivalProbBps hs₂ ≤ survivalProbBps hs₁ := by
    induction hle with
    | nil => exact Bps.le_refl Bps.one
    | @cons a b tl₁ tl₂ hab _ ih =>
        have hutl₁ : allUnitBps tl₁ := fun x hx => hu₁ x (by simp [hx])
        have hutl₂ : allUnitBps tl₂ := fun x hx => hu₂ x (by simp [hx])
        have hcomp : b.comp ≤ a.comp := by simp only [Bps.le_iff, Bps.comp] at *; omega
        exact Bps.mul_le_mul (ih hutl₁ hutl₂) hcomp
          (Bps.comp_isUnit (hu₂ b (by simp))).1 (survivalProbBps_isUnit hutl₁).1
  simp only [Bps.le_iff, cumEventProbBps, Bps.comp] at *; omega

/-- Finite geometric cascade sum `∑_{k=0}^{n} ρ^k` in `QPos`. -/
def geomPartialQ (rho : QPos) : Nat → QPos
  | 0 => QPos.one
  | n + 1 => QPos.one + rho * geomPartialQ rho n

/-- Exact rational Leontief–Hawkes cascade amplification multiplier `(1 - ρ)⁻¹`. -/
def cascadeMultQ (rho : Bps) (hsub : rho.val < bpsScale) : QPos :=
  have hpos : 0 < (QPos.one - QPos.ofBps rho).num := by
    change 0 < (1 : Int) * (bpsScaleNat : Int) + (-rho.val) * (1 : Int)
    unfold bpsScale bpsScaleNat at *; omega
  QPos.divPos QPos.one (QPos.one - QPos.ofBps rho) hpos

/-- Basis-point scaled cascade amplification multiplier `⌊10⁸ / (10000 - ρ)⌋`. -/
def cascadeMultBps (rho : Bps) : Int := (bpsScale * bpsScale) / (bpsScale - rho.val)

theorem cascadeMultQ_identity (rho : Bps) (hsub : rho.val < bpsScale) :
    ((QPos.one - QPos.ofBps rho) * cascadeMultQ rho hsub).equiv QPos.one :=
  QPos.equiv_trans (QPos.mul_comm _ _)
    (Regimes.qpos_divPos_mul_self QPos.one (QPos.one - QPos.ofBps rho) _)

theorem cascadeMultQ_ge_one {rho : Bps} (hr0 : rho.isNonneg) (hsub : rho.val < bpsScale) :
    QPos.one ≤ cascadeMultQ rho hsub := by
  unfold cascadeMultQ; rw [Regimes.qpos_le_divPos_iff]
  have hle : QPos.one - QPos.ofBps rho ≤ QPos.one := by
    rw [Regimes.qpos_sub_le_iff_le_add]; exact Regimes.qpos_le_add_of_nonneg hr0
  exact QPos.le_trans (QPos.le_of_equiv (QPos.equiv_trans (QPos.mul_comm _ _) (QPos.mul_one _))) hle

/-- **Strict Monotonicity of Cascade Amplification**: `r₁ < r₂ < 1 → R(r₁) < R(r₂)`. -/
theorem cascadeMultQ_strict_mono {r₁ r₂ : Bps}
    (h1 : r₁.val < bpsScale) (h2 : r₂.val < bpsScale) (hlt : r₁ < r₂) :
    cascadeMultQ r₁ h1 < cascadeMultQ r₂ h2 := by
  unfold cascadeMultQ
  have hden1 : 0 < (QPos.one - QPos.ofBps r₁).num := by
    change 0 < (1 : Int) * (bpsScaleNat : Int) + (-r₁.val) * (1 : Int)
    unfold bpsScale bpsScaleNat at *; omega
  have hden2 : 0 < (QPos.one - QPos.ofBps r₂).num := by
    change 0 < (1 : Int) * (bpsScaleNat : Int) + (-r₂.val) * (1 : Int)
    unfold bpsScale bpsScaleNat at *; omega
  have hden_lt : QPos.one - QPos.ofBps r₂ < QPos.one - QPos.ofBps r₁ := by
    apply Regimes.qpos_lt_of_sub_pos
    have hpos := Regimes.qpos_sub_pos_of_lt ((QPos.ofBps_lt_iff r₁ r₂).mpr hlt)
    have heq : ((QPos.one - QPos.ofBps r₁) - (QPos.one - QPos.ofBps r₂)).equiv
        (QPos.ofBps r₂ - QPos.ofBps r₁) := by
      unfold QPos.equiv
      simp only [Regimes.qpos_sub_num, Regimes.qpos_sub_denInt,
        Regimes.qpos_one_num, Regimes.qpos_one_denInt]; grind
    exact Regimes.qpos_pos_of_equiv (QPos.equiv_symm heq) hpos
  have hinv_lt : (QPos.one - QPos.ofBps r₁).inv hden1 < (QPos.one - QPos.ofBps r₂).inv hden2 := by
    change (QPos.one - QPos.ofBps r₁).denInt * ((QPos.one - QPos.ofBps r₂).inv hden2).denInt <
      (QPos.one - QPos.ofBps r₂).denInt * ((QPos.one - QPos.ofBps r₁).inv hden1).denInt
    rw [QPos.inv_denInt, QPos.inv_denInt,
        Int.mul_comm (QPos.one - QPos.ofBps r₁).denInt,
        Int.mul_comm (QPos.one - QPos.ofBps r₂).denInt]
    exact hden_lt
  exact QPos.mul_lt_mul_of_pos_left qpos_one_isPos hinv_lt

/-- **Finite-Order Hawkes Cascade Uniform Upper Bound**: `∑_{k=0}^{n} ρ^k ≤ (1 - ρ)⁻¹`. -/
theorem geomPartialQ_le_cascadeMultQ {rho : Bps} (hr0 : rho.isNonneg) (hsub : rho.val < bpsScale)
    (n : Nat) : geomPartialQ (QPos.ofBps rho) n ≤ cascadeMultQ rho hsub := by
  induction n with
  | zero => exact cascadeMultQ_ge_one hr0 hsub
  | succ n ih =>
      simp only [geomPartialQ]
      have hr0q : (QPos.ofBps rho).isNonneg := hr0
      have hadd := QPos.add_le_add (QPos.le_refl QPos.one) (QPos.mul_le_mul_of_nonneg_left hr0q ih)
      have hfix : (QPos.one + QPos.ofBps rho * cascadeMultQ rho hsub).equiv (cascadeMultQ rho hsub) := by
        have hdist : (cascadeMultQ rho hsub - QPos.ofBps rho * cascadeMultQ rho hsub).equiv QPos.one :=
          QPos.equiv_trans (by
            unfold QPos.equiv
            simp only [Regimes.qpos_sub_num, Regimes.qpos_mul_num, Regimes.qpos_sub_denInt,
              QPos.mul_denInt, Regimes.qpos_one_num, Regimes.qpos_one_denInt]; grind)
            (cascadeMultQ_identity rho hsub)
        exact QPos.equiv_trans
          (QPos.equiv_symm (QPos.add_congr hdist (QPos.equiv_refl _)))
          (Regimes.qpos_add_sub_cancel _ _)
      exact Regimes.qpos_equiv_le_right hfix hadd

/-- Three-regime Hawkes spectral radius profile (`0 ≤ ρ_S < ρ_L < ρ_E < 10000`). -/
structure HawkesSpectralProfile where
  rhoS : Bps
  rhoL : Bps
  rhoE : Bps
  h_nonneg : rhoS.isNonneg
  h_SL : rhoS < rhoL
  h_LE : rhoL < rhoE
  h_subcrit : rhoE.val < bpsScale
  deriving DecidableEq, Repr

namespace HawkesSpectralProfile

def rho (P : HawkesSpectralProfile) : Regime → Bps
  | .Stagnation => P.rhoS | .Linear => P.rhoL | .Exponential => P.rhoE

theorem all_subcritical (P : HawkesSpectralProfile) (r : Regime) : (P.rho r).val < bpsScale := by
  have h1 := P.h_SL; have h2 := P.h_LE; have h3 := P.h_subcrit
  cases r <;> simp only [rho, Bps.lt_iff] at * <;> omega

def effectiveRhoBps (P : HawkesSpectralProfile) (w : RegimeWeights) : Int :=
  w.expected (fun r => (P.rho r).val)

theorem effectiveRhoBps_subcritical (P : HawkesSpectralProfile) (w : RegimeWeights) :
    0 ≤ P.effectiveRhoBps w ∧ P.effectiveRhoBps w < bpsScale := by
  have h0 : 0 ≤ P.rhoS.val := P.h_nonneg
  have h1 : P.rhoS.val < P.rhoL.val := P.h_SL
  have h2 : P.rhoL.val < P.rhoE.val := P.h_LE
  have h3 := P.h_subcrit
  have hb := w.expected_bounds (fun r => (P.rho r).val) (lo := P.rhoS.val) (hi := P.rhoE.val)
    ⟨by simp [rho], by simp [rho]; omega⟩
    ⟨by simp [rho]; omega, by simp [rho]; omega⟩
    ⟨by simp [rho]; omega, by simp [rho]⟩
  exact ⟨Int.le_trans h0 hb.1, Int.lt_of_le_of_lt hb.2 h3⟩

/-- Strict ordering of Leontief–Hawkes cascade multipliers: `R_S < R_L < R_E`. -/
theorem multipliers_strictly_ordered (P : HawkesSpectralProfile) :
    cascadeMultQ P.rhoS (P.all_subcritical .Stagnation) <
      cascadeMultQ P.rhoL (P.all_subcritical .Linear) ∧
    cascadeMultQ P.rhoL (P.all_subcritical .Linear) <
      cascadeMultQ P.rhoE (P.all_subcritical .Exponential) :=
  ⟨cascadeMultQ_strict_mono _ _ P.h_SL, cascadeMultQ_strict_mono _ _ P.h_LE⟩

end HawkesSpectralProfile

/-- **Calibrated 2026 Three-Regime Hawkes Spectral Profile** (`02_SHOCK_TAXONOMY_BAYESIAN.md` §4.2). -/
def hawkes2026Calibrated : HawkesSpectralProfile :=
  ⟨⟨2951⟩, ⟨4099⟩, ⟨5246⟩, by decide, by decide, by decide, by decide⟩

/-- Machine-checked witness: `ρ_S = 2951 < ρ_L = 4099 < ρ_E = 5246 < 10000`,
    `R_S ≈ 1.42× < R_L ≈ 1.69× < R_E ≈ 2.10×`, scaling `0.72 / 1.00 / 1.28`,
    and `SR-03`/`RC06` Taiwan containment identity (`12500 + 4500 = 17000`, `4453 ≤ 17000`). -/
theorem hawkes2026_spectral_and_rc06_witness :
    hawkes2026Calibrated.rhoS.val = 2951 ∧
    hawkes2026Calibrated.rhoL.val = 4099 ∧
    hawkes2026Calibrated.rhoE.val = 5246 ∧
    cascadeMultBps hawkes2026Calibrated.rhoS = 14186 ∧
    cascadeMultBps hawkes2026Calibrated.rhoL = 16946 ∧
    cascadeMultBps hawkes2026Calibrated.rhoE = 21034 ∧
    cascadeMultBps hawkes2026Calibrated.rhoS < cascadeMultBps hawkes2026Calibrated.rhoL ∧
    cascadeMultBps hawkes2026Calibrated.rhoL < cascadeMultBps hawkes2026Calibrated.rhoE ∧
    (7200 * hawkes2026Calibrated.rhoL.val) / 10000 = 2951 ∧
    (12800 * hawkes2026Calibrated.rhoL.val) / 10000 = 5246 ∧
    hawkes2026Calibrated.effectiveRhoBps regimePrior2026 = 4157 ∧
    (12500 : Int) + 4500 = 17000 ∧ (4453 : Int) ≤ 17000 := by
  decide


/-! ============================================================================
    Section 3: Cross-Regime Mixture CI Envelope Theorems
    ============================================================================ -/

/-- Componentwise regime-weighted expected 5-quantile band. -/
def regimeExpectedBand (w : RegimeWeights) (q : Regime → QuantileBand5) : QuantileBand5 :=
  ⟨w.expected (fun r => (q r).p10), w.expected (fun r => (q r).p20),
   w.expected (fun r => (q r).p50), w.expected (fun r => (q r).p80),
   w.expected (fun r => (q r).p90),
   w.expected_mono (fun r => (q r).h10_20), w.expected_mono (fun r => (q r).h20_50),
   w.expected_mono (fun r => (q r).h50_80), w.expected_mono (fun r => (q r).h80_90)⟩

/-- Cross-regime hull envelope `QuantileBand5` with weighted-expected median. -/
def regimeEnvelopeBand (w : RegimeWeights) (q : Regime → QuantileBand5) : QuantileBand5 :=
  let env60 := Regimes.regimeEnvelope (fun r => (q r).ci60)
  let env80 := Regimes.regimeEnvelope (fun r => (q r).ci80)
  let med := w.expected (fun r => (q r).p50)
  have hsub : env60.subset env80 := by
    have hlo : ∀ r : Regime, env80.lo ≤ (q r).p20 := fun r =>
      Int.le_trans (Regimes.regimeEnvelope_contains_branch (fun r => (q r).ci80) r).1 (q r).h10_20
    have hhi : ∀ r : Regime, (q r).p80 ≤ env80.hi := fun r =>
      Int.le_trans (q r).h80_90 (Regimes.regimeEnvelope_contains_branch (fun r => (q r).ci80) r).2
    constructor
    · dsimp only [env60, Regimes.regimeEnvelope, Interval.hull, QuantileBand5.ci60]
      have hS := hlo .Stagnation; have hL := hlo .Linear; have hE := hlo .Exponential; omega
    · dsimp only [env60, Regimes.regimeEnvelope, Interval.hull, QuantileBand5.ci60]
      have hS := hhi .Stagnation; have hL := hhi .Linear; have hE := hhi .Exponential; omega
  have hmed : env60.lo ≤ med ∧ med ≤ env60.hi :=
    w.expected_bounds (fun r => (q r).p50)
      ⟨Int.le_trans (Regimes.regimeEnvelope_contains_branch (fun r => (q r).ci60) .Stagnation).1 (q .Stagnation).h20_50,
       Int.le_trans (q .Stagnation).h50_80 (Regimes.regimeEnvelope_contains_branch (fun r => (q r).ci60) .Stagnation).2⟩
      ⟨Int.le_trans (Regimes.regimeEnvelope_contains_branch (fun r => (q r).ci60) .Linear).1 (q .Linear).h20_50,
       Int.le_trans (q .Linear).h50_80 (Regimes.regimeEnvelope_contains_branch (fun r => (q r).ci60) .Linear).2⟩
      ⟨Int.le_trans (Regimes.regimeEnvelope_contains_branch (fun r => (q r).ci60) .Exponential).1 (q .Exponential).h20_50,
       Int.le_trans (q .Exponential).h50_80 (Regimes.regimeEnvelope_contains_branch (fun r => (q r).ci60) .Exponential).2⟩
  ⟨env80.lo, env60.lo, med, env60.hi, env80.hi, hsub.1, hmed.1, hmed.2, hsub.2⟩

theorem regimeExpectedBand_ci60_eq (w : RegimeWeights) (q : Regime → QuantileBand5) :
    (regimeExpectedBand w q).ci60 = w.expectedInterval (fun r => (q r).ci60) := rfl
theorem regimeExpectedBand_ci80_eq (w : RegimeWeights) (q : Regime → QuantileBand5) :
    (regimeExpectedBand w q).ci80 = w.expectedInterval (fun r => (q r).ci80) := rfl

/-- **Cross-Regime Mixture CI Envelope Theorem**: weighted-expected `[P20, P80]`
    and `[P10, P90]`, every single regime branch, and the expected median all sit
    strictly inside the cross-regime hull envelope, with bounded width. -/
theorem mixture_ci_envelope_theorem (w : RegimeWeights) (q : Regime → QuantileBand5) :
    let expBand := regimeExpectedBand w q
    let env60 := Regimes.regimeEnvelope (fun r => (q r).ci60)
    let env80 := Regimes.regimeEnvelope (fun r => (q r).ci80)
    expBand.ci60.subset env60 ∧ expBand.ci80.subset env80 ∧
    (∀ r : Regime, (q r).ci60.subset env60) ∧
    expBand.ci60.contains expBand.p50 ∧ env60.contains expBand.p50 ∧
    expBand.width60 ≤ env60.width := by
  intro expBand env60 env80
  have hsub60 := Regimes.expectedInterval_subset_regimeEnvelope w (fun r => (q r).ci60)
  have hsub80 := Regimes.expectedInterval_subset_regimeEnvelope w (fun r => (q r).ci80)
  exact ⟨hsub60, hsub80,
    fun r => Regimes.regimeEnvelope_contains_branch (fun r => (q r).ci60) r,
    expBand.p50_mem_ci60, Interval.contains_of_subset hsub60 expBand.p50_mem_ci60,
    Interval.width_le_of_subset hsub60⟩

/-- **Combined CDF–Quantile Envelope Soundness**: ≥ 60% mixture mass inside hull. -/
theorem mixture_cdf_and_tail_bound (F : Regimes.RegimeCDFFamily)
    (q : Regime → QuantileBand5) (hmatch : ∀ r, F.interval r = (q r).ci60)
    (w : RegimeWeights) :
    let env := (regimeEnvelopeBand w q).ci60
    F.mixCDF w (env.lo - 1) ≤ 2000 ∧ 8000 ≤ F.mixCDF w env.hi ∧
    6000 ≤ F.mixCDF w env.hi - F.mixCDF w (env.lo - 1) := by
  have h := F.mixture_60pct_credible_envelope_theorem w
  have heq : Regimes.regimeEnvelope F.interval = (regimeEnvelopeBand w q).ci60 := by
    rw [show F.interval = fun r => (q r).ci60 from funext hmatch]; rfl
  rw [heq] at h; exact ⟨h.1, h.2.1, h.2.2.1⟩


/-! ============================================================================
    Section 4: Decidable Civilizational Snapshot Certificate Protocol
               (Python MC JSON -> Lean 4 Kernel `by decide` Verification)
    ============================================================================ -/

/-- Unverified raw 5-quantile record exported by the Python Monte Carlo engine. -/
structure RawQuantile5 where
  (p10 p20 p50 p80 p90 : Int)
  deriving DecidableEq, Repr

namespace RawQuantile5
def isOrdered (r : RawQuantile5) : Bool :=
  decide (r.p10 ≤ r.p20 ∧ r.p20 ≤ r.p50 ∧ r.p50 ≤ r.p80 ∧ r.p80 ≤ r.p90)
def isValidUnitBps (r : RawQuantile5) : Bool :=
  r.isOrdered && decide (0 ≤ r.p10 ∧ r.p90 ≤ bpsScale)
def isValidNonneg (r : RawQuantile5) : Bool :=
  r.isOrdered && decide (0 ≤ r.p10)
def toBand? (r : RawQuantile5) : Option QuantileBand5 :=
  if h : r.p10 ≤ r.p20 ∧ r.p20 ≤ r.p50 ∧ r.p50 ≤ r.p80 ∧ r.p80 ≤ r.p90 then
    some ⟨r.p10, r.p20, r.p50, r.p80, r.p90, h.1, h.2.1, h.2.2.1, h.2.2.2⟩
  else none
theorem toBand_of_isOrdered {r : RawQuantile5} (h : r.isOrdered = true) :
    ∃ q : QuantileBand5, r.toBand? = some q ∧
      q.p10 = r.p10 ∧ q.p20 = r.p20 ∧ q.p50 = r.p50 ∧ q.p80 = r.p80 ∧ q.p90 = r.p90 := by
  unfold isOrdered at h; simp only [decide_eq_true_eq] at h
  exact ⟨⟨r.p10, r.p20, r.p50, r.p80, r.p90, h.1, h.2.1, h.2.2.1, h.2.2.2⟩,
    by simp [toBand?, h], rfl, rfl, rfl, rfl, rfl⟩
theorem isValidUnitBps_sound {r : RawQuantile5} (h : r.isValidUnitBps = true) :
    ∃ q : QuantileBand5, r.toBand? = some q ∧ q.isUnitBps ∧
      q.p10 = r.p10 ∧ q.p20 = r.p20 ∧ q.p50 = r.p50 ∧ q.p80 = r.p80 ∧ q.p90 = r.p90 := by
  unfold isValidUnitBps at h; simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  rcases toBand_of_isOrdered h.1 with ⟨q, hsome, h10, h20, h50, h80, h90⟩
  exact ⟨q, hsome, ⟨by simp [QuantileBand5.ci80, h10]; exact h.2.1,
    by simp [QuantileBand5.ci80, h90]; exact h.2.2⟩, h10, h20, h50, h80, h90⟩
theorem isValidNonneg_sound {r : RawQuantile5} (h : r.isValidNonneg = true) :
    ∃ q : QuantileBand5, r.toBand? = some q ∧ q.isNonneg ∧
      q.p10 = r.p10 ∧ q.p20 = r.p20 ∧ q.p50 = r.p50 ∧ q.p80 = r.p80 ∧ q.p90 = r.p90 := by
  unfold isValidNonneg at h; simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  rcases toBand_of_isOrdered h.1 with ⟨q, hsome, h10, h20, h50, h80, h90⟩
  exact ⟨q, hsome, by simp [QuantileBand5.isNonneg, h10]; exact h.2, h10, h20, h50, h80, h90⟩
end RawQuantile5

/-- Unverified raw regime probability triple (`S + L + E = 10000`). -/
structure RawRegimeWeights where
  (stagnation linear exponential : Int)
  deriving DecidableEq, Repr

namespace RawRegimeWeights
def isValid (w : RawRegimeWeights) : Bool :=
  decide (0 ≤ w.stagnation ∧ 0 ≤ w.linear ∧ 0 ≤ w.exponential ∧
    w.stagnation + w.linear + w.exponential = bpsScale)
theorem isValid_sound {w : RawRegimeWeights} (h : w.isValid = true) :
    ∃ rw : RegimeWeights, rw.stagnation.val = w.stagnation ∧
      rw.linear.val = w.linear ∧ rw.exponential.val = w.exponential := by
  unfold isValid at h; simp only [decide_eq_true_eq] at h
  exact ⟨⟨⟨w.stagnation⟩, ⟨w.linear⟩, ⟨w.exponential⟩, h.1, h.2.1, h.2.2.1, h.2.2.2⟩,
    rfl, rfl, rfl⟩
end RawRegimeWeights

/-- Unverified tripartite agency control box `(Old Human, Silicon AI, New Human)`. -/
structure RawSimplex3Box where
  (oldHuman siliconAI newHuman : RawQuantile5)
  deriving DecidableEq, Repr

namespace RawSimplex3Box
def isFeasible (b : RawSimplex3Box) : Bool :=
  b.oldHuman.isValidUnitBps && b.siliconAI.isValidUnitBps && b.newHuman.isValidUnitBps &&
  decide (b.oldHuman.p20 + b.siliconAI.p20 + b.newHuman.p20 ≤ bpsScale ∧
          bpsScale ≤ b.oldHuman.p80 + b.siliconAI.p80 + b.newHuman.p80 ∧
          b.oldHuman.p10 + b.siliconAI.p10 + b.newHuman.p10 ≤ bpsScale ∧
          bpsScale ≤ b.oldHuman.p90 + b.siliconAI.p90 + b.newHuman.p90)

theorem isFeasible_sound {b : RawSimplex3Box} (h : b.isFeasible = true) :
    ∃ (qO qS qN : QuantileBand5) (box60 : Simplex3Box),
      b.oldHuman.toBand? = some qO ∧ qO.isUnitBps ∧
      b.siliconAI.toBand? = some qS ∧ qS.isUnitBps ∧
      b.newHuman.toBand? = some qN ∧ qN.isUnitBps ∧
      box60.oldHuman = qO.ci60 ∧ box60.siliconAI = qS.ci60 ∧ box60.newHuman = qN.ci60 ∧
      box60.oldHuman.lo + box60.siliconAI.lo + box60.newHuman.lo ≤ bpsScale ∧
      bpsScale ≤ box60.oldHuman.hi + box60.siliconAI.hi + box60.newHuman.hi ∧
      qO.p10 + qS.p10 + qN.p10 ≤ bpsScale ∧
      bpsScale ≤ qO.p90 + qS.p90 + qN.p90 := by
  unfold isFeasible at h; simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  rcases h with ⟨⟨⟨hO, hS⟩, hN⟩, hsum⟩
  rcases RawQuantile5.isValidUnitBps_sound hO with ⟨qO, hOs, hOu, hO10, hO20, _, hO80, hO90⟩
  rcases RawQuantile5.isValidUnitBps_sound hS with ⟨qS, hSs, hSu, hS10, hS20, _, hS80, hS90⟩
  rcases RawQuantile5.isValidUnitBps_sound hN with ⟨qN, hNs, hNu, hN10, hN20, _, hN80, hN90⟩
  refine ⟨qO, qS, qN, ⟨qO.ci60, qS.ci60, qN.ci60⟩, hOs, hOu, hSs, hSu, hNs, hNu, rfl, rfl, rfl,
    ?_, ?_, ?_, ?_⟩
  · change qO.p20 + qS.p20 + qN.p20 ≤ bpsScale; rw [hO20, hS20, hN20]; exact hsum.1
  · change bpsScale ≤ qO.p80 + qS.p80 + qN.p80; rw [hO80, hS80, hN80]; exact hsum.2.1
  · rw [hO10, hS10, hN10]; exact hsum.2.2.1
  · rw [hO90, hS90, hN90]; exact hsum.2.2.2

end RawSimplex3Box

/-- **Civilizational Snapshot Certificate (`CivilizationalSnapshotCert`)**:
    Machine-checkable annual/epoch 60% CI snapshot exported by the Python MC engine. -/
structure CivilizationalSnapshotCert where
  yearOffset          : YearOffset
  isBaseline2026      : Bool
  regimeWeights       : RawRegimeWeights
  (dcElecShareBps laborShareBps debtToGdpBps : RawQuantile5)
  (taxBaseRatioBps bciPenetrationBps youthShareL1bBps : RawQuantile5)
  tripartiteCtrl      : RawSimplex3Box
  (primaryPowerTW_x100 aiDcPowerGW bioHeatCritTW_x100 : Int)
  (sanctuaryFloorBps hawkesRhoBps : Int)
  deriving DecidableEq, Repr

/-- **Decidable Boolean Certificate Verifier**: checks all simplex conservation laws,
    thermodynamic boundaries, quantile ordering, `Simplex3Box` feasibility, sanctuary
    floor compatibility, and strict Hawkes subcriticality. -/
def checkSnapshotValid (c : CivilizationalSnapshotCert) : Bool :=
  c.regimeWeights.isValid && c.dcElecShareBps.isValidUnitBps &&
  c.laborShareBps.isValidUnitBps && c.debtToGdpBps.isValidNonneg &&
  c.taxBaseRatioBps.isValidUnitBps && c.bciPenetrationBps.isValidUnitBps &&
  c.youthShareL1bBps.isValidUnitBps && c.tripartiteCtrl.isFeasible &&
  decide (0 < c.aiDcPowerGW ∧ 0 < c.primaryPowerTW_x100 ∧
          c.aiDcPowerGW * 100 ≤ c.primaryPowerTW_x100 * 1000 ∧
          c.primaryPowerTW_x100 < c.bioHeatCritTW_x100 ∧
          0 ≤ c.sanctuaryFloorBps ∧ c.sanctuaryFloorBps ≤ 3333 ∧
          c.sanctuaryFloorBps ≤ c.tripartiteCtrl.oldHuman.p80 ∧
          0 ≤ c.hawkesRhoBps ∧ c.hawkesRhoBps < bpsScale)

/-- Semantic mathematical invariants certified by `checkSnapshotValid`. -/
structure VerifiedSnapshot (c : CivilizationalSnapshotCert) : Prop where
  timeline_valid : 2027 ≤ c.yearOffset.toCalendarYear ∧ c.yearOffset.toCalendarYear ≤ 2077
  regime_valid   : ∃ rw : RegimeWeights,
    rw.stagnation.val = c.regimeWeights.stagnation ∧
    rw.linear.val = c.regimeWeights.linear ∧ rw.exponential.val = c.regimeWeights.exponential
  dc_elec_valid  : ∃ q : QuantileBand5, c.dcElecShareBps.toBand? = some q ∧ q.isUnitBps
  labor_valid    : ∃ q : QuantileBand5, c.laborShareBps.toBand? = some q ∧ q.isUnitBps
  debt_valid     : ∃ q : QuantileBand5, c.debtToGdpBps.toBand? = some q ∧ q.isNonneg
  tax_base_valid : ∃ q : QuantileBand5, c.taxBaseRatioBps.toBand? = some q ∧ q.isUnitBps
  bci_valid      : ∃ q : QuantileBand5, c.bciPenetrationBps.toBand? = some q ∧ q.isUnitBps
  youth_valid    : ∃ q : QuantileBand5, c.youthShareL1bBps.toBand? = some q ∧ q.isUnitBps
  simplex3_valid : ∃ (qO qS qN : QuantileBand5) (box60 : Simplex3Box),
    c.tripartiteCtrl.oldHuman.toBand? = some qO ∧ qO.isUnitBps ∧
    c.tripartiteCtrl.siliconAI.toBand? = some qS ∧ qS.isUnitBps ∧
    c.tripartiteCtrl.newHuman.toBand? = some qN ∧ qN.isUnitBps ∧
    box60.oldHuman = qO.ci60 ∧ box60.siliconAI = qS.ci60 ∧ box60.newHuman = qN.ci60 ∧
    box60.oldHuman.lo + box60.siliconAI.lo + box60.newHuman.lo ≤ bpsScale ∧
    bpsScale ≤ box60.oldHuman.hi + box60.siliconAI.hi + box60.newHuman.hi ∧
    qO.p10 + qS.p10 + qN.p10 ≤ bpsScale ∧ bpsScale ≤ qO.p90 + qS.p90 + qN.p90
  thermo_conservation :
    0 < c.aiDcPowerGW ∧ 0 < c.primaryPowerTW_x100 ∧
    c.aiDcPowerGW * 100 ≤ c.primaryPowerTW_x100 * 1000 ∧
    c.primaryPowerTW_x100 < c.bioHeatCritTW_x100
  sanctuary_feasible :
    0 ≤ c.sanctuaryFloorBps ∧ c.sanctuaryFloorBps ≤ 3333 ∧
    c.sanctuaryFloorBps ≤ c.tripartiteCtrl.oldHuman.p80
  hawkes_subcritical : 0 ≤ c.hawkesRhoBps ∧ c.hawkesRhoBps < bpsScale

/-- **Soundness Theorem (`checkSnapshotValid_sound`)**: `checkSnapshotValid c = true`
    guarantees all physical conservation laws, simplex feasibility, and quantile ordering. -/
theorem checkSnapshotValid_sound {c : CivilizationalSnapshotCert}
    (h : checkSnapshotValid c = true) : VerifiedSnapshot c := by
  unfold checkSnapshotValid at h; simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  rcases h with ⟨⟨⟨⟨⟨⟨⟨⟨hw, hdc⟩, hsL⟩, hd⟩, htb⟩, hbci⟩, hy⟩, hbox⟩, hphys⟩
  rcases RawQuantile5.isValidUnitBps_sound hdc with ⟨qdc, hqdc1, hqdc2, _⟩
  rcases RawQuantile5.isValidUnitBps_sound hsL with ⟨qsL, hqsL1, hqsL2, _⟩
  rcases RawQuantile5.isValidNonneg_sound hd with ⟨qd, hqd1, hqd2, _⟩
  rcases RawQuantile5.isValidUnitBps_sound htb with ⟨qtb, hqtb1, hqtb2, _⟩
  rcases RawQuantile5.isValidUnitBps_sound hbci with ⟨qbci, hqbci1, hqbci2, _⟩
  rcases RawQuantile5.isValidUnitBps_sound hy with ⟨qy, hqy1, hqy2, _⟩
  exact ⟨c.yearOffset.toCalendarYear_bounds, RawRegimeWeights.isValid_sound hw,
    ⟨qdc, hqdc1, hqdc2⟩, ⟨qsL, hqsL1, hqsL2⟩, ⟨qd, hqd1, hqd2⟩,
    ⟨qtb, hqtb1, hqtb2⟩, ⟨qbci, hqbci1, hqbci2⟩, ⟨qy, hqy1, hqy2⟩,
    RawSimplex3Box.isFeasible_sound hbox,
    ⟨hphys.1, hphys.2.1, hphys.2.2.1, hphys.2.2.2.1⟩,
    ⟨hphys.2.2.2.2.1, hphys.2.2.2.2.2.1, hphys.2.2.2.2.2.2.1⟩,
    ⟨hphys.2.2.2.2.2.2.2.1, hphys.2.2.2.2.2.2.2.2⟩⟩

/-- **Concrete Witness 1: 2026 Empirical Baseline Certificate** (`isBaseline2026 = true`). -/
def baseline2026Cert : CivilizationalSnapshotCert :=
  { yearOffset := YearOffset.first, isBaseline2026 := true
    regimeWeights := ⟨2472, 4542, 2986⟩
    dcElecShareBps := ⟨130, 140, 150, 165, 180⟩
    laborShareBps := ⟨5180, 5230, 5280, 5330, 5380⟩
    debtToGdpBps := ⟨9800, 9950, 10060, 10200, 10350⟩
    taxBaseRatioBps := ⟨5000, 5150, 5280, 5400, 5550⟩
    bciPenetrationBps := ⟨0, 0, 1, 2, 5⟩
    youthShareL1bBps := ⟨1200, 1400, 1600, 1800, 2000⟩
    tripartiteCtrl := ⟨⟨9550, 9600, 9650, 9700, 9750⟩,
                       ⟨240, 290, 340, 390, 440⟩, ⟨5, 8, 10, 15, 25⟩⟩
    primaryPowerTW_x100 := 1901, aiDcPowerGW := 40, bioHeatCritTW_x100 := 51000
    sanctuaryFloorBps := 2500, hawkesRhoBps := 4157 }

/-- **Concrete Witness 2: 2032 Perez Installation Bottleneck Peak Certificate**
    (`YearOffset = 5` → `2032`, anchored to `Regimes.markovTrajectory 6`). -/
def perez2032PeakCert : CivilizationalSnapshotCert :=
  { yearOffset := ⟨5, by decide⟩, isBaseline2026 := false
    regimeWeights := ⟨3392, 3680, 2928⟩
    dcElecShareBps := ⟨210, 280, 420, 680, 950⟩
    laborShareBps := ⟨4300, 4650, 4950, 5200, 5350⟩
    debtToGdpBps := ⟨10900, 11800, 12900, 14400, 16200⟩
    taxBaseRatioBps := ⟨4100, 4450, 4800, 5100, 5300⟩
    bciPenetrationBps := ⟨2, 5, 12, 35, 90⟩
    youthShareL1bBps := ⟨1450, 1650, 1900, 2200, 2500⟩
    tripartiteCtrl := ⟨⟨7800, 8250, 8750, 9150, 9450⟩,
                       ⟨520, 810, 1180, 1620, 2050⟩, ⟨15, 30, 70, 160, 320⟩⟩
    primaryPowerTW_x100 := 2150, aiDcPowerGW := 185, bioHeatCritTW_x100 := 51000
    sanctuaryFloorBps := 2500, hawkesRhoBps := 4045 }

theorem baseline2026Cert_valid : checkSnapshotValid baseline2026Cert = true := by decide
theorem perez2032PeakCert_valid : checkSnapshotValid perez2032PeakCert = true := by decide
theorem baseline2026Cert_verified : VerifiedSnapshot baseline2026Cert :=
  checkSnapshotValid_sound baseline2026Cert_valid
theorem perez2032PeakCert_verified : VerifiedSnapshot perez2032PeakCert :=
  checkSnapshotValid_sound perez2032PeakCert_valid

/-- Exact consistency link between the 2026/2032 certificates and upstream models
    (`Axioms.regimePrior2026`, `hawkes2026Calibrated`, `Regimes.markovTrajectory 6`). -/
theorem witnesses_match_upstream_models :
    baseline2026Cert.regimeWeights =
      ⟨regimePrior2026.stagnation.val, regimePrior2026.linear.val,
       regimePrior2026.exponential.val⟩ ∧
    baseline2026Cert.hawkesRhoBps = hawkes2026Calibrated.effectiveRhoBps regimePrior2026 ∧
    perez2032PeakCert.yearOffset.toCalendarYear = 2032 ∧
    perez2032PeakCert.regimeWeights =
      ⟨(Regimes.markovTrajectory 6).stagnation.val,
       (Regimes.markovTrajectory 6).linear.val,
       (Regimes.markovTrajectory 6).exponential.val⟩ ∧
    perez2032PeakCert.hawkesRhoBps =
      hawkes2026Calibrated.effectiveRhoBps (Regimes.markovTrajectory 6) ∧
    baseline2026Cert.regimeWeights.stagnation < perez2032PeakCert.regimeWeights.stagnation := by
  have hw6 := Regimes.perez_2032_unique_global_peak.2.2.2.1
  rw [hw6]; decide

end StochasticCI
end FutureHistory
